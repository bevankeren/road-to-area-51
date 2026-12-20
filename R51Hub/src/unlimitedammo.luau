-- R51 Hub - unlimited ammo
-- The game keeps ammo entirely as attributes on the player:
--   reserve: R51Ammo_<Type>   (Pistol, Rifle, Shells, Sniper, Explosive, ...)
--   magazine: R51Clip_<weapon>
-- Road51.Ammo reads and writes those same attributes on the client.
--
-- Reserve is rewritten every frame, so Ammo.take() never visibly drains it and
-- every reload fills the magazine. The clip attribute is written once per
-- equipped weapon (the game clamps it to the weapon's mag size on read); writing
-- it every frame would fight the game's own R51Clip updates while firing.

local Services = require(script.Parent.services)

local UnlimitedAmmo = {}

local state = {
	enabled = false,
	-- above every type's max; the game clamps on read
	reserve = 9999,
	clip = 999,
}

local lastWeapon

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

	-- reserve per ammo type, every frame
	for typeKey in pairs(Ammo.TYPES) do
		local attribute = Ammo.attr(typeKey)
		if (player:GetAttribute(attribute) or 0) < state.reserve then
			player:SetAttribute(attribute, state.reserve)
		end
	end

	-- magazine: only when the equipped weapon changes
	local character = player.Character
	local tool = character and character:FindFirstChildWhichIsA("Tool")
	local weaponName = tool and tool:GetAttribute("WeaponName")

	if weaponName and weaponName ~= lastWeapon then
		lastWeapon = weaponName
		local clipAttribute = Ammo.clipAttr(weaponName)
		player:SetAttribute(clipAttribute, state.clip)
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

	if key == "enabled" and not value then
		lastWeapon = nil
	end
end

function UnlimitedAmmo.get(key)
	return state[key]
end

return UnlimitedAmmo
