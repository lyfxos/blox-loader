--!nocheck
-- RealKid sub loader - pick a sibling, edit its loader config, run it keyless.
-- BloxFruits (main) is Loader_Main.lua; it is not in this list.

local REPO_RAW = "https://raw.githubusercontent.com/lyfxos/blox-loader/main/"
local REPO_JSD = "https://cdn.jsdelivr.net/gh/lyfxos/blox-loader@main/"
local cfgURLs = { REPO_RAW .. "cfg.lua", REPO_JSD .. "cfg.lua" }
local shimURLs = { REPO_RAW .. "universal.lua", REPO_JSD .. "universal.lua" }

local env = _G
if type(getgenv) == "function" then
	local ok, g = pcall(getgenv)
	if ok and type(g) == "table" then env = g end
end

local function fetchAny(urls)
	for _, url in ipairs(urls) do
		local ok, src = pcall(function() return game:HttpGet(url) end)
		if ok and type(src) == "string" and #src > 100 then return src end
	end
	return nil
end

local function ensureConfigUI()
	if type(env.rkcfg_open) == "function" then return true end
	local src = fetchAny(cfgURLs)
	if not src then return false end
	local fn = loadstring(src)
	if type(fn) ~= "function" then return false end
	local ok = pcall(fn)
	return ok and type(env.rkcfg_open) == "function"
end

local function getShim()
	if type(env.__rk21) == "table" and type(env.__rk21.run) == "function" then
		return env.__rk21
	end
	if env.__rk21_auto == nil then env.__rk21_auto = {} end
	local src = fetchAny(shimURLs)
	if not src then return nil end
	local fn = loadstring(src)
	if type(fn) ~= "function" then return nil end
	local ok, err = pcall(fn)
	if not ok then warn("[rk-sub] shim load error: " .. tostring(err)) end
	if type(env.__rk21) == "table" then return env.__rk21 end
	return nil
end

-- ---------------------------------------------------------------- builds
-- Loader-side config only. Key-only builds (Kaitun Max, RealKid Hop) carry
-- no loader config: they launch straight with nothing touched.
local BUILDS = {
	{ id = "kaitundungeon", label = "Kaitun Dungeon", hint = "dungeon" },
	{ id = "kaitunv4",      label = "KaiTun V4",      hint = "race v4" },
	{ id = "kaitunlevi",    label = "Kaitun Leviathan", hint = "leviathan" },
	{ id = "kaitunmax",     label = "Kaitun Max",     hint = "max" },
	{ id = "hop",           label = "RealKid Hop",    hint = "fruit hop" },
}
local BUILD_BY_ID = {}
for _, b in ipairs(BUILDS) do BUILD_BY_ID[b.id] = b end

-- ------------------------------------------------------------ config seeds
local function fill(dst, defaults)
	if type(dst) ~= "table" then return defaults end
	for k, v in pairs(defaults) do
		if dst[k] == nil then dst[k] = v end
	end
	return dst
end

local LEVI_SWORDS = {
	"Dual-Headed Blade", "Smoke Admiral", "Wardens Sword", "Cutlass", "Katana",
	"Dual Katana", "Triple Katana", "Iron Mace", "Saber", "Pole (1st Form)",
	"Gravity Blade", "Longsword", "Rengoku", "Midnight Blade", "Soul Cane",
	"Bisento", "Yama", "Tushita", "Cursed Dual Katana",
}
local LEVI_GUNS = {
	"Skull Guitar", "Kabucha", "Venom Bow", "Musket", "Flintlock",
	"Refined Slingshot", "Magma Blaster", "Dual Flintlock", "Cannon",
	"Bizarre Revolver", "Bazooka",
}

local DUNGEON_DEFAULT = {
	MainAccount = "",
	Difficulty = "Normal",
	MinPlayers = 2,
	Team = "Pirates",
	Tool = "Melee",
	CardPriority = { "Lifesteal", "HYPER!" },
}
local V4_DEFAULT = {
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
}
local LEVI_DEFAULT = {
	Quest = {
		["Evo Race V1"] = true, ["Evo Race V2"] = true,
		["RGB Haki"] = true, ["Pull Lerver"] = true,
	},
	GetMelee = true,
	Sword = LEVI_SWORDS,
	Gun = LEVI_GUNS,
	["Auto Active Race V4"] = true,
	["FPS Limit"] = 60,
	["Auto Load"] = true,
	["Boost FPS"] = true,
	["Hop Fruits"] = true,
	["Hop Near"] = { Enabled = false, Distance = 500 },
	Webhook = { URL = "", Interval = 300 },
}

