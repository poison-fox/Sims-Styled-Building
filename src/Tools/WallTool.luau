--!strict
-- Wall tool (Studio-only): hover shows a marker on the nearest grid vertex; click-drag from a vertex
-- shows an axis-aligned wall preview; release places the wall (one part per straight run of new edges).

local Config = require(script.Parent.Parent.Config)
local Grid = require(script.Parent.Parent.Core.Grid)
local Preview = require(script.Parent.Parent.Studio.Preview)
local Walls = require(script.Parent.Parent.Core.Walls)
local Builder = require(script.Parent.Parent.Studio.Builder)
local BuildStore = require(script.Parent.Parent.Studio.BuildStore)

type Vertex = { x: number, z: number }

local WallTool = {}
WallTool.__index = WallTool

type Fields = {
	mouse: PluginMouse,
	store: BuildStore.BuildStore,
	marker: Preview.Preview,
	wall: Preview.Preview,
	dragStart: Vertex?,
	dragEnd: Vertex?,
}
export type WallTool = typeof(setmetatable({} :: Fields, WallTool))

function WallTool.new(mouse: PluginMouse, store: BuildStore.BuildStore): WallTool
	return setmetatable(
		{
			mouse = mouse,
			store = store,
			marker = Preview.new("SimsBuildVertexPreview", Enum.PartType.Ball),
			wall = Preview.new("SimsBuildWallPreview"),
			dragStart = nil,
			dragEnd = nil,
		} :: Fields,
		WallTool
	)
end

-- Nearest grid vertex under the mouse on the grid plane, or nil (e.g. pointing at the sky).
local function hoverVertex(mouse: PluginMouse): Vertex?
	local g = Config.Grid
	local o, d = mouse.UnitRay.Origin, mouse.UnitRay.Direction
	local hx, hz = Grid.rayToPlaneY(o.X, o.Y, o.Z, d.X, d.Y, d.Z, g.originY)
	if hx == nil or hz == nil then
		return nil
	end
	local vx, vz = Grid.worldToVertex(g, hx, hz)
	return { x = vx, z = vz }
end

function WallTool.showMarker(self: WallTool, v: Vertex)
	local g = Config.Grid
	local px, pz = Grid.vertexPosition(g, v.x, v.z)
	local m = Config.VertexMarkerSize
	self.marker:showBox(px, g.originY + Config.FloorThickness, pz, m, m, m)
end

function WallTool.onMove(self: WallTool)
	local v = hoverVertex(self.mouse)
	local start = self.dragStart
	if not start then
		self.wall:hide()
		if v then
			self:showMarker(v)
		else
			self.marker:hide()
		end
		return
	end

	if v then
		self.dragEnd = v
	end
	local finish = self.dragEnd or start
	local runs = Walls.runs(Walls.path(start.x, start.z, finish.x, finish.z))
	if #runs == 0 then
		self.wall:hide()
		self:showMarker(start)
		return
	end
	self.marker:hide()
	local cx, cy, cz, sx, sy, sz = Builder.wallBox(runs[1])
	self.wall:showBox(cx, cy, cz, sx, sy, sz)
end

function WallTool.onDown(self: WallTool)
	local v = hoverVertex(self.mouse)
	if not v then
		return
	end
	self.dragStart = v
	self.dragEnd = v
	self:onMove()
end

function WallTool.onUp(self: WallTool)
	local a, b = self.dragStart, self.dragEnd
	self.dragStart, self.dragEnd = nil, nil
	if a and b then
		self.store:placeWalls(Walls.path(a.x, a.z, b.x, b.z))
	end
	self:onMove()
end

-- Tool switched off: cancel any drag and hide the previews.
function WallTool.deactivate(self: WallTool)
	self.dragStart, self.dragEnd = nil, nil
	self.marker:hide()
	self.wall:hide()
end

function WallTool.destroy(self: WallTool)
	self.marker:destroy()
	self.wall:destroy()
end

return WallTool
