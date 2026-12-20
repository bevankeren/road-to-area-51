-- R51 Hub - weapon
-- Auto fire activates the equipped Tool the same way a real click does:
-- Tool:Activate() runs the game's own activation handler and the server-side
-- cooldown/ammo path it drives. Rapid fire just calls it faster than a human.
-- The old _G.Network / _G.SelectedTool path was dropped: live probes showed
-- those globals are not reachable from an executor context.

local Services = require(script.Parent.services)

local Weapon = {}

local state = {
	autoFire = false,
	fireCooldown = 0.05,
	infiniteAmmo = false,
	noRecoil = false,
	noSpread = false,
	noCooldown = false,
}

-- The equipped weapon tool. The "Backpack" holder tool has no WeaponName.
local function equippedTool()
	local character = Services.LocalPlayer.Character

	local tool = character and character:FindFirstChildOfClass("Tool")
	if tool and tool:GetAttribute("WeaponName") then
		return tool
	end

	-- Fall back to the backpack's real weapon if the holder is equipped.
	local backpack = Services.LocalPlayer:FindFirstChildOfClass("Backpack")
	if backpack then
		for _, child in ipairs(backpack:GetChildren()) do
			if child:IsA("Tool") and child:GetAttribute("WeaponName") then
				return child
			end
		end
	end

	return nil
end

local function fireOnce()
	local tool = equippedTool()
	if not tool then
		return
	end

	pcall(function()
		tool:Activate()
	end)
end

local nextFire = 0

local function step()
	if not state.autoFire then
		return
	end

	local now = os.clock()
	if now < nextFire then
		return
	end

	nextFire = now + state.fireCooldown
	fireOnce()
end

-- Client-side knobs on the controller data the client owns.
local function patch()
	local tool = equippedTool()
	if not tool then
		return
	end

	if state.infiniteAmmo and type(tool.Ammo) == "number" then
		tool.Ammo = 999
	end

	if state.noCooldown and type(tool.Cooldown) == "table" then
		tool.Cooldown = { 0, 0 }
	end

	if state.noRecoil and tool.Recoil then
		tool.Recoil.Fireport = 0
		tool.Recoil.Camera = 0
		tool.Recoil.Shake = 0
	end

	if state.noSpread and tool.Spread then
		tool.Spread.Min = 0
		tool.Spread.Max = 0
		tool.Spread.Inc = 0
	end
end

function Weapon.start()
	Services.RunService.Heartbeat:Connect(step)
	Services.RunService.Heartbeat:Connect(patch)
end

function Weapon.set(key, value)
	state[key] = value
end

function Weapon.get(key)
	return state[key]
end

return Weapon
