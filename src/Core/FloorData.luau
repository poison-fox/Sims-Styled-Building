--!strict
-- Pure floor data (no Roblox APIs): the set of tiles that have a floor.

export type Tile = { x: number, z: number }
export type FloorData = { tiles: { [string]: Tile } }

local FloorData = {}

-- Must match TileMerge.key (tests/CoreCopiesSpec checks it).
function FloorData.key(x: number, z: number): string
	return string.format("%d,%d", x, z)
end

function FloorData.new(): FloorData
	return { tiles = {} }
end

-- test helper (used only by tests/)
function FloorData.fromTiles(list: { Tile }): FloorData
	local data = FloorData.new()
	for _, t in list do
		FloorData.add(data, t.x, t.z)
	end
	return data
end

function FloorData.has(data: FloorData, x: number, z: number): boolean
	return data.tiles[FloorData.key(x, z)] ~= nil
end

-- Returns true if the tile was newly added.
function FloorData.add(data: FloorData, x: number, z: number): boolean
	local k = FloorData.key(x, z)
	if data.tiles[k] then
		return false
	end
	data.tiles[k] = { x = x, z = z }
	return true
end

-- Returns true if the tile was present.
function FloorData.remove(data: FloorData, x: number, z: number): boolean
	local k = FloorData.key(x, z)
	if not data.tiles[k] then
		return false
	end
	data.tiles[k] = nil
	return true
end

-- test helper (used only by tests/)
function FloorData.count(data: FloorData): number
	local n = 0
	for _ in data.tiles do
		n += 1
	end
	return n
end

-- Split requested tiles into ones to place and ones skipped because they already have a floor.
-- Repeats within the request are placed once and not reported as skipped.
function FloorData.plan(data: FloorData, tiles: { Tile }): ({ Tile }, { Tile })
	local toPlace, skipped = {}, {}
	local seen: { [string]: boolean } = {}
	for _, t in tiles do
		local k = FloorData.key(t.x, t.z)
		if not seen[k] then
			seen[k] = true
			if data.tiles[k] then
				table.insert(skipped, t)
			else
				table.insert(toPlace, t)
			end
		end
	end
	return toPlace, skipped
end

return FloorData
