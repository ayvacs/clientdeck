--!strict
-- Player movement control settings.

local Players = game:GetService("Players")

local section = require(script.Parent.Parent.section)

export type Controls = {
	Movement: boolean,
}

local player = Players.LocalPlayer
local movementEnabled = true

local movement: section.Accessor = {
	get = function()
		return movementEnabled
	end,
	set = function(value)
		local module = player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")
		local controls = (require :: any)(module):GetControls()
		if value then
			controls:Enable()
		else
			controls:Disable()
		end
		movementEnabled = value
	end,
}

return section("Controls", {
	Movement = movement,
}) :: Controls
