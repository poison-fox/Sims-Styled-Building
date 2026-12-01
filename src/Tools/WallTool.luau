--!strict
-- Wall tool (Studio-only): hover shows a marker on the nearest grid vertex; click-drag from a vertex
-- shows an axis-aligned wall preview in the current alignment mode; release places the wall
-- (one part per straight run of new edges with the same alignment).

local Config = require(script.Parent.Parent.Config)
local Grid = require(script.Parent.Parent.Core.Grid)
local Preview = require(script.Parent.Parent.Studio.Preview)
local Pointer = require(script.Parent.Parent.Studio.Pointer)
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
	wallPreviews: Preview.PreviewPool, -- one preview per run
	dragStart: Vertex?,
	dragEnd: Vertex?,
}
export type WallTool = typeof(setmetatable({} :: Fields, WallTool))

function WallTool.new(mouse: PluginMouse, store: BuildStore.BuildStore): WallTool
	return setmetatable(
		{
			mouse = mouse,
			store = store,
			marker = Preview.new(Config.PreviewNames.Vertex, Enum.PartType.Ball),
			wallPreviews = Preview.Pool.new(Config.PreviewNames.Wall),
			dragStart = nil,
			dragEnd = nil,
		} :: Fields,
		WallTool
	)
end

function WallTool.showMarker(self: WallTool, v: Vertex)
	local g = Config.Grid
	local px, pz = Grid.vertexPosition(g, v.x, v.z)
	local m = Config.VertexMarkerSize
	self.marker:showBox(px, g.originY + Config.FloorThickness, pz, m, m, m)
end

-- Show one preview box per run, hiding any spare previews.
function WallTool.showRuns(self: WallTool, runs: { Walls.Run })
	local boxes = {}
	for i, run in runs do
		boxes[i] = Preview.box(Builder.wallBox(run))
	end
	self.wallPreviews:show(boxes)
end

function WallTool.onMove(self: WallTool)
	local vx, vz = Pointer.hoverVertex(self.mouse)
	local v: Vertex? = if vx and vz then { x = vx, z = vz } else nil
	local start = self.dragStart
	if not start then
		self:showRuns({})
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
	local runs = self.store:wallRuns(Walls.path(start.x, start.z, finish.x, finish.z))
	self:showRuns(runs)
	if #runs == 0 then
		self:showMarker(start)
	else
		self.marker:hide()
	end
end

function WallTool.onDown(self: WallTool)
	local vx, vz = Pointer.hoverVertex(self.mouse)
	local v: Vertex? = if vx and vz then { x = vx, z = vz } else nil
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
	self:showRuns({})
end

function WallTool.destroy(self: WallTool)
	self.marker:destroy()
	self.wallPreviews:destroy()
end

return WallTool
