--!strict
-- CoreGui visibility and reset button settings.

local StarterGui = game:GetService("StarterGui")

local section = require(script.Parent.Parent.section)

export type CoreGui = {
	All: boolean, -- write this one; reading it is not very meaningful
	Backpack: boolean,
	Chat: boolean,
	EmotesMenu: boolean,
	Health: boolean,
	PlayerList: boolean,
	SelfView: boolean,
	ResetButton: boolean,
}

local function coreGui(guiType: Enum.CoreGuiType): section.Accessor
	return {
		get = function()
			return StarterGui:GetCoreGuiEnabled(guiType)
		end,
		set = function(value)
			StarterGui:SetCoreGuiEnabled(guiType, value)
		end,
	}
end

-- SetCore can fail until Roblox's core scripts have loaded, so retry.
local resetEnabled = true
local resetRequest = 0

local resetButton: section.Accessor = {
	get = function()
		return resetEnabled
	end,
	set = function(value)
		resetEnabled = value
		resetRequest += 1
		local request = resetRequest
		task.spawn(function()
			for _ = 1, 50 do
				if request ~= resetRequest then
					return -- a newer value replaced this one
				end
				if pcall(StarterGui.SetCore, StarterGui, "ResetButtonCallback", value) then
					return
				end
				task.wait(0.1)
			end
			warn("ClientDeck: could not set the reset button")
		end)
	end,
}

return section("CoreGui", {
	All = coreGui(Enum.CoreGuiType.All),
	Backpack = coreGui(Enum.CoreGuiType.Backpack),
	Chat = coreGui(Enum.CoreGuiType.Chat),
	EmotesMenu = coreGui(Enum.CoreGuiType.EmotesMenu),
	Health = coreGui(Enum.CoreGuiType.Health),
	PlayerList = coreGui(Enum.CoreGuiType.PlayerList),
	SelfView = coreGui(Enum.CoreGuiType.SelfView),
	ResetButton = resetButton,
}) :: CoreGui
