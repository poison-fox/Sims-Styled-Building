--!strict
local Grid = require("../src/Core/Grid")

local grid = { tileSize = 4, originX = 0, originY = 0, originZ = 0 }
local offset = { tileSize = 4, originX = 10, originY = 5, originZ = -2 }

local function eq2(a1: number?, a2: number?, b1: number, b2: number, label: string)
	assert(
		a1 == b1 and a2 == b2,
		string.format("%s: got (%s, %s), want (%s, %s)", label, tostring(a1), tostring(a2), tostring(b1), tostring(b2))
	)
end

return function(test: (string, () -> ()) -> ())
	test("worldToTile: positive, negative and boundary points", function()
		local a, b = Grid.worldToTile(grid, 1, 1)
		eq2(a, b, 0, 0, "inside tile 0,0")
		a, b = Grid.worldToTile(grid, 4, 7.99)
		eq2(a, b, 1, 1, "on boundary goes to next tile")
		a, b = Grid.worldToTile(grid, -0.1, -4)
		eq2(a, b, -1, -1, "negative side")
		a, b = Grid.worldToTile(grid, -4.1, 0)
		eq2(a, b, -2, 0, "past -4")
	end)

	test("worldToTile respects origin", function()
		local a, b = Grid.worldToTile(offset, 10, -2)
		eq2(a, b, 0, 0, "origin is tile 0,0")
		a, b = Grid.worldToTile(offset, 9.9, -2.1)
		eq2(a, b, -1, -1, "just below origin")
	end)

	test("tileCenter is the middle of the tile", function()
		local a, b = Grid.tileCenter(grid, 0, 0)
		eq2(a, b, 2, 2, "tile 0,0")
		a, b = Grid.tileCenter(grid, -1, 2)
		eq2(a, b, -2, 10, "tile -1,2")
		a, b = Grid.tileCenter(offset, 0, 0)
		eq2(a, b, 12, 0, "offset tile 0,0")
	end)

	test("tileCenter round-trips through worldToTile", function()
		for tx = -3, 3 do
			for tz = -3, 3 do
				local cx, cz = Grid.tileCenter(offset, tx, tz)
				local a, b = Grid.worldToTile(offset, cx, cz)
				eq2(a, b, tx, tz, "round trip")
			end
		end
	end)

	test("worldToVertex snaps to nearest grid intersection", function()
		local a, b = Grid.worldToVertex(grid, 1.9, 2.1)
		eq2(a, b, 0, 1, "nearest")
		a, b = Grid.worldToVertex(grid, -1.9, -2.1)
		eq2(a, b, 0, -1, "negative")
		a, b = Grid.worldToVertex(grid, 7, 9)
		eq2(a, b, 2, 2, "further out")
		a, b = Grid.worldToVertex(offset, 10, -2)
		eq2(a, b, 0, 0, "offset origin")
	end)

	test("vertexPosition maps vertex to world", function()
		local a, b = Grid.vertexPosition(grid, 2, -3)
		eq2(a, b, 8, -12, "plain")
		a, b = Grid.vertexPosition(offset, 1, 1)
		eq2(a, b, 14, 2, "offset")
	end)

	test("rayToPlaneY hits the plane", function()
		local a, b = Grid.rayToPlaneY(0, 10, 0, 1, -1, 0, 0)
		eq2(a, b, 10, 0, "45 degrees")
		a, b = Grid.rayToPlaneY(3, 5, 4, 0, -1, 0, 5)
		eq2(a, b, 3, 4, "origin on plane")
	end)

	test("rayToPlaneY misses when parallel or pointing away", function()
		local x, z = Grid.rayToPlaneY(0, 10, 0, 1, 0, 0, 0)
		assert(x == nil and z == nil, "parallel")
		x, z = Grid.rayToPlaneY(0, 10, 0, 0, 1, 0, 0)
		assert(x == nil and z == nil, "pointing up")
	end)

	test("rectBounds orders corners in every drag direction", function()
		local cases = {
			{ 0, 0, 2, 3 },
			{ 2, 3, 0, 0 },
			{ 2, 0, 0, 3 },
			{ 0, 3, 2, 0 },
		}
		for _, c in cases do
			local a, b, cc, d = Grid.rectBounds(c[1], c[2], c[3], c[4])
			assert(a == 0 and b == 0 and cc == 2 and d == 3, "bounds for " .. table.concat(c, ","))
		end
	end)

	test("rectTiles covers the whole rectangle once", function()
		local tiles = Grid.rectTiles(2, 3, 0, 0)
		assert(#tiles == 12, "3 x 4 = 12 tiles, got " .. #tiles)
		local seen = {}
		for _, t in tiles do
			local k = t.x .. "," .. t.z
			assert(not seen[k], "duplicate " .. k)
			assert(t.x >= 0 and t.x <= 2 and t.z >= 0 and t.z <= 3, "out of range " .. k)
			seen[k] = true
		end
	end)

	test("rectTiles single tile and negative tiles", function()
		local one = Grid.rectTiles(-1, -1, -1, -1)
		assert(#one == 1 and one[1].x == -1 and one[1].z == -1, "single tile")
		assert(#Grid.rectTiles(-2, -2, -1, -1) == 4, "negative 2x2")
	end)

	test("rectWorld gives center and size of the area", function()
		local cx, cz, sx, sz = Grid.rectWorld(grid, 0, 0, 0, 0)
		assert(cx == 2 and cz == 2 and sx == 4 and sz == 4, "single tile")
		cx, cz, sx, sz = Grid.rectWorld(grid, -1, 0, 1, 2)
		assert(cx == 2 and cz == 6 and sx == 12 and sz == 12, "3x3 from -1")
		cx, cz, sx, sz = Grid.rectWorld(offset, 0, 0, 1, 0)
		assert(cx == 14 and cz == 0 and sx == 8 and sz == 4, "offset 2x1")
	end)

	test("rectWorld center matches tileCenter for one tile", function()
		local cx, cz = Grid.rectWorld(offset, 3, -2, 3, -2)
		local tx, tz = Grid.tileCenter(offset, 3, -2)
		assert(cx == tx and cz == tz, "same center")
	end)

	test("samplePoints spaces points at most `step` apart and ends at B", function()
		local pts = Grid.samplePoints(0, 0, 30, 40, 6) -- distance 50
		assert(#pts == 9, "ceil(50 / 6) = 9 points, got " .. #pts)
		local px, py = 0, 0
		for _, p in pts do
			local d = math.sqrt((p[1] - px) ^ 2 + (p[2] - py) ^ 2)
			assert(d <= 6 + 1e-9, "gap too big: " .. d)
			px, py = p[1], p[2]
		end
		assert(px == 30 and py == 40, "ends at B")
	end)

	test("samplePoints with no movement returns just B", function()
		local pts = Grid.samplePoints(5, 5, 5, 5, 6)
		assert(#pts == 1 and pts[1][1] == 5 and pts[1][2] == 5, "one point")
	end)
end
