--!strict
-- Erase planning (pure): given the pieces to erase (floor tiles / wall segments of parts), work out for each
-- affected part what is left of it. No Roblox APIs: a part is any value P (a BasePart in Studio).
-- Core modules don't require each other, so the "what is left" functions are passed in
-- (TileMerge.minus and Walls.minus in the plugin).
-- Also the erase filter (All / Walls only / Floors only): which kinds of piece an erase may remove.

local ErasePlan = {}

type Tile = { x: number, z: number }
type Rect = { minX: number, minZ: number, maxX: number, maxZ: number }
type Run = { axis: "X" | "Z", line: number, from: number, to: number, offset: number }

export type Piece<P> =
	{ kind: "Floor", part: P, rect: Rect, tx: number, tz: number }
	| { kind: "Wall", part: P, run: Run, pos: number }

-- One affected part and the parts to build in its place (only floors for a floor, only walls for a wall).
export type PartPlan<P> = { part: P, floors: { Rect }, walls: { Run } }

-- Erase filter: which kinds of piece an erase may remove.
export type Filter = "All" | "Walls" | "Floors"

ErasePlan.Filters = { "All", "Walls", "Floors" } :: { Filter }

-- A known filter name passes through; anything else (wrong case, nil, ...) is "All".
function ErasePlan.parseFilter(s: string?): Filter
	for _, f in ErasePlan.Filters do
		if f == s then
			return f
		end
	end
	return "All"
end

-- The filter after f in the panel cycle (All -> Walls -> Floors -> All).
function ErasePlan.nextFilter(f: Filter): Filter
	for i, m in ErasePlan.Filters do
		if m == f then
			return ErasePlan.Filters[i % #ErasePlan.Filters + 1]
		end
	end
	return ErasePlan.Filters[1]
end

-- Whether the filter lets an erase remove a piece of this kind.
function ErasePlan.allows(filter: Filter, kind: "Floor" | "Wall"): boolean
	if filter == "Walls" then
		return kind == "Wall"
	elseif filter == "Floors" then
		return kind == "Floor"
	end
	return true
end

-- The pieces the filter allows, as a new list in the same order (the input is not changed).
function ErasePlan.filterPieces<P>(pieces: { Piece<P> }, filter: Filter): { Piece<P> }
	local out: { Piece<P> } = {}
	for _, p in pieces do
		if ErasePlan.allows(filter, p.kind) then
			table.insert(out, p)
		end
	end
	return out
end

-- Group pieces by part (in order of first appearance) and compute what remains of each part.
function ErasePlan.plan<P>(
	pieces: { Piece<P> },
	minusRect: (Rect, { Tile }) -> { Rect },
	minusRun: (Run, { number }) -> { Run }
): { PartPlan<P> }
	local parts: { P } = {}
	local byPart: { [P]: { Piece<P> } } = {}
	for _, t in pieces do
		local list = byPart[t.part]
		if not list then
			list = {}
			byPart[t.part] = list
			table.insert(parts, t.part)
		end
		table.insert(list, t)
	end

	local plans: { PartPlan<P> } = {}
	for _, part in parts do
		local list = byPart[part]
		local first = list[1]
		local plan: PartPlan<P> = { part = part, floors = {}, walls = {} }
		if first.kind == "Floor" then
			local tiles: { Tile } = {}
			for _, t in list do
				if t.kind == "Floor" then
					table.insert(tiles, { x = t.tx, z = t.tz })
				end
			end
			plan.floors = minusRect(first.rect, tiles)
		else
			local positions: { number } = {}
			for _, t in list do
				if t.kind == "Wall" then
					table.insert(positions, t.pos)
				end
			end
			plan.walls = minusRun(first.run, positions)
		end
		table.insert(plans, plan)
	end
	return plans
end

return ErasePlan
