-- R51 Hub - world / lighting
-- Pure local lighting edits: fullbright, no fog. Nothing replicated.

local Services = require(script.Parent.services)

local World = {}

local state = {
	fullbright = false,
	noFog = false,
}

local saved = {}

local function save(key, value)
	if saved[key] == nil then
		saved[key] = value
	end
end

local function restore(key, target)
	if saved[key] ~= nil then
		target[key] = saved[key]
		saved[key] = nil
	end
end

function World.start()
	Services.RunService.Heartbeat:Connect(function()
		local lighting = Services.Lighting

		if state.fullbright then
			save("Brightness", lighting.Brightness)
			save("Ambient", lighting.Ambient)
			save("OutdoorAmbient", lighting.OutdoorAmbient)
			lighting.Brightness = 2
			lighting.Ambient = Color3.fromRGB(180, 180, 180)
			lighting.OutdoorAmbient = Color3.fromRGB(180, 180, 180)
		else
			restore("Brightness", lighting)
			restore("Ambient", lighting)
			restore("OutdoorAmbient", lighting)
		end

		if state.noFog then
			save("FogEnd", lighting.FogEnd)
			save("FogStart", lighting.FogStart)
			lighting.FogEnd = 1e6
			lighting.FogStart = 1e6
		else
			restore("FogEnd", lighting)
			restore("FogStart", lighting)
		end
	end)
end

function World.set(key, value)
	state[key] = value
end

function World.get(key)
	return state[key]
end

return World
