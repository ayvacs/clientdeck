--!strict
-- Builds a metatable-backed settings section from named accessors.

local prop = require(script.Parent.prop)

export type Accessor = prop.Accessor

local function section(sectionName: string, accessors: { [string]: Accessor }): any
	local function find(key: string): Accessor
		local accessor = accessors[key]
		if not accessor then
			error(`Unknown setting {sectionName}.{key}`, 3)
		end
		return accessor
	end

	return setmetatable({}, {
		__index = function(_, key)
			return find(key).get()
		end,
		__newindex = function(_, key, value)
			find(key).set(value)
		end,
	})
end

return section
