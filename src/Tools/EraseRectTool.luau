--!strict
-- Erase tool, rectangle style (Studio-only; the default, Config.EraseMode = "Rectangle").
-- What you press on decides the drag:
--   on a wall:   wall line erase. Drag along that wall; the segments from the pressed one to the one under
--                the mouse turn red (snapping like the Wall tool). Release erases only those wall segments;
--                floors are never touched.
--   elsewhere:   rectangle erase. Drag a rectangle of tiles; release erases the floor tiles inside it and the
--                wall segments strictly inside it (walls on its border are kept).
-- Hover: a red box on the wall segment under the mouse, or else a red tile on the grid.

local Config = require(script.Parent.Parent.Config)
local Grid = require(script.Parent.Parent.Core.Grid)
local Preview = require(script.Parent.Parent.Studio.Preview)
local Walls = require(script.Parent.Parent.Core.Walls)
local Builder = require(script.Parent.Parent.Studio.Builder)
local BuildStore = require(script.Parent.Parent.Studio.BuildStore)

type WallDrag = { axis: Walls.Axis, line: number, from: number, to: number }

local EraseRectTool = {}
EraseRectTool.__index = EraseRectTool

type Fields = {
	mouse: PluginMouse,
	store: BuildStore.BuildStore,
	area: Preview.Preview, -- the rectangle / hovered tile (floor height)
	walls: { Preview.Preview }, -- pool: one per wall segment that will be erased
	dragStart: Grid.Tile?, -- rectangle drag
	dragEnd: Grid.Tile?,
	wallDrag: WallDrag?, -- wall line drag
}
export type EraseRectTool = typeof(setmetatable({} :: Fields, EraseRectTool))

function EraseRectTool.new(mouse: PluginMouse, store: BuildStore.BuildStore): EraseRectTool
	return setmetatable(
		{
			mouse = mouse,
			store = store,
			area = Preview.new("SimsBuildEraseArea", nil, Config.ErasePreviewColor),
			walls = {},
			dragStart = nil,
			dragEnd = nil,
			wallDrag = nil,
		} :: Fields,
		EraseRectTool
	)
end

-- Where the mouse ray meets the grid plane, or nil (e.g. pointing at the sky).
local function planeHit(mouse: PluginMouse): (number?, number?)
	local g = Config.Grid
	local o, d = mouse.UnitRay.Origin, mouse.UnitRay.Direction
	return Grid.rayToPlaneY(o.X, o.Y, o.Z, d.X, d.Y, d.Z, g.originY)
end

local function hoverTile(mouse: PluginMouse): Grid.Tile?
	local hx, hz = planeHit(mouse)
	if hx == nil or hz == nil then
		return nil
	end
	local tx, tz = Grid.worldToTile(Config.Grid, hx, hz)
	return { x = tx, z = tz }
end

-- The wall segment under the mouse (raycast against Workspace/Build), or nil if it isn't a wall.
function EraseRectTool.wallUnderMouse(self: EraseRectTool): BuildStore.EraseTarget?
	local ray = self.mouse.UnitRay
	local t = self.store:raycastTarget(ray.Origin, ray.Direction)
	if t and t.run then
		return t
	end
	return nil
end

-- Show a red box over each wall segment, hiding spare previews.
function EraseRectTool.showWalls(self: EraseRectTool, targets: { BuildStore.EraseTarget })
	local n = 0
	for _, t in targets do
		if t.run then
			n += 1
			local p = self.walls[n]
			if not p then
				p = Preview.new("SimsBuildEraseWall", nil, Config.ErasePreviewColor)
				self.walls[n] = p
			end
			local cx, cy, cz, sx, sy, sz = Builder.wallBox(Walls.segment(t.run, t.pos))
			p:showBox(cx, cy, cz, sx, sy, sz)
		end
	end
	for i = n + 1, #self.walls do
		self.walls[i]:hide()
	end
end

-- Wall segments a wall line drag would erase.
function EraseRectTool.wallDragTargets(self: EraseRectTool, drag: WallDrag): { BuildStore.EraseTarget }
	return self.store:edgeTargets(Walls.lineEdges(drag.axis, drag.line, drag.from, drag.to))
end

function EraseRectTool.onMove(self: EraseRectTool)
	-- Wall line drag: follow the mouse along the pressed wall's line.
	local wd = self.wallDrag
	if wd then
		local hx, hz = planeHit(self.mouse)
		if hx and hz then
			wd.to = Walls.posAlong(Config.Grid, wd.axis, hx, hz)
		end
		self.area:hide()
		self:showWalls(self:wallDragTargets(wd))
		return
	end

	-- Rectangle drag.
	if self.dragStart then
		local tile = hoverTile(self.mouse)
		if tile then
			self.dragEnd = tile
		end
		local a, b = self.dragStart, self.dragEnd or self.dragStart
		local minX, minZ, maxX, maxZ = Grid.rectBounds(a.x, a.z, b.x, b.z)
		local cx, cy, cz, sx, sy, sz = Builder.floorBox({ minX = minX, minZ = minZ, maxX = maxX, maxZ = maxZ })
		self.area:showBox(cx, cy, cz, sx, sy, sz)
		self:showWalls(self.store:rectTargets(minX, minZ, maxX, maxZ))
		return
	end

	-- Hover: a wall segment if the mouse is on a wall, else a tile.
	local wall = self:wallUnderMouse()
	if wall then
		self.area:hide()
		self:showWalls({ wall })
		return
	end
	self:showWalls({})
	local tile = hoverTile(self.mouse)
	if tile then
		local cx, cy, cz, sx, sy, sz = Builder.floorBox({ minX = tile.x, minZ = tile.z, maxX = tile.x, maxZ = tile.z })
		self.area:showBox(cx, cy, cz, sx, sy, sz)
	else
		self.area:hide()
	end
end

function EraseRectTool.onDown(self: EraseRectTool)
	local wall = self:wallUnderMouse()
	if wall and wall.run then
		self.wallDrag = { axis = wall.run.axis, line = wall.run.line, from = wall.pos, to = wall.pos }
		self:onMove()
		return
	end
	local tile = hoverTile(self.mouse)
	if not tile then
		return
	end
	self.dragStart = tile
	self.dragEnd = tile
	self:onMove()
end

function EraseRectTool.onUp(self: EraseRectTool)
	local wd = self.wallDrag
	local a, b = self.dragStart, self.dragEnd
	self.wallDrag, self.dragStart, self.dragEnd = nil, nil, nil
	if wd then
		self.store:eraseMany(self:wallDragTargets(wd))
	elseif a and b then
		local minX, minZ, maxX, maxZ = Grid.rectBounds(a.x, a.z, b.x, b.z)
		self.store:eraseMany(self.store:rectTargets(minX, minZ, maxX, maxZ))
	end
	self:onMove()
end

-- Tool switched off: cancel any drag (nothing erased) and hide the previews.
function EraseRectTool.deactivate(self: EraseRectTool)
	self.wallDrag, self.dragStart, self.dragEnd = nil, nil, nil
	self.area:hide()
	self:showWalls({})
end

function EraseRectTool.destroy(self: EraseRectTool)
	self.area:destroy()
	for _, p in self.walls do
		p:destroy()
	end
end

return EraseRectTool
