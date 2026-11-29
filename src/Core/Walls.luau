--!strict
-- Pure wall math (no Roblox APIs).
-- An edge is one grid-line segment between two neighbouring vertices:
--   axis "X": from vertex (x, z) to (x + 1, z)
--   axis "Z": from vertex (x, z) to (x, z + 1)
-- A run is a straight line of consecutive edges: same axis, same line, same offset, positions from..to (inclusive).
--   axis "X": line = z, positions are x.   axis "Z": line = x, positions are z.
-- Side = which side of the edge the floor is on:
--   +1 = positive side (+Z for an X edge, +X for a Z edge), -1 = negative side, 0 = neither or both.
-- Offset = which way the wall is shifted off the edge line, by half its thickness:
--   +1 / -1 along the positive / negative perpendicular axis, 0 = centered.
--   EdgeAligned (outer): away from the floor (offset = -side). InnerEdge: into the floor (offset = side).

-- Pure modules don't require each other so they load the same in Studio and Lune.
-- GridSpec matches Grid.GridSpec; Edge matches WallData.Edge.
type GridSpec = { tileSize: number, originX: number, originY: number, originZ: number }

export type Axis = "X" | "Z"
export type AlignMode = "Centered" | "EdgeAligned" | "InnerEdge"
export type Edge = { axis: Axis, x: number, z: number }
export type Run = { axis: Axis, line: number, from: number, to: number, offset: number }

local Walls = {}

-- Order the panel toggle cycles through.
Walls.AlignModes = { "Centered", "EdgeAligned", "InnerEdge" } :: { AlignMode }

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

-- Offset function for an alignment mode: Centered is always 0; EdgeAligned shifts away from the
-- floor; InnerEdge shifts into the floor. No floor or floor on both sides -> 0 in every mode.
function Walls.offsetFor(mode: AlignMode, hasFloor: (number, number) -> boolean): (Edge) -> number
	if mode == "EdgeAligned" then
		return function(e: Edge): number
			return -Walls.edgeSide(e, hasFloor)
		end
	elseif mode == "InnerEdge" then
		return function(e: Edge): number
			return Walls.edgeSide(e, hasFloor)
		end
	end
	return function(_e: Edge): number
		return 0
	end
end

-- The mode after `mode` in the panel toggle cycle.
function Walls.nextAlignMode(mode: AlignMode): AlignMode
	for i, m in Walls.AlignModes do
		if m == mode then
			return Walls.AlignModes[i % #Walls.AlignModes + 1]
		end
	end
	return Walls.AlignModes[1]
end

local function lineOf(e: Edge): number
	return if e.axis == "X" then e.z else e.x
end

local function posOf(e: Edge): number
	return if e.axis == "X" then e.x else e.z
end

-- Group edges into straight runs of consecutive edges with the same offset (one run = one wall part).
-- offsetOf defaults to 0 (Centered) for every edge.
function Walls.runs(edges: { Edge }, offsetOf: ((Edge) -> number)?): { Run }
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
		local offset = if offsetOf then offsetOf(e) else 0
		if
			current
			and current.axis == e.axis
			and current.line == line
			and current.offset == offset
			and current.to + 1 == pos
		then
			current.to = pos
		else
			current = { axis = e.axis, line = line, from = pos, to = pos, offset = offset }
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
-- offset 0 straddles the edge line; offset +1 / -1 shifts the wall half its thickness along the
-- positive / negative perpendicular axis, so one face is flush with the edge line.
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
	local shift = run.offset * thickness / 2
	if run.axis == "X" then
		return grid.originX + mid, cy, grid.originZ + run.line * s + shift, length, height, thickness
	end
	return grid.originX + run.line * s + shift, cy, grid.originZ + mid, thickness, height, length
end

return Walls
