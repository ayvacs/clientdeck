--!strict
-- Applies several settings and returns a function that undoes them.
-- Restore overlapping calls in reverse order.
-- Avoid CoreGui.All here; list the individual elements so they restore exactly.

export type Changes = { [string]: { [string]: any } }

local function createApply(sections: { [string]: any }): (changes: Changes) -> () -> ()
	return function(changes: Changes): () -> ()
		local history: { { any } } = {}
		for sectionName, values in changes do
			local target = sections[sectionName]
			assert(target, `Unknown section {sectionName}`)
			for key, value in values do
				table.insert(history, { target, key, target[key] })
				target[key] = value
			end
		end

		local restored = false
		return function()
			if restored then
				return
			end
			restored = true
			for index = #history, 1, -1 do
				local entry = history[index]
				entry[1][entry[2]] = entry[3]
			end
		end
	end
end

return createApply