local DEFAULTS = {
	kaitundungeon = DUNGEON_DEFAULT,
	kaitunv4 = V4_DEFAULT,
	kaitunlevi = LEVI_DEFAULT,
	kaitunmax = LEVI_DEFAULT,
}

local function seed(build)
	if build.id == "kaitundungeon" then
		env.Config = fill(env.Config, DUNGEON_DEFAULT)
	elseif build.id == "kaitunv4" then
		env.config = fill(env.config, V4_DEFAULT)
	elseif build.id == "kaitunlevi" or build.id == "kaitunmax" then
		env.Configs = fill(env.Configs, LEVI_DEFAULT)
	end
end

-- ------------------------------------------------------------ path helpers
local function splitPath(path)
	local out = {}
	for part in tostring(path):gmatch("[^%.]+") do out[#out + 1] = part end
	return out
end

local function tget(t, path)
	local cur = t
	for _, k in ipairs(splitPath(path)) do
		if type(cur) ~= "table" then return nil end
		cur = cur[k]
	end
	return cur
end

local function tset(t, path, value)
	local cur = t
	local parts = splitPath(path)
	for i = 1, #parts - 1 do
		local k = parts[i]
		if type(cur[k]) ~= "table" then cur[k] = {} end
		cur = cur[k]
	end
	cur[parts[#parts]] = value
end

-- --------------------------------------------------------- field builders
local function tableFields(var, defaults, spec)
	local fields = {}
	for _, s in ipairs(spec) do
		fields[#fields + 1] = {
			label = s[2],
			kind = s[3],
			options = s[4],
			min = s[5],
			max = s[6],
			get = function()
				if type(env[var]) ~= "table" then env[var] = {} end
				local v = tget(env[var], s[1])
				if v == nil then v = tget(defaults, s[1]) end
				return v
			end,
			set = function(v)
				if type(env[var]) ~= "table" then env[var] = {} end
				tset(env[var], s[1], v)
			end,
		}
	end
	return fields
end

local SCHEMAS = {
	kaitundungeon = function()
		return "Kaitun Dungeon - config loader", tableFields("Config", DUNGEON_DEFAULT, {
			{ "MainAccount", "Main Account", "text" },
			{ "Difficulty", "Difficulty", "select", { "Normal", "Hard", "Challenge" } },
			{ "MinPlayers", "Min Players", "number", nil, 1, 4 },
			{ "Team", "Team", "select", { "Pirates", "Marines" } },
			{ "Tool", "Tool", "select", { "Melee", "Sword", "Gun", "Blox Fruit" } },
			{ "CardPriority", "Card Priority (one per line, top = first)", "list" },
		})
	end,
	kaitunv4 = function()
		local fields = tableFields("config", V4_DEFAULT, {
			{ "Language", "Language", "select", { "vi", "en" } },
			{ "Enabled", "Enabled", "bool" },
			{ "Auto Load", "Auto Load (reload on teleport)", "bool" },
			{ "FPS", "FPS", "number", nil, 30, 240 },
			{ "TweenSpeed", "Tween Speed", "number", nil, 100, 200 },
			{ "Team", "Team", "select", { "Marines", "Pirates" } },
			{ "AutoTrial", "Auto Trial", "bool" },
			{ "AutoUpgradeRace", "Auto Upgrade Race", "bool" },
			{ "HelpGhoulV3", "Help Ghoul V3", "bool" },
			{ "trainingAreas", "Training Area", "select", { "Bone", "Cake" } },
			{ "HopNear", "Hop Near", "bool" },
			{ "HopFullMoon", "Hop Full Moon", "bool" },
			{ "Main.Account", "Main Account", "text" },
			{ "Main.Tier", "Main Tier", "number", nil, 1, 10 },
			{ "Main.Gear", "Main Gear", "select", { "A-B-A", "B-A-B" } },
			{ "Help.Account", "Help Account(s)", "list" },
			{ "Help.Reset", "Help Reset", "bool" },
			{ "Fruit.Random", "Fruit Random", "bool" },
			{ "Fruit.Store", "Fruit Store", "bool" },
			{ "Webhook.Enabled", "Webhook Enabled", "bool" },
			{ "Webhook.Url", "Webhook Url", "text" },
			{ "Webhook.PingMode", "Webhook Ping Mode", "select", { "Không ping", "Ping" } },
			{ "Webhook.UserId", "Webhook UserId", "text" },
		})
		-- Main.Account is one account: the loader expects { "acc" }, the editor a string.
		for _, f in ipairs(fields) do
			if f.label == "Main Account" then
				f.get = function()
					if type(env.config) ~= "table" then env.config = {} end
					local v = tget(env.config, "Main.Account")
					if v == nil then return "" end
					if type(v) == "table" then return tostring(v[1] or "") end
					return tostring(v)
				end
				f.set = function(v)
					if type(env.config) ~= "table" then env.config = {} end
					tset(env.config, "Main.Account", { tostring(v or "") })
				end
			end
		end
		return "KaiTun V4 - config loader", fields
	end,
	kaitunmax = function()
		return "Kaitun Max - config loader", tableFields("Configs", LEVI_DEFAULT, {
			{ "Quest.Evo Race V1", "Quest: Evo Race V1", "bool" },
			{ "Quest.Evo Race V2", "Quest: Evo Race V2", "bool" },
			{ "Quest.RGB Haki", "Quest: RGB Haki", "bool" },
			{ "Quest.Pull Lerver", "Quest: Pull Lever", "bool" },
			{ "GetMelee", "Get Melee (buy + mastery)", "bool" },
			{ "Sword", "Swords (one per line)", "list" },
			{ "Gun", "Guns (one per line)", "list" },
			{ "Auto Active Race V4", "Auto Activate Race V4", "bool" },
			{ "FPS Limit", "FPS Limit", "number", nil, 30, 240 },
			{ "Auto Load", "Auto Load", "bool" },
			{ "Boost FPS", "Boost FPS", "bool" },
			{ "Hop Fruits", "Hop Fruits", "bool" },
			{ "Hop Near.Enabled", "Hop Near: Enabled", "bool" },
			{ "Hop Near.Distance", "Hop Near: Distance", "number", nil, 100, 2000 },
			{ "Webhook.URL", "Webhook URL", "text" },
			{ "Webhook.Interval", "Webhook Interval", "number", nil, 30, 3600 },
		})
	end,
	kaitunlevi = function()
		return "Kaitun Leviathan - config loader", tableFields("Configs", LEVI_DEFAULT, {
			{ "Quest.Evo Race V1", "Quest: Evo Race V1", "bool" },
			{ "Quest.Evo Race V2", "Quest: Evo Race V2", "bool" },
			{ "Quest.RGB Haki", "Quest: RGB Haki", "bool" },
			{ "Quest.Pull Lerver", "Quest: Pull Lever", "bool" },
			{ "GetMelee", "Get Melee (buy + mastery)", "bool" },
			{ "Sword", "Swords (one per line)", "list" },
			{ "Gun", "Guns (one per line)", "list" },
			{ "Auto Active Race V4", "Auto Activate Race V4", "bool" },
			{ "FPS Limit", "FPS Limit", "number", nil, 30, 240 },
			{ "Auto Load", "Auto Load", "bool" },
			{ "Boost FPS", "Boost FPS", "bool" },
			{ "Hop Fruits", "Hop Fruits", "bool" },
			{ "Hop Near.Enabled", "Hop Near: Enabled", "bool" },
			{ "Hop Near.Distance", "Hop Near: Distance", "number", nil, 100, 2000 },
			{ "Webhook.URL", "Webhook URL", "text" },
			{ "Webhook.Interval", "Webhook Interval", "number", nil, 30, 3600 },
		})
	end,
}

-- ------------------------------------------------------------------ runner
local function launch(build)
	local shim = getShim()
	if not shim then
		warn("[rk-sub] shim unreachable - cannot start " .. tostring(build.id))
		return false
	end
	seed(build)
	local ok = shim.run(build.id)
	print("[rk-sub] launch " .. build.id .. " ok=" .. tostring(ok))
	return ok
end

env.RealKidSub = { launch = launch, builds = BUILDS }

-- -------------------------------------------------------------------- menu
if type(env.__rk_hub_menu) == "function" then pcall(env.__rk_hub_menu) end

local function picker()
	local Players = game:GetService("Players")
	local okC, cg = pcall(function() return game:GetService("CoreGui") end)
	local host = okC and cg or Players.LocalPlayer:WaitForChild("PlayerGui", 5)
	if not host then return end

	local gui = Instance.new("ScreenGui")
	gui.Name = "RealKidHubPicker"
	gui.ResetOnSpawn = false
	if okC and cg then gui.Parent = cg else gui.Parent = host end

	local height = 66 + #BUILDS * 44 + 12
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(0, 420, 0, height)
	frame.Position = UDim2.new(0.5, -210, 0.5, -height / 2)
	frame.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
	frame.BackgroundTransparency = 0.04
	frame.BorderSizePixel = 0
	frame.Active = true
	frame.Draggable = true
	frame.Parent = gui
	local c0 = Instance.new("UICorner")
	c0.CornerRadius = UDim.new(0, 12)
	c0.Parent = frame

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, -32, 0, 2)
	bar.Position = UDim2.new(0, 16, 0, 0)
	bar.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
	bar.BorderSizePixel = 0
	bar.Parent = frame

	local function tl(text, size, color, bold)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
		l.TextSize = size
		l.TextColor3 = color
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.Text = text
		l.Parent = frame
		return l
	end
	local title = tl("REALKID SUB LOADERS", 20, Color3.fromRGB(232, 238, 250), true)
	title.Size = UDim2.new(1, -48, 0, 44)
	title.Position = UDim2.new(0, 16, 0, 8)

	local sub = tl("chọn bản - keyless, không cần key", 12, Color3.fromRGB(130, 148, 184))
	sub.Size = UDim2.new(1, -48, 0, 16)
	sub.Position = UDim2.new(0, 16, 0, 44)

	local close = Instance.new("TextButton")
	close.Size = UDim2.new(0, 28, 0, 28)
	close.Position = UDim2.new(1, -40, 0, 12)
	close.BackgroundColor3 = Color3.fromRGB(34, 40, 56)
	close.BorderSizePixel = 0
	close.Font = Enum.Font.GothamBold
	close.TextSize = 16
	close.TextColor3 = Color3.fromRGB(232, 238, 250)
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
		if env.__rk_hub_menu == kill then env.__rk_hub_menu = nil end
	end
	env.__rk_hub_menu = kill
	close.MouseButton1Click:Connect(kill)

	for i, build in ipairs(BUILDS) do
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

		local name = tl(build.label, 14, Color3.fromRGB(232, 238, 250), false)
		name.Font = Enum.Font.GothamMedium
		name.Parent = row
		name.Size = UDim2.new(0.7, 0, 1, 0)
		name.Position = UDim2.new(0, 12, 0, 0)

		local hint = tl(build.hint, 11, Color3.fromRGB(130, 148, 184), false)
		hint.Parent = row
		hint.Size = UDim2.new(0.3, 0, 1, 0)
		hint.Position = UDim2.new(0.7, -12, 0, 0)
		hint.TextXAlignment = Enum.TextXAlignment.Right

		row.MouseButton1Click:Connect(function()
			kill()
			local schemaFn = SCHEMAS[build.id]
			if not schemaFn then
				launch(build)
				return
			end
			if not ensureConfigUI() then
				warn("[rk-sub] config screen unreachable")
				launch(build)
				return
			end
			local subtitle, fields = schemaFn()
			env.rkcfg_open({
				title = build.label,
				subtitle = subtitle,
				fields = fields,
				runLabel = "LƯU & CHẠY",
				backLabel = "QUAY LẠI",
				onRun = function() launch(build) end,
				onBack = picker,
			})
		end)
	end
end

task.spawn(function()
	local ok, err = pcall(picker)
	if not ok then warn("[rk-sub] menu error: " .. tostring(err)) end
end)
