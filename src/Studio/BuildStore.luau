--!strict
-- Owns the floor and wall data and keeps it in sync with the parts in Workspace/Build (Studio-only).
-- Data is rebuilt from the parts' attributes when the folder is (re)bound, and the folder is
-- watched so deletes / Ctrl+Z / redo keep the data matching the parts.

local ChangeHistoryService = game:GetService("ChangeHistoryService")

local Builder = require(script.Parent.Builder)
local Config = require(script.Parent.Parent.Config)
local Grid = require(script.Parent.Parent.Core.Grid)
local FloorData = require(script.Parent.Parent.Core.FloorData)
local TileMerge = require(script.Parent.Parent.Core.TileMerge)
local WallData = require(script.Parent.Parent.Core.WallData)
local Walls = require(script.Parent.Parent.Core.Walls)
local Warnings = require(script.Parent.Parent.Core.Warnings)

local BuildStore = {}
BuildStore.__index = BuildStore

type Fields = {
	floors: FloorData.FloorData,
	walls: WallData.WallData,
	folder: Folder?,
	connections: { RBXScriptConnection },
	alignMode: Walls.AlignMode, -- used for new walls only; existing walls keep their Offset
	onWarning: ((string) -> ())?, -- called with a message when a placement skips duplicates
}
export type BuildStore = typeof(setmetatable({} :: Fields, BuildStore))

function BuildStore.new(alignMode: Walls.AlignMode): BuildStore
	local self = setmetatable(
		{
			floors = FloorData.new(),
			walls = WallData.new(),
			folder = nil,
			connections = {},
			alignMode = alignMode,
			onWarning = nil,
		} :: Fields,
		BuildStore
	)
	self:sync()
	return self
end

function BuildStore.unbind(self: BuildStore)
	for _, c in self.connections do
		c:Disconnect()
	end
	self.connections = {}
	self.folder = nil
	self.floors = FloorData.new()
	self.walls = WallData.new()
end

-- Add (or remove) the data covered by one of our parts. Other instances are ignored.
function BuildStore.apply(self: BuildStore, inst: Instance, adding: boolean)
	local rect = Builder.readFloorRect(inst)
	if rect then
		for _, t in TileMerge.tilesOf(rect) do
			if adding then
				FloorData.add(self.floors, t.x, t.z)
			else
				FloorData.remove(self.floors, t.x, t.z)
			end
		end
		return
	end
	local run = Builder.readWallRun(inst)
	if run then
		for _, e in Walls.edgesOf(run) do
			if adding then
				WallData.add(self.walls, e)
			else
				WallData.remove(self.walls, e)
			end
		end
	end
end

function BuildStore.bind(self: BuildStore, folder: Folder)
	self:unbind()
	self.folder = folder
	for _, child in folder:GetChildren() do
		self:apply(child, true)
	end
	table.insert(
		self.connections,
		folder.ChildAdded:Connect(function(child)
			self:apply(child, true)
		end)
	)
	table.insert(
		self.connections,
		folder.ChildRemoved:Connect(function(child)
			self:apply(child, false)
		end)
	)
end

-- Rebind if the Build folder was created, deleted or replaced since we last looked.
function BuildStore.sync(self: BuildStore)
	local folder = Builder.getBuildFolder(false)
	if folder == self.folder then
		return
	end
	if folder then
		self:bind(folder)
	else
		self:unbind()
	end
end

-- Run fn(folder) as one undo step, creating Workspace/Build if needed.
function BuildStore.record(self: BuildStore, name: string, fn: (Folder) -> ())
	local recording = ChangeHistoryService:TryBeginRecording(name)
	local folder = Builder.getBuildFolder(true) :: Folder
	if folder ~= self.folder then
		self:bind(folder)
	end
	fn(folder)
	if recording then
		ChangeHistoryService:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
	end
end

