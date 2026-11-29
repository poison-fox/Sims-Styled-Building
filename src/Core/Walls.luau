--!strict
-- Pure wall math (no Roblox APIs).
-- An edge is one grid-line segment between two neighbouring vertices:
--   axis "X": from vertex (x, z) to (x + 1, z)
--   axis "Z": from vertex (x, z) to (x, z + 1)
-- A run is a straight line of consecutive edges: same axis, same line, same side, positions from..to (inclusive).
--   axis "X": line = z, positions are x.   axis "Z": line = x, positions are z.
-- Side = which side of the edge the floor is on (the wall's inner side):
--   +1 = positive side (+Z for an X edge, +X for a Z edge), -1 = negative side, 0 = centered.

-- Pure modules don't require each other so they load the same in Studio and Lune.
-- GridSpec matches Grid.GridSpec; Edge matches WallData.Edge.
type GridSpec = { tileSize: number, originX: number, originY: number, originZ: number }

export type Axis = "X" | "Z"
export type AlignMode = "Centered" | "EdgeAligned"
export type Edge = { axis: Axis, x: number, z: number }
export type Run = { axis: Axis, line: number, from: number, to: number, side: number }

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

-- The two tiles an edge separates: (negative-side tile x, z, positive-side tile x, z).
function Walls.edgeTiles(e: Edge): (number, number, number, number)
	if e.axis == "X" then
		return e.x, e.z - 1, e.x, e.z
	end
	return e.x - 1, e.z, e.x, e.z
end

-- Side of the floor for an edge: +1 / -1 if exactly one side has a floor, 0 if neither or both.
function Walls.edgeSide(e: Edge, hasFloor: (number, number) -> boolean): number
	local nx, nz, px, pz = Walls.edgeTiles(e)
	local neg, pos = hasFloor(nx, nz), hasFloor(px, pz)
	if pos and not neg then
		return 1
	elseif neg and not pos then
		return -1
	end
	return 0
end

-- Side function for an alignment mode: Centered is always 0; EdgeAligned looks at the floors.
function Walls.sideFor(mode: AlignMode, hasFloor: (number, number) -> boolean): (Edge) -> number
	if mode == "EdgeAligned" then
		return function(e: Edge): number
			return Walls.edgeSide(e, hasFloor)
		end
	end
	return function(_e: Edge): number
		return 0
	end
end

local function lineOf(e: Edge): number
	return if e.axis == "X" then e.z else e.x
end

local function posOf(e: Edge): number
	return if e.axis == "X" then e.x else e.z
end

-- Group edges into straight runs of consecutive edges with the same side (one run = one wall part).
-- sideOf defaults to 0 (Centered) for every edge.
function Walls.runs(edges: { Edge }, sideOf: ((Edge) -> number)?): { Run }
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
		local side = if sideOf then sideOf(e) else 0
		if
			current
			and current.axis == e.axis
			and current.line == line
			and current.side == side
			and current.to + 1 == pos
		then
			current.to = pos
		else
			current = { axis = e.axis, line = line, from = pos, to = pos, side = side }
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

-- Wall box for a run: center (cx, cy, cz) and size (sx, sy, sz).
-- side 0 straddles the edge line; side +1 / -1 shifts the wall half its thickness away from the floor,
-- so its inner face is flush with the edge line.
function Walls.box(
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
	local shift = -run.side * thickness / 2
	if run.axis == "X" then
		return grid.originX + mid, cy, grid.originZ + run.line * s + shift, length, height, thickness
	end
	return grid.originX + run.line * s + shift, cy, grid.originZ + mid, thickness, height, length
end

return Walls
