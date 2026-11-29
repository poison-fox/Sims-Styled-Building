--!strict
-- Plugin entry point: toolbar button that toggles the build dock panel.
-- Step 2: while the panel is open, a preview snaps to the grid tile / vertex under the mouse.

local Config = require(script.Config)
local Grid = require(script.Grid)
local Preview = require(script.Preview)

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

local mouse = plugin:GetMouse()
local preview = Preview.new()
local active = false

local function updatePreview()
	if not active then
		return
	end
	local ray = mouse.UnitRay
	local g = Config.Grid
	local o, d = ray.Origin, ray.Direction
	local hx, hz = Grid.rayToPlaneY(o.X, o.Y, o.Z, d.X, d.Y, d.Z, g.originY)
	if hx == nil or hz == nil then
		preview:hide()
		return
	end
	local tx, tz = Grid.worldToTile(g, hx, hz)
	local cx, cz = Grid.tileCenter(g, tx, tz)
	local vx, vz = Grid.worldToVertex(g, hx, hz)
	local px, pz = Grid.vertexPosition(g, vx, vz)
	preview:show()
	preview:update(cx, cz, px, pz)
end

local function setActive(on: boolean)
	if on == active then
		return
	end
	active = on
	if on then
		plugin:Activate(true)
		updatePreview()
	else
		preview:hide()
		plugin:Deactivate()
	end
end

local function syncButton()
	button:SetActive(widget.Enabled)
	setActive(widget.Enabled)
end

button.Click:Connect(function()
	widget.Enabled = not widget.Enabled
end)

widget:GetPropertyChangedSignal("Enabled"):Connect(syncButton)
mouse.Move:Connect(updatePreview)

-- Another plugin or Studio tool took over the mouse: stop previewing (panel stays open).
plugin.Deactivation:Connect(function()
	active = false
	preview:hide()
end)

plugin.Unloading:Connect(function()
	preview:destroy()
end)

syncButton()
