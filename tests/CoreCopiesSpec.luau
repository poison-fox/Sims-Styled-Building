--!strict
-- Core modules don't require each other (they must load the same in Studio and Lune), so a few small
-- types and key formats are copied between them. Types can't be checked at run time, but the copied
-- key functions can: they must produce identical keys, or data built by one module won't match another.

local FloorData = require("../src/Core/FloorData")
local TileMerge = require("../src/Core/TileMerge")
local WallData = require("../src/Core/WallData")
local Walls = require("../src/Core/Walls")

local values = { -1000, -13, -1, 0, 1, 2, 7, 64, 999 }

return function(test: (string, () -> ()) -> ())
	test("CoreCopies: TileMerge.key == FloorData.key", function()
		for _, x in values do
			for _, z in values do
				local a, b = TileMerge.key(x, z), FloorData.key(x, z)
				assert(a == b, string.format("tile %d,%d: %s vs %s", x, z, a, b))
			end
		end
	end)

	test("CoreCopies: Walls.edgeKey == WallData.key", function()
		for _, axis in { "X", "Z" } :: { Walls.Axis } do
			for _, x in values do
				for _, z in values do
					local e = { axis = axis, x = x, z = z }
					local a, b = Walls.edgeKey(e), WallData.key(e)
					assert(a == b, string.format("edge %s: %s vs %s", axis, a, b))
				end
			end
		end
	end)

	test("CoreCopies: keys are distinct for distinct tiles / edges", function()
		assert(TileMerge.key(1, 23) ~= TileMerge.key(12, 3), "tile keys don't collide")
		assert(
			Walls.edgeKey({ axis = "X", x = 1, z = 2 }) ~= Walls.edgeKey({ axis = "Z", x = 1, z = 2 }),
			"axis is in the key"
		)
	end)
end
