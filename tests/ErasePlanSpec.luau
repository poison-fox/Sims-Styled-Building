--!strict
local ErasePlan = require("../src/Core/ErasePlan")
local TileMerge = require("../src/Core/TileMerge")
local Walls = require("../src/Core/Walls")

local function tileCount(rects: { TileMerge.Rect }): number
	local n = 0
	for _, r in rects do
		n += (r.maxX - r.minX + 1) * (r.maxZ - r.minZ + 1)
	end
	return n
end

return function(test: (string, () -> ()) -> ())
	local floorRect = { minX = 0, minZ = 0, maxX = 2, maxZ = 2 }
	local wallRun: Walls.Run = { axis = "X", line = 1, from = 0, to = 4, offset = -1 }

	test("ErasePlan: groups pieces by part in first-appearance order", function()
		local pieces: { ErasePlan.Piece<string> } = {
			{ kind = "Wall", part = "W", run = wallRun, pos = 2 },
			{ kind = "Floor", part = "F", rect = floorRect, tx = 1, tz = 1 },
			{ kind = "Wall", part = "W", run = wallRun, pos = 3 },
		}
		local plans = ErasePlan.plan(pieces, TileMerge.minus, Walls.minus)
		assert(#plans == 2, "two parts")
		assert(plans[1].part == "W" and plans[2].part == "F", "order of first appearance")
	end)

	test("ErasePlan: floor part keeps every tile but the erased ones", function()
		local pieces: { ErasePlan.Piece<string> } = {
			{ kind = "Floor", part = "F", rect = floorRect, tx = 1, tz = 1 },
		}
		local plan = ErasePlan.plan(pieces, TileMerge.minus, Walls.minus)[1]
		assert(#plan.walls == 0, "no walls for a floor")
		assert(#plan.floors == 4, "a ring around the middle tile = 4 rects")
		assert(tileCount(plan.floors) == 8, "8 tiles left")
		for _, r in plan.floors do
			assert(not (r.minX <= 1 and r.maxX >= 1 and r.minZ <= 1 and r.maxZ >= 1), "middle tile gone")
			assert(r.minX >= 0 and r.maxX <= 2 and r.minZ >= 0 and r.maxZ <= 2, "inside the old floor")
		end
	end)

	test("ErasePlan: wall part splits around erased segments and keeps its offset", function()
		local pieces: { ErasePlan.Piece<string> } = {
			{ kind = "Wall", part = "W", run = wallRun, pos = 2 },
		}
		local plan = ErasePlan.plan(pieces, TileMerge.minus, Walls.minus)[1]
		assert(#plan.floors == 0, "no floors for a wall")
		assert(#plan.walls == 2, "split in two")
		local a, b = plan.walls[1], plan.walls[2]
		assert(a.from == 0 and a.to == 1 and b.from == 3 and b.to == 4, "0..1 and 3..4")
		assert(a.offset == -1 and b.offset == -1 and a.line == 1 and a.axis == "X", "same axis / line / offset")
	end)

	test("ErasePlan: erasing the ends of a wall shortens it", function()
		local pieces: { ErasePlan.Piece<string> } = {
			{ kind = "Wall", part = "W", run = wallRun, pos = 0 },
			{ kind = "Wall", part = "W", run = wallRun, pos = 4 },
		}
		local walls = ErasePlan.plan(pieces, TileMerge.minus, Walls.minus)[1].walls
		assert(#walls == 1 and walls[1].from == 1 and walls[1].to == 3, "1..3 left")
	end)

	test("ErasePlan: erasing every piece of a part leaves nothing", function()
		local single = { minX = 5, minZ = 5, maxX = 5, maxZ = 5 }
		local pieces: { ErasePlan.Piece<string> } = {
			{ kind = "Floor", part = "F", rect = single, tx = 5, tz = 5 },
			{ kind = "Floor", part = "F", rect = single, tx = 5, tz = 5 },
		}
		local plan = ErasePlan.plan(pieces, TileMerge.minus, Walls.minus)[1]
		assert(#plan.floors == 0 and #plan.walls == 0, "part removed entirely")
		assert(#ErasePlan.plan({}, TileMerge.minus, Walls.minus) == 0, "no pieces, no plans")
	end)

	-- Erase filter (step 8)

	test("ErasePlan.Filters: All, Walls, Floors in panel order", function()
		local f = ErasePlan.Filters
		assert(#f == 3, "three filters")
		assert(f[1] == "All" and f[2] == "Walls" and f[3] == "Floors", "order All, Walls, Floors")
	end)

	test("ErasePlan.parseFilter: known names pass through", function()
		assert(ErasePlan.parseFilter("All") == "All", "All")
		assert(ErasePlan.parseFilter("Walls") == "Walls", "Walls")
		assert(ErasePlan.parseFilter("Floors") == "Floors", "Floors")
	end)

	test("ErasePlan.parseFilter: unknown, wrong case, empty and nil fall back to All", function()
		for _, s in { "walls", "WALLS", "floors", "all", "WallsOnly", "Wall", "Floor", " Walls", "Walls ", "" } do
			assert(ErasePlan.parseFilter(s) == "All", "'" .. s .. "' -> All")
		end
		assert(ErasePlan.parseFilter(nil) == "All", "nil -> All")
	end)

	test("ErasePlan.nextFilter: cycles All -> Walls -> Floors -> All", function()
		assert(ErasePlan.nextFilter("All") == "Walls", "All -> Walls")
		assert(ErasePlan.nextFilter("Walls") == "Floors", "Walls -> Floors")
		assert(ErasePlan.nextFilter("Floors") == "All", "Floors -> All")
		local f: ErasePlan.Filter = "All"
		for _ = 1, 3 do
			f = ErasePlan.nextFilter(f)
		end
		assert(f == "All", "three steps return to All")
	end)

	test("ErasePlan.allows: full filter x kind table", function()
		assert(ErasePlan.allows("All", "Floor") == true, "All allows Floor")
		assert(ErasePlan.allows("All", "Wall") == true, "All allows Wall")
		assert(ErasePlan.allows("Walls", "Floor") == false, "Walls blocks Floor")
		assert(ErasePlan.allows("Walls", "Wall") == true, "Walls allows Wall")
		assert(ErasePlan.allows("Floors", "Floor") == true, "Floors allows Floor")
		assert(ErasePlan.allows("Floors", "Wall") == false, "Floors blocks Wall")
	end)

	local function mixedPieces(): { ErasePlan.Piece<string> }
		return {
			{ kind = "Floor", part = "F1", rect = floorRect, tx = 0, tz = 0 },
			{ kind = "Wall", part = "W1", run = wallRun, pos = 1 },
			{ kind = "Floor", part = "F1", rect = floorRect, tx = 1, tz = 0 },
			{ kind = "Wall", part = "W2", run = wallRun, pos = 3 },
			{ kind = "Floor", part = "F2", rect = floorRect, tx = 2, tz = 2 },
			{ kind = "Wall", part = "W1", run = wallRun, pos = 2 },
		}
	end

	test("ErasePlan.filterPieces: All keeps every piece in order", function()
		local pieces = mixedPieces()
		local out = ErasePlan.filterPieces(pieces, "All")
		assert(#out == #pieces, "same count")
		for i = 1, #pieces do
			assert(out[i] == pieces[i], "same piece at " .. i)
		end
	end)

	test("ErasePlan.filterPieces: Walls keeps only walls, in order", function()
		local pieces = mixedPieces()
		local out = ErasePlan.filterPieces(pieces, "Walls")
		assert(#out == 3, "three walls")
		assert(out[1] == pieces[2] and out[2] == pieces[4] and out[3] == pieces[6], "walls in input order")
		for _, p in out do
			assert(p.kind == "Wall", "only walls")
		end
	end)

	test("ErasePlan.filterPieces: Floors keeps only floors, in order", function()
		local pieces = mixedPieces()
		local out = ErasePlan.filterPieces(pieces, "Floors")
		assert(#out == 3, "three floors")
		assert(out[1] == pieces[1] and out[2] == pieces[3] and out[3] == pieces[5], "floors in input order")
		for _, p in out do
			assert(p.kind == "Floor", "only floors")
		end
	end)

	test("ErasePlan.filterPieces: empty input gives a new empty table for every filter", function()
		for _, f in ErasePlan.Filters do
			local empty: { ErasePlan.Piece<string> } = {}
			local out = ErasePlan.filterPieces(empty, f)
			assert(#out == 0, f .. ": empty")
			assert(out ~= empty, f .. ": a new table")
		end
	end)

	test("ErasePlan.filterPieces: floors-only input with Walls, walls-only with Floors -> empty", function()
		local floorsOnly: { ErasePlan.Piece<string> } = {
			{ kind = "Floor", part = "F", rect = floorRect, tx = 0, tz = 0 },
		}
		local wallsOnly: { ErasePlan.Piece<string> } = {
			{ kind = "Wall", part = "W", run = wallRun, pos = 0 },
		}
		assert(#ErasePlan.filterPieces(floorsOnly, "Walls") == 0, "no walls to keep")
		assert(#ErasePlan.filterPieces(wallsOnly, "Floors") == 0, "no floors to keep")
	end)

	test("ErasePlan.filterPieces: input unchanged and result is a new table", function()
		for _, f in ErasePlan.Filters do
			local pieces = mixedPieces()
			local before = table.clone(pieces)
			local out = ErasePlan.filterPieces(pieces, f)
			assert(out ~= pieces, f .. ": new table")
			assert(#pieces == #before, f .. ": input length unchanged")
			for i = 1, #before do
				assert(pieces[i] == before[i], f .. ": input piece " .. i .. " unchanged")
			end
			-- Changing the result must not touch the input.
			table.clear(out)
			assert(#pieces == #before, f .. ": clearing the result leaves the input")
		end
	end)

	test("ErasePlan: plan(filterPieces(mixed, Walls)) yields only wall-part plans", function()
		local plans = ErasePlan.plan(ErasePlan.filterPieces(mixedPieces(), "Walls"), TileMerge.minus, Walls.minus)
		assert(#plans == 2, "two wall parts (W1, W2)")
		assert(plans[1].part == "W1" and plans[2].part == "W2", "first-appearance order")
		for _, p in plans do
			assert(#p.floors == 0, "no floors rebuilt")
		end
		-- W1 0..4 minus 1, 2 -> 0..0 and 3..4; W2 0..4 minus 3 -> 0..2 and 4..4.
		local w1, w2 = plans[1].walls, plans[2].walls
		assert(#w1 == 2 and w1[1].from == 0 and w1[1].to == 0 and w1[2].from == 3 and w1[2].to == 4, "W1 split")
		assert(#w2 == 2 and w2[1].from == 0 and w2[1].to == 2 and w2[2].from == 4 and w2[2].to == 4, "W2 split")
	end)

	test("ErasePlan: plan(filterPieces(mixed, Floors)) yields only floor-part plans", function()
		local plans = ErasePlan.plan(ErasePlan.filterPieces(mixedPieces(), "Floors"), TileMerge.minus, Walls.minus)
		assert(#plans == 2, "two floor parts (F1, F2)")
		assert(plans[1].part == "F1" and plans[2].part == "F2", "first-appearance order")
		for _, p in plans do
			assert(#p.walls == 0, "no walls rebuilt")
		end
		assert(tileCount(plans[1].floors) == 7, "F1: 9 - 2 tiles")
		assert(tileCount(plans[2].floors) == 8, "F2: 9 - 1 tile")
	end)
end
