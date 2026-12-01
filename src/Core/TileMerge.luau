--!strict
-- Pure tile merging (no Roblox APIs): turn a set of tiles into few axis-aligned rectangles.
-- Greedy: scan tiles by row (z, then x); from each unused tile grow as far as possible in +x,
-- then grow that strip in +z while the whole strip is available. A full rectangle always
-- becomes one rect; odd shapes may use slightly more than the true minimum.

export type Tile = { x: number, z: number }
export type Rect = { minX: number, minZ: number, maxX: number, maxZ: number }

local TileMerge = {}

-- Tile key; must match FloorData.key (Core modules don't require each other; tests/CoreCopiesSpec checks it).
local function key(x: number, z: number): string
	return string.format("%d,%d", x, z)
end
TileMerge.key = key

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

-- Clamp a tile to lie inside a rect (a raycast on a part's edge can land one tile outside it).
function TileMerge.clampToRect(rect: Rect, tx: number, tz: number): (number, number)
	return math.clamp(tx, rect.minX, rect.maxX), math.clamp(tz, rect.minZ, rect.maxZ)
end

-- Overlap of two rects, or nil if they don't overlap.
function TileMerge.intersect(a: Rect, b: Rect): Rect?
	local minX, minZ = math.max(a.minX, b.minX), math.max(a.minZ, b.minZ)
	local maxX, maxZ = math.min(a.maxX, b.maxX), math.min(a.maxZ, b.maxZ)
	if minX > maxX or minZ > maxZ then
		return nil
	end
	return { minX = minX, minZ = minZ, maxX = maxX, maxZ = maxZ }
end

-- What is left of a rect after removing some of its tiles, merged into rects (empty if none are left).
function TileMerge.minus(rect: Rect, removed: { Tile }): { Rect }
	local gone: { [string]: boolean } = {}
	for _, t in removed do
		gone[key(t.x, t.z)] = true
	end
	local rest = {}
	for _, t in TileMerge.tilesOf(rect) do
		if not gone[key(t.x, t.z)] then
			table.insert(rest, t)
		end
	end
	return TileMerge.rects(rest)
end

-- What is left of a rect after removing one tile.
function TileMerge.without(rect: Rect, tx: number, tz: number): { Rect }
	return TileMerge.minus(rect, { { x = tx, z = tz } })
end

-- Tiles of rect that lie inside area (empty if they don't overlap).
function TileMerge.tilesInRect(rect: Rect, area: Rect): { Tile }
	local overlap = TileMerge.intersect(rect, area)
	return if overlap then TileMerge.tilesOf(overlap) else {}
end

return TileMerge
