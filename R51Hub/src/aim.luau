-- R51 Hub - aim
-- Silent aim / aimbot / loot aim / movement aim.
-- Every frame: pick a target from the game's Damageable registry,
-- resolve its hit point, then move the camera CFrame onto it.
-- The gun's own raycast reads workspace.CurrentCamera, so moving the
-- camera moves every shot without touching any remote.

local Services = require(script.Parent.services)
local Target = require(script.Parent.target)

local Aim = {}

local state = {
	enabled = false,
	lootEnabled = false,
	movementAim = false,
	mode = "Silent",
	hitPart = "Closest",
	fov = 200,
	maxDistance = 100,
	smoothing = 0.18,
	wallCheck = true,
	drawFov = false,
	fovColor = Color3.fromRGB(232, 232, 236),
}

local fovCircle

local function drawFovCircle()
	if fovCircle then
		fovCircle.Visible = state.drawFov and state.enabled
		fovCircle.Position = UDim2.fromOffset(Services.Camera.ViewportSize.X / 2, Services.Camera.ViewportSize.Y / 2)
		fovCircle.Size = UDim2.fromOffset(state.fov, state.fov)
		fovCircle.ImageColor3 = state.fovColor
	end
end

local function ensureFovCircle()
	if fovCircle then
		return
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "R51Fov"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.Parent = Services.LocalPlayer:WaitForChild("PlayerGui")

	local image = Instance.new("ImageLabel")
	image.Name = "Fov"
	image.BackgroundTransparency = 1
	image.Image = "rbxasset://textures/ui/GuiImagePlaceholder.png"
	image.ImageTransparency = 0.5
	image.Size = UDim2.fromOffset(200, 200)
	image.AnchorPoint = Vector2.new(0.5, 0.5)
	image.Position = UDim2.fromScale(0.5, 0.5)
	image.Parent = gui

	fovCircle = image
end

local function wallBlocked(origin, point)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {
		Services.LocalPlayer.Character or Services.Camera,
		Services.Camera,
	}

	local hit = workspace:Raycast(origin, point - origin, params)
	return hit ~= nil
end

local function resolveTarget()
	local camera = Services.Camera
	local origin = camera.CFrame.Position
	local look = camera.CFrame.LookVector

	local best, bestScore
	local halfFov = math.cos(math.rad(state.fov / 2))

	for _, entity in ipairs(Target.getEnemies()) do
		local model = entity.Model
		if not model or not model.Parent then
			continue
		end
		if entity.IsAlive and not entity:IsAlive() then
			continue
		end

		local point = Target.hitPoint(entity, origin, state.hitPart, 10)
		if not point then
			continue
		end

		local offset = point.Position - origin
		local distance = offset.Magnitude
		if distance > state.maxDistance or distance < 0.1 then
			continue
		end

		local dot = offset.Unit:Dot(look)
		if dot < halfFov then
			continue
		end
		if state.wallCheck and wallBlocked(origin, point.Position) then
			continue
		end

		local score = dot * 1000 - distance
		if not bestScore or score > bestScore then
			best = point
			bestScore = score
		end
	end

	return best
end

-- Loot aim: move the camera onto the nearest tagged R51Grab item, which the
-- game's own grab assist (Grab.ASSIST_DEG) then picks up for us.
local function resolveLoot()
	local origin = Services.Camera.CFrame.Position
	local best, bestDistance

	for _, item in ipairs(Services.CollectionService:GetTagged("R51Grab")) do
		if not item:IsA("Model") or not item.PrimaryPart then
			continue
		end
		if item:GetAttribute("CarriedBy") then
			continue
		end
		if (item:GetAttribute("NoPickupUntil") or 0) > workspace:GetServerTimeNow() then
			continue
		end

		local distance = (item.PrimaryPart.Position - origin).Magnitude
		if distance > state.maxDistance then
			continue
		end
		if bestDistance and distance >= bestDistance then
			continue
		end

		best = item.PrimaryPart
		bestDistance = distance
	end

	return best
end

local function resolveMovement()
	local character = Services.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		return nil
	end

	local velocity = root.AssemblyLinearVelocity
	if velocity.Magnitude < 2 then
		return nil
	end

	return root.Position + velocity.Unit * 50
end

local function step()
	if not state.enabled and not state.lootEnabled and not state.movementAim then
		drawFovCircle()
		return
	end

	local camera = Services.Camera
	local point

	if state.lootEnabled then
		point = resolveLoot()
	elseif state.movementAim then
		point = resolveMovement()
	else
		point = resolveTarget()
	end

	if point then
		local goal = CFrame.lookAt(camera.CFrame.Position, point.Position)
		if state.smoothing and state.smoothing > 0 then
			camera.CFrame = camera.CFrame:Lerp(goal, math.clamp(state.smoothing, 0, 1))
		else
			camera.CFrame = goal
		end
	end

	drawFovCircle()
end

function Aim.start()
	ensureFovCircle()
	Services.RunService.RenderStepped:Connect(step)
end

function Aim.set(key, value)
	state[key] = value
end

function Aim.get(key)
	return state[key]
end

return Aim
