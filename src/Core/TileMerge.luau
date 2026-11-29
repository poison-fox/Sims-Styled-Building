--!strict
-- Pure tile merging (no Roblox APIs): turn a set of tiles into few axis-aligned rectangles.
-- Greedy: scan tiles by row (z, then x); from each unused tile grow as far as possible in +x,
-- then grow that strip in +z while the whole strip is available. A full rectangle always
-- becomes one rect; odd shapes may use slightly more than the true minimum.

export type Tile = { x: number, z: number }
export type Rect = { minX: number, minZ: number, maxX: number, maxZ: number }

local TileMerge = {}

local function key(x: number, z: number): string
	return string.format("%d,%d", x, z)
end

function TileMerge.rects(tiles: { Tile }): { Rect }
	local present: { [string]: boolean } = {}
	local unique: { Tile } = {}
	for _, t in tiles do
		local k = key(t.x, t.z)
		if not present[k] then
			present[k] = true
			table.insert(unique, t)
		end
	end
	table.sort(unique, function(a, b)
		if a.z ~= b.z then
			return a.z < b.z
		end
		return a.x < b.x
	end)

	local used: { [string]: boolean } = {}
	local function free(x: number, z: number): boolean
		local k = key(x, z)
		return present[k] == true and not used[k]
	end

	local rects: { Rect } = {}
	for _, t in unique do
		if free(t.x, t.z) then
			local maxX = t.x
			while free(maxX + 1, t.z) do
				maxX += 1
			end
			local maxZ = t.z
			while true do
				local nz = maxZ + 1
				local rowFree = true
				for x = t.x, maxX do
					if not free(x, nz) then
						rowFree = false
						break
					end
				end
				if not rowFree then
					break
				end
				maxZ = nz
			end
			for x = t.x, maxX do
				for z = t.z, maxZ do
					used[key(x, z)] = true
				end
			end
			table.insert(rects, { minX = t.x, minZ = t.z, maxX = maxX, maxZ = maxZ })
		end
	end
	return rects
end

-- Every tile inside a rect (inclusive).
function TileMerge.tilesOf(rect: Rect): { Tile }
	local tiles = {}
	for x = rect.minX, rect.maxX do
		for z = rect.minZ, rect.maxZ do
			table.insert(tiles, { x = x, z = z })
		end
	end
	return tiles
end

return TileMerge
