-- R51 Hub - standalone loader
-- Loads the hub from the GitHub repo with a single loadstring when the folder
-- is not on disk:
--
--   loadstring(game:HttpGet("https://raw.githubusercontent.com/bevankeren/road-to-area-51/main/R51Hub/loader.luau"))()
--
-- Each module is fetched from the repo and every `script.Parent.x` require is
-- resolved against a faked instance tree, so the modules run unmodified.
--
-- Note: a raw.githubusercontent.com branch URL can serve a stale cached copy
-- for a few minutes after a push. If a tab comes up empty, pin the commit:
--   https://raw.githubusercontent.com/bevankeren/road-to-area-51/<sha>/R51Hub/loader.luau

local BASE = "https://raw.githubusercontent.com/bevankeren/road-to-area-51/main/R51Hub/"

local FILES = {
	config = "config.luam",
	["src.services"] = "src/services.luau",
	["src.target"] = "src/target.luau",
	["src.aim"] = "src/aim.luau",
	["src.weapon"] = "src/weapon.luau",
	["src.unlimitedammo"] = "src/unlimitedammo.luau",
	["src.movement"] = "src/movement.luau",
	["src.loot"] = "src/loot.luau",
	["src.player"] = "src/player.luau",
	["src.world"] = "src/world.luau",
	["src.visuals"] = "src/visuals.luau",
	["src.gui"] = "src/gui.luau",
}

local fetched = {}

local function get(url)
	if fetched[url] then
		return fetched[url]
	end

	local ok, source = pcall(function()
		return game:HttpGet(BASE .. url)
	end)

	if not ok or type(source) ~= "string" then
		error("R51 loader: failed to fetch " .. url .. ": " .. tostring(source))
	end

	fetched[url] = source
	return source
end

local cache = {}

-- Faked instance node: any indexed child is created on demand, like a real
-- instance tree, and `Parent` links back up. This is what makes
-- `script.Parent.services` resolve to a node instead of nil.
local function node(name, parent)
	local n = { Name = name, children = {} }
	rawset(n, "parent", parent)
	return setmetatable(n, {
		__index = function(self, key)
			if key == "Parent" then
				return rawget(self, "parent")
			end
			local existing = rawget(self, "children")[key]
			if existing then
				return existing
			end
			local created = node(key, self)
			rawget(self, "children")[key] = created
			return created
		end,
	})
end

local root = node("R51Hub")

-- The module path "src.gui" maps to R51Hub.src.gui
local function pathNode(path)
	local current = root
	for part in string.gmatch(path, "[^%.]+") do
		current = current[part]
	end
	return current
end

local function requireModule(path)
	if cache[path] then
		return cache[path]
	end

	local fileName = FILES[path]
	if not fileName then
		error("R51 loader: unknown module " .. path)
	end

	local source = get(fileName)
	local fn, compileErr = loadstring(source, "R51Hub/" .. fileName)
	if not fn then
		error("R51 loader: compile failed for " .. path .. ": " .. tostring(compileErr))
	end

	-- build an env where `script` points at this module's fake node
	local scriptNode = pathNode(path)
	local env = setmetatable({
		script = scriptNode,
		-- the executor injects these globals per script; a raw loadstring env
		-- only inherits _G, so provide them explicitly
		game = game,
		workspace = workspace,
		Enum = Enum,
		Instance = Instance,
		Vector2 = Vector2,
		Vector3 = Vector3,
		CFrame = CFrame,
		Color3 = Color3,
		UDim2 = UDim2,
		UDim = UDim,
		RaycastParams = RaycastParams,
		OverlapParams = OverlapParams,
		BrickColor = BrickColor,
		NumberRange = NumberRange,
		NumberSequence = NumberSequence,
		ColorSequence = ColorSequence,
		ColorSequenceKeypoint = ColorSequenceKeypoint,
		NumberSequenceKeypoint = NumberSequenceKeypoint,
		Rect = Rect,
		TweenInfo = TweenInfo,
		DateTime = DateTime,
		Font = Font,
		Random = Random,
		PhysicalProperties = PhysicalProperties,
		Faces = Faces,
		Axes = Axes,
		Ray = Ray,
		Region3 = Region3,
		Region3int16 = Region3int16,
		Vector3int16 = Vector3int16,
		Vector2int16 = Vector2int16,
		-- pure-Lua stdlib is not inherited by a fresh env either
		string = string,
		table = table,
		math = math,
		os = os,
		task = task,
		coroutine = coroutine,
		utf8 = utf8,
		bit32 = bit32,
		buffer = buffer,
		debug = debug,
		typeof = typeof,
		tick = tick,
		time = time,
		wait = wait,
		delay = delay,
		spawn = spawn,
		warn = warn,
		select = select,
		tonumber = tonumber,
		unpack = unpack,
		newproxy = newproxy,
		require = function(target)
			if type(target) ~= "table" then
				return require(target)
			end
			local parts = {}
			local n = target
			while n and n.Name ~= "R51Hub" do
				table.insert(parts, 1, n.Name)
				n = n.Parent
			end
			local path = table.concat(parts, ".")
			if FILES[path] then
				return requireModule(path)
			end
			error("R51 loader: unknown module path " .. path)
		end,
	}, { __index = _G })

	setfenv(fn, env)
	local result = fn()
	cache[path] = result
	return result
end

local Config = requireModule("config")

-- Re-exec safety: tear down the previous instance so repeated execs do not
-- stack windows (each load used to leave another ObsidianOverlay behind).
local previous = getgenv and getgenv().R51Library
if previous then
	pcall(function()
		if previous.Unload then
			previous:Unload()
		end
	end)
	getgenv().R51Library = nil
end

local Library = loadstring(game:HttpGet(Config.libraryUrl))()

local build = requireModule("src.gui")
local Window = build(Library)

Library:OnUnload(function()
	if Window then
		Window:Destroy()
	end
end)

getgenv().R51Library = Library
return Library
