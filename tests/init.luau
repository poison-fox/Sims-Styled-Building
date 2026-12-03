--!strict
-- Test runner: `lune run tests`. Each spec module returns a function(t) that registers tests.

local specs = {
	require("@self/ConfigSpec"),
	require("@self/GridSpec"),
	require("@self/FloorDataSpec"),
	require("@self/TileMergeSpec"),
	require("@self/WallsSpec"),
	require("@self/WallDataSpec"),
	require("@self/WarningsSpec"),
	require("@self/ErasePlanSpec"),
	require("@self/CoreCopiesSpec"),
	require("@self/RequiresSpec"),
}

local passed, failed = 0, 0

local function test(name: string, fn: () -> ())
	local ok, err = pcall(fn)
	if ok then
		passed += 1
		print("PASS " .. name)
	else
		failed += 1
		print("FAIL " .. name .. "\n     " .. tostring(err))
	end
end

for _, spec in specs do
	spec(test)
end

print(string.format("\n%d passed, %d failed", passed, failed))
if failed > 0 then
	error("tests failed", 0)
end
