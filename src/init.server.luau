--!strict
-- Plugin entry point: toolbar button that toggles the build dock panel.

local Config = require(script.Config)

local toolbar = plugin:CreateToolbar(Config.ToolbarName)
local button = toolbar:CreateButton(Config.ButtonId, Config.ButtonTooltip, Config.ButtonIcon, Config.ButtonText)
button.ClickableWhenViewportHidden = true

local widgetInfo = DockWidgetPluginGuiInfo.new(
	Enum.InitialDockState.Right,
	false, -- initially enabled
	false, -- override saved enabled state
	Config.WidgetDefaultSize.width,
	Config.WidgetDefaultSize.height,
	Config.WidgetMinSize.width,
	Config.WidgetMinSize.height
)

local widget = plugin:CreateDockWidgetPluginGuiAsync(Config.WidgetId, widgetInfo)
widget.Title = Config.WidgetTitle
widget.Name = Config.WidgetId

local function syncButton()
	button:SetActive(widget.Enabled)
end

button.Click:Connect(function()
	widget.Enabled = not widget.Enabled
end)

widget:GetPropertyChangedSignal("Enabled"):Connect(syncButton)
syncButton()
