-- R51 Hub - visuals / ESP
-- Draws a Highlight over every live Damageable enemy plus an optional name and
-- distance tag. Uses the same registry aim uses, so what is drawn is what aim
-- can hit. All UI objects live under one folder and are cleaned up on disable.

local Services = require(script.Parent.services)
local Target = require(script.Parent.target)

local Visuals = {}

local state = {
	esp = false,
	espNames = true,
	espDistance = true,
	espRange = 500,
}

local folder
local tracked = {}

local function ensureFolder()
	if folder and folder.Parent then
		return folder
	end

	folder = Instance.new("Folder")
	folder.Name = "R51HubESP"
	folder.Parent = Services.LocalPlayer:WaitForChild("PlayerGui")
	return folder
end

local function makeEntry(model)
	local entry = tracked[model]
	if entry then
		return entry
	end

	entry = {}

	local highlight = Instance.new("Highlight")
	highlight.Name = "R51HubHL"
	highlight.FillColor = Color3.fromRGB(255, 70, 90)
	highlight.FillTransparency = 0.55
	highlight.OutlineColor = Color3.fromRGB(255, 220, 220)
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.Adornee = model
	highlight.Parent = folder
	entry.highlight = highlight

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "R51HubTag"
	billboard.Size = UDim2.fromOffset(200, 40)
	billboard.StudsOffset = Vector3.new(0, 3, 0)
	billboard.AlwaysOnTop = true
	billboard.Adornee = model:FindFirstChild("Head") or model.PrimaryPart or model
	billboard.Parent = folder
	entry.billboard = billboard

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 13
	label.TextColor3 = Color3.fromRGB(255, 220, 220)
	label.TextStrokeTransparency = 0.4
	label.Text = model.Name
	label.Parent = billboard
	entry.label = label

	tracked[model] = entry
	return entry
end

local function cleanup(model)
	local entry = tracked[model]
	if not entry then
		return
	end

	for _, instance in pairs(entry) do
		if typeof(instance) == "Instance" then
			instance:Destroy()
		end
	end

	tracked[model] = nil
end

local function step()
	if not state.esp then
		for model in pairs(tracked) do
			cleanup(model)
		end
		return
	end

	ensureFolder()

	local cameraPosition = Services.Camera.CFrame.Position
	local seen = {}

	for _, entity in ipairs(Target.getEnemies()) do
		local model = entity.Model
		if not model or not model.Parent then
			continue
		end
		if entity.IsAlive and not entity:IsAlive() then
			continue
		end

		local distance = (entity:GetPosition() - cameraPosition).Magnitude
		if distance > state.espRange then
			continue
		end

		seen[model] = true
		local entry = makeEntry(model)
		entry.highlight.Enabled = true
		entry.billboard.Enabled = state.espNames or state.espDistance

		if state.espNames and state.espDistance then
			entry.label.Text = string.format("%s  [%d]", model.Name, distance)
		elseif state.espNames then
			entry.label.Text = model.Name
		elseif state.espDistance then
			entry.label.Text = string.format("[%d]", distance)
		else
			entry.label.Text = ""
		end
	end

	for model in pairs(tracked) do
		if not seen[model] then
			cleanup(model)
		end
	end
end

function Visuals.start()
	Services.RunService.RenderStepped:Connect(step)
end

function Visuals.set(key, value)
	state[key] = value
end

function Visuals.get(key)
	return state[key]
end

return Visuals
