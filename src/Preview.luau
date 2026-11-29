--!strict
-- Translucent preview parts (Studio-only). Parented to the camera so they are never saved
-- and don't clutter Workspace.

local Config = require(script.Parent.Config)

local Preview = {}
Preview.__index = Preview

export type Preview = typeof(setmetatable({} :: { tile: Part, vertex: Part }, Preview))

local function color(c: { r: number, g: number, b: number }): Color3
	return Color3.fromRGB(c.r, c.g, c.b)
end

local function makePart(name: string, size: Vector3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Locked = true
	part.Archivable = false
	part.Color = color(Config.PreviewColor)
	part.Material = (Enum.Material :: any)[Config.PreviewMaterial]
	part.Transparency = Config.PreviewTransparency
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	return part
end

function Preview.new(): Preview
	local s = Config.Grid.tileSize
	local m = Config.VertexMarkerSize
	local self = setmetatable({
		tile = makePart("SimsBuildPreviewTile", Vector3.new(s, Config.FloorThickness, s)),
		vertex = makePart("SimsBuildPreviewVertex", Vector3.new(m, m, m)),
	}, Preview)
	self.vertex.Shape = Enum.PartType.Ball
	self.vertex.Transparency = 0
	return self
end

function Preview.show(self: Preview)
	local camera = workspace.CurrentCamera
	self.tile.Parent = camera
	self.vertex.Parent = camera
end

function Preview.hide(self: Preview)
	self.tile.Parent = nil
	self.vertex.Parent = nil
end

-- Place the tile preview centered on (tileX, tileZ) and the vertex marker at (vertexX, vertexZ).
function Preview.update(self: Preview, tileX: number, tileZ: number, vertexX: number, vertexZ: number)
	local y = Config.Grid.originY
	self.tile.CFrame = CFrame.new(tileX, y + Config.FloorThickness / 2, tileZ)
	self.vertex.CFrame = CFrame.new(vertexX, y + Config.FloorThickness, vertexZ)
end

function Preview.destroy(self: Preview)
	self.tile:Destroy()
	self.vertex:Destroy()
end

return Preview
