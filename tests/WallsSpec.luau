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
		local run = { axis = "Z" :: Walls.Axis, line = -2, from = 1, to = 4, offset = 0 }
		local e = Walls.edgesOf(run)
		assert(#e == 4 and e[1].x == -2 and e[1].z == 1 and e[4].z == 4, "edges")
		local back = Walls.runs(e)
		assert(#back == 1 and back[1].from == 1 and back[1].to == 4 and back[1].line == -2, "round trip")
	end)

	test("box (offset 0) for an X run straddles the edge line", function()
		local run = { axis = "X" :: Walls.Axis, line = 0, from = 0, to = 2, offset = 0 }
		assertBox("X run", { Walls.box(grid, run, 12, 0.5, 0) }, { 6, 6, 0, 12, 12, 0.5 })
	end)

	test("box (offset 0) for a Z run, negative positions", function()
		local run = { axis = "Z" :: Walls.Axis, line = 1, from = -1, to = 0, offset = 0 }
		assertBox("Z run", { Walls.box(grid, run, 12, 0.5, 0) }, { 4, 6, 0, 0.5, 12, 8 })
	end)

	test("box (offset 0) respects grid origin and base height", function()
		local run = { axis = "X" :: Walls.Axis, line = 1, from = 0, to = 0, offset = 0 }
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

	test("offsetFor: Centered ignores floors; outer shifts away from the floor; inner shifts into it", function()
		local e: Walls.Edge = { axis = "X", x = 0, z = 0 }
		local floors = floorsAt({ { 0, 0 } }) -- floor on +Z
		assert(Walls.offsetFor("Centered", floors)(e) == 0, "centered")
		assert(Walls.offsetFor("EdgeAligned", floors)(e) == -1, "outer: away (-Z)")
		assert(Walls.offsetFor("InnerEdge", floors)(e) == 1, "inner: into floor (+Z)")
		local none = floorsAt({})
		local both = floorsAt({ { 0, 0 }, { 0, -1 } })
		for _, mode in { "EdgeAligned", "InnerEdge" } :: { Walls.AlignMode } do
			assert(Walls.offsetFor(mode, none)(e) == 0, mode .. ": no floor -> centered")
			assert(Walls.offsetFor(mode, both)(e) == 0, mode .. ": floor on both sides -> centered")
		end
	end)

	test("parseAlignMode: known modes pass through, anything else is Centered", function()
		for _, m in Walls.AlignModes do
			assert(Walls.parseAlignMode(m) == m, m)
		end
		assert(Walls.parseAlignMode("Edge") == "Centered", "typo")
		assert(Walls.parseAlignMode("centered") == "Centered", "wrong case")
		assert(Walls.parseAlignMode("") == "Centered", "empty")
		assert(Walls.parseAlignMode(nil) == "Centered", "nil")
	end)

	test("nextAlignMode cycles Centered -> EdgeAligned -> InnerEdge -> Centered", function()
		assert(Walls.nextAlignMode("Centered") == "EdgeAligned", "1")
		assert(Walls.nextAlignMode("EdgeAligned") == "InnerEdge", "2")
		assert(Walls.nextAlignMode("InnerEdge") == "Centered", "3")
	end)

	test("runs split where the offset changes", function()
		-- along the bottom edge of a 3x3 room, one tile past each end
		local runs = Walls.runs(Walls.path(-1, 0, 4, 0), Walls.offsetFor("EdgeAligned", room3x3()))
		assert(#runs == 3, "3 runs, got " .. #runs)
		assert(runs[1].from == -1 and runs[1].to == -1 and runs[1].offset == 0, "left overhang centered")
		assert(runs[2].from == 0 and runs[2].to == 2 and runs[2].offset == -1, "along the floor")
		assert(runs[3].from == 3 and runs[3].to == 3 and runs[3].offset == 0, "right overhang centered")
	end)

	test("runs without an offset function are all centered", function()
		local runs = Walls.runs(Walls.path(0, 0, 3, 0))
		assert(#runs == 1 and runs[1].offset == 0, "one centered run")
	end)

	local function roomWalls(mode: Walls.AlignMode): { { number } }
		local offsetOf = Walls.offsetFor(mode, room3x3())
		local out = {}
		for _, p in { { 0, 0, 3, 0 }, { 0, 3, 3, 3 }, { 0, 0, 0, 3 }, { 3, 0, 3, 3 } } do
			local runs = Walls.runs(Walls.path(p[1], p[2], p[3], p[4]), offsetOf)
			assert(#runs == 1, "one run per side")
			table.insert(out, { Walls.box(grid, runs[1], 12, 0.5, 0) })
		end
		return out
	end

	test("EdgeAligned: all four walls of a 3x3 room sit outside the floor", function()
		local w = roomWalls("EdgeAligned")
		assertBox("bottom (z = 0)", w[1], { 6, 6, -0.25, 12, 12, 0.5 })
		assertBox("top (z = 12)", w[2], { 6, 6, 12.25, 12, 12, 0.5 })
		assertBox("left (x = 0)", w[3], { -0.25, 6, 6, 0.5, 12, 12 })
		assertBox("right (x = 12)", w[4], { 12.25, 6, 6, 0.5, 12, 12 })
	end)

	test("InnerEdge: all four walls of a 3x3 room sit inside the floor", function()
		local w = roomWalls("InnerEdge")
		assertBox("bottom (z = 0)", w[1], { 6, 6, 0.25, 12, 12, 0.5 })
		assertBox("top (z = 12)", w[2], { 6, 6, 11.75, 12, 12, 0.5 })
		assertBox("left (x = 0)", w[3], { 0.25, 6, 6, 0.5, 12, 12 })
		assertBox("right (x = 12)", w[4], { 11.75, 6, 6, 0.5, 12, 12 })
	end)

	test("offset +1 / -1 puts one wall face exactly on the edge line", function()
		local run = { axis = "Z" :: Walls.Axis, line = 2, from = 0, to = 0, offset = 1 }
		local cx, _, _, sx = Walls.box(grid, run, 12, 0.5, 0)
		assert(near(cx - sx / 2, 8), "offset +1: -X face at x = 8")
		run.offset = -1
		cx, _, _, sx = Walls.box(grid, run, 12, 0.5, 0)
		assert(near(cx + sx / 2, 8), "offset -1: +X face at x = 8")
	end)

	-- Erase helpers -----------------------------------------------------------------

	test("posAt picks the segment under the point and clamps to the run", function()
		local xr = { axis = "X" :: Walls.Axis, line = 0, from = 0, to = 2, offset = 0 }
		assert(Walls.posAt(grid, xr, 5, 0.1) == 1, "x = 5 -> segment 1")
		assert(Walls.posAt(grid, xr, 12, 0) == 2, "end face clamps to last segment")
		assert(Walls.posAt(grid, xr, -0.1, 0) == 0, "start face clamps to first segment")
		local zr = { axis = "Z" :: Walls.Axis, line = 3, from = -2, to = 1, offset = 1 }
		assert(Walls.posAt(grid, zr, 12, -5) == -2, "Z run uses z")
		assert(
			Walls.posAt(offset, { axis = "X" :: Walls.Axis, line = 0, from = 0, to = 3, offset = 0 }, 15, 0) == 1,
			"grid origin"
		)
	end)

	test("minus one position: middle, ends and single segment, keeping offset", function()
		local run = { axis = "Z" :: Walls.Axis, line = 2, from = 0, to = 2, offset = -1 }
		local mid = Walls.minus(run, { 1 })
		assert(#mid == 2, "middle -> 2 runs")
		assert(mid[1].from == 0 and mid[1].to == 0 and mid[2].from == 2 and mid[2].to == 2, "both ends kept")
		for _, r in mid do
			assert(r.axis == "Z" and r.line == 2 and r.offset == -1, "axis / line / offset kept")
		end
		local first = Walls.minus(run, { 0 })
		assert(#first == 1 and first[1].from == 1 and first[1].to == 2, "first segment removed")
		local last = Walls.minus(run, { 2 })
		assert(#last == 1 and last[1].from == 0 and last[1].to == 1, "last segment removed")
		assert(#Walls.minus(Walls.segment(run, 1), { 1 }) == 0, "single segment -> nothing left")
	end)

	test("segment is a one-edge run with the same alignment", function()
		local s = Walls.segment({ axis = "X" :: Walls.Axis, line = 4, from = 0, to = 5, offset = 1 }, 3)
		assert(s.from == 3 and s.to == 3 and s.line == 4 and s.offset == 1 and s.axis == "X", "segment")
	end)

	test("minus removes several segments, splitting into runs with the same alignment", function()
		local run = { axis = "X" :: Walls.Axis, line = 1, from = 0, to = 5, offset = 1 }
		local rest = Walls.minus(run, { 1, 3, 4 })
		assert(#rest == 3, "3 runs left, got " .. #rest)
		assert(rest[1].from == 0 and rest[1].to == 0, "first")
		assert(rest[2].from == 2 and rest[2].to == 2, "second")
		assert(rest[3].from == 5 and rest[3].to == 5, "third")
		for _, r in rest do
			assert(r.axis == "X" and r.line == 1 and r.offset == 1, "alignment kept")
		end
		assert(#Walls.minus(run, { 0, 1, 2, 3, 4, 5 }) == 0, "all removed")
		local same = Walls.minus(run, {})
		assert(#same == 1 and same[1].from == 0 and same[1].to == 5, "nothing removed")
	end)

	test("insideRect: inner edges yes, border and outside edges no", function()
		-- tile rectangle 0..2 x 0..2 (a 3x3); its border lines are x = 0, x = 3, z = 0, z = 3
		local function inside(axis: Walls.Axis, x: number, z: number): boolean
			return Walls.insideRect({ axis = axis, x = x, z = z }, 0, 0, 2, 2)
		end
		assert(inside("X", 1, 1), "X edge between rows 0 and 1")
		assert(inside("Z", 2, 0), "Z edge between columns 1 and 2")
		assert(not inside("X", 0, 0), "bottom border")
		assert(not inside("X", 1, 3), "top border")
		assert(not inside("Z", 0, 1), "left border")
		assert(not inside("Z", 3, 1), "right border")
		assert(not inside("X", 3, 1), "outside to the right")
		assert(not Walls.insideRect({ axis = "X", x = 0, z = 0 }, 0, 0, 0, 0), "a single tile has no inside edges")
		assert(Walls.insideRect({ axis = "X", x = 0, z = 1 }, 0, 0, 0, 1), "1x2 rectangle: its middle edge")
	end)

	test("posAlong gives the segment along an axis without clamping", function()
		assert(Walls.posAlong(grid, "X", 9, 100) == 2, "X uses x")
		assert(Walls.posAlong(grid, "Z", 100, -0.5) == -1, "Z uses z, negative")
		assert(Walls.posAlong(offset, "X", 15, 0) == 1, "grid origin")
	end)

	test("edgesOf maps a line stretch to edges (what the wall line erase drag uses)", function()
		local e = Walls.edgesOf({ axis = "Z", line = 3, from = -1, to = 2, offset = 0 })
		assert(#e == 4, "4 edges")
		for i, edge in e do
			assert(edge.axis == "Z" and edge.x == 3 and edge.z == i - 2, "Z edge " .. i)
		end
		local one = Walls.edgesOf({ axis = "X", line = 0, from = 5, to = 5, offset = 0 })
		assert(#one == 1 and one[1].axis == "X" and one[1].x == 5 and one[1].z == 0, "single X segment")
	end)

	test("posOf is the position along the edge's own axis", function()
		assert(Walls.posOf({ axis = "X", x = 3, z = -7 }) == 3, "X edge -> x")
		assert(Walls.posOf({ axis = "Z", x = 3, z = -7 }) == -7, "Z edge -> z")
		-- BuildStore relies on this: for every edge of a run, posOf(e) is its position in the run.
		for _, run in
			{
				{ axis = "X", line = 5, from = 4, to = 6, offset = 1 },
				{ axis = "Z", line = 2, from = -1, to = 1, offset = 0 },
			}
		do
			local edges = Walls.edgesOf(run :: Walls.Run)
			assert(#edges == 3, run.axis .. ": 3 edges")
			for i, e in edges do
				assert(e.axis == run.axis, run.axis .. ": edge keeps the run axis")
				assert(Walls.posOf(e) == run.from + i - 1, run.axis .. ": posOf matches run position")
			end
		end
	end)

	test("positionsOnEdges: run positions on the given edges, in run order", function()
		local run: Walls.Run = { axis = "Z", line = 3, from = -2, to = 2, offset = 0 }
		local edges: { Walls.Edge } = {
			{ axis = "Z", x = 3, z = 1 },
			{ axis = "Z", x = 3, z = -2 },
			{ axis = "Z", x = 4, z = 0 }, -- other line
			{ axis = "X", x = 3, z = 0 }, -- other axis
			{ axis = "Z", x = 3, z = 9 }, -- past the run
		}
		local p = Walls.positionsOnEdges(run, edges)
		assert(#p == 2 and p[1] == -2 and p[2] == 1, "only -2 and 1, in run order")
		assert(#Walls.positionsOnEdges(run, {}) == 0, "no edges")
	end)

	test("positionsInsideRect: only segments strictly inside (border kept)", function()
		-- 3x3 tiles 0..2: line x = 1 runs between tiles, line x = 0 is the border.
		local inner: Walls.Run = { axis = "Z", line = 1, from = -1, to = 3, offset = 0 }
		local p = Walls.positionsInsideRect(inner, 0, 0, 2, 2)
		assert(#p == 3 and p[1] == 0 and p[3] == 2, "inner line: 0..2")
		local border: Walls.Run = { axis = "Z", line = 0, from = 0, to = 2, offset = 1 }
		assert(#Walls.positionsInsideRect(border, 0, 0, 2, 2) == 0, "border line kept")
	end)

	test("positionsInsideRect with includeBorder: inner and border segments, nothing outside", function()
		-- 3x3 tiles 0..2: lines x = 0 and x = 3 are the borders, x = 4 is outside.
		local inner: Walls.Run = { axis = "Z", line = 1, from = -1, to = 3, offset = 0 }
		local p = Walls.positionsInsideRect(inner, 0, 0, 2, 2, true)
		assert(#p == 3 and p[1] == 0 and p[3] == 2, "inner line: 0..2 (not -1 or 3, which stick out)")
		local low: Walls.Run = { axis = "Z", line = 0, from = 0, to = 2, offset = 1 }
		assert(#Walls.positionsInsideRect(low, 0, 0, 2, 2, true) == 3, "border x = 0: all 3")
		local high: Walls.Run = { axis = "X", line = 3, from = -2, to = 5, offset = 0 }
		local q = Walls.positionsInsideRect(high, 0, 0, 2, 2, true)
		assert(#q == 3 and q[1] == 0 and q[3] == 2, "border z = 3: only 0..2")
		local outside: Walls.Run = { axis = "Z", line = 4, from = 0, to = 2, offset = 0 }
		assert(#Walls.positionsInsideRect(outside, 0, 0, 2, 2, true) == 0, "outside line: none")
		assert(#Walls.positionsInsideRect(low, 0, 0, 2, 2, false) == 0, "false: border kept")
	end)

	test("touchesRect: 1x1 rectangle touches its 4 edges only", function()
		assert(Walls.touchesRect({ axis = "X", x = 0, z = 0 }, 0, 0, 0, 0), "z = 0 edge")
		assert(Walls.touchesRect({ axis = "X", x = 0, z = 1 }, 0, 0, 0, 0), "z = 1 edge")
		assert(Walls.touchesRect({ axis = "Z", x = 0, z = 0 }, 0, 0, 0, 0), "x = 0 edge")
		assert(Walls.touchesRect({ axis = "Z", x = 1, z = 0 }, 0, 0, 0, 0), "x = 1 edge")
		assert(not Walls.touchesRect({ axis = "X", x = 1, z = 0 }, 0, 0, 0, 0), "neighbour's edge")
		assert(not Walls.touchesRect({ axis = "Z", x = 2, z = 0 }, 0, 0, 0, 0), "two lines away")
	end)

	test("decodeRun: current, step 5 (Side) and step 4 (none) formats", function()
		local function getter(attrs: { [string]: any }): (string) -> any
			return function(name: string): any
				return attrs[name]
			end
		end
		local base = { Kind = "Wall", Axis = "X", Line = 2, From = 1, To = 4 }
		local function with(extra: { [string]: any }): { [string]: any }
			local t: { [string]: any } = table.clone(base)
			for k, v in extra do
				t[k] = v
			end
			return t
		end

		local cur = Walls.decodeRun(getter(with({ Offset = -1 })))
		assert(cur and cur.axis == "X" and cur.line == 2 and cur.from == 1 and cur.to == 4, "fields read")
		assert(cur.offset == -1, "current: Offset kept")
		local side = Walls.decodeRun(getter(with({ Side = 1 })))
		assert(side and side.offset == -1, "step 5: offset = -Side")
		local sideNeg = Walls.decodeRun(getter(with({ Side = -1 })))
		assert(sideNeg and sideNeg.offset == 1, "step 5: Side -1 -> offset 1")
		local old = Walls.decodeRun(getter(base))
		assert(old and old.offset == 0, "step 4: centered")
		local both = Walls.decodeRun(getter(with({ Offset = 1, Side = 1 })))
		assert(both and both.offset == 1, "Offset wins over Side")
		local odd = Walls.decodeRun(getter(with({ Offset = 5 })))
		assert(odd and odd.offset == 0, "unknown offset -> centered")

		assert(Walls.decodeRun(getter(with({ Kind = "Floor" }))) == nil, "not a wall")
		assert(Walls.decodeRun(getter(with({ Axis = "Y" }))) == nil, "bad axis")
		assert(Walls.decodeRun(getter(with({ Line = "2" }))) == nil, "non-number line")
		assert(Walls.decodeRun(getter({})) == nil, "no attributes")
	end)
end
