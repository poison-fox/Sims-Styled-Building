--!strict
-- Plugin entry point: toolbar button toggles the build dock panel; the panel picks the active tool.

local Config = require(script.Config)
local BuildStore = require(script.Studio.BuildStore)
local EraseBrushTool = require(script.Tools.EraseBrushTool)
local EraseRectTool = require(script.Tools.EraseRectTool)
local ErasePlan = require(script.Core.ErasePlan)
local Eraser = require(script.Studio.Eraser)
local FloorTool = require(script.Tools.FloorTool)
local Panel = require(script.UI.Panel)
local Tool = require(script.Tools.Tool)
local WallTool = require(script.Tools.WallTool)
local Walls = require(script.Core.Walls)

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
local store = BuildStore.new(Walls.parseAlignMode(Config.AlignmentMode))
-- One Eraser (owner of the erase filter), shared by whichever erase tool is created.
local eraser = Eraser.new(store, ErasePlan.parseFilter(Config.EraseFilter))
-- The one tool list, in panel order.
local toolList: { Tool.Entry } = {
	{ name = "Floor", tool = Tool.from(FloorTool.new(mouse, store), FloorTool) },
	{ name = "Wall", tool = Tool.from(WallTool.new(mouse, store), WallTool) },
	-- Config.EraseMode picks the erase style ("Rectangle" default; "Brush" kept for later, untested in Studio).
	{
		name = "Erase",
		tool = if Config.EraseMode == "Brush"
			then Tool.from(EraseBrushTool.new(mouse, eraser), EraseBrushTool)
			else Tool.from(EraseRectTool.new(mouse, eraser), EraseRectTool),
	},
}
local tools: { [string]: Tool.Tool } = {}
local toolNames: { string } = {}
for _, entry in toolList do
	tools[entry.name] = entry.tool
	table.insert(toolNames, entry.name)
end
local currentTool: string? = nil

local panel: Panel.Panel

local function setTool(name: string?)
	local previous = currentTool
	if previous then
		tools[previous].deactivate()
	end
	currentTool = name
	panel:setActiveTool(name)
	if name then
		plugin:Activate(true)
		tools[name].onMove()
	elseif previous then
		-- Only give the mouse back if one of our tools had it.
		plugin:Deactivate()
	end
end

panel = Panel.new(widget, toolNames, function(name)
	setTool(if currentTool == name then nil else name)
end, function()
	-- Affects new walls only; existing walls keep their alignment.
	panel:setAlignMode(store:cycleAlignMode())
	if currentTool then
		tools[currentTool].onMove()
	end
end, function()
	-- Takes effect at once: the preview refreshes now and a drag in progress erases with the new filter.
	panel:setEraseFilter(eraser:cycleFilter())
	if currentTool then
		tools[currentTool].onMove()
	end
end)
panel:setAlignMode(store.alignMode)
panel:setEraseFilter(eraser.filter)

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
		tools[currentTool].onMove()
	end
end)
mouse.Button1Down:Connect(function()
	if currentTool then
		tools[currentTool].onDown()
	end
end)
mouse.Button1Up:Connect(function()
	if currentTool then
		tools[currentTool].onUp()
	end
end)

-- Another plugin or Studio tool took over the mouse: switch our tool off (panel stays open).
plugin.Deactivation:Connect(function()
	if currentTool then
		tools[currentTool].deactivate()
		currentTool = nil
		panel:setActiveTool(nil)
	end
end)

plugin.Unloading:Connect(function()
	for _, entry in toolList do
		entry.tool.destroy()
	end
	store:destroy()
	panel:destroy()
end)

button:SetActive(widget.Enabled)
