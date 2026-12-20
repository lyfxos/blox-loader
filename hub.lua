--!nocheck
-- RealKid Hub - one script, pick the build, get its own keyless settings UI.
--
-- The picker is a launcher, not a settings screen: it seeds that build's
-- default config table (so the hub opens with sane values and no key prompt),
-- then hands off to the universal keyless shim which answers the shared key
-- server for whichever sibling was chosen. After that, the build's own UI
-- draws its settings.

local SHIM_URLS = {
	"https://raw.githubusercontent.com/lyfxos/blox-loader/main/universal.lua",
	"https://cdn.jsdelivr.net/gh/lyfxos/blox-loader@main/universal.lua",
}

local env = _G
if type(getgenv) == "function" then
	local ok, g = pcall(getgenv)
	if ok and type(g) == "table" then env = g end
end

local BUILD_LIST = {
	{ id = "main",          label = "Blox Fruits",         hint = "main hub" },
	{ id = "egg",           label = "RealKid Egg",         hint = "egg island" },
	{ id = "kaitundungeon", label = "Kaitun Dungeon",      hint = "dungeon raid" },
	{ id = "kaitunv4",      label = "KaiTun V4",           hint = "race v4" },
	{ id = "kaitunlevi",    label = "Kaitun Leviathan",    hint = "leviathan" },
	{ id = "kaitunmax",     label = "Kaitun Max",          hint = "max" },
	{ id = "hop",           label = "RealKid Hop",         hint = "fruit hop" },
	{ id = "halloween",     label = "Halloween",           hint = "event" },
	{ id = "anhdomixi",     label = "Anh Do Mixi",         hint = "sibling" },
}

-- ------------------------------------------------------------ config seeds
-- Filled only when the field is absent, so a config the player already tuned
-- survives the relaunch.
local function fill(dst, defaults)
	if type(dst) ~= "table" then return defaults end
	for k, v in pairs(defaults) do
		if dst[k] == nil then dst[k] = v end
	end
	return dst
end

local PRESETS = {
	kaitundungeon = function()
		env.Config = fill(env.Config, {
			Key = "",
			MainAccount = "",
			Difficulty = "Normal",
			MinPlayers = 2,
			Team = "Pirates",
			Tool = "Melee",
			CardPriority = { "Lifesteal", "HYPER!" },
		})
	end,
	kaitunv4 = function()
		env.config = fill(env.config, {
			Key = "",
			Language = "vi",
			Enabled = true,
			["Auto Load"] = true,
			FPS = 60,
			TweenSpeed = 200,
			Team = "Marines",
			AutoTrial = true,
			AutoUpgradeRace = true,
			HelpGhoulV3 = false,
			Main = { Account = { "" }, Tier = 6, Gear = "A-B-A" },
			Help = { Account = { "", "" }, Reset = true },
			Fruit = { Random = false, Store = false },
			Webhook = { Enabled = false, Url = "", PingMode = "Không ping", UserId = "" },
			trainingAreas = "Bone",
			HopNear = false,
			HopFullMoon = true,
		})
	end,
	kaitunlevi = function()
		env.Configs = fill(env.Configs, {
			Key = "",
			Quest = {
				["Evo Race V1"] = true,
				["Evo Race V2"] = true,
				["RGB Haki"] = true,
				["Pull Lerver"] = true,
			},
			GetMelee = true,
			Sword = {
				"Dual-Headed Blade", "Smoke Admiral", "Wardens Sword", "Cutlass", "Katana",
				"Dual Katana", "Triple Katana", "Iron Mace", "Saber", "Pole (1st Form)",
				"Gravity Blade", "Longsword", "Rengoku", "Midnight Blade", "Soul Cane",
				"Bisento", "Yama", "Tushita", "Cursed Dual Katana",
			},
			Gun = {
				"Skull Guitar", "Kabucha", "Venom Bow", "Musket", "Flintlock",
				"Refined Slingshot", "Magma Blaster", "Dual Flintlock", "Cannon",
				"Bizarre Revolver", "Bazooka",
			},
			["Auto Active Race V4"] = true,
			["FPS Limit"] = 60,
			["Auto Load"] = true,
			["Boost FPS"] = true,
			["Hop Fruits"] = true,
			["Hop Near"] = { Enabled = false, Distance = 500 },
			["Webhook"] = { URL = "", Interval = 300 },
		})
	end,
	kaitunmax = function()
		if env.Key == nil then env.Key = "" end
	end,
	hop = function()
		if env.Key == nil then env.Key = "" end
	end,
	main = function()
		if env.Key == nil then env.Key = "" end
	end,
}

-- ------------------------------------------------------------------- shim
local function getShim()
	if type(env.__rk21) == "table" and type(env.__rk21.run) == "function" then
		return env.__rk21
	end
	if env.__rk21_auto == nil then env.__rk21_auto = {} end
	for _, url in ipairs(SHIM_URLS) do
		local ok, src = pcall(function() return game:HttpGet(url) end)
		if ok and type(src) == "string" and #src > 100 then
			local fn = loadstring(src)
			if type(fn) == "function" then
				local ran, err = pcall(fn)
				if ran and type(env.__rk21) == "table" then return env.__rk21 end
				warn("[rk-hub] shim load error: " .. tostring(err))
			end
		end
	end
	return nil
