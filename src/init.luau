--!strict
-- ClientDeck: one place for per-player client settings.
-- ModuleScript named ClientDeck in StarterGui. Require from LocalScripts only.
-- Always require the StarterGui original, not the PlayerGui copy, so every
-- script shares one state that survives respawns.
--
--   local Deck = require(game:GetService("StarterGui"):WaitForChild("ClientDeck"))
--   Deck.Mouse.Visible = false
--   Deck.CoreGui.Backpack = false
--
--   local restore = Deck.apply({
--       Camera = { FieldOfView = 40 },
--       Controls = { Movement = false },
--   })
--   restore()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local GuiService = game:GetService("GuiService")
local TextChatService = game:GetService("TextChatService")
local ProximityPromptService = game:GetService("ProximityPromptService")

assert(RunService:IsClient(), "ClientDeck can only be required on the client")
local player = Players.LocalPlayer

export type Deck = {
	Mouse: {
		Visible: boolean,
		Icon: string,
		Sensitivity: number,
		Behavior: Enum.MouseBehavior?, -- forced every frame; nil releases it
	},
	CoreGui: {
		All: boolean, -- write this one; reading it is not very meaningful
		Backpack: boolean,
		Chat: boolean,
		EmotesMenu: boolean,
		Health: boolean,
		PlayerList: boolean,
		SelfView: boolean,
		ResetButton: boolean,
	},
	Gui: {
		TouchControls: boolean,
		ProximityPrompts: boolean,
		ChatWindow: boolean,
		ChatInputBar: boolean,
		GamepadNavigation: boolean,
		AutoSelect: boolean,
		Selected: GuiObject?,
		Modal: boolean,
	},
	Camera: {
		Type: Enum.CameraType,
		Subject: (Humanoid | BasePart)?,
		FieldOfView: number,
		Mode: Enum.CameraMode,
		MinZoom: number,
		MaxZoom: number,
	},
	Controls: {
		Movement: boolean,
	},
	apply: (changes: { [string]: { [string]: any } }) -> () -> (),
}

type Accessor = { get: () -> any, set: (any) -> () }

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

local function on(instance: Instance, name: string): Accessor
	return prop(function()
		return instance
	end, name)
end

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

-- Mouse ---------------------------------------------------------------------
-- The default camera scripts overwrite MouseBehavior, so setting it once
-- often does nothing. We reapply it after the camera updates.
local forcedBehavior: Enum.MouseBehavior? = nil
local BINDING = "ClientDeckMouse"

local behavior: Accessor = {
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

-- CoreGui -------------------------------------------------------------------
local function coreGui(guiType: Enum.CoreGuiType): Accessor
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

local resetButton: Accessor = {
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

-- Camera and controls -------------------------------------------------------
local function camera(): Instance
	return workspace.CurrentCamera :: Camera
end

local function localPlayer(): Instance
	return player
end

local movementEnabled = true

local movement: Accessor = {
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

-- Public table --------------------------------------------------------------
local sections: { [string]: any } = {
	Mouse = section("Mouse", {
		Visible = on(UserInputService, "MouseIconEnabled"),
		Icon = on(UserInputService, "MouseIcon"),
		Sensitivity = on(UserInputService, "MouseDeltaSensitivity"),
		Behavior = behavior,
	}),
	CoreGui = section("CoreGui", {
		All = coreGui(Enum.CoreGuiType.All),
		Backpack = coreGui(Enum.CoreGuiType.Backpack),
		Chat = coreGui(Enum.CoreGuiType.Chat),
		EmotesMenu = coreGui(Enum.CoreGuiType.EmotesMenu),
		Health = coreGui(Enum.CoreGuiType.Health),
		PlayerList = coreGui(Enum.CoreGuiType.PlayerList),
		SelfView = coreGui(Enum.CoreGuiType.SelfView),
		ResetButton = resetButton,
	}),
	Gui = section("Gui", {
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
	}),
	Camera = section("Camera", {
		Type = prop(camera, "CameraType"),
		Subject = prop(camera, "CameraSubject"),
		FieldOfView = prop(camera, "FieldOfView"),
		Mode = prop(localPlayer, "CameraMode"),
		MinZoom = prop(localPlayer, "CameraMinZoomDistance"),
		MaxZoom = prop(localPlayer, "CameraMaxZoomDistance"),
	}),
	Controls = section("Controls", {
		Movement = movement,
	}),
}

-- Applies several settings and returns a function that undoes them.
-- Restore overlapping calls in reverse order.
-- Avoid CoreGui.All here; list the individual elements so they restore exactly.
function sections.apply(changes: { [string]: { [string]: any } }): () -> ()
	local history = {}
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

return (table.freeze(sections) :: any) :: Deck
