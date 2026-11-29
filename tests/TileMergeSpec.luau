--!strict
local Grid = require("../src/Core/Grid")
local TileMerge = require("../src/Core/TileMerge")

type Tile = TileMerge.Tile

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
		local tiles = Grid.rectTiles(0, 0, 2, 2)
		local rects = TileMerge.rects(tiles)
		assert(#rects == 1, "3x3 -> 1 rect, got " .. #rects)
		local r = rects[1]
		assert(r.minX == 0 and r.minZ == 0 and r.maxX == 2 and r.maxZ == 2, "bounds")
		assertExactCover(tiles, rects, "3x3")
	end)

	test("TileMerge: single tile and negative coordinates", function()
		local rects = TileMerge.rects({ { x = -3, z = -5 } })
		assert(#rects == 1 and rects[1].minX == -3 and rects[1].maxZ == -5, "single")
		local tiles = Grid.rectTiles(-4, -4, -1, -2)
		assert(#TileMerge.rects(tiles) == 1, "negative 4x3 -> 1 rect")
	end)

	test("TileMerge: L-shape is two rects", function()
		-- 3x3 with the top-right 2x2 already floored
		local tiles = Grid.rectTiles(0, 0, 2, 2)
		for _, t in Grid.rectTiles(1, 1, 2, 2) do
			tiles = without(tiles, t.x, t.z)
		end
		local rects = TileMerge.rects(tiles)
		assert(#rects == 2, "L -> 2 rects, got " .. #rects)
		assertExactCover(tiles, rects, "L")
	end)

	test("TileMerge: ring around an existing tile is four rects", function()
		local tiles = without(Grid.rectTiles(0, 0, 2, 2), 1, 1)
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
			without(without(Grid.rectTiles(0, 0, 4, 4), 2, 2), 0, 4),
			without(without(Grid.rectTiles(-2, 0, 3, 1), 0, 0), 1, 1),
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
end
