--!strict
local Warnings = require("../src/Core/Warnings")

return function(test: (string, () -> ()) -> ())
	test("Warnings.skipped: nothing skipped -> no message", function()
		assert(Warnings.skipped("Sims Build", "Floor", 0) == nil, "floor 0")
		assert(Warnings.skipped("Sims Build", "Wall", 0) == nil, "wall 0")
	end)

	test("Warnings.skipped: floors, singular and plural", function()
		assert(Warnings.skipped("Sims Build", "Floor", 1) == "Sims Build: skipped 1 tile that already has a floor", "1")
		assert(
			Warnings.skipped("Sims Build", "Floor", 4) == "Sims Build: skipped 4 tiles that already have a floor",
			"4"
		)
	end)

	test("Warnings.skipped: walls, singular and plural, custom prefix", function()
		assert(Warnings.skipped("X", "Wall", 1) == "X: skipped 1 wall segment that already has a wall", "1")
		assert(Warnings.skipped("X", "Wall", 3) == "X: skipped 3 wall segments that already have a wall", "3")
	end)
end
