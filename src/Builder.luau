--!strict
-- Generates parts from data (Studio-only). Each floor part covers a rectangle of tiles and carries
-- Kind / MinX / MinZ / MaxX / MaxZ attributes so the data can be rebuilt from the place.

local Config = require(script.Parent.Config)
local Grid = require(script.Parent.Grid)
local TileMerge = require(script.Parent.TileMerge)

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

function Builder.makeFloorPart(rect: TileMerge.Rect): Part
	local g = Config.Grid
	local c = Config.FloorColor
	local cx, cz, sx, sz = Grid.rectWorld(g, rect.minX, rect.minZ, rect.maxX, rect.maxZ)
	local part = Instance.new("Part")
	part.Name = "Floor"
	part.Anchored = true
	part.Size = Vector3.new(sx, Config.FloorThickness, sz)
	part.CFrame = CFrame.new(cx, g.originY + Config.FloorThickness / 2, cz)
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

return Builder