-- Report skipped duplicates (Output warning + panel status, via onWarning).
function BuildStore.warnSkipped(self: BuildStore, kind: Warnings.Kind, count: number)
	local message = Warnings.skipped(Config.WarningPrefix, kind, count)
	if message and self.onWarning then
		self.onWarning(message)
	end
end

-- Place floors on the given tiles, skipping ones that already have a floor. New tiles are merged
-- into as few rectangles as practical, one part each. Returns (placed tiles, skipped tiles).
function BuildStore.placeFloors(self: BuildStore, tiles: { FloorData.Tile }): ({ FloorData.Tile }, { FloorData.Tile })
	self:sync()
	local toPlace, skipped = FloorData.plan(self.floors, tiles)
	if #toPlace > 0 then
		self:record("Place floors", function(folder)
			for _, t in toPlace do
				FloorData.add(self.floors, t.x, t.z)
			end
			for _, rect in TileMerge.rects(toPlace) do
				Builder.makeFloorPart(rect).Parent = folder
			end
		end)
	end
	self:warnSkipped("Floor", #skipped)
	return toPlace, skipped
end

function BuildStore.setAlignMode(self: BuildStore, mode: Walls.AlignMode)
	self.alignMode = mode
end

-- Group edges into wall runs using the current alignment mode and the current floors.
function BuildStore.wallRuns(self: BuildStore, edges: { Walls.Edge }): { Walls.Run }
	self:sync()
	local offsetOf = Walls.offsetFor(self.alignMode, function(x: number, z: number): boolean
		return FloorData.has(self.floors, x, z)
	end)
	return Walls.runs(edges, offsetOf)
end

-- Place walls on the given edges, skipping ones that already have a wall. Each straight run of
-- new edges with the same alignment becomes one part. Returns (placed edges, skipped edges).
function BuildStore.placeWalls(self: BuildStore, edges: { Walls.Edge }): ({ Walls.Edge }, { Walls.Edge })
	self:sync()
	local toPlace, skipped = WallData.plan(self.walls, edges)
	if #toPlace > 0 then
		local runs = self:wallRuns(toPlace)
		self:record("Place walls", function(folder)
			for _, e in toPlace do
				WallData.add(self.walls, e)
			end
			for _, run in runs do
				Builder.makeWallPart(run).Parent = folder
			end
		end)
	end
	self:warnSkipped("Wall", #skipped)
	return toPlace, skipped
end

-- One erasable piece: a single floor tile (rect + tile) or a single wall edge (run + pos) of a part.
export type EraseTarget = {
	part: BasePart,
	rect: TileMerge.Rect?,
	tx: number,
	tz: number,
	run: Walls.Run?,
	pos: number,
}

-- The piece of one of our parts under world point (x, z), or nil if inst isn't one of our parts.
function BuildStore.eraseTarget(self: BuildStore, inst: Instance, x: number, z: number): EraseTarget?
	self:sync()
	if not self.folder or inst.Parent ~= self.folder or not inst:IsA("BasePart") then
		return nil
	end
	local rect = Builder.readFloorRect(inst)
	if rect then
		local tx, tz = Grid.worldToTile(Config.Grid, x, z)
		tx, tz = TileMerge.clampToRect(rect, tx, tz)
		return { part = inst, rect = rect, tx = tx, tz = tz, run = nil, pos = 0 }
	end
	local run = Builder.readWallRun(inst)
	if run then
		local pos = Walls.posAt(Config.Grid, run, x, z)
		return { part = inst, rect = nil, tx = 0, tz = 0, run = run, pos = pos }
	end
	return nil
end

-- The erasable piece hit by a ray: raycast against Workspace/Build only (previews are never hit).
function BuildStore.raycastTarget(self: BuildStore, origin: Vector3, direction: Vector3): EraseTarget?
	self:sync()
	local folder = self.folder
	if not folder then
		return nil
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { folder }
	local hit = workspace:Raycast(origin, direction.Unit * Config.EraseRayLength, params)
	if not hit then
		return nil
	end
	-- Nudge the hit point slightly into the part so a hit on a face between tiles picks the part's own tile.
	local p = hit.Position - hit.Normal * 0.01
	return self:eraseTarget(hit.Instance, p.X, p.Z)
end

-- Every wall segment that sits on one of the given edges (from any wall part).
function BuildStore.edgeTargets(self: BuildStore, edges: { Walls.Edge }): { EraseTarget }
	self:sync()
	local targets: { EraseTarget } = {}
	local folder = self.folder
	if not folder then
		return targets
	end
	local wanted: { [string]: boolean } = {}
	for _, e in edges do
		wanted[WallData.key(e)] = true
	end
	for _, child in folder:GetChildren() do
		local run = if child:IsA("BasePart") then Builder.readWallRun(child) else nil
		if run then
			for _, e in Walls.edgesOf(run) do
				if wanted[WallData.key(e)] then
					local pos = if run.axis == "X" then e.x else e.z
					table.insert(
						targets,
						{ part = child :: BasePart, rect = nil, tx = 0, tz = 0, run = run, pos = pos }
					)
				end
			end
		end
	end
	return targets
end

-- Every piece a rectangle erase would remove: floor tiles inside the tile rectangle, and wall segments
-- strictly inside it (walls on its border are kept).
function BuildStore.rectTargets(
	self: BuildStore,
	minX: number,
	minZ: number,
	maxX: number,
	maxZ: number
): { EraseTarget }
	self:sync()
	local targets: { EraseTarget } = {}
	local folder = self.folder
	if not folder then
		return targets
	end
	local area = { minX = minX, minZ = minZ, maxX = maxX, maxZ = maxZ }
	for _, child in folder:GetChildren() do
		if child:IsA("BasePart") then
			local rect = Builder.readFloorRect(child)
			local run = if rect then nil else Builder.readWallRun(child)
			if rect then
				local overlap = TileMerge.intersect(rect, area)
				if overlap then
					for _, t in TileMerge.tilesOf(overlap) do
						table.insert(targets, { part = child, rect = rect, tx = t.x, tz = t.z, run = nil, pos = 0 })
					end
				end
			elseif run then
				for _, e in Walls.edgesOf(run) do
					if Walls.insideRect(e, minX, minZ, maxX, maxZ) then
						local pos = if run.axis == "X" then e.x else e.z
						table.insert(targets, { part = child, rect = nil, tx = 0, tz = 0, run = run, pos = pos })
					end
				end
			end
		end
	end
	return targets
end

-- Erase many pieces as one undo step: each affected part is removed and what is left of it rebuilt.
-- The folder watcher updates the data (removed parts' tiles / edges out, rebuilt parts' back in).
function BuildStore.eraseMany(self: BuildStore, targets: { EraseTarget })
	if #targets == 0 then
		return
	end
	-- Group pieces by part.
	local parts: { BasePart } = {}
	local byPart: { [BasePart]: { EraseTarget } } = {}
	for _, t in targets do
		if not byPart[t.part] then
			byPart[t.part] = {}
			table.insert(parts, t.part)
		end
		table.insert(byPart[t.part], t)
	end

	self:record("Erase", function(folder)
		for _, part in parts do
			if part.Parent == folder then
				local pieces = byPart[part]
				local first = pieces[1]
				part.Parent = nil
				if first.rect then
					local tiles = {}
					for _, t in pieces do
						table.insert(tiles, { x = t.tx, z = t.tz })
					end
					for _, rect in TileMerge.minus(first.rect, tiles) do
						Builder.makeFloorPart(rect).Parent = folder
					end
				elseif first.run then
					local positions = {}
					for _, t in pieces do
						table.insert(positions, t.pos)
					end
					for _, run in Walls.minus(first.run, positions) do
						Builder.makeWallPart(run).Parent = folder
					end
				end
			end
		end
	end)
end

function BuildStore.destroy(self: BuildStore)
	self:unbind()
end

return BuildStore
