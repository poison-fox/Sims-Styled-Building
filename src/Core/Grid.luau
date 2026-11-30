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

export type Tile = { x: number, z: number }

-- Two corner tiles (any order) -> inclusive bounds minX, minZ, maxX, maxZ.
function Grid.rectBounds(ax: number, az: number, bx: number, bz: number): (number, number, number, number)
	return math.min(ax, bx), math.min(az, bz), math.max(ax, bx), math.max(az, bz)
end

-- Every tile in the rectangle between two corner tiles (inclusive, any order).
function Grid.rectTiles(ax: number, az: number, bx: number, bz: number): { Tile }
	local minX, minZ, maxX, maxZ = Grid.rectBounds(ax, az, bx, bz)
	local tiles = {}
	for x = minX, maxX do
		for z = minZ, maxZ do
			table.insert(tiles, { x = x, z = z })
		end
	end
	return tiles
end

-- Inclusive tile bounds -> world center (x, z) and size (x, z) of the covered area.
function Grid.rectWorld(
	grid: GridSpec,
	minX: number,
	minZ: number,
	maxX: number,
	maxZ: number
): (number, number, number, number)
	local s = grid.tileSize
	local sizeX = (maxX - minX + 1) * s
	local sizeZ = (maxZ - minZ + 1) * s
	return grid.originX + minX * s + sizeX / 2, grid.originZ + minZ * s + sizeZ / 2, sizeX, sizeZ
end

-- Points from A to B (2D, e.g. screen pixels) spaced at most `step` apart, excluding A, ending exactly at B.
-- Used by the erase brush so a fast mouse sweep doesn't skip pieces.
function Grid.samplePoints(ax: number, ay: number, bx: number, by: number, step: number): { { number } }
	local dist = math.sqrt((bx - ax) ^ 2 + (by - ay) ^ 2)
	local n = math.max(1, math.ceil(dist / step))
	local points = {}
	for i = 1, n do
		local t = i / n
		table.insert(points, { ax + (bx - ax) * t, ay + (by - ay) * t })
	end
	return points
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
