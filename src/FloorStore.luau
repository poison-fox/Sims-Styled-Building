--!strict
-- Owns the floor data and keeps it in sync with the floor parts in Workspace/Build (Studio-only).
-- Data is rebuilt from the parts' attributes when the folder is (re)bound, and the folder is
-- watched so deletes / Ctrl+Z / redo keep the data matching the parts.

local ChangeHistoryService = game:GetService("ChangeHistoryService")

local Builder = require(script.Parent.Builder)
local FloorData = require(script.Parent.FloorData)
local TileMerge = require(script.Parent.TileMerge)

local FloorStore = {}
FloorStore.__index = FloorStore

type Fields = {
	data: FloorData.FloorData,
	folder: Folder?,
	connections: { RBXScriptConnection },
}
export type FloorStore = typeof(setmetatable({} :: Fields, FloorStore))

function FloorStore.new(): FloorStore
	local self = setmetatable(
		{
			data = FloorData.new(),
			folder = nil,
			connections = {},
		} :: Fields,
		FloorStore
	)
	self:sync()
	return self
end

function FloorStore.unbind(self: FloorStore)
	for _, c in self.connections do
		c:Disconnect()
	end
	self.connections = {}
	self.folder = nil
	self.data = FloorData.new()
end

local function forEachTile(inst: Instance, fn: (number, number) -> ())
	local rect = Builder.readFloorRect(inst)
	if rect then
		for _, t in TileMerge.tilesOf(rect) do
			fn(t.x, t.z)
		end
	end
end

function FloorStore.bind(self: FloorStore, folder: Folder)
	self:unbind()
	self.folder = folder
	local function add(x: number, z: number)
		FloorData.add(self.data, x, z)
	end
	local function remove(x: number, z: number)
		FloorData.remove(self.data, x, z)
	end
	for _, child in folder:GetChildren() do
		forEachTile(child, add)
	end
	table.insert(
		self.connections,
		folder.ChildAdded:Connect(function(child)
			forEachTile(child, add)
		end)
	)
	table.insert(
		self.connections,
		folder.ChildRemoved:Connect(function(child)
			forEachTile(child, remove)
		end)
	)
end

-- Rebind if the Build folder was created, deleted or replaced since we last looked.
function FloorStore.sync(self: FloorStore)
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

-- Place floors on the given tiles, skipping ones that already have a floor. New tiles are merged
-- into as few rectangles as practical, one part each. Returns (placed tiles, skipped tiles).
function FloorStore.place(self: FloorStore, tiles: { FloorData.Tile }): ({ FloorData.Tile }, { FloorData.Tile })
	self:sync()
	local toPlace, skipped = FloorData.plan(self.data, tiles)
	if #toPlace == 0 then
		return toPlace, skipped
	end

	local recording = ChangeHistoryService:TryBeginRecording("Place floors")
	local folder = Builder.getBuildFolder(true) :: Folder
	if folder ~= self.folder then
		self:bind(folder)
	end
	for _, t in toPlace do
		FloorData.add(self.data, t.x, t.z)
	end
	for _, rect in TileMerge.rects(toPlace) do
		Builder.makeFloorPart(rect).Parent = folder
	end
	if recording then
		ChangeHistoryService:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
	end
	return toPlace, skipped
end

function FloorStore.destroy(self: FloorStore)
	self:unbind()
end

return FloorStore
