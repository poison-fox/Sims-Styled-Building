--!strict
-- All tunable values for the plugin live here.
-- Pure data only (no Roblox API calls) so Lune tests can require it.
-- Colors are { r, g, b } in 0-255; materials are Enum.Material names.

local Config = {}

-- Toolbar / panel
Config.ToolbarName = "Sims Build"
Config.ButtonId = "SimsBuildToggle"
Config.ButtonText = "Build"
Config.ButtonTooltip = "Open the Sims-style build panel"
Config.ButtonIcon = "" -- empty = text-only button
Config.WidgetId = "SimsBuildPanel"
Config.WidgetTitle = "Sims Build"
Config.WidgetDefaultSize = { width = 240, height = 320 }
Config.WidgetMinSize = { width = 180, height = 200 }

-- Grid (fixed for v0)
Config.Grid = {
	tileSize = 4,
	originX = 0,
	originY = 0, -- height of the grid plane (bottom of floors)
	originZ = 0,
}

-- Output folder: all built parts go in Workspace/<BuildFolderName>
Config.BuildFolderName = "Build"

-- Floors
Config.FloorThickness = 1
Config.FloorColor = { r = 163, g = 162, b = 165 }
Config.FloorMaterial = "SmoothPlastic"

-- Walls
Config.WallHeight = 12
Config.WallThickness = 0.5
Config.WallBaseOffset = 0 -- wall bottom = Grid.originY + this (0 = stands on the grid plane, through the floor)
Config.WallColor = { r = 234, g = 230, b = 222 }
Config.WallMaterial = "SmoothPlastic"
Config.AlignmentMode = "Centered" -- starting mode: "Centered" | "EdgeAligned" (outer) | "InnerEdge" (cycled in the panel); unknown values fall back to "Centered"

-- Preview
Config.VertexMarkerSize = 0.8
Config.PreviewColor = { r = 80, g = 170, b = 255 }
Config.PreviewMaterial = "SmoothPlastic"
Config.PreviewTransparency = 0.6
Config.PreviewInflate = 0.05 -- extra size so the preview doesn't z-fight with placed parts
-- Names of the preview parts (under the camera, never saved), so they are easy to spot in Explorer.
Config.PreviewNames = {
	Floor = "SimsBuildFloorPreview",
	Vertex = "SimsBuildVertexPreview",
	Wall = "SimsBuildWallPreview",
	EraseArea = "SimsBuildEraseArea",
	EraseWall = "SimsBuildEraseWall",
	EraseBrush = "SimsBuildErasePreview",
}

-- Erase
Config.EraseMode = "Rectangle" -- "Rectangle" (drag a box) | "Brush" (EXPERIMENTAL: sweep; kept for later, never tested in Studio)
Config.EraseFilter = "All" -- starting erase filter: "All" | "Walls" | "Floors" (cycled in the panel); unknown values fall back to "All"
Config.ErasePreviewColor = { r = 255, g = 70, b = 70 }
Config.EraseRayLength = 2000 -- how far Erase looks for parts under the mouse
Config.EraseBrushStep = 6 -- (Brush mode) pixels between extra samples while sweeping, so fast sweeps don't skip pieces

-- Panel
Config.PanelButtonHeight = 32
Config.PanelTextSize = 16 -- tool and align buttons
Config.PanelStatusTextSize = 14 -- warning status line
Config.PanelPadding = 8
Config.StatusSeconds = 4 -- how long a warning stays in the panel status line

-- Warnings
Config.WarningPrefix = "Sims Build" -- start of every warning, e.g. "Sims Build: skipped 4 tiles ..."

return Config
