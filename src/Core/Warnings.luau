--!strict
-- Pure warning text (no Roblox APIs).

export type Kind = "Floor" | "Wall"

local Warnings = {}

-- Message for duplicates skipped by one placement, or nil if nothing was skipped.
-- e.g. "Sims Build: skipped 4 tiles that already have a floor"
function Warnings.skipped(prefix: string, kind: Kind, count: number): string?
	if count <= 0 then
		return nil
	end
	local what
	if kind == "Floor" then
		what = if count == 1 then "1 tile that already has a floor" else count .. " tiles that already have a floor"
	else
		what = if count == 1
			then "1 wall segment that already has a wall"
			else count .. " wall segments that already have a wall"
	end
	return prefix .. ": skipped " .. what
end

return Warnings
