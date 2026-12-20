-- R51 Hub - GUI
-- BeverlyLIB window: aim, weapon, movement, loot, player, world, visuals.
-- Every control writes straight into a feature module via module.set(key, value).

local Services = require(script.Parent.services)

local function build(Library)
	local Aim = require(script.Parent.aim)
	local Weapon = require(script.Parent.weapon)
	local UnlimitedAmmo = require(script.Parent.unlimitedammo)
	local Movement = require(script.Parent.movement)
	local Loot = require(script.Parent.loot)
	local Player = require(script.Parent.player)
	local World = require(script.Parent.world)
	local Visuals = require(script.Parent.visuals)
	local Config = require(script.Parent.Parent.config)

	Aim.start()
	Weapon.start()
	UnlimitedAmmo.start()
	Movement.start()
	Loot.start()
	Player.start()
	World.start()
	Visuals.start()

	local windowConfig = Config.window
	local Window = Library:CreateWindow({
		Title = windowConfig.Title,
		Version = windowConfig.Version,
		TabLayout = windowConfig.TabLayout,
		Footer = windowConfig.Footer,
		NotifySide = windowConfig.NotifySide,
		Username = windowConfig.Username,
	})

	local Options = Library.Options
	local Toggles = Library.Toggles

	local Combat = Window:AddCategory("Combat")
	local AimTab = Combat:AddTab("Aim", "crosshair")
	local WeaponsTab = Combat:AddTab("Weapons", "crosshair")

	local MovementCategory = Window:AddCategory("Movement")
	local MovementTab = MovementCategory:AddTab("Movement", "footprints")

	local WorldCategory = Window:AddCategory("World")
	local LootTab = WorldCategory:AddTab("Loot", "package")
	local VisualsTab = WorldCategory:AddTab("Visuals", "eye")
	local PlayerTab = WorldCategory:AddTab("Player", "user")
	local SettingsTab = Window:AddTab("Settings", "settings")

	-- Aim ------------------------------------------------------------------
	local AimBox = AimTab:AddGroupbox({ Side = "Left", Name = "Aiming", IconName = "crosshair" })

	AimBox:AddToggle("AimEnabled", { Text = "Aim Enabled", Default = false }):AddKeyPicker("AimKey", {
		Default = "Q",
		Mode = "Toggle",
		SyncToggleState = true,
		Text = "Aim",
	})

	AimBox:AddDropdown("AimMode", {
		Text = "Aim Mode",
		Values = { "Silent", "Camera" },
		Default = "Silent",
	})

	AimBox:AddDropdown("AimHitPart", {
		Text = "Hit Part",
		Values = { "Closest", "Head", "HumanoidRootPart", "Torso" },
		Default = "Closest",
	})

	AimBox:AddSlider("AimFov", {
		Text = "FOV",
		Default = 200,
		Min = 10,
		Max = 800,
		Rounding = 0,
	})

	AimBox:AddSlider("AimDistance", {
		Text = "Max Distance",
		Default = 100,
		Min = 10,
		Max = 1000,
		Rounding = 0,
		Suffix = " studs",
	})

	AimBox:AddSlider("AimSmoothing", {
		Text = "Smoothing",
		Default = 0.18,
		Min = 0,
		Max = 1,
		Rounding = 2,
		FormatDisplayValue = function(_, value)
			if value == 0 then
				return "Instant"
			end
			return string.format("%d%%", value * 100)
		end,
	})

	AimBox:AddToggle("AimWallCheck", { Text = "Wall Check", Default = true })
	AimBox:AddToggle("AimDrawFov", { Text = "Show FOV Circle", Default = false }):AddColorPicker("AimFovColor", {
		Default = Color3.fromRGB(232, 232, 236),
		Transparency = 0,
	})

	local AimLootBox = AimTab:AddGroupbox({ Side = "Right", Name = "Auto Aim", IconName = "crosshair" })
	AimLootBox:AddToggle("LootAim", { Text = "Loot Aim", Default = false })
	AimLootBox:AddToggle("MovementAim", { Text = "Movement Aim", Default = false })
	AimLootBox:AddSlider("LootAimRange", {
		Text = "Loot Range",
		Default = 12.5,
		Min = 4,
		Max = 60,
		Rounding = 1,
	})

	-- Weapons --------------------------------------------------------------
	local WeaponBox = WeaponsTab:AddGroupbox({ Side = "Left", Name = "Firing", IconName = "crosshair" })
	WeaponBox:AddToggle("AutoFire", { Text = "Auto Fire", Default = false })
	WeaponBox:AddSlider("FireCooldown", {
		Text = "Fire Delay",
		Default = 0.05,
		Min = 0.01,
		Max = 0.5,
		Rounding = 2,
	})

	local AmmoBox = WeaponsTab:AddGroupbox({ Side = "Right", Name = "Weapon Mods", IconName = "wrench" })
	AmmoBox:AddToggle("InfiniteAmmo", { Text = "Unlimited Ammo", Default = false })
	AmmoBox:AddToggle("NoRecoil", { Text = "No Recoil", Default = false })
	AmmoBox:AddToggle("NoSpread", { Text = "No Spread", Default = false })
	AmmoBox:AddToggle("NoCooldown", { Text = "No Cooldown (client)", Default = false })

	local KillBox = WeaponsTab:AddGroupbox({ Side = "Right", Name = "Instakill", IconName = "skull" })
	KillBox:AddToggle("Instakill", {
		Text = "Instakill (nearest)",
		Default = false,
		Tooltip = "TakeDamage(1e9) on the nearest enemy humanoid. Verified live against the game's own damage path.",
	})
	KillBox:AddSlider("InstakillRange", {
		Text = "Kill Range",
		Default = 120,
		Min = 10,
		Max = 1000,
		Rounding = 0,
		Suffix = " studs",
	})
	KillBox:AddButton("Kill All In Range", function()
		local character = Services.LocalPlayer.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not root then
			return
		end

		local TargetMod = require(script.Parent.target)
		local range = Options.InstakillRange and Options.InstakillRange.Value or 120
		local killed = TargetMod.killAll(root.Position, range)
		Library:Notify({
			Title = "Instakill",
			Description = ("Killed %d enemies"):format(killed),
			Time = 3,
		})
	end)

	-- Movement -------------------------------------------------------------
	local MoveBox = MovementTab:AddGroupbox({ Side = "Left", Name = "Speed", IconName = "footprints" })
	MoveBox:AddSlider("WalkSpeed", {
		Text = "Walk Speed",
		Default = 16,
		Min = 16,
		Max = 300,
		Rounding = 0,
	})
	MoveBox:AddSlider("JumpPower", {
		Text = "Jump Power",
		Default = 50,
		Min = 50,
		Max = 500,
		Rounding = 0,
	})
	MoveBox:AddToggle("EnableJump", { Text = "Apply Jump Power", Default = false })

	local MoveTricks = MovementTab:AddGroupbox({ Side = "Right", Name = "Tricks", IconName = "zap" })
	MoveTricks:AddToggle("InfiniteJump", { Text = "Infinite Jump", Default = false })
	MoveTricks:AddToggle("NoClip", { Text = "Noclip", Default = false })
	MoveTricks:AddToggle("Fly", { Text = "Fly", Default = false })
	MoveTricks:AddSlider("FlySpeed", {
		Text = "Fly Speed",
		Default = 60,
		Min = 10,
		Max = 400,
		Rounding = 0,
	})

	-- Loot -----------------------------------------------------------------
	local LootBox = LootTab:AddGroupbox({ Side = "Left", Name = "Looting", IconName = "package" })
	LootBox:AddToggle("AutoGrab", { Text = "Auto Grab", Default = false })
	LootBox:AddSlider("GrabCooldown", {
		Text = "Grab Delay",
		Default = 0.25,
		Min = 0.05,
		Max = 1,
		Rounding = 2,
	})

	-- Visuals --------------------------------------------------------------
	local EspBox = VisualsTab:AddGroupbox({ Side = "Left", Name = "ESP", IconName = "eye" })
	EspBox:AddToggle("Esp", { Text = "Enemy ESP", Default = false })
	EspBox:AddToggle("EspNames", { Text = "Names", Default = true })
	EspBox:AddToggle("EspDistance", { Text = "Distance", Default = true })
	EspBox:AddSlider("EspRange", {
		Text = "ESP Range",
		Default = 500,
		Min = 50,
		Max = 2000,
		Rounding = 0,
	})

	local WorldBox = VisualsTab:AddGroupbox({ Side = "Right", Name = "World", IconName = "sun" })
	WorldBox:AddToggle("Fullbright", { Text = "Fullbright", Default = false })
	WorldBox:AddToggle("NoFog", { Text = "No Fog", Default = false })

	-- Player ---------------------------------------------------------------
	local PlayerBox = PlayerTab:AddGroupbox({ Side = "Left", Name = "Character", IconName = "user" })
	PlayerBox:AddToggle("Heal", { Text = "Heal", Default = false })
	PlayerBox:AddToggle("Godmode", {
		Text = "Godmode (local)",
		Default = false,
		Tooltip = "Sets your humanoid health high locally. Server damage rules still apply.",
		Risky = true,
	})

	-- Settings -------------------------------------------------------------
	local SettingsBox = SettingsTab:AddGroupbox({ Side = "Left", Name = "Menu", IconName = "settings" })
	SettingsBox:AddDropdown("MenuTabLayout", {
		Text = "Tab Layout",
		Values = { "Top", "Side" },
		Default = Window:GetTabLayout(),
		Callback = function(value)
			Window:SetTabLayout(value)
		end,
	})
	SettingsBox:AddCheckbox("KeybindMenuOpen", {
		Text = "Open Keybind Menu",
		Default = Library.KeybindFrame.Visible,
		Callback = function(value)
			Library.KeybindFrame.Visible = value
		end,
	})
	SettingsBox:AddLabel("Menu bind"):AddKeyPicker("MenuKeybind", {
		Default = "RightShift",
		NoUI = true,
		Text = "Menu keybind",
	})
	SettingsBox:AddButton("Unload", function()
		Library:Unload()
	end)

	Library.ToggleKeybind = Options.MenuKeybind

	-- Bindings -------------------------------------------------------------
	Toggles.AimEnabled:OnChanged(function(value)
		Aim.set("enabled", value)
	end)
	Options.AimMode:OnChanged(function(value)
		Aim.set("mode", value)
	end)
	Options.AimHitPart:OnChanged(function(value)
		Aim.set("hitPart", value)
	end)
	Options.AimFov:OnChanged(function(value)
		Aim.set("fov", value)
	end)
	Options.AimDistance:OnChanged(function(value)
		Aim.set("maxDistance", value)
	end)
	Options.AimSmoothing:OnChanged(function(value)
		Aim.set("smoothing", value)
	end)
	Toggles.AimWallCheck:OnChanged(function(value)
		Aim.set("wallCheck", value)
	end)
	Toggles.AimDrawFov:OnChanged(function(value)
		Aim.set("drawFov", value)
	end)
	Options.AimFovColor:OnChanged(function(value)
		Aim.set("fovColor", value)
	end)
	Toggles.LootAim:OnChanged(function(value)
		Aim.set("lootEnabled", value)
	end)
	Toggles.MovementAim:OnChanged(function(value)
		Aim.set("movementAim", value)
	end)
	Options.LootAimRange:OnChanged(function(value)
		Loot.set("range", value)
	end)

	Toggles.AutoFire:OnChanged(function(value)
		Weapon.set("autoFire", value)
	end)
	Options.FireCooldown:OnChanged(function(value)
		Weapon.set("fireCooldown", value)
	end)
	Toggles.InfiniteAmmo:OnChanged(function(value)
		Weapon.set("infiniteAmmo", value)
		UnlimitedAmmo.set("enabled", value)
	end)
	Toggles.NoRecoil:OnChanged(function(value)
		Weapon.set("noRecoil", value)
	end)
	Toggles.NoSpread:OnChanged(function(value)
		Weapon.set("noSpread", value)
	end)
	Toggles.NoCooldown:OnChanged(function(value)
		Weapon.set("noCooldown", value)
	end)

	-- Instakill loop: nearest enemy inside range, killed through its humanoid.
	local TargetMod = require(script.Parent.target)
	local nextKill = 0

	Services.RunService.Heartbeat:Connect(function()
		if not Toggles.Instakill.Value then
			return
		end

		local now = os.clock()
		if now < nextKill then
			return
		end
		nextKill = now + 0.1

		local origin = Services.Camera.CFrame.Position
		local range = Options.InstakillRange.Value
		local entity = TargetMod.nearestEnemy(origin, range)
		if entity then
			TargetMod.kill(entity)
		end
	end)

	Options.WalkSpeed:OnChanged(function(value)
		Movement.set("walkSpeed", value)
	end)
	Options.JumpPower:OnChanged(function(value)
		Movement.set("jumpPower", value)
	end)
	Toggles.EnableJump:OnChanged(function(value)
		Movement.set("enableJump", value)
	end)
	Toggles.InfiniteJump:OnChanged(function(value)
		Movement.set("infiniteJump", value)
	end)
	Toggles.NoClip:OnChanged(function(value)
		Movement.set("noClip", value)
	end)
	Toggles.Fly:OnChanged(function(value)
		Movement.set("fly", value)
	end)
	Options.FlySpeed:OnChanged(function(value)
		Movement.set("flySpeed", value)
	end)

	Toggles.AutoGrab:OnChanged(function(value)
		Loot.set("autoGrab", value)
	end)
	Options.GrabCooldown:OnChanged(function(value)
		Loot.set("grabCooldown", value)
	end)

	Toggles.Esp:OnChanged(function(value)
		Visuals.set("esp", value)
	end)
	Toggles.EspNames:OnChanged(function(value)
		Visuals.set("espNames", value)
	end)
	Toggles.EspDistance:OnChanged(function(value)
		Visuals.set("espDistance", value)
	end)
	Options.EspRange:OnChanged(function(value)
		Visuals.set("espRange", value)
	end)
	Toggles.Fullbright:OnChanged(function(value)
		World.set("fullbright", value)
	end)
	Toggles.NoFog:OnChanged(function(value)
		World.set("noFog", value)
	end)

	Toggles.Heal:OnChanged(function(value)
		Player.set("healOn", value)
	end)
	Toggles.Godmode:OnChanged(function(value)
		Player.set("godmode", value)
	end)

	Library:Notify({
		Title = "R51 Hub loaded",
		Description = "Aim, loot, movement and visuals are on the rail.",
		Time = 4,
	})

	return Window
end

return build
