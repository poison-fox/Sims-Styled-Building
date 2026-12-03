--!strict
-- Erase tool, rectangle style (Studio-only; the default, Config.EraseMode = "Rectangle").
-- Rectangle erase: drag a rectangle of tiles; release erases the floor tiles and wall segments in it.
-- Pressing on a wall starts the rectangle from the grid tile under the mouse. Hover: a red tile on the grid,
-- plus a red box on each wall segment a click there would erase (the preview always matches the erase).
-- The erase filter (panel; owned by the shared Eraser) limits what goes:
--   All:         floors and walls, wherever you press; walls on the rectangle's border go too.
--   Walls only:  pressing on a wall starts a wall line erase instead: drag along that wall; the segments from
--                the pressed one to the one under the mouse turn red (snapping like the Wall tool) and only
--                those go. Pressing elsewhere: a rectangle that erases only the walls strictly inside it.
--                Hover: a red box on the wall segment under the mouse, or else a red tile.
--   Floors only: a rectangle that erases only floor tiles.

local Config = require(script.Parent.Parent.Config)
local Grid = require(script.Parent.Parent.Core.Grid)
local Preview = require(script.Parent.Parent.Studio.Preview)
local Pointer = require(script.Parent.Parent.Studio.Pointer)
local Walls = require(script.Parent.Parent.Core.Walls)
local Builder = require(script.Parent.Parent.Studio.Builder)
local Eraser = require(script.Parent.Parent.Studio.Eraser)

type WallDrag = { axis: Walls.Axis, line: number, from: number, to: number }

local EraseRectTool = {}
EraseRectTool.__index = EraseRectTool

type Fields = {
	mouse: PluginMouse,
	eraser: Eraser.Eraser,
	area: Preview.Preview, -- the rectangle / hovered tile (floor height)
	wallPreviews: Preview.PreviewPool, -- one per wall segment that will be erased
	dragStart: Grid.Tile?, -- rectangle drag
	dragEnd: Grid.Tile?,
	wallDrag: WallDrag?, -- wall line drag
}
export type EraseRectTool = typeof(setmetatable({} :: Fields, EraseRectTool))

function EraseRectTool.new(mouse: PluginMouse, eraser: Eraser.Eraser): EraseRectTool
	return setmetatable(
		{
			mouse = mouse,
			eraser = eraser,
			area = Preview.new(Config.PreviewNames.EraseArea, nil, Config.ErasePreviewColor),
			wallPreviews = Preview.Pool.new(Config.PreviewNames.EraseWall, Config.ErasePreviewColor),
			dragStart = nil,
			dragEnd = nil,
			wallDrag = nil,
		} :: Fields,
		EraseRectTool
	)
end

-- The wall segment under the mouse (raycast against Workspace/Build), or nil if it isn't a wall.
-- Only in Walls only: in All and Floors only a press on a wall starts a rectangle like anywhere else.
function EraseRectTool.wallUnderMouse(self: EraseRectTool): Builder.WallTarget?
	if self.eraser.filter ~= "Walls" then
		return nil
	end
	local ray = self.mouse.UnitRay
	local t = self.eraser:raycastTarget(ray.Origin, ray.Direction)
	if t and t.kind == "Wall" then
		return t
	end
	return nil
end

-- Show a red box over each wall segment, hiding spare previews.
function EraseRectTool.showWalls(self: EraseRectTool, targets: { Eraser.EraseTarget })
	local boxes = {}
	for _, t in targets do
		if t.kind == "Wall" then
			table.insert(boxes, Preview.box(Builder.targetBox(t)))
		end
	end
	self.wallPreviews:show(boxes)
end

-- Wall segments a wall line drag would erase.
function EraseRectTool.wallDragTargets(self: EraseRectTool, drag: WallDrag): { Eraser.EraseTarget }
	-- The dragged stretch of the line, pressed segment to current one, in either order.
	local from, to = math.min(drag.from, drag.to), math.max(drag.from, drag.to)
	return self.eraser:edgeTargets(
		Walls.edgesOf({ axis = drag.axis, line = drag.line, from = from, to = to, offset = 0 })
	)
end

function EraseRectTool.onMove(self: EraseRectTool)
	-- Wall line drag: follow the mouse along the pressed wall's line.
	local wd = self.wallDrag
	if wd then
		local hx, hz = Pointer.planeHit(self.mouse)
		if hx and hz then
			wd.to = Walls.posAlong(Config.Grid, wd.axis, hx, hz)
		end
		self.area:hide()
		self:showWalls(self:wallDragTargets(wd))
		return
	end

	-- Rectangle drag.
	if self.dragStart then
		local tx, tz = Pointer.hoverTile(self.mouse)
		local tile: Grid.Tile? = if tx and tz then { x = tx, z = tz } else nil
		if tile then
			self.dragEnd = tile
		end
		local a, b = self.dragStart, self.dragEnd or self.dragStart
		local minX, minZ, maxX, maxZ = Grid.rectBounds(a.x, a.z, b.x, b.z)
		local cx, cy, cz, sx, sy, sz = Builder.floorBox({ minX = minX, minZ = minZ, maxX = maxX, maxZ = maxZ })
		self.area:showBox(cx, cy, cz, sx, sy, sz)
		self:showWalls(self.eraser:rectTargets(minX, minZ, maxX, maxZ))
		return
	end

	-- Hover: a wall segment if the mouse is on a wall (Walls only), else a tile plus the wall segments a click
	-- there would erase (in All: the walls along that tile's edges).
	local wall = self:wallUnderMouse()
	if wall then
		self.area:hide()
		self:showWalls({ wall })
		return
	end
	local tx, tz = Pointer.hoverTile(self.mouse)
	if tx and tz then
		local cx, cy, cz, sx, sy, sz = Builder.floorBox({ minX = tx, minZ = tz, maxX = tx, maxZ = tz })
		self.area:showBox(cx, cy, cz, sx, sy, sz)
		self:showWalls(self.eraser:rectTargets(tx, tz, tx, tz))
	else
		self.area:hide()
		self:showWalls({})
	end
end

function EraseRectTool.onDown(self: EraseRectTool)
	local wall = self:wallUnderMouse()
	if wall then
		self.wallDrag = { axis = wall.run.axis, line = wall.run.line, from = wall.pos, to = wall.pos }
		self:onMove()
		return
	end
	local tx, tz = Pointer.hoverTile(self.mouse)
	local tile: Grid.Tile? = if tx and tz then { x = tx, z = tz } else nil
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
		self.eraser:eraseMany(self:wallDragTargets(wd))
	elseif a and b then
		local minX, minZ, maxX, maxZ = Grid.rectBounds(a.x, a.z, b.x, b.z)
		self.eraser:eraseMany(self.eraser:rectTargets(minX, minZ, maxX, maxZ))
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
	self.wallPreviews:destroy()
end

return EraseRectTool
