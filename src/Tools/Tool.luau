--!strict
-- The common shape of every tool, as the entry script and panel see it.
-- Tool.from(obj, Module) checks under --!strict that Module has every method for obj's type
-- (a tool missing one fails type checking) and binds them, so callers don't need `self` types or `any`.

export type Tool = {
	onMove: () -> (),
	onDown: () -> (),
	onUp: () -> (),
	deactivate: () -> (), -- tool switched off: cancel any drag and hide previews
	destroy: () -> (), -- plugin unloading: free previews
}

export type Methods<T> = {
	onMove: (T) -> (),
	onDown: (T) -> (),
	onUp: (T) -> (),
	deactivate: (T) -> (),
	destroy: (T) -> (),
}

-- A named tool, in panel order.
export type Entry = { name: string, tool: Tool }

local Tool = {}

function Tool.from<T>(obj: T, methods: Methods<T>): Tool
	return {
		onMove = function()
			methods.onMove(obj)
		end,
		onDown = function()
			methods.onDown(obj)
		end,
		onUp = function()
			methods.onUp(obj)
		end,
		deactivate = function()
			methods.deactivate(obj)
		end,
		destroy = function()
			methods.destroy(obj)
		end,
	}
end

return Tool
