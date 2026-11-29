--!strict
-- Pure grid math (no Roblox APIs) so Lune can test it.
-- Tiles are indexed by integer (tx, tz): tile (0, 0) spans origin .. origin + tileSize.
-- Vertices are grid-line intersections, indexed by integer (vx, vz): vertex (0, 0) is the origin.

export type GridSpec = {
	tileSize: number,
	originX: number,
	originY: number,
	originZ: number,
}

local Grid = {}

-- World (x, z) -> tile containing that point.
function Grid.worldToTile(grid: GridSpec, x: number, z: number): (number, number)
	local s = grid.tileSize
	return math.floor((x - grid.originX) / s), math.floor((z - grid.originZ) / s)
end

-- Tile -> world (x, z) of its center.
function Grid.tileCenter(grid: GridSpec, tx: number, tz: number): (number, number)
	local s = grid.tileSize
	return grid.originX + (tx + 0.5) * s, grid.originZ + (tz + 0.5) * s
end

-- World (x, z) -> nearest grid vertex.
function Grid.worldToVertex(grid: GridSpec, x: number, z: number): (number, number)
	local s = grid.tileSize
	return math.floor((x - grid.originX) / s + 0.5), math.floor((z - grid.originZ) / s + 0.5)
end

-- Vertex -> world (x, z).
function Grid.vertexPosition(grid: GridSpec, vx: number, vz: number): (number, number)
	local s = grid.tileSize
	return grid.originX + vx * s, grid.originZ + vz * s
end

-- Intersect a ray with the horizontal plane y = planeY.
-- Returns the hit (x, z), or nil if the ray is parallel to or points away from the plane.
function Grid.rayToPlaneY(
	ox: number,
	oy: number,
	oz: number,
	dx: number,
	dy: number,
	dz: number,
	planeY: number
): (number?, number?)
	if math.abs(dy) < 1e-9 then
		return nil, nil
	end
	local t = (planeY - oy) / dy
	if t < 0 then
		return nil, nil
	end
	return ox + dx * t, oz + dz * t
end

return Grid
