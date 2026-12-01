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
end