end

local function launch(build)
	local shim = getShim()
	if not shim then
		warn("[rk-hub] shim unreachable - cannot start " .. tostring(build.id))
		return false
	end
	local seed = PRESETS[build.id]
	if seed then pcall(seed) end
	local ok = shim.run(build.id)
	print("[rk-hub] launch " .. build.id .. " ok=" .. tostring(ok))
	return ok
end

env.RealKidHub = { launch = launch, builds = BUILD_LIST }

-- -------------------------------------------------------------------- ui
if type(env.__rk_hub_menu) == "function" then pcall(env.__rk_hub_menu) end

local function buildMenu()
	local Players = game:GetService("Players")
	local okC, cg = pcall(function() return game:GetService("CoreGui") end)
	local parent = okC and cg or Players.LocalPlayer:WaitForChild("PlayerGui", 5)
	if not parent then return end

	local gui = Instance.new("ScreenGui")
	gui.Name = "RealKidHubPicker"
	gui.ResetOnSpawn = false
	if okC and cg then gui.Parent = cg else gui.Parent = parent end

	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(0, 320, 0, 62 + #BUILD_LIST * 44)
	frame.Position = UDim2.new(0.5, -160, 0.5, -frame.Size.Y.Offset / 2)
	frame.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
	frame.BackgroundTransparency = 0.06
	frame.BorderSizePixel = 0
	frame.Active = true
	frame.Draggable = true
	frame.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = frame

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -48, 0, 44)
	title.Position = UDim2.new(0, 16, 0, 8)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBold
	title.TextSize = 20
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextColor3 = Color3.fromRGB(240, 244, 255)
	title.Text = "REALKID HUB"
	title.Parent = frame

	local sub = Instance.new("TextLabel")
	sub.Size = UDim2.new(1, -48, 0, 16)
	sub.Position = UDim2.new(0, 16, 0, 44)
	sub.BackgroundTransparency = 1
	sub.Font = Enum.Font.Gotham
	sub.TextSize = 12
	sub.TextXAlignment = Enum.TextXAlignment.Left
	sub.TextColor3 = Color3.fromRGB(140, 160, 200)
	sub.Text = "chọn bản - keyless, không cần key"
	sub.Parent = frame

	local close = Instance.new("TextButton")
	close.Size = UDim2.new(0, 28, 0, 28)
	close.Position = UDim2.new(1, -40, 0, 12)
	close.BackgroundColor3 = Color3.fromRGB(34, 38, 52)
	close.BorderSizePixel = 0
	close.Font = Enum.Font.GothamBold
	close.TextSize = 16
	close.TextColor3 = Color3.fromRGB(220, 228, 244)
	close.Text = "x"
	close.Parent = frame
	local cc = Instance.new("UICorner")
	cc.CornerRadius = UDim.new(0, 8)
	cc.Parent = close

	local scope = { destroyed = false }
	local function kill()
		if scope.destroyed then return end
		scope.destroyed = true
		gui:Destroy()
	end
	env.__rk_hub_menu = kill
	close.MouseButton1Click:Connect(kill)

	for i, build in ipairs(BUILD_LIST) do
		local row = Instance.new("TextButton")
		row.Size = UDim2.new(1, -32, 0, 38)
		row.Position = UDim2.new(0, 16, 0, 66 + (i - 1) * 44)
		row.BackgroundColor3 = Color3.fromRGB(28, 32, 44)
		row.BorderSizePixel = 0
		row.AutoButtonColor = true
		row.Text = ""
		row.Parent = frame
		local rc = Instance.new("UICorner")
		rc.CornerRadius = UDim.new(0, 8)
		rc.Parent = row

		local name = Instance.new("TextLabel")
		name.Size = UDim2.new(0.7, 0, 1, 0)
		name.Position = UDim2.new(0, 12, 0, 0)
		name.BackgroundTransparency = 1
		name.Font = Enum.Font.GothamMedium
		name.TextSize = 14
		name.TextXAlignment = Enum.TextXAlignment.Left
		name.TextColor3 = Color3.fromRGB(232, 238, 250)
		name.Text = build.label
		name.Parent = row

		local hint = Instance.new("TextLabel")
		hint.Size = UDim2.new(0.3, 0, 1, 0)
		hint.Position = UDim2.new(0.7, -12, 0, 0)
		hint.BackgroundTransparency = 1
		hint.Font = Enum.Font.Gotham
		hint.TextSize = 11
		hint.TextXAlignment = Enum.TextXAlignment.Right
		hint.TextColor3 = Color3.fromRGB(120, 140, 178)
		hint.Text = build.hint
		hint.Parent = row

		row.MouseButton1Click:Connect(function()
			kill()
			launch(build)
		end)
	end
end

task.spawn(function()
	local ok, err = pcall(buildMenu)
	if not ok then warn("[rk-hub] menu error: " .. tostring(err)) end
end)
