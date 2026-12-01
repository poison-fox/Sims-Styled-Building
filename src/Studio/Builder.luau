--!strict
-- Generates parts from data (Studio-only). Parts carry attributes so the data can be rebuilt from the place:
--   floors: Kind = "Floor", MinX / MinZ / MaxX / MaxZ (tile rectangle)
--   walls:  Kind = "Wall", Axis / Line / From / To (edge run), Offset (0 centered, +1 / -1 shift direction)

local Config = require(script.Parent.Parent.Config)
local Grid = require(script.Parent.Parent.Core.Grid)
local TileMerge = require(script.Parent.Parent.Core.TileMerge)
local Walls = require(script.Parent.Parent.Core.Walls)

local Builder = {}

-- Workspace/Build. Returns nil if it doesn't exist and create is false.
function Builder.getBuildFolder(create: boolean): Folder?
	local existing = workspace:FindFirstChild(Config.BuildFolderName)
	if existing and existing:IsA("Folder") then
		return existing
	end
	if not create then
		return nil
	end
	local folder = Instance.new("Folder")
	folder.Name = Config.BuildFolderName
	folder.Parent = workspace
	return folder
end

-- Floor box for a tile rect: center (cx, cy, cz) and size (sx, sy, sz).
function Builder.floorBox(rect: TileMerge.Rect): (number, number, number, number, number, number)
	local g = Config.Grid
	local t = Config.FloorThickness
	local cx, cz, sx, sz = Grid.rectWorld(g, rect.minX, rect.minZ, rect.maxX, rect.maxZ)
	return cx, g.originY + t / 2, cz, sx, t, sz
end

function Builder.makeFloorPart(rect: TileMerge.Rect): Part
	local c = Config.FloorColor
	local cx, cy, cz, sx, sy, sz = Builder.floorBox(rect)
	local part = Instance.new("Part")
	part.Name = "Floor"
	part.Anchored = true
	part.Size = Vector3.new(sx, sy, sz)
	part.CFrame = CFrame.new(cx, cy, cz)
	part.Color = Color3.fromRGB(c.r, c.g, c.b)
	part.Material = (Enum.Material :: any)[Config.FloorMaterial]
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part:SetAttribute("Kind", "Floor")
	part:SetAttribute("MinX", rect.minX)
	part:SetAttribute("MinZ", rect.minZ)
	part:SetAttribute("MaxX", rect.maxX)
	part:SetAttribute("MaxZ", rect.maxZ)
	return part
end

-- Wall box for a run; run.offset (0 = centered, +1 / -1 = shift direction) places it off the edge line.
function Builder.wallBox(run: Walls.Run): (number, number, number, number, number, number)
	return Walls.box(
		Config.Grid,
		run,
		Config.WallHeight,
		Config.WallThickness,
		Config.Grid.originY + Config.WallBaseOffset
	)
end

function Builder.makeWallPart(run: Walls.Run): Part
	local c = Config.WallColor
	local cx, cy, cz, sx, sy, sz = Builder.wallBox(run)
	local part = Instance.new("Part")
	part.Name = "Wall"
	part.Anchored = true
	part.Size = Vector3.new(sx, sy, sz)
	part.CFrame = CFrame.new(cx, cy, cz)
	part.Color = Color3.fromRGB(c.r, c.g, c.b)
	part.Material = (Enum.Material :: any)[Config.WallMaterial]
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part:SetAttribute("Kind", "Wall")
	part:SetAttribute("Axis", run.axis)
	part:SetAttribute("Line", run.line)
	part:SetAttribute("From", run.from)
	part:SetAttribute("To", run.to)
	part:SetAttribute("Offset", run.offset)
	return part
end

-- Edge run stored on a wall part, or nil if it isn't one of our walls.
function Builder.readWallRun(inst: Instance): Walls.Run?
	if inst:GetAttribute("Kind") ~= "Wall" then
		return nil
	end
	local axis = inst:GetAttribute("Axis")
	local line, from, to = inst:GetAttribute("Line"), inst:GetAttribute("From"), inst:GetAttribute("To")
	if (axis ~= "X" and axis ~= "Z") or type(line) ~= "number" or type(from) ~= "number" or type(to) ~= "number" then
		return nil
	end
	local offset = inst:GetAttribute("Offset")
	if offset == nil then
		-- Step 5 walls stored Side (floor side) and were always outer-edge aligned: offset = -Side.
		-- Step 4 walls have neither attribute: centered.
		local side = inst:GetAttribute("Side")
		offset = if type(side) == "number" then -side else 0
	end
	if offset ~= 1 and offset ~= -1 then
		offset = 0
	end
	return { axis = axis :: Walls.Axis, line = line, from = from, to = to, offset = offset :: number }
end

-- Tile rectangle stored on a floor part, or nil if it isn't one of our floors.
function Builder.readFloorRect(inst: Instance): TileMerge.Rect?
	if inst:GetAttribute("Kind") ~= "Floor" then
		return nil
	end
	local minX, minZ = inst:GetAttribute("MinX"), inst:GetAttribute("MinZ")
	local maxX, maxZ = inst:GetAttribute("MaxX"), inst:GetAttribute("MaxZ")
	if type(minX) ~= "number" or type(minZ) ~= "number" or type(maxX) ~= "number" or type(maxZ) ~= "number" then
		return nil
	end
	return { minX = minX, minZ = minZ, maxX = maxX, maxZ = maxZ }
end

-- One erasable piece of one of our parts: a single floor tile or a single wall segment.
export type FloorTarget = { kind: "Floor", part: BasePart, rect: TileMerge.Rect, tx: number, tz: number }
export type WallTarget = { kind: "Wall", part: BasePart, run: Walls.Run, pos: number }
export type EraseTarget = FloorTarget | WallTarget

-- Floor tile (tx, tz) of the floor part covering rect.
function Builder.floorTarget(part: BasePart, rect: TileMerge.Rect, tx: number, tz: number): FloorTarget
	return { kind = "Floor", part = part, rect = rect, tx = tx, tz = tz }
end

-- Wall segment pos of the wall part holding run.
function Builder.wallTarget(part: BasePart, run: Walls.Run, pos: number): WallTarget
	return { kind = "Wall", part = part, run = run, pos = pos }
end

-- Preview box for one erasable piece: the single floor tile or the single wall segment.
function Builder.targetBox(t: EraseTarget): (number, number, number, number, number, number)
	if t.kind == "Floor" then
		return Builder.floorBox({ minX = t.tx, minZ = t.tz, maxX = t.tx, maxZ = t.tz })
	end
	return Builder.wallBox(Walls.segment(t.run, t.pos))
end

return Builder
