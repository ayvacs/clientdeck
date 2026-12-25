--!strict
-- Mouse visibility, icon, sensitivity, and behavior settings.

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local on = require(script.Parent.Parent.on)
local section = require(script.Parent.Parent.section)

export type Mouse = {
	Visible: boolean,
	Icon: string,
	Sensitivity: number,
	Behavior: Enum.MouseBehavior?, -- forced every frame; nil releases it
}

-- The default camera scripts overwrite MouseBehavior, so setting it once
-- often does nothing. We reapply it after the camera updates.
local forcedBehavior: Enum.MouseBehavior? = nil
local BINDING = "ClientDeckMouse"

local behavior: section.Accessor = {
	get = function()
		return forcedBehavior
	end,
	set = function(value)
		RunService:UnbindFromRenderStep(BINDING)
		forcedBehavior = value
		if value then
			RunService:BindToRenderStep(BINDING, Enum.RenderPriority.Camera.Value + 1, function()
				UserInputService.MouseBehavior = value
			end)
		else
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		end
	end,
}

return section("Mouse", {
	Visible = on(UserInputService, "MouseIconEnabled"),
	Icon = on(UserInputService, "MouseIcon"),
	Sensitivity = on(UserInputService, "MouseDeltaSensitivity"),
	Behavior = behavior,
}) :: Mouse
