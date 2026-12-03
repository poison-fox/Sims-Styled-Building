--!strict
-- Dock panel contents (Studio-only): one toggle button per tool, then the alignment and erase-filter toggles,
-- styled with the Studio theme.

local Config = require(script.Parent.Parent.Config)
local ErasePlan = require(script.Parent.Parent.Core.ErasePlan)
local Walls = require(script.Parent.Parent.Core.Walls)

local Panel = {}
Panel.__index = Panel

type Fields = {
	root: Frame,
	buttons: { [string]: TextButton },
	alignButton: TextButton,
	eraseFilterButton: TextButton,
	status: TextLabel,
	statusToken: number, -- bumps on every setStatus so an old timer doesn't clear a newer message
	activeTool: string?,
	themeConnection: RBXScriptConnection,
}
export type Panel = typeof(setmetatable({} :: Fields, Panel))

local ALIGN_LABELS: { [Walls.AlignMode]: string } = {
	Centered = "Align: Centered",
	EdgeAligned = "Align: Outer Edge",
	InnerEdge = "Align: Inner Edge",
}

local ERASE_FILTER_LABELS: { [ErasePlan.Filter]: string } = {
	All = "Erase: All",
	Walls = "Erase: Walls only",
	Floors = "Erase: Floors only",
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
	button.TextSize = Config.PanelTextSize
	button.Parent = parent
	return button
end

-- toolNames: tool buttons in display order. onTool(toolName) fires when a tool button is clicked;
-- onAlign() / onEraseFilter() fire when the alignment / erase-filter toggle is clicked.
function Panel.new(
	widget: DockWidgetPluginGui,
	toolNames: { string },
	onTool: (string) -> (),
	onAlign: () -> (),
	onEraseFilter: () -> ()
): Panel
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

	local eraseFilterButton = makeButton("EraseFilterButton", "", #toolNames + 2, root)
	eraseFilterButton.Activated:Connect(onEraseFilter)

	local status = Instance.new("TextLabel")
	status.Name = "Status"
	status.LayoutOrder = #toolNames + 3
	status.Size = UDim2.fromScale(1, 0)
	status.AutomaticSize = Enum.AutomaticSize.Y
	status.BackgroundTransparency = 1
	status.TextWrapped = true
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.Font = Enum.Font.SourceSans
	status.TextSize = Config.PanelStatusTextSize
	status.Text = ""
	status.Parent = root

	root.Parent = widget

	local self = setmetatable(
		{
			root = root,
			buttons = buttons,
			alignButton = alignButton,
			eraseFilterButton = eraseFilterButton,
			status = status,
			statusToken = 0,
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
	styleButton(self.eraseFilterButton, false)
	self.status.TextColor3 = themeColor(Enum.StudioStyleGuideColor.WarningText)
end

function Panel.setActiveTool(self: Panel, name: string?)
	self.activeTool = name
	self:refresh()
end

function Panel.setAlignMode(self: Panel, mode: Walls.AlignMode)
	self.alignButton.Text = ALIGN_LABELS[mode] or mode
end

function Panel.setEraseFilter(self: Panel, filter: ErasePlan.Filter)
	self.eraseFilterButton.Text = ERASE_FILTER_LABELS[filter] or filter
end

-- Show a message in the status line; it clears itself after Config.StatusSeconds.
function Panel.setStatus(self: Panel, text: string)
	self.statusToken += 1
	local token = self.statusToken
	self.status.Text = text
	task.delay(Config.StatusSeconds, function()
		if self.statusToken == token and self.status.Parent then
			self.status.Text = ""
		end
	end)
end

function Panel.destroy(self: Panel)
	self.themeConnection:Disconnect()
	self.root:Destroy()
end

return Panel
