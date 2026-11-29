--!strict
local Grid = require("../src/Grid")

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
end
