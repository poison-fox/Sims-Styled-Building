--!strict
-- Dock panel contents (Studio-only): one toggle button per tool, then the alignment mode toggle,
-- styled with the Studio theme.

local Config = require(script.Parent.Parent.Config)

local Panel = {}
Panel.__index = Panel

type Fields = {
	root: Frame,
	buttons: { [string]: TextButton },
	alignButton: TextButton,
	activeTool: string?,
	themeConnection: RBXScriptConnection,
}
export type Panel = typeof(setmetatable({} :: Fields, Panel))

local ALIGN_LABELS: { [string]: string } = {
	Centered = "Align: Centered",
	EdgeAligned = "Align: Outer Edge",
	InnerEdge = "Align: Inner Edge",
}

local function themeColor(color: Enum.StudioStyleGuideColor, modifier: Enum.StudioStyleGuideModifier?): Color3
	return settings().Studio.Theme:GetColor(color, modifier or Enum.StudioStyleGuideModifier.Default)
end

local function makeButton(name: string, text: string, order: number, parent: Instance): TextButton
	local button = Instance.new("TextButton")
	button.Name = name
	button.Text = text
	button.LayoutOrder = order
	button.Size = UDim2.new(1, 0, 0, Config.PanelButtonHeight)
	button.AutoButtonColor = true
	button.BorderSizePixel = 1
	button.Font = Enum.Font.SourceSans
	button.TextSize = 16
	button.Parent = parent
	return button
end

-- toolNames: tool buttons in display order. onTool(toolName) fires when a tool button is clicked;
-- onAlign() fires when the alignment toggle is clicked.
function Panel.new(widget: DockWidgetPluginGui, toolNames: { string }, onTool: (string) -> (), onAlign: () -> ()): Panel
	local root = Instance.new("Frame")
	root.Name = "Root"
	root.Size = UDim2.fromScale(1, 1)
	root.BorderSizePixel = 0

	local pad = UDim.new(0, Config.PanelPadding)
	local padding = Instance.new("UIPadding")
	padding.PaddingTop, padding.PaddingBottom, padding.PaddingLeft, padding.PaddingRight = pad, pad, pad, pad
	padding.Parent = root

	local layout = Instance.new("UIListLayout")
	layout.Padding = pad
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = root

	local buttons = {}
	for i, name in toolNames do
		local button = makeButton(name .. "Button", name, i, root)
		button.Activated:Connect(function()
			onTool(name)
		end)
		buttons[name] = button
	end

	local alignButton = makeButton("AlignButton", "", #toolNames + 1, root)
	alignButton.Activated:Connect(onAlign)

	root.Parent = widget

	local self = setmetatable(
		{
			root = root,
			buttons = buttons,
			alignButton = alignButton,
			activeTool = nil,
			themeConnection = nil :: any,
		} :: Fields,
		Panel
	)
	self.themeConnection = settings().Studio.ThemeChanged:Connect(function()
		self:refresh()
	end)
	self:refresh()
	return self
end

local function styleButton(button: TextButton, selected: boolean)
	local modifier = if selected then Enum.StudioStyleGuideModifier.Selected else Enum.StudioStyleGuideModifier.Default
	button.BackgroundColor3 = themeColor(Enum.StudioStyleGuideColor.Button, modifier)
	button.BorderColor3 = themeColor(Enum.StudioStyleGuideColor.ButtonBorder, modifier)
	button.TextColor3 = themeColor(Enum.StudioStyleGuideColor.ButtonText, modifier)
	button.Font = if selected then Enum.Font.SourceSansBold else Enum.Font.SourceSans
end

function Panel.refresh(self: Panel)
	self.root.BackgroundColor3 = themeColor(Enum.StudioStyleGuideColor.MainBackground)
	for name, button in self.buttons do
		styleButton(button, name == self.activeTool)
	end
	styleButton(self.alignButton, false)
end

function Panel.setActiveTool(self: Panel, name: string?)
	self.activeTool = name
	self:refresh()
end

function Panel.setAlignMode(self: Panel, mode: string)
	self.alignButton.Text = ALIGN_LABELS[mode] or mode
end

function Panel.destroy(self: Panel)
	self.themeConnection:Disconnect()
	self.root:Destroy()
end

return Panel
