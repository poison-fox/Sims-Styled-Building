--!strict
local WallData = require("../src/Core/WallData")

type Edge = WallData.Edge

local function edge(axis: WallData.Axis, x: number, z: number): Edge
	return { axis = axis, x = x, z = z }
end

return function(test: (string, () -> ()) -> ())
	test("WallData add / has / remove / count", function()
		local d = WallData.new()
		assert(WallData.add(d, edge("X", 0, 0)) == true, "first add")
		assert(WallData.add(d, edge("X", 0, 0)) == false, "repeat add")
		assert(WallData.has(d, edge("X", 0, 0)), "has")
		assert(not WallData.has(d, edge("Z", 0, 0)), "other axis at same vertex is a different edge")
		assert(WallData.count(d) == 1, "count")
		assert(WallData.remove(d, edge("X", 0, 0)) == true, "remove")
		assert(WallData.remove(d, edge("X", 0, 0)) == false, "remove again")
		assert(WallData.count(d) == 0, "empty")
	end)

	test("WallData.key distinguishes axis, sign and order", function()
		assert(WallData.key(edge("X", 1, 2)) ~= WallData.key(edge("Z", 1, 2)), "axis")
		assert(WallData.key(edge("X", 1, -2)) ~= WallData.key(edge("X", -1, 2)), "sign")
		assert(WallData.key(edge("X", 12, 3)) ~= WallData.key(edge("X", 1, 23)), "digits")
	end)

	test("WallData.plan skips existing edges and dedupes the request", function()
		local d = WallData.fromEdges({ edge("X", 1, 0) })
		local place, skip = WallData.plan(d, { edge("X", 0, 0), edge("X", 1, 0), edge("X", 2, 0), edge("X", 2, 0) })
		assert(#place == 2 and place[1].x == 0 and place[2].x == 2, "places new edges once")
		assert(#skip == 1 and skip[1].x == 1, "skips existing")
		assert(WallData.count(d) == 1, "plan does not modify data")
	end)
end
