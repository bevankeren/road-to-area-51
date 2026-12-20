-- R51 Hub - entry point
-- Road to Area 51 (place 115862955981341)
-- Loads BeverlyLIB, builds the window, wires every module.
--
-- Usage: paste into an executor and run, or execfile this file after
-- dropping the R51Hub folder into workspace/ReplicatedStorage.

local Config = require(script.Parent.config)

local Library

local function loadLibrary()
	local url = Config.libraryUrl

	local globals = getgenv and getgenv() or getfenv()

	if globals.isfile and globals.readfile and globals.isfile("R51Hub/Library.lua") then
		local source = globals.readfile("R51Hub/Library.lua")
		return loadstring(source)()
	end

	if globals.httpget then
		local source = globals.httpget(url)
		if globals.writefile then
			globals.writefile("R51Hub/Library.lua", source)
		end
		return loadstring(source)()
	end

	local ok, source = pcall(game.HttpGet, game, url)

	if not ok or type(source) ~= "string" then
		ok, source = pcall(function()
			return game:HttpGet(url)
		end)
	end

	if ok and type(source) == "string" then
		return loadstring(source)()
	end

	error("R51 Hub: no way to load BeverlyLIB (no httpget / game:HttpGet)")
end

local function main()
	Library = loadLibrary()

	local build = require(script.Parent.src.gui)
	local Window = build(Library)

	Library:OnUnload(function()
		if Window then
			Window:Destroy()
		end
	end)

	return Library
end

return main()
