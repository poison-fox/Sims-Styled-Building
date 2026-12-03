--!strict
local Config = require("../src/Config")
local ErasePlan = require("../src/Core/ErasePlan")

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

	test("Config.EraseFilter is a known erase filter", function()
		assert(type(Config.EraseFilter) == "string", "EraseFilter is a string")
		assert(ErasePlan.parseFilter(Config.EraseFilter) == Config.EraseFilter, "parseFilter keeps it (no fallback)")
	end)
end
