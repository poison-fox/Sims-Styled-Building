--!strict
-- Plugin entry point: toolbar button toggles the build dock panel; the panel picks the active tool.

local Config = require(script.Config)
local BuildStore = require(script.Studio.BuildStore)
local EraseBrushTool = require(script.Tools.EraseBrushTool)
local EraseRectTool = require(script.Tools.EraseRectTool)
local FloorTool = require(script.Tools.FloorTool)
local Panel = require(script.UI.Panel)
local WallTool = require(script.Tools.WallTool)
local Walls = require(script.Core.Walls)

-- Every tool has the same mouse / lifecycle methods.
type Tool = {
	onMove: (self: any) -> (),
	onDown: (self: any) -> (),
	onUp: (self: any) -> (),
	deactivate: (self: any) -> (),
	destroy: (self: any) -> (),
}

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
local alignMode: Walls.AlignMode = "Centered"
for _, m in Walls.AlignModes do
	if m == Config.AlignmentMode then
		alignMode = m
	end
end
local store = BuildStore.new(alignMode)
local tools: { [string]: Tool } = {
	Floor = FloorTool.new(mouse, store) :: any,
	Wall = WallTool.new(mouse, store) :: any,
	-- Config.EraseMode picks the erase style ("Rectangle" default; "Brush" kept for later, untested in Studio).
	Erase = (
			if Config.EraseMode == "Brush" then EraseBrushTool.new(mouse, store) else EraseRectTool.new(mouse, store)
		) :: any,
}
local currentTool: string? = nil

local panel: Panel.Panel

local function setTool(name: string?)
	if currentTool then
		tools[currentTool]:deactivate()
	end
	currentTool = name
	panel:setActiveTool(name)
	if name then
		plugin:Activate(true)
		tools[name]:onMove()
	else
		plugin:Deactivate()
	end
end

panel = Panel.new(widget, { "Floor", "Wall", "Erase" }, function(name)
	setTool(if currentTool == name then nil else name)
end, function()
	-- Affects new walls only; existing walls keep their alignment.
	alignMode = Walls.nextAlignMode(alignMode)
	store:setAlignMode(alignMode)
	panel:setAlignMode(alignMode)
	if currentTool then
		tools[currentTool]:onMove()
	end
end)
panel:setAlignMode(alignMode)

-- Duplicate warnings go to the Output window and the panel status line.
store.onWarning = function(message: string)
	warn(message)
	panel:setStatus(message)
end

button.Click:Connect(function()
	widget.Enabled = not widget.Enabled
end)

widget:GetPropertyChangedSignal("Enabled"):Connect(function()
	button:SetActive(widget.Enabled)
	if not widget.Enabled then
		setTool(nil)
	end
end)

mouse.Move:Connect(function()
	if currentTool then
		tools[currentTool]:onMove()
	end
end)
mouse.Button1Down:Connect(function()
	if currentTool then
		tools[currentTool]:onDown()
	end
end)
mouse.Button1Up:Connect(function()
	if currentTool then
		tools[currentTool]:onUp()
	end
end)

-- Another plugin or Studio tool took over the mouse: switch our tool off (panel stays open).
plugin.Deactivation:Connect(function()
	if currentTool then
		tools[currentTool]:deactivate()
		currentTool = nil
		panel:setActiveTool(nil)
	end
end)

plugin.Unloading:Connect(function()
	for _, tool in tools do
		tool:destroy()
	end
	store:destroy()
	panel:destroy()
end)

button:SetActive(widget.Enabled)
