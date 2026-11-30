--!strict
-- Erase tool, brush style (Studio-only; picked with Config.EraseMode = "Brush"; not yet tested in Studio):
--   hover:   a red box over just the floor tile / wall segment under the mouse
--   drag:    every tile / segment the mouse sweeps over is added (red boxes)
--   release: all of them are erased as one undo step; the rest of each affected part is rebuilt

local Config = require(script.Parent.Parent.Config)
local Grid = require(script.Parent.Parent.Core.Grid)
local Preview = require(script.Parent.Parent.Studio.Preview)
local Walls = require(script.Parent.Parent.Core.Walls)
local Builder = require(script.Parent.Parent.Studio.Builder)
local BuildStore = require(script.Parent.Parent.Studio.BuildStore)

local EraseBrushTool = {}
EraseBrushTool.__index = EraseBrushTool

type Fields = {
	mouse: PluginMouse,
	store: BuildStore.BuildStore,
	previews: { Preview.Preview }, -- pool: one per shown piece
	brushing: boolean,
	selected: { BuildStore.EraseTarget }, -- pieces picked during the current sweep, in order
	selectedKeys: { [BasePart]: { [string]: boolean } },
	lastX: number,
	lastY: number,
}
export type EraseBrushTool = typeof(setmetatable({} :: Fields, EraseBrushTool))

function EraseBrushTool.new(mouse: PluginMouse, store: BuildStore.BuildStore): EraseBrushTool
	return setmetatable(
		{
			mouse = mouse,
			store = store,
			previews = {},
			brushing = false,
			selected = {},
			selectedKeys = {},
			lastX = 0,
			lastY = 0,
		} :: Fields,
		EraseBrushTool
	)
end

local function pieceKey(t: BuildStore.EraseTarget): string
	return if t.rect then string.format("F:%d,%d", t.tx, t.tz) else string.format("W:%d", t.pos)
end

-- The erasable piece hit by a ray: raycast against Workspace/Build only.
function EraseBrushTool.targetForRay(self: EraseBrushTool, origin: Vector3, direction: Vector3): BuildStore.EraseTarget?
	return self.store:raycastTarget(origin, direction)
end

function EraseBrushTool.targetUnderMouse(self: EraseBrushTool): BuildStore.EraseTarget?
	local ray = self.mouse.UnitRay
	return self:targetForRay(ray.Origin, ray.Direction)
end

-- A function turning a mouse pixel position into a ray that matches mouse.UnitRay, or nil if neither
-- camera conversion matches (then the sweep only samples the actual mouse positions).
function EraseBrushTool.pixelRay(self: EraseBrushTool): ((number, number) -> Ray)?
	local camera = workspace.CurrentCamera
	local actual = self.mouse.UnitRay.Direction
	local x, y = self.mouse.X, self.mouse.Y
	if camera:ViewportPointToRay(x, y).Direction:Dot(actual) > 0.9999 then
		return function(px: number, py: number): Ray
			return camera:ViewportPointToRay(px, py)
		end
	elseif camera:ScreenPointToRay(x, y).Direction:Dot(actual) > 0.9999 then
		return function(px: number, py: number): Ray
			return camera:ScreenPointToRay(px, py)
		end
	end
	return nil
end

function EraseBrushTool.add(self: EraseBrushTool, t: BuildStore.EraseTarget?)
	if not t then
		return
	end
	local keys = self.selectedKeys[t.part]
	if not keys then
		keys = {}
		self.selectedKeys[t.part] = keys
	end
	local k = pieceKey(t)
	if not keys[k] then
		keys[k] = true
		table.insert(self.selected, t)
	end
end

-- Show a red box over each piece, hiding spare previews.
function EraseBrushTool.show(self: EraseBrushTool, pieces: { BuildStore.EraseTarget })
	for i, t in pieces do
		local p = self.previews[i]
		if not p then
			p = Preview.new("SimsBuildErasePreview", nil, Config.ErasePreviewColor)
			self.previews[i] = p
		end
		local cx, cy, cz, sx, sy, sz
		if t.rect then
			cx, cy, cz, sx, sy, sz = Builder.floorBox({ minX = t.tx, minZ = t.tz, maxX = t.tx, maxZ = t.tz })
		elseif t.run then
			cx, cy, cz, sx, sy, sz = Builder.wallBox(Walls.segment(t.run, t.pos))
		end
		if cx then
			p:showBox(cx, cy, cz, sx, sy, sz)
		else
			p:hide()
		end
	end
	for i = #pieces + 1, #self.previews do
		self.previews[i]:hide()
	end
end

function EraseBrushTool.onMove(self: EraseBrushTool)
	if not self.brushing then
		local t = self:targetUnderMouse()
		self:show(if t then { t } else {})
		return
	end
	-- Sample between the last and current mouse positions so a fast sweep doesn't skip pieces.
	local toRay = self:pixelRay()
	local x, y = self.mouse.X, self.mouse.Y
	if toRay then
		for _, pt in Grid.samplePoints(self.lastX, self.lastY, x, y, Config.EraseBrushStep) do
			local ray = toRay(pt[1], pt[2])
			self:add(self:targetForRay(ray.Origin, ray.Direction))
		end
	else
		self:add(self:targetUnderMouse())
	end
	self.lastX, self.lastY = x, y
	self:show(self.selected)
end

function EraseBrushTool.onDown(self: EraseBrushTool)
	self.brushing = true
	self.selected, self.selectedKeys = {}, {}
	self.lastX, self.lastY = self.mouse.X, self.mouse.Y
	self:add(self:targetUnderMouse())
	self:show(self.selected)
end

function EraseBrushTool.onUp(self: EraseBrushTool)
	if not self.brushing then
		return
	end
	local pieces = self.selected
	self.brushing = false
	self.selected, self.selectedKeys = {}, {}
	self.store:eraseMany(pieces)
	self:onMove()
end

-- Tool switched off: cancel the sweep (nothing erased) and hide the previews.
function EraseBrushTool.deactivate(self: EraseBrushTool)
	self.brushing = false
	self.selected, self.selectedKeys = {}, {}
	self:show({})
end

function EraseBrushTool.destroy(self: EraseBrushTool)
	for _, p in self.previews do
		p:destroy()
	end
end

return EraseBrushTool
