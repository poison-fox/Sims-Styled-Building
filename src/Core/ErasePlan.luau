--!strict
-- Erase planning (pure): given the pieces to erase (floor tiles / wall segments of parts), work out for each
-- affected part what is left of it. No Roblox APIs: a part is any value P (a BasePart in Studio).
-- Core modules don't require each other, so the "what is left" functions are passed in
-- (TileMerge.minus and Walls.minus in the plugin).

local ErasePlan = {}

type Tile = { x: number, z: number }
type Rect = { minX: number, minZ: number, maxX: number, maxZ: number }
type Run = { axis: "X" | "Z", line: number, from: number, to: number, offset: number }

export type Piece<P> =
	{ kind: "Floor", part: P, rect: Rect, tx: number, tz: number }
	| { kind: "Wall", part: P, run: Run, pos: number }

-- One affected part and the parts to build in its place (only floors for a floor, only walls for a wall).
export type PartPlan<P> = { part: P, floors: { Rect }, walls: { Run } }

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
