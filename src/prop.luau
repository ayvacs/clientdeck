--!strict
-- Accessor factory for a property on a dynamically resolved Instance.

export type Accessor = {
	get: () -> any,
	set: (any) -> (),
}

local function prop(getInstance: () -> Instance, name: string): Accessor
	return {
		get = function()
			return (getInstance() :: any)[name]
		end,
		set = function(value)
			(getInstance() :: any)[name] = value
		end,
	}
end

return prop
