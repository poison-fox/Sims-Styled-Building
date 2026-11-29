--!strict
-- Checks that every `require(script...)` in src points at a module that exists, using Rojo's mapping:
-- src/init.server.luau is the root Script, folders become Folders, X.luau becomes ModuleScript X.
-- Catches broken paths after moving files, without needing Studio.

local fs = require("@lune/fs")

local SRC = "src"

-- All .luau files under src, as paths relative to src (e.g. "Core/Grid.luau").
local function listFiles(dir: string, prefix: string, out: { string })
	for _, name in fs.readDir(dir) do
		local full = dir .. "/" .. name
		local rel = if prefix == "" then name else prefix .. "/" .. name
		if fs.isDir(full) then
			listFiles(full, rel, out)
		elseif string.sub(name, -5) == ".luau" then
			table.insert(out, rel)
		end
	end
end

-- Instance path (list of names below the root Script) for a source file.
local function instancePath(rel: string): { string }
	if rel == "init.server.luau" then
		return {}
	end
	local path = string.split(string.sub(rel, 1, -6), "/")
	return path
end

local function exists(path: { string }): boolean
	if #path == 0 then
		return true
	end
	local p = SRC .. "/" .. table.concat(path, "/")
	return fs.isDir(p) or fs.isFile(p .. ".luau")
end

return function(test: (string, () -> ()) -> ())
	test("every require(script...) in src resolves to an existing module", function()
		local files = {}
		listFiles(SRC, "", files)
		assert(#files > 0, "no source files found (run from the repo root)")
		local checked = 0
		for _, rel in files do
			local source = fs.readFile(SRC .. "/" .. rel)
			for chain in string.gmatch(source, "require%(script([%w_%.]*)%)") do
				local path = table.clone(instancePath(rel))
				for segment in string.gmatch(chain, "[%w_]+") do
					if segment == "Parent" then
						assert(#path > 0, rel .. ": require goes above the plugin root: script" .. chain)
						table.remove(path)
					else
						table.insert(path, segment)
					end
				end
				assert(#path > 0 and exists(path), rel .. ": require(script" .. chain .. ") does not resolve")
				checked += 1
			end
		end
		assert(checked > 0, "found no requires to check")
	end)
end
