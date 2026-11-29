--!strict
-- All tunable values for the plugin live here.
-- Pure data only (no Roblox API calls) so Lune tests can require it.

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

return Config
