--!strict
local Grid = require("../src/Core/Grid")
local TileMerge = require("../src/Core/TileMerge")

type Tile = TileMerge.Tile

-- Every tile between two corner tiles (any order), the way the Floor tool builds a drag.
local function rectTiles(ax: number, az: number, bx: number, bz: number): { Tile }
	local minX, minZ, maxX, maxZ = Grid.rectBounds(ax, az, bx, bz)
	return TileMerge.tilesOf({ minX = minX, minZ = minZ, maxX = maxX, maxZ = maxZ })
end

local function key(x: number, z: number): string
	return x .. "," .. z
end

-- Rects must cover exactly the input tiles, each tile once.
local function assertExactCover(tiles: { Tile }, rects: { TileMerge.Rect }, label: string)
	local want: { [string]: boolean } = {}
	local wantCount = 0
	for _, t in tiles do
		if not want[key(t.x, t.z)] then
			want[key(t.x, t.z)] = true
			wantCount += 1
		end
	end
	local got: { [string]: boolean } = {}
	local gotCount = 0
	for _, r in rects do
		for _, t in TileMerge.tilesOf(r) do
			local k = key(t.x, t.z)
			assert(want[k], label .. ": rect covers extra tile " .. k)
			assert(not got[k], label .. ": tile covered twice " .. k)
			got[k] = true
			gotCount += 1
		end
	end
	assert(gotCount == wantCount, label .. ": covered " .. gotCount .. " of " .. wantCount)
end

local function without(tiles: { Tile }, x: number, z: number): { Tile }
	local out = {}
	for _, t in tiles do
		if not (t.x == x and t.z == z) then
			table.insert(out, t)
		end
	end
	return out
end

