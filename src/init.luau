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

local RunService = game:GetService("RunService")
assert(RunService:IsClient(), "ClientDeck can only be required on the client")


local apply    = require(script:WaitForChild("apply"))

local sections = script:WaitForChild("Sections")
local Gui      = require(sections:WaitForChild("Gui"))
local Mouse    = require(sections:WaitForChild("Mouse"))
local Camera   = require(sections:WaitForChild("Camera"))
local CoreGui  = require(sections:WaitForChild("CoreGui"))
local Controls = require(sections:WaitForChild("Controls"))

export type Deck = {
	Gui:      Gui.Gui,
	Mouse:    Mouse.Mouse,
	Camera:   Camera.Camera,
	CoreGui:  CoreGui.CoreGui,
	Controls: Controls.Controls,
	apply:    (changes: apply.Changes) -> () -> (),
}

local sections: { [string]: any } = {
	Gui      = Gui,
	Mouse    = Mouse,
	Camera   = Camera,
	CoreGui  = CoreGui,
	Controls = Controls,
}

sections.apply = apply(sections)
return (table.freeze(sections) :: any) :: Deck
