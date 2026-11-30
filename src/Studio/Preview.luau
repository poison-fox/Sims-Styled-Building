--!strict
-- Translucent preview box (Studio-only). Parented to the camera so it is never saved
-- and doesn't clutter Workspace.

local Config = require(script.Parent.Parent.Config)

local Preview = {}
Preview.__index = Preview

export type Preview = typeof(setmetatable({} :: { part: Part }, Preview))

function Preview.new(name: string, shape: Enum.PartType?, rgb: { r: number, g: number, b: number }?): Preview
	local c = rgb or Config.PreviewColor
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = shape or Enum.PartType.Block
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Locked = true
	part.Archivable = false
	part.Color = Color3.fromRGB(c.r, c.g, c.b)
	part.Material = (Enum.Material :: any)[Config.PreviewMaterial]
	part.Transparency = Config.PreviewTransparency
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	return setmetatable({ part = part }, Preview)
end

-- Show the box centered at (cx, cy, cz) with size (sx, sy, sz), slightly inflated.
function Preview.showBox(self: Preview, cx: number, cy: number, cz: number, sx: number, sy: number, sz: number)
	local e = Config.PreviewInflate
	self.part.Size = Vector3.new(sx + e, sy + e, sz + e)
	self.part.CFrame = CFrame.new(cx, cy, cz)
	self.part.Parent = workspace.CurrentCamera
end

function Preview.hide(self: Preview)
	self.part.Parent = nil
end

function Preview.destroy(self: Preview)
	self.part:Destroy()
end

return Preview
