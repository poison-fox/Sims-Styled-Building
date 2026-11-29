--!strict
local Config = require("../src/Config")

return function(test: (string, () -> ()) -> ())
	test("Config has toolbar and widget ids", function()
		assert(type(Config.ToolbarName) == "string" and #Config.ToolbarName > 0, "ToolbarName")
		assert(type(Config.ButtonId) == "string" and #Config.ButtonId > 0, "ButtonId")
		assert(type(Config.WidgetId) == "string" and #Config.WidgetId > 0, "WidgetId")
	end)

	test("Widget min size is not larger than default size", function()
		assert(Config.WidgetMinSize.width <= Config.WidgetDefaultSize.width, "width")
		assert(Config.WidgetMinSize.height <= Config.WidgetDefaultSize.height, "height")
	end)
end
