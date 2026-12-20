-- R51 Hub - service handles + shared helpers
-- One place for every service reference and the small utilities the modules share.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local CollectionService = game:GetService("CollectionService")

local Services = {
	Players = Players,
	RunService = RunService,
	ReplicatedStorage = ReplicatedStorage,
	UserInputService = UserInputService,
	Lighting = Lighting,
	CollectionService = CollectionService,
	LocalPlayer = Players.LocalPlayer,
	Camera = workspace.CurrentCamera,
}

-- The game's own config tables, when they are reachable.
function Services.getGameConfig()
	local Road51 = ReplicatedStorage:FindFirstChild("Road51")
	local Config = Road51 and Road51:FindFirstChild("Config")
	if not Config then
		return nil
	end

	local success, result = pcall(require, Config)
	return if success and type(result) == "table" then result else nil
end

-- safe read of a workspace attribute with a default
function Services.attr(name, default)
	local value = workspace:GetAttribute(name)
	return if value == nil then default else value
end

-- a tiny signal-ish helper: returns a bindable event wrapper
function Services.newSignal()
	local event = Instance.new("BindableEvent")
	return {
		Fire = function(...)
			event:Fire(...)
		end,
		Connect = function(callback)
			return event.Event:Connect(callback)
		end,
	}
end

-- health readers for any character
function Services.humanoidOf(character)
	return character and character:FindFirstChildOfClass("Humanoid") or nil
end

return Services
