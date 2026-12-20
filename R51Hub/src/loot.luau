-- R51 Hub - loot
-- Loot is whatever the game tags "R51Grab". Auto-grab walks the tagged list,
-- finds the nearest item in range, points the camera at it (the game's own
-- grab assist does the rest) and fires the grab remote the client already uses.

local Services = require(script.Parent.services)

local Loot = {}

local state = {
	range = 12.5,
	assistDeg = 8,
	autoGrab = false,
	grabCooldown = 0.25,
}

local nextGrab = 0

local function grabbable(item)
	return item:IsA("Model")
		and item.PrimaryPart ~= nil
		and not item:GetAttribute("CarriedBy")
		and (item:GetAttribute("NoPickupUntil") or 0) <= workspace:GetServerTimeNow()
end

local function nearest()
	local origin = Services.Camera.CFrame.Position
	local best, bestDistance

	for _, item in ipairs(Services.CollectionService:GetTagged("R51Grab")) do
		if not grabbable(item) then
			continue
		end

		local distance = (item.PrimaryPart.Position - origin).Magnitude
		if distance > state.range then
			continue
		end
		if bestDistance and distance >= bestDistance then
			continue
		end

		best = item
		bestDistance = distance
	end

	return best
end

-- fire the same remote the game's Grab client uses: remote:FireServer(item)
local function grab(item)
	local character = Services.LocalPlayer.Character
	local pack = character and character:FindFirstChild("R51Pack")
	local remote = nil

	-- The grab remote lives under Road51.Remotes; resolve it defensively.
	local Road51 = Services.ReplicatedStorage:FindFirstChild("Road51")
	local Remotes = Road51 and Road51:FindFirstChild("Remotes")
	if Remotes then
		for _, child in ipairs(Remotes:GetChildren()) do
			if child:IsA("RemoteEvent") and string.find(string.lower(child.Name), "grab", 1, true) then
				remote = child
				break
			end
		end
	end

	if not remote then
		return false
	end

	local ok = pcall(function()
		remote:FireServer(item)
	end)

	return ok and (pack ~= nil)
end

function Loot.start()
	Services.RunService.Heartbeat:Connect(function()
		if not state.autoGrab then
			return
		end

		local now = os.clock()
		if now < nextGrab then
			return
		end

		local item = nearest()
		if not item then
			return
		end

		nextGrab = now + state.grabCooldown
		grab(item)
	end)
end

function Loot.set(key, value)
	state[key] = value
end

function Loot.get(key)
	return state[key]
end

return Loot