return function(test: (string, () -> ()) -> ())
	test("TileMerge: no tiles gives no rects", function()
		assert(#TileMerge.rects({}) == 0, "empty")
	end)

	test("TileMerge: a full rectangle is one rect", function()
		local tiles = rectTiles(0, 0, 2, 2)
		local rects = TileMerge.rects(tiles)
		assert(#rects == 1, "3x3 -> 1 rect, got " .. #rects)
		local r = rects[1]
		assert(r.minX == 0 and r.minZ == 0 and r.maxX == 2 and r.maxZ == 2, "bounds")
		assertExactCover(tiles, rects, "3x3")
	end)

	test("TileMerge: single tile and negative coordinates", function()
		local rects = TileMerge.rects({ { x = -3, z = -5 } })
		assert(#rects == 1 and rects[1].minX == -3 and rects[1].maxZ == -5, "single")
		local tiles = rectTiles(-4, -4, -1, -2)
		assert(#TileMerge.rects(tiles) == 1, "negative 4x3 -> 1 rect")
	end)

	test("TileMerge: L-shape is two rects", function()
		-- 3x3 with the top-right 2x2 already floored
		local tiles = rectTiles(0, 0, 2, 2)
		for _, t in rectTiles(1, 1, 2, 2) do
			tiles = without(tiles, t.x, t.z)
		end
		local rects = TileMerge.rects(tiles)
		assert(#rects == 2, "L -> 2 rects, got " .. #rects)
		assertExactCover(tiles, rects, "L")
	end)

	test("TileMerge: ring around an existing tile is four rects", function()
		local tiles = without(rectTiles(0, 0, 2, 2), 1, 1)
		local rects = TileMerge.rects(tiles)
		assert(#rects == 4, "ring -> 4 rects, got " .. #rects)
		assertExactCover(tiles, rects, "ring")
	end)

	test("TileMerge: separate tiles stay separate", function()
		local tiles = { { x = 0, z = 0 }, { x = 5, z = 5 }, { x = -2, z = 3 } }
		local rects = TileMerge.rects(tiles)
		assert(#rects == 3, "3 islands")
		assertExactCover(tiles, rects, "islands")
	end)

	test("TileMerge: duplicate input tiles are ignored", function()
		local tiles = { { x = 0, z = 0 }, { x = 0, z = 0 }, { x = 1, z = 0 } }
		local rects = TileMerge.rects(tiles)
		assert(#rects == 1, "1x2 -> 1 rect")
		assertExactCover(tiles, rects, "dupes")
	end)

	test("TileMerge: irregular shapes are covered exactly", function()
		local shapes: { { Tile } } = {
			without(without(rectTiles(0, 0, 4, 4), 2, 2), 0, 4),
			without(without(rectTiles(-2, 0, 3, 1), 0, 0), 1, 1),
			{ { x = 0, z = 0 }, { x = 1, z = 1 }, { x = 0, z = 1 }, { x = 2, z = 1 }, { x = 2, z = 0 } },
		}
		for i, tiles in shapes do
			assertExactCover(tiles, TileMerge.rects(tiles), "shape " .. i)
		end
	end)

	test("TileMerge.tilesOf lists every tile in a rect", function()
		local tiles = TileMerge.tilesOf({ minX = -1, minZ = 0, maxX = 1, maxZ = 1 })
		assert(#tiles == 6, "3x2 = 6")
	end)

	-- Erase helpers -----------------------------------------------------------------

	test("rectTiles (tilesOf + rectBounds) covers the whole rectangle once", function()
		local tiles = rectTiles(2, 3, 0, 0)
		assert(#tiles == 12, "3 x 4 = 12 tiles, got " .. #tiles)
		local seen = {}
		for _, t in tiles do
			local k = t.x .. "," .. t.z
			assert(not seen[k], "duplicate " .. k)
			assert(t.x >= 0 and t.x <= 2 and t.z >= 0 and t.z <= 3, "out of range " .. k)
			seen[k] = true
		end
	end)

	test("rectTiles (tilesOf + rectBounds) single tile and negative tiles", function()
		local one = rectTiles(-1, -1, -1, -1)
		assert(#one == 1 and one[1].x == -1 and one[1].z == -1, "single tile")
		assert(#rectTiles(-2, -2, -1, -1) == 4, "negative 2x2")
	end)

	local r3: TileMerge.Rect = { minX = 0, minZ = 0, maxX = 2, maxZ = 2 }

	test("TileMerge.minus one tile: middle of a 3x3 leaves a 4-rect ring", function()
		local rest = TileMerge.minus(r3, { { x = 1, z = 1 } })
		assert(#rest == 4, "ring -> 4, got " .. #rest)
		assertExactCover(without(rectTiles(0, 0, 2, 2), 1, 1), rest, "ring")
	end)

	test("TileMerge.minus one tile: corner of a 3x3 leaves 2 rects", function()
		local rest = TileMerge.minus(r3, { { x = 2, z = 2 } })
		assert(#rest == 2, "corner -> 2, got " .. #rest)
		assertExactCover(without(rectTiles(0, 0, 2, 2), 2, 2), rest, "corner")
	end)

	test("TileMerge.minus one tile: edge-middle of a 3x3 and the only tile", function()
		local rest = TileMerge.minus(r3, { { x = 1, z = 0 } })
		assertExactCover(without(rectTiles(0, 0, 2, 2), 1, 0), rest, "edge middle")
		assert(
			#TileMerge.minus({ minX = 5, minZ = -1, maxX = 5, maxZ = -1 }, { { x = 5, z = -1 } }) == 0,
			"single tile -> nothing left"
		)
	end)

	test("TileMerge.clampToRect keeps tiles inside the rect", function()
		local x, z = TileMerge.clampToRect(r3, 3, -1)
		assert(x == 2 and z == 0, "clamped")
		x, z = TileMerge.clampToRect(r3, 1, 1)
		assert(x == 1 and z == 1, "inside unchanged")
	end)

	test("TileMerge.minus removes several tiles at once", function()
		local removed = { { x = 0, z = 0 }, { x = 1, z = 1 }, { x = 2, z = 2 } } -- diagonal of a 3x3
		local rest = TileMerge.minus(r3, removed)
		local want = rectTiles(0, 0, 2, 2)
		for _, t in removed do
			want = without(want, t.x, t.z)
		end
		assertExactCover(want, rest, "diagonal removed")
		assert(#TileMerge.minus(r3, rectTiles(0, 0, 2, 2)) == 0, "all removed -> nothing left")
		assert(#TileMerge.minus(r3, {}) == 1, "nothing removed -> same rect")
	end)

	test("TileMerge.intersect: overlap, touching and apart", function()
		local o = TileMerge.intersect(r3, { minX = 1, minZ = -2, maxX = 5, maxZ = 1 })
		assert(o and o.minX == 1 and o.minZ == 0 and o.maxX == 2 and o.maxZ == 1, "overlap")
		local edge = TileMerge.intersect(r3, { minX = 2, minZ = 2, maxX = 4, maxZ = 4 })
		assert(edge and edge.minX == 2 and edge.maxX == 2 and edge.minZ == 2 and edge.maxZ == 2, "shares one tile")
		assert(TileMerge.intersect(r3, { minX = 3, minZ = 0, maxX = 4, maxZ = 2 }) == nil, "apart")
	end)

	test("tilesInRect: tiles of the overlap, or none", function()
		local r = { minX = 0, minZ = 0, maxX = 3, maxZ = 3 }
		local tiles = TileMerge.tilesInRect(r, { minX = 2, minZ = -5, maxX = 9, maxZ = 0 })
		assert(#tiles == 2, "2 tiles overlap")
		for _, t in tiles do
			assert(t.x >= 2 and t.x <= 3 and t.z == 0, "inside both")
		end
		assert(#TileMerge.tilesInRect(r, { minX = 4, minZ = 0, maxX = 5, maxZ = 3 }) == 0, "apart")
		assert(#TileMerge.tilesInRect(r, r) == 16, "same rect = all tiles")
	end)
end
