--!strict
-- Erasing (Studio-only): finds the erasable pieces (floor tiles / wall segments of our parts) under the mouse,
-- along a wall line or inside a tile rectangle, and erases them as one undo step. Uses the BuildStore's
-- folder, sync() and record(); the planning itself is pure (Core/ErasePlan, Walls, TileMerge).
-- Owns the erase filter (All / Walls only / Floors only): every target it returns, and every erase, only
-- includes the kinds of piece the filter allows. One Eraser is shared by whichever erase tool is in use.

local Builder = require(script.Parent.Builder)
local BuildStore = require(script.Parent.BuildStore)
local Config = require(script.Parent.Parent.Config)
local ErasePlan = require(script.Parent.Parent.Core.ErasePlan)
local Grid = require(script.Parent.Parent.Core.Grid)
local TileMerge = require(script.Parent.Parent.Core.TileMerge)
local Walls = require(script.Parent.Parent.Core.Walls)

-- How far (studs) a ray hit is pushed back into the part it hit, so a hit on a face between two tiles picks the
-- part's own tile.
local HIT_NUDGE = 0.01

local Eraser = {}
Eraser.__index = Eraser

type Fields = { store: BuildStore.BuildStore, filter: ErasePlan.Filter }
export type Eraser = typeof(setmetatable({} :: Fields, Eraser))

function Eraser.new(store: BuildStore.BuildStore, filter: ErasePlan.Filter): Eraser
	return setmetatable({ store = store, filter = filter } :: Fields, Eraser)
end

-- Move to the next erase filter (All -> Walls -> Floors -> All) and return it.
function Eraser.cycleFilter(self: Eraser): ErasePlan.Filter
	self.filter = ErasePlan.nextFilter(self.filter)
	return self.filter
end

-- One erasable piece: a single floor tile or a single wall segment of a part (see Builder).
export type EraseTarget = Builder.EraseTarget

-- The piece of one of our parts under world point (x, z), or nil if inst isn't one of our parts.
function Eraser.eraseTarget(self: Eraser, inst: Instance, x: number, z: number): EraseTarget?
	self.store:sync()
	if not self.store.folder or inst.Parent ~= self.store.folder or not inst:IsA("BasePart") then
		return nil
	end
	local rect = Builder.readFloorRect(inst)
	if rect then
		local tx, tz = Grid.worldToTile(Config.Grid, x, z)
		tx, tz = TileMerge.clampToRect(rect, tx, tz)
		return Builder.floorTarget(inst, rect, tx, tz)
	end
	local run = Builder.readWallRun(inst)
	if run then
		local pos = Walls.posAt(Config.Grid, run, x, z)
		return Builder.wallTarget(inst, run, pos)
	end
	return nil
end

-- The erasable piece hit by a ray: raycast against Workspace/Build only (previews are never hit).
-- nil if the filter doesn't allow the piece hit (e.g. a wall in Floors only).
function Eraser.raycastTarget(self: Eraser, origin: Vector3, direction: Vector3): EraseTarget?
	self.store:sync()
	local folder = self.store.folder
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
	local p = hit.Position - hit.Normal * HIT_NUDGE
	local target = self:eraseTarget(hit.Instance, p.X, p.Z)
	if target and not ErasePlan.allows(self.filter, target.kind) then
		return nil
	end
	return target
end

-- Every wall segment that sits on one of the given edges (from any wall part); none if the filter doesn't
-- allow walls.
function Eraser.edgeTargets(self: Eraser, edges: { Walls.Edge }): { EraseTarget }
	self.store:sync()
	local targets: { EraseTarget } = {}
	local folder = self.store.folder
	if not folder or not ErasePlan.allows(self.filter, "Wall") then
		return targets
	end
	for _, child in folder:GetChildren() do
		local run = if child:IsA("BasePart") then Builder.readWallRun(child) else nil
		if run then
			for _, pos in Walls.positionsOnEdges(run, edges) do
				table.insert(targets, Builder.wallTarget(child :: BasePart, run, pos))
			end
		end
	end
	return targets
end

-- Every piece a rectangle erase would remove: floor tiles inside the tile rectangle, and wall segments
-- inside it; only the kinds the filter allows. Walls on the rectangle's border go too in All, and are kept in
-- Walls only.
function Eraser.rectTargets(self: Eraser, minX: number, minZ: number, maxX: number, maxZ: number): { EraseTarget }
	self.store:sync()
	local targets: { EraseTarget } = {}
	local folder = self.store.folder
	if not folder then
		return targets
	end
	local area = { minX = minX, minZ = minZ, maxX = maxX, maxZ = maxZ }
	local floors, walls = ErasePlan.allows(self.filter, "Floor"), ErasePlan.allows(self.filter, "Wall")
	local border = self.filter == "All"
	for _, child in folder:GetChildren() do
		if child:IsA("BasePart") then
			local rect = Builder.readFloorRect(child)
			local run = if rect then nil else Builder.readWallRun(child)
			if rect then
				if floors then
					for _, t in TileMerge.tilesInRect(rect, area) do
						table.insert(targets, Builder.floorTarget(child, rect, t.x, t.z))
					end
				end
			elseif run and walls then
				for _, pos in Walls.positionsInsideRect(run, minX, minZ, maxX, maxZ, border) do
					table.insert(targets, Builder.wallTarget(child, run, pos))
				end
			end
		end
	end
	return targets
end

-- Erase many pieces as one undo step: each affected part is removed and what is left of it rebuilt.
-- The folder watcher updates the data (removed parts' tiles / edges out, rebuilt parts' back in).
-- Pieces the filter doesn't allow are dropped first (the filter may have changed mid-drag).
function Eraser.eraseMany(self: Eraser, targets: { EraseTarget })
	targets = ErasePlan.filterPieces(targets, self.filter)
	if #targets == 0 then
		return
	end
	-- What is left of each affected part (pure, in Core/ErasePlan).
	local plans = ErasePlan.plan(targets, TileMerge.minus, Walls.minus)
	self.store:record("Erase", function(folder)
		for _, plan in plans do
			if plan.part.Parent == folder then
				plan.part.Parent = nil
				for _, rect in plan.floors do
					Builder.makeFloorPart(rect).Parent = folder
				end
				for _, run in plan.walls do
					Builder.makeWallPart(run).Parent = folder
				end
			end
		end
	end)
end

return Eraser
