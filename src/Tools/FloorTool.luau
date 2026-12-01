--!strict
-- Floor tool (Studio-only): hover shows one tile, click-drag shows the rectangle,
-- release places the floor (new tiles merged into as few parts as practical).

local Config = require(script.Parent.Parent.Config)
local Grid = require(script.Parent.Parent.Core.Grid)
local TileMerge = require(script.Parent.Parent.Core.TileMerge)
local Preview = require(script.Parent.Parent.Studio.Preview)
local Pointer = require(script.Parent.Parent.Studio.Pointer)
local Builder = require(script.Parent.Parent.Studio.Builder)
local BuildStore = require(script.Parent.Parent.Studio.BuildStore)

local FloorTool = {}
FloorTool.__index = FloorTool

type Fields = {
	mouse: PluginMouse,
	store: BuildStore.BuildStore,
	preview: Preview.Preview,
	dragStart: Grid.Tile?,
	dragEnd: Grid.Tile?,
}
export type FloorTool = typeof(setmetatable({} :: Fields, FloorTool))

function FloorTool.new(mouse: PluginMouse, store: BuildStore.BuildStore): FloorTool
	return setmetatable(
		{
			mouse = mouse,
			store = store,
			preview = Preview.new(Config.PreviewNames.Floor),
			dragStart = nil,
			dragEnd = nil,
		} :: Fields,
		FloorTool
	)
end

function FloorTool.onMove(self: FloorTool)
	local tx, tz = Pointer.hoverTile(self.mouse)
	local tile: Grid.Tile? = if tx and tz then { x = tx, z = tz } else nil
	if self.dragStart then
		if tile then
			self.dragEnd = tile
		end
		tile = self.dragEnd
	end
	if not tile then
		self.preview:hide()
		return
	end
	local a = self.dragStart or tile
	local minX, minZ, maxX, maxZ = Grid.rectBounds(a.x, a.z, tile.x, tile.z)
	-- Same box as the placed part, so the preview matches it exactly.
	local cx, cy, cz, sx, sy, sz = Builder.floorBox({ minX = minX, minZ = minZ, maxX = maxX, maxZ = maxZ })
	self.preview:showBox(cx, cy, cz, sx, sy, sz)
end

function FloorTool.onDown(self: FloorTool)
	local tx, tz = Pointer.hoverTile(self.mouse)
	local tile: Grid.Tile? = if tx and tz then { x = tx, z = tz } else nil
	if not tile then
		return
	end
	self.dragStart = tile
	self.dragEnd = tile
	self:onMove()
end

function FloorTool.onUp(self: FloorTool)
	local a, b = self.dragStart, self.dragEnd
	self.dragStart, self.dragEnd = nil, nil
	if a and b then
		local minX, minZ, maxX, maxZ = Grid.rectBounds(a.x, a.z, b.x, b.z)
		self.store:placeFloors(TileMerge.tilesOf({ minX = minX, minZ = minZ, maxX = maxX, maxZ = maxZ }))
	end
	self:onMove()
end

-- Tool switched off: cancel any drag and hide the preview.
function FloorTool.deactivate(self: FloorTool)
	self.dragStart, self.dragEnd = nil, nil
	self.preview:hide()
end

function FloorTool.destroy(self: FloorTool)
	self.preview:destroy()
end

return FloorTool
