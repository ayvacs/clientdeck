--!strict
-- Camera type, subject, field of view, mode, and zoom distance settings.

local Players = game:GetService("Players")

local prop = require(script.Parent.Parent.prop)
local section = require(script.Parent.Parent.section)

export type Camera = {
	Type: Enum.CameraType,
	Subject: (Humanoid | BasePart)?,
	FieldOfView: number,
	Mode: Enum.CameraMode,
	MinZoom: number,
	MaxZoom: number,
}

local player = Players.LocalPlayer

local function camera(): Instance
	return workspace.CurrentCamera :: Camera
end

local function localPlayer(): Instance
	return player
end

return section("Camera", {
	Type = prop(camera, "CameraType"),
	Subject = prop(camera, "CameraSubject"),
	FieldOfView = prop(camera, "FieldOfView"),
	Mode = prop(localPlayer, "CameraMode"),
	MinZoom = prop(localPlayer, "CameraMinZoomDistance"),
	MaxZoom = prop(localPlayer, "CameraMaxZoomDistance"),
}) :: Camera
