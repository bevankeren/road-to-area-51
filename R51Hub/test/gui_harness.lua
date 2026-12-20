-- Headless harness for the R51 Hub GUI.
-- Stubs BeverlyLIB just enough to load src/gui.luau outside Roblox and record
-- every control it creates. Real Library API shape from BeverlyLIB's Example.lua.
--
-- Run:  lua R51Hub/test/gui_harness.lua

local built = {}
local bindings = 0

local function makeOptions()
	local options = {}

	local mt = {
		__index = function(_, key)
			local cached = rawget(options, key)
			if cached then
				return cached
			end

			local option
			option = {
				Value = nil,
				OnChanged = function(_, callback)
					option._changed = callback
					bindings += 1
				end,
				SetText = function() end,
			}
			options[key] = option
			return option
		end,
	}

	return setmetatable(options, mt)
end

local Options = makeOptions()
local Toggles = makeOptions()

local groupbox

local chainable = function()
	return groupbox
end

groupbox = setmetatable({
	AddToggle = function(_, name)
		table.insert(built, { kind = "Toggle", name = name })
		return groupbox
	end,
	AddSlider = function(_, name)
		table.insert(built, { kind = "Slider", name = name })
		return groupbox
	end,
	AddDropdown = function(_, name)
		table.insert(built, { kind = "Dropdown", name = name })
		return groupbox
	end,
	AddCheckbox = function(_, name)
		table.insert(built, { kind = "Checkbox", name = name })
		return groupbox
	end,
	AddButton = function(_, name)
		table.insert(built, { kind = "Button", name = name })
		return groupbox
	end,
	AddLabel = function(_, name)
		table.insert(built, { kind = "Label", name = name })
		return groupbox
	end,
	AddDivider = function()
		return groupbox
	end,
	AddKeyPicker = function(_, name)
		table.insert(built, { kind = "KeyPicker", name = name })
		return groupbox
	end,
	AddColorPicker = function(_, name)
		table.insert(built, { kind = "ColorPicker", name = name })
		return groupbox
	end,
}, {
	__index = function()
		return chainable
	end,
})

local tab

tab = setmetatable({
	AddGroupbox = function(_, config)
		table.insert(built, { kind = "Groupbox", name = config.Name })
		return groupbox
	end,
	AddSubTab = function()
		return tab
	end,
}, {
	__index = function()
		return function()
			return tab
		end
	end,
})

local Window = setmetatable({
	AddCategory = function()
		return {
			AddTab = function()
				return tab
			end,
		}
	end,
	AddTab = function()
		return tab
	end,
	GetTabLayout = function()
		return "Top"
	end,
	SetTabLayout = function() end,
	Destroy = function() end,
}, {
	__index = function()
		return function() end
	end,
})

local Library = {
	CreateWindow = function()
		table.insert(built, { kind = "Window" })
		return Window
	end,
	Notify = function() end,
	OnUnload = function() end,
	Unload = function() end,
	Options = Options,
	Toggles = Toggles,
	KeybindFrame = { Visible = true },
}

return {
	Library = Library,
	built = built,
	bindings = function()
		return bindings
	end,
}
