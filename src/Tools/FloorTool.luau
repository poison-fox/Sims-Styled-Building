--!strict
-- Floor tool (Studio-only): hover shows one tile, click-drag shows the rectangle,
-- release places the floor (new tiles merged into as few parts as practical).

local Config = require(script.Parent.Parent.Config)
local Grid = require(script.Parent.Parent.Core.Grid)
local Preview = require(script.Parent.Parent.Studio.Preview)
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
			preview = Preview.new("SimsBuildFloorPreview"),
			dragStart = nil,
			dragEnd = nil,
		} :: Fields,
		FloorTool
	)
end

-- Tile under the mouse on the grid plane, or nil (e.g. pointing at the sky).
local function hoverTile(mouse: PluginMouse): Grid.Tile?
	local g = Config.Grid
	local o, d = mouse.UnitRay.Origin, mouse.UnitRay.Direction
	local hx, hz = Grid.rayToPlaneY(o.X, o.Y, o.Z, d.X, d.Y, d.Z, g.originY)
	if hx == nil or hz == nil then
		return nil
	end
	local tx, tz = Grid.worldToTile(g, hx, hz)
	return { x = tx, z = tz }
end

function FloorTool.onMove(self: FloorTool)
	local tile = hoverTile(self.mouse)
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
	local g = Config.Grid
	local cx, cz, sx, sz = Grid.rectWorld(g, minX, minZ, maxX, maxZ)
	local t = Config.FloorThickness
	self.preview:showBox(cx, g.originY + t / 2, cz, sx, t, sz)
end

function FloorTool.onDown(self: FloorTool)
	local tile = hoverTile(self.mouse)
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
		self.store:placeFloors(Grid.rectTiles(a.x, a.z, b.x, b.z))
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
