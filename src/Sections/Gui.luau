--!strict
-- Built-in UI, chat, prompt, and gamepad navigation settings.

local GuiService = game:GetService("GuiService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")

local on = require(script.Parent.Parent.on)
local prop = require(script.Parent.Parent.prop)
local section = require(script.Parent.Parent.section)

export type Gui = {
	TouchControls: boolean,
	ProximityPrompts: boolean,
	ChatWindow: boolean,
	ChatInputBar: boolean,
	GamepadNavigation: boolean,
	AutoSelect: boolean,
	Selected: GuiObject?,
	Modal: boolean,
}

return section("Gui", {
	TouchControls = on(GuiService, "TouchControlsEnabled"),
	ProximityPrompts = on(ProximityPromptService, "Enabled"),
	ChatWindow = prop(function()
		return TextChatService:FindFirstChildOfClass("ChatWindowConfiguration") :: Instance
	end, "Enabled"),
	ChatInputBar = prop(function()
		return TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration") :: Instance
	end, "Enabled"),
	GamepadNavigation = on(GuiService, "GuiNavigationEnabled"),
	AutoSelect = on(GuiService, "AutoSelectGuiEnabled"),
	Selected = on(GuiService, "SelectedObject"),
	Modal = on(UserInputService, "ModalEnabled"),
}) :: Gui
