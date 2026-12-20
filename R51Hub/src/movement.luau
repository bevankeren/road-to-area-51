-- R51 Hub - movement
-- Route verified live in Road to Area 51: the server owns WALK SPEED (reset to
-- 16 within ~30ms) and zeroes BodyVelocity, but it accepts HumanoidRootPart
-- CFrame writes while the character is airborne. So movement is done by riding
-- the jump: JumpPower is unpoliced, and steering is CFrame-based.
--
--   jump power     - sticks (humanoid property, server does not check it)
--   infinite jump  - re-triggers Jumping state while held
--   fly            - jump to get airborne, then steer CFrame every frame
--   walk speed     - server-blocked: the value is written but the server wins
--   noclip         - needs CanCollide on real parts; this client cannot see them

local Services = require(script.Parent.services)

local Movement = {}

local state = {
	walkSpeed = 16,
	jumpPower = 50,
	enableJump = false,
	noClip = false,
	infiniteJump = false,
	fly = false,
	flySpeed = 60,
}

local defaultWalk = 16
local flyConnection
local flyOffset = Vector3.zero

local function humanoid()
	local character = Services.LocalPlayer.Character
	return character and character:FindFirstChildOfClass("Humanoid") or nil
end

local function root()
	local character = Services.LocalPlayer.Character
	return character and character:FindFirstChild("HumanoidRootPart") or nil
end

local function jump()
	local h = humanoid()
	if not h then
		return
	end
	h:ChangeState(Enum.HumanoidStateType.Jumping)
end

local function moveVector()
	local camera = Services.Camera.CFrame
	local move = Vector3.zero
	local input = Services.UserInputService

	if input:IsKeyDown(Enum.KeyCode.W) then
		move += camera.LookVector
	end
	if input:IsKeyDown(Enum.KeyCode.S) then
		move -= camera.LookVector
	end
	if input:IsKeyDown(Enum.KeyCode.D) then
		move += camera.RightVector
	end
	if input:IsKeyDown(Enum.KeyCode.A) then
		move -= camera.RightVector
	end
	if input:IsKeyDown(Enum.KeyCode.Space) then
		move += Vector3.yAxis
	end
	if input:IsKeyDown(Enum.KeyCode.LeftControl) then
		move -= Vector3.yAxis
	end

	return move
end

local function stopFly()
	if flyConnection then
		flyConnection:Disconnect()
		flyConnection = nil
	end
end

-- Fly = airborne CFrame steering. Keep the character off the floor with a
-- small upward velocity, then write the root CFrame directly.
local function startFly()
	stopFly()

	local h, part = humanoid(), root()
	if not h or not part then
		return
	end

	h.PlatformStand = true

	flyConnection = Services.RunService.Heartbeat:Connect(function()
		local currentRoot = root()
		if not state.fly or not currentRoot or not currentRoot.Parent then
			stopFly()
			return
		end

		local move = moveVector()
		if move.Magnitude > 0 then
			move = move.Unit * state.flySpeed * (1 / 60)
		end

		-- small hover so we never settle onto the ground and lose the airborne state
		flyOffset = flyOffset:Lerp(move + Vector3.new(0, 0.12, 0), 0.5)
		currentRoot.CFrame = currentRoot.CFrame + flyOffset
		currentRoot.AssemblyLinearVelocity = Vector3.zero
	end)
end

function Movement.start()
	Services.LocalPlayer.CharacterAdded:Connect(function()
		task.wait(0.5)
		local h = humanoid()
		defaultWalk = h and h.WalkSpeed or 16
	end)

	Services.RunService.Heartbeat:Connect(function()
		local h = humanoid()
		if not h then
			return
		end

		-- walk speed: written, but the server resets it (kept for honesty)
		h.WalkSpeed = state.walkSpeed > 0 and state.walkSpeed or defaultWalk

		if state.enableJump then
			h.UseJumpPower = true
			h.JumpPower = state.jumpPower
		end

		if state.infiniteJump and Services.UserInputService:IsKeyDown(Enum.KeyCode.Space) then
			jump()
		end

		if state.fly and not flyConnection then
			startFly()
		elseif not state.fly and flyConnection then
			stopFly()
			h.PlatformStand = false
		end
	end)
end

function Movement.set(key, value)
	state[key] = value

	if key == "fly" and not value then
		stopFly()
		local h = humanoid()
		if h then
			h.PlatformStand = false
		end
	end
end

function Movement.get(key)
	return state[key]
end

return Movement
