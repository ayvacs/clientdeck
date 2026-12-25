--!strict
-- Accessor factory for a property on a fixed Instance.

local prop = require(script.Parent.prop)

local function on(instance: Instance, name: string): prop.Accessor
	return prop(function()
		return instance
	end, name)
end

return on
