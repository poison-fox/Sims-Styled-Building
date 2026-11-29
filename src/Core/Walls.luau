--!strict
-- Pure wall math (no Roblox APIs).
-- An edge is one grid-line segment between two neighbouring vertices:
--   axis "X": from vertex (x, z) to (x + 1, z)
--   axis "Z": from vertex (x, z) to (x, z + 1)
-- A run is a straight line of consecutive edges: same axis, same line, positions from..to (inclusive).
--   axis "X": line = z, positions are x.   axis "Z": line = x, positions are z.

-- Pure modules don't require each other so they load the same in Studio and Lune.
-- GridSpec matches Grid.GridSpec; Edge matches WallData.Edge.
type GridSpec = { tileSize: number, originX: number, originY: number, originZ: number }

export type Axis = "X" | "Z"
export type Edge = { axis: Axis, x: number, z: number }
export type Run = { axis: Axis, line: number, from: number, to: number }

local Walls = {}

local function edgeKey(e: Edge): string
	return string.format("%s:%d,%d", e.axis, e.x, e.z)
end

-- Snap a drag end vertex so the wall is axis-aligned with the start (longer axis wins; ties -> X).
function Walls.snapEnd(ax: number, az: number, bx: number, bz: number): (number, number)
	if math.abs(bx - ax) >= math.abs(bz - az) then
		return bx, az
	end
	return ax, bz
end

-- Edges along the axis-aligned line from vertex A towards vertex B (snapped). Empty if A == snapped B.
function Walls.path(ax: number, az: number, bx: number, bz: number): { Edge }
	local ex, ez = Walls.snapEnd(ax, az, bx, bz)
	local edges: { Edge } = {}
	if ex ~= ax then
		for x = math.min(ax, ex), math.max(ax, ex) - 1 do
			table.insert(edges, { axis = "X", x = x, z = az })
		end
	elseif ez ~= az then
		for z = math.min(az, ez), math.max(az, ez) - 1 do
			table.insert(edges, { axis = "Z", x = ax, z = z })
		end
	end
	return edges
end

local function lineOf(e: Edge): number
	return if e.axis == "X" then e.z else e.x
end

local function posOf(e: Edge): number
	return if e.axis == "X" then e.x else e.z
end

-- Group edges into straight runs of consecutive edges (one run = one wall part).
function Walls.runs(edges: { Edge }): { Run }
	local seen: { [string]: boolean } = {}
	local unique: { Edge } = {}
	for _, e in edges do
		local k = edgeKey(e)
		if not seen[k] then
			seen[k] = true
			table.insert(unique, e)
		end
	end
	table.sort(unique, function(a, b)
		if a.axis ~= b.axis then
			return a.axis < b.axis
		end
		if lineOf(a) ~= lineOf(b) then
			return lineOf(a) < lineOf(b)
		end
		return posOf(a) < posOf(b)
	end)

	local runs: { Run } = {}
	local current: Run? = nil
	for _, e in unique do
		local line, pos = lineOf(e), posOf(e)
		if current and current.axis == e.axis and current.line == line and current.to + 1 == pos then
			current.to = pos
		else
			current = { axis = e.axis, line = line, from = pos, to = pos }
			table.insert(runs, current :: Run)
		end
	end
	return runs
end

-- Every edge in a run.
function Walls.edgesOf(run: Run): { Edge }
	local edges: { Edge } = {}
	for p = run.from, run.to do
		if run.axis == "X" then
			table.insert(edges, { axis = "X", x = p, z = run.line })
		else
			table.insert(edges, { axis = "Z", x = run.line, z = p })
		end
	end
	return edges
end

-- Centered wall box for a run: center (cx, cy, cz) and size (sx, sy, sz). Straddles the edge line.
function Walls.centeredBox(
	grid: GridSpec,
	run: Run,
	height: number,
	thickness: number,
	baseY: number
): (number, number, number, number, number, number)
	local s = grid.tileSize
	local length = (run.to - run.from + 1) * s
	local mid = (run.from + run.to + 1) / 2 * s
	local cy = baseY + height / 2
	if run.axis == "X" then
		return grid.originX + mid, cy, grid.originZ + run.line * s, length, height, thickness
	end
	return grid.originX + run.line * s, cy, grid.originZ + mid, thickness, height, length
end

return Walls
