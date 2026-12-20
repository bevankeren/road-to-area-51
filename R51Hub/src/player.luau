-- R51 Hub - player / character
-- Local-side quality of life: keep the humanoid alive, heal on demand.
-- Anything the server enforces stays enforced - this never fakes server state.

local Services = require(script.Parent.services)

local Player = {}

local state = {
	godmode = false,
	healOn = false,
}

local function humanoid()
	local character = Services.LocalPlayer.Character
	return character and character:FindFirstChildOfClass("Humanoid") or nil
end

function Player.start()
	Services.RunService.Heartbeat:Connect(function()
		local h = humanoid()
		if not h then
			return
		end

		if state.godmode then
			h.MaxHealth = math.huge
			h.Health = math.huge
		elseif h.MaxHealth == math.huge then
			h.MaxHealth = 100
			h.Health = 100
		end

		if state.healOn and h.Health < h.MaxHealth then
			h.Health = h.MaxHealth
		end
	end)
end

function Player.set(key, value)
	state[key] = value

	if key == "godmode" and not value then
		local h = humanoid()
		if h and h.MaxHealth == math.huge then
			h.MaxHealth = 100
			h.Health = 100
		end
	end
end

function Player.get(key)
	return state[key]
end

return Player
