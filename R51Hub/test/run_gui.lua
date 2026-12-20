-- Runs the real src/gui.luau against the BeverlyLIB stub and reports what it
-- built. gui.luau does `require(script.Parent.services)` inside build(), so
-- `script` is faked with just that one path - the point is exercising the GUI
-- wiring, not booting the feature loops.
--
-- Run:  luau R51Hub/test/run_gui.lua

local fakeScript = {
	Parent = {
		services = {},
		Parent = {
			config = {
				window = {
					Title = "test",
					Version = "1",
					TabLayout = "Top",
					Footer = "",
					NotifySide = "Right",
					Username = false,
				},
			},
		},
	},
}

-- gui.luau is a module that indexes `script`, so load its source with a
-- faked `script` in the environment instead of requiring it directly.
-- The Luau CLI has no io library, so the source is embedded by the shell.
local source = GUI_SOURCE
assert(source, "GUI_SOURCE missing - run through test/run_gui.ps1")

local __SETS = {}

local env = setmetatable({
	script = fakeScript,
	require = function(target)
		if type(target) == "string" then
			return require(target)
		end
		-- script.Parent.services in the fake tree
		if target == fakeScript.Parent.services then
			return {
				LocalPlayer = {
					Character = nil,
					FindFirstChildOfClass = function()
						return nil
					end,
				},
				Camera = { CFrame = { Position = { Magnitude = 0 } }, ViewportSize = { X = 800, Y = 600 } },
				RunService = {
					Heartbeat = {
						Connect = function()
							return {}
						end,
					},
					RenderStepped = {
						Connect = function()
							return {}
						end,
					},
				},
				CollectionService = {
					GetTagged = function()
						return {}
					end,
				},
				ReplicatedStorage = {
					FindFirstChild = function()
						return nil
					end,
				},
				UserInputService = {
					IsKeyDown = function()
						return false
					end,
				},
				Lighting = {},
			}
		end
		-- script.Parent.Parent.config in the fake tree
		if target == fakeScript.Parent.Parent.config then
			return target
		end
		-- feature modules (src/aim, src/target, ...): record set() calls
		return {
			start = function() end,
			set = function(key)
				__SETS[#__SETS + 1] = key
			end,
			get = function() end,
			kill = function()
				return true
			end,
			killAll = function()
				return 1
			end,
			nearestEnemy = function()
				return nil
			end,
		}
	end,
	print = print,
	error = error,
	pcall = pcall,
	math = math,
	table = table,
	string = string,
	tostring = tostring,
	typeof = typeof,
	Instance = {
		new = function()
			return {}
		end,
	},
	Color3 = {
		fromRGB = function(r, g, b)
			return { r, g, b }
		end,
	},
	UDim2 = {
		fromOffset = function()
			return {}
		end,
		fromScale = function()
			return {}
		end,
	},
	Enum = {
		Font = { GothamBold = 1 },
		HighlightDepthMode = { AlwaysOnTop = 1 },
	},
	Vector2 = {
		new = function()
			return {}
		end,
	},
	Vector3 = {
		new = function()
			return {}
		end,
	},
	workspace = {},
}, { __index = _G })

local chunk = assert(loadstring(source, "src/gui.luau"))
setfenv(chunk, env)
local build = chunk()

local ok, err = pcall(build, harness.Library)

local windowCount, groupboxCount, controlCount = 0, 0, 0
for _, item in ipairs(harness.built) do
	if item.kind == "Window" then
		windowCount += 1
	elseif item.kind == "Groupbox" then
		groupboxCount += 1
	else
		controlCount += 1
	end
end

print(
	("window=%d groupboxes=%d controls=%d bindings=%d"):format(
		windowCount,
		groupboxCount,
		controlCount,
		harness.bindings()
	)
)

if not ok then
	print("FAILED: " .. tostring(err))
	error(err)
end

-- Spot-check the controls the objective asked for.
local wanted = {
	"Instakill",
	"InstakillRange",
	"AutoGrab",
	"Esp",
	"AimEnabled",
	"AimMode",
	"AutoFire",
	"WalkSpeed",
	"NoClip",
	"Fly",
	"Godmode",
}
local names = {}
for _, item in ipairs(harness.built) do
	if type(item.name) == "string" then
		names[item.name] = true
	end
end

local missing = {}
for _, name in ipairs(wanted) do
	if not names[name] then
		table.insert(missing, name)
	end
end

if #missing > 0 then
	print("MISSING CONTROLS: " .. table.concat(missing, ", "))
else
	print("all requested controls present")
end
