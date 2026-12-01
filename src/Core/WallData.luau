--!strict
-- Pure wall data (no Roblox APIs): the set of grid edges that have a wall.
-- Edge matches Walls.Edge (pure modules don't require each other).

export type Axis = "X" | "Z"
export type Edge = { axis: Axis, x: number, z: number }
export type WallData = { edges: { [string]: Edge } }

local WallData = {}

-- Must match Walls.edgeKey (tests/CoreCopiesSpec checks it).
function WallData.key(e: Edge): string
	return string.format("%s:%d,%d", e.axis, e.x, e.z)
end

function WallData.new(): WallData
	return { edges = {} }
end

-- test helper (used only by tests/)
function WallData.fromEdges(list: { Edge }): WallData
	local data = WallData.new()
	for _, e in list do
		WallData.add(data, e)
	end
	return data
end

-- test helper (used only by tests/)
function WallData.has(data: WallData, e: Edge): boolean
	return data.edges[WallData.key(e)] ~= nil
end

-- Returns true if the edge was newly added.
function WallData.add(data: WallData, e: Edge): boolean
	local k = WallData.key(e)
	if data.edges[k] then
		return false
	end
	data.edges[k] = { axis = e.axis, x = e.x, z = e.z }
	return true
end

-- Returns true if the edge was present.
function WallData.remove(data: WallData, e: Edge): boolean
	local k = WallData.key(e)
	if not data.edges[k] then
		return false
	end
	data.edges[k] = nil
	return true
end

-- test helper (used only by tests/)
function WallData.count(data: WallData): number
	local n = 0
	for _ in data.edges do
		n += 1
	end
	return n
end

-- Split requested edges into ones to place and ones skipped because they already have a wall.
-- Repeats within the request are placed once and not reported as skipped.
function WallData.plan(data: WallData, edges: { Edge }): ({ Edge }, { Edge })
	local toPlace, skipped = {}, {}
	local seen: { [string]: boolean } = {}
	for _, e in edges do
		local k = WallData.key(e)
		if not seen[k] then
			seen[k] = true
			if data.edges[k] then
				table.insert(skipped, e)
			else
				table.insert(toPlace, e)
			end
		end
	end
	return toPlace, skipped
end

return WallData
