-- R51 Hub - unlimited ammo
-- The game keeps ammo entirely as attributes on the player:
--   reserve: R51Ammo_<Type>   (Pistol, Rifle, Shells, Sniper, Explosive, ...)
--   magazine: R51Clip_<weapon>
-- Road51.Ammo reads and writes those same attributes on the client, so
-- topping them up is the same operation the game itself performs.

local Services = require(script.Parent.services)

local UnlimitedAmmo = {}

local state = {
	enabled = false,
	-- a value above every type's max so reloads always find a reserve
	reserve = 9999,
	clip = 999,
}

local function ammoModule()
	local Road51 = Services.ReplicatedStorage:FindFirstChild("Road51")
	local Ammo = Road51 and Road51:FindFirstChild("Ammo")
	if not Ammo then
		return nil
	end

	local success, result = pcall(require, Ammo)
	return if success and type(result) == "table" then result else nil
end

local function apply()
	local player = Services.LocalPlayer
	local Ammo = ammoModule()
	if not Ammo then
		return
	end

	-- reserve per ammo type
	for typeKey in pairs(Ammo.TYPES) do
		local attribute = Ammo.attr(typeKey)
		if (player:GetAttribute(attribute) or 0) < state.reserve then
			player:SetAttribute(attribute, state.reserve)
		end
	end

	-- magazine per equipped weapon
	local character = player.Character
	local tool = character and character:FindFirstChildWhichIsA("Tool")
	local weaponName = tool and tool:GetAttribute("WeaponName")
	if weaponName then
		local clipAttribute = Ammo.clipAttr(weaponName)
		if (player:GetAttribute(clipAttribute) or 0) < state.clip then
			player:SetAttribute(clipAttribute, state.clip)
		end
	end
end

function UnlimitedAmmo.start()
	Services.RunService.Heartbeat:Connect(function()
		if state.enabled then
			apply()
		end
	end)
end

function UnlimitedAmmo.set(key, value)
	state[key] = value
end

function UnlimitedAmmo.get(key)
	return state[key]
end

return UnlimitedAmmo
