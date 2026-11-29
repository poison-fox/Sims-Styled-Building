--!strict
local Walls = require("../src/Core/Walls")

local grid = { tileSize = 4, originX = 0, originY = 0, originZ = 0 }
local offset = { tileSize = 4, originX = 10, originY = 5, originZ = -2 }

local function near(a: number, b: number): boolean
	return math.abs(a - b) < 1e-9
end

local function assertBox(label: string, got: { number }, want: { number })
	for i = 1, 6 do
		assert(
			near(got[i], want[i]),
			string.format("%s: value %d got %s want %s", label, i, tostring(got[i]), tostring(want[i]))
		)
	end
end

return function(test: (string, () -> ()) -> ())
	test("snapEnd keeps the longer axis (ties go to X)", function()
		local x, z = Walls.snapEnd(0, 0, 5, 2)
		assert(x == 5 and z == 0, "mostly X")
		x, z = Walls.snapEnd(0, 0, 1, -4)
		assert(x == 0 and z == -4, "mostly Z")
		x, z = Walls.snapEnd(1, 1, 3, 3)
		assert(x == 3 and z == 1, "tie -> X")
	end)

	test("path along X in both directions", function()
		local e = Walls.path(0, 2, 3, 2)
		assert(#e == 3, "3 edges")
		for i, edge in e do
			assert(edge.axis == "X" and edge.z == 2 and edge.x == i - 1, "edge " .. i)
		end
		local back = Walls.path(3, 2, 0, 2)
		assert(#back == 3 and back[1].x == 0 and back[3].x == 2, "reverse covers same edges")
	end)

	test("path along Z in both directions, with negatives", function()
		local e = Walls.path(1, 0, 1, -2)
		assert(#e == 2, "2 edges")
		assert(e[1].axis == "Z" and e[1].x == 1 and e[1].z == -2, "first")
		assert(e[2].z == -1, "second")
	end)

	test("path snaps a diagonal drag to one axis", function()
		local e = Walls.path(0, 0, 4, 1)
		assert(#e == 4, "4 edges")
		for _, edge in e do
			assert(edge.axis == "X" and edge.z == 0, "stays on start line")
		end
	end)

	test("path is empty for a click without drag", function()
		assert(#Walls.path(2, 2, 2, 2) == 0, "no edges")
	end)

	test("runs merges a straight drag into one run", function()
		local r = Walls.runs(Walls.path(-1, 3, 4, 3))
		assert(#r == 1, "one run")
		assert(r[1].axis == "X" and r[1].line == 3 and r[1].from == -1 and r[1].to == 3, "run bounds")
	end)

	test("runs splits around gaps (existing walls skipped)", function()
		local edges = {
			{ axis = "X" :: Walls.Axis, x = 0, z = 0 },
			{ axis = "X" :: Walls.Axis, x = 1, z = 0 },
			{ axis = "X" :: Walls.Axis, x = 3, z = 0 },
		}
		local r = Walls.runs(edges)
		assert(#r == 2, "two runs")
		assert(r[1].from == 0 and r[1].to == 1, "first run")
		assert(r[2].from == 3 and r[2].to == 3, "second run")
	end)

	test("runs keeps different axes and lines apart", function()
		local edges = {
			{ axis = "X" :: Walls.Axis, x = 0, z = 0 },
			{ axis = "Z" :: Walls.Axis, x = 0, z = 0 },
			{ axis = "X" :: Walls.Axis, x = 1, z = 1 },
			{ axis = "X" :: Walls.Axis, x = 0, z = 0 }, -- duplicate
		}
		assert(#Walls.runs(edges) == 3, "three runs")
	end)

	test("edgesOf round-trips through runs", function()
		local run = { axis = "Z" :: Walls.Axis, line = -2, from = 1, to = 4, side = 0 }
		local e = Walls.edgesOf(run)
		assert(#e == 4 and e[1].x == -2 and e[1].z == 1 and e[4].z == 4, "edges")
		local back = Walls.runs(e)
		assert(#back == 1 and back[1].from == 1 and back[1].to == 4 and back[1].line == -2, "round trip")
	end)

	test("box (side 0) for an X run straddles the edge line", function()
		local run = { axis = "X" :: Walls.Axis, line = 0, from = 0, to = 2, side = 0 }
		assertBox("X run", { Walls.box(grid, run, 12, 0.5, 0) }, { 6, 6, 0, 12, 12, 0.5 })
	end)

	test("box (side 0) for a Z run, negative positions", function()
		local run = { axis = "Z" :: Walls.Axis, line = 1, from = -1, to = 0, side = 0 }
		assertBox("Z run", { Walls.box(grid, run, 12, 0.5, 0) }, { 4, 6, 0, 0.5, 12, 8 })
	end)

	test("box (side 0) respects grid origin and base height", function()
		local run = { axis = "X" :: Walls.Axis, line = 1, from = 0, to = 0, side = 0 }
		assertBox("offset", { Walls.box(offset, run, 10, 1, 5) }, { 12, 10, 2, 4, 10, 1 })
	end)

	-- EdgeAligned ---------------------------------------------------------------

	local function floorsAt(tiles: { { number } }): (number, number) -> boolean
		local set: { [string]: boolean } = {}
		for _, t in tiles do
			set[t[1] .. "," .. t[2]] = true
		end
		return function(x: number, z: number): boolean
			return set[x .. "," .. z] == true
		end
	end

	local function room3x3(): (number, number) -> boolean
		local tiles = {}
		for x = 0, 2 do
			for z = 0, 2 do
				table.insert(tiles, { x, z })
			end
		end
		return floorsAt(tiles)
	end

	test("edgeTiles gives the negative-side and positive-side tiles", function()
		local a, b, c, d = Walls.edgeTiles({ axis = "X", x = 2, z = 3 })
		assert(a == 2 and b == 2 and c == 2 and d == 3, "X edge: tiles below and above in Z")
		a, b, c, d = Walls.edgeTiles({ axis = "Z", x = 2, z = 3 })
		assert(a == 1 and b == 3 and c == 2 and d == 3, "Z edge: tiles left and right in X")
	end)

	test("edgeSide: floor on one side, neither, or both", function()
		local x0: Walls.Edge = { axis = "X", x = 0, z = 0 }
		local z0: Walls.Edge = { axis = "Z", x = 0, z = 0 }
		assert(Walls.edgeSide(x0, floorsAt({ { 0, 0 } })) == 1, "X edge, floor on +Z")
		assert(Walls.edgeSide(x0, floorsAt({ { 0, -1 } })) == -1, "X edge, floor on -Z")
		assert(Walls.edgeSide(z0, floorsAt({ { 0, 0 } })) == 1, "Z edge, floor on +X")
		assert(Walls.edgeSide(z0, floorsAt({ { -1, 0 } })) == -1, "Z edge, floor on -X")
		assert(Walls.edgeSide(x0, floorsAt({})) == 0, "no floor -> centered")
		assert(Walls.edgeSide(x0, floorsAt({ { 0, 0 }, { 0, -1 } })) == 0, "floor on both sides -> centered")
	end)

	test("sideFor: Centered ignores floors, EdgeAligned uses them", function()
		local e: Walls.Edge = { axis = "X", x = 0, z = 0 }
		local floors = floorsAt({ { 0, 0 } })
		assert(Walls.sideFor("Centered", floors)(e) == 0, "centered")
		assert(Walls.sideFor("EdgeAligned", floors)(e) == 1, "edge aligned")
	end)

	test("runs split where the floor side changes", function()
		-- along the bottom edge of a 3x3 room, one tile past each end
		local runs = Walls.runs(Walls.path(-1, 0, 4, 0), Walls.sideFor("EdgeAligned", room3x3()))
		assert(#runs == 3, "3 runs, got " .. #runs)
		assert(runs[1].from == -1 and runs[1].to == -1 and runs[1].side == 0, "left overhang centered")
		assert(runs[2].from == 0 and runs[2].to == 2 and runs[2].side == 1, "along the floor")
		assert(runs[3].from == 3 and runs[3].to == 3 and runs[3].side == 0, "right overhang centered")
	end)

	test("runs without a side function are all centered", function()
		local runs = Walls.runs(Walls.path(0, 0, 3, 0))
		assert(#runs == 1 and runs[1].side == 0, "one centered run")
	end)

	test("EdgeAligned: all four walls of a 3x3 room sit outside the floor", function()
		local sideOf = Walls.sideFor("EdgeAligned", room3x3())
		local function wall(ax: number, az: number, bx: number, bz: number): { number }
			local runs = Walls.runs(Walls.path(ax, az, bx, bz), sideOf)
			assert(#runs == 1, "one run per side")
			return { Walls.box(grid, runs[1], 12, 0.5, 0) }
		end
		assertBox("bottom (z = 0)", wall(0, 0, 3, 0), { 6, 6, -0.25, 12, 12, 0.5 })
		assertBox("top (z = 12)", wall(0, 3, 3, 3), { 6, 6, 12.25, 12, 12, 0.5 })
		assertBox("left (x = 0)", wall(0, 0, 0, 3), { -0.25, 6, 6, 0.5, 12, 12 })
		assertBox("right (x = 12)", wall(3, 0, 3, 3), { 12.25, 6, 6, 0.5, 12, 12 })
	end)

	test("EdgeAligned: inner face is flush with the edge line", function()
		local thickness = 0.5
		local run = { axis = "X" :: Walls.Axis, line = 2, from = 0, to = 0, side = 1 }
		local _, _, cz, _, _, sz = Walls.box(grid, run, 12, thickness, 0)
		assert(near(cz + sz / 2, 8), "inner (+Z) face at z = 8")
		run.side = -1
		_, _, cz, _, _, sz = Walls.box(grid, run, 12, thickness, 0)
		assert(near(cz - sz / 2, 8), "inner (-Z) face at z = 8")
	end)
end
