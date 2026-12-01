--!strict
-- Mouse → grid (Studio-only). Reads the mouse ray and hands the math to Core/Grid.
-- Each function returns nil, nil when the ray misses the grid plane (e.g. pointing at the sky).

-- TODO: picking uses the plane at Config.Grid.originY, not the floor top (originY + FloorThickness),
-- so there is a little parallax when pointing at an existing floor. This is the one place to fix it.

local Config = require(script.Parent.Parent.Config)
local Grid = require(script.Parent.Parent.Core.Grid)

local Pointer = {}

-- World x, z where the mouse ray meets the grid plane.
function Pointer.planeHit(mouse: PluginMouse): (number?, number?)
	local o, d = mouse.UnitRay.Origin, mouse.UnitRay.Direction
	return Grid.rayToPlaneY(o.X, o.Y, o.Z, d.X, d.Y, d.Z, Config.Grid.originY)
end

-- Tile tx, tz under the mouse.
function Pointer.hoverTile(mouse: PluginMouse): (number?, number?)
	local hx, hz = Pointer.planeHit(mouse)
	if hx == nil or hz == nil then
		return nil, nil
	end
	return Grid.worldToTile(Config.Grid, hx, hz)
end

-- Nearest grid vertex vx, vz under the mouse.
function Pointer.hoverVertex(mouse: PluginMouse): (number?, number?)
	local hx, hz = Pointer.planeHit(mouse)
	if hx == nil or hz == nil then
		return nil, nil
	end
	return Grid.worldToVertex(Config.Grid, hx, hz)
end

return Pointer
