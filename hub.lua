--!nocheck
-- RealKid Hub - one script: pick a build, edit its loader config in a real
-- settings screen, then LOAD runs that build keyless.
--
-- The config screen edits the loader-side tables the official loaders seed
-- before the hub payload runs (getgenv().Config / .config / .Configs / .Key).
-- Each build's own in-game UI still opens after LOAD and keeps its own saves.

local SHIM_URLS = {
	"https://raw.githubusercontent.com/lyfxos/blox-loader/main/universal.lua",
	"https://cdn.jsdelivr.net/gh/lyfxos/blox-loader@main/universal.lua",
}

local env = _G
if type(getgenv) == "function" then
	local ok, g = pcall(getgenv)
	if ok and type(g) == "table" then env = g end
end

-- ---------------------------------------------------------------- build list
-- `var` names the loader-side config table; `fields` below drives the editor.
local BUILD_LIST = {
	{ id = "main",          label = "Blox Fruits",      hint = "main hub",    var = "Key" },
	{ id = "egg",           label = "RealKid Egg",      hint = "egg island",  var = nil },
	{ id = "kaitundungeon", label = "Kaitun Dungeon",   hint = "dungeon",     var = "Config" },
	{ id = "kaitunv4",      label = "KaiTun V4",        hint = "race v4",     var = "config" },
	{ id = "kaitunlevi",    label = "Kaitun Leviathan", hint = "leviathan",   var = "Configs" },
	{ id = "kaitunmax",     label = "Kaitun Max",       hint = "max",         var = "Key" },
	{ id = "hop",           label = "RealKid Hop",      hint = "fruit hop",   var = "Key" },
	{ id = "halloween",     label = "Halloween",        hint = "event",       var = nil },
	{ id = "anhdomixi",     label = "Anh Do Mixi",      hint = "sibling",     var = nil },
}

-- ------------------------------------------------------------ config seeds
-- Filled only when a field is absent, so a config the player already tuned
-- (or just edited in the config screen) survives the launch.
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
	Key = "",
	MainAccount = "",
	Difficulty = "Normal",
	MinPlayers = 2,
	Team = "Pirates",
	Tool = "Melee",
	CardPriority = { "Lifesteal", "HYPER!" },
}
local V4_DEFAULT = {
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
}
local LEVI_DEFAULT = {
	Key = "",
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

local PRESETS = {
	kaitundungeon = function()
		env.Config = fill(env.Config, DUNGEON_DEFAULT)
	end,
	kaitunv4 = function()
		env.config = fill(env.config, V4_DEFAULT)
	end,
	kaitunlevi = function()
		env.Configs = fill(env.Configs, LEVI_DEFAULT)
	end,
	kaitunmax = function() if env.Key == nil then env.Key = "" end end,
	hop = function() if env.Key == nil then env.Key = "" end end,
	main = function() if env.Key == nil then env.Key = "" end end,
}

local BUILD_DEFAULTS = {
	kaitundungeon = DUNGEON_DEFAULT,
	kaitunv4 = V4_DEFAULT,
	kaitunlevi = LEVI_DEFAULT,
}

-- ------------------------------------------------------------- edit schemas
-- kind: bool | number | text | select | list | keypair
-- path is dotted into the loader config table; `key` fields are the raw
-- getgenv().Key string (main/max/hop read that instead of a table).
local SCHEMAS = {
	kaitundungeon = {
		var = "Config", root = true,
		fields = {
			{ path = "Key", label = "Key", kind = "text" },
			{ path = "MainAccount", label = "Main Account", kind = "text" },
			{ path = "Difficulty", label = "Difficulty", kind = "select", options = { "Normal", "Hard", "Challenge" } },
			{ path = "MinPlayers", label = "Min Players", kind = "number", min = 1, max = 4 },
			{ path = "Team", label = "Team", kind = "select", options = { "Pirates", "Marines" } },
			{ path = "Tool", label = "Tool", kind = "select", options = { "Melee", "Sword", "Gun", "Blox Fruit" } },
			{ path = "CardPriority", label = "Card Priority (one per line, top = first)", kind = "list" },
		},
	},
	kaitunv4 = {
		var = "config", root = true,
		fields = {
			{ path = "Key", label = "Key", kind = "text" },
			{ path = "Language", label = "Language", kind = "select", options = { "vi", "en" } },
			{ path = "Enabled", label = "Enabled", kind = "bool" },
			{ path = "Auto Load", label = "Auto Load (reload on teleport)", kind = "bool" },
			{ path = "FPS", label = "FPS", kind = "number", min = 30, max = 240 },
			{ path = "TweenSpeed", label = "Tween Speed", kind = "number", min = 100, max = 200 },
			{ path = "Team", label = "Team", kind = "select", options = { "Marines", "Pirates" } },
			{ path = "AutoTrial", label = "Auto Trial", kind = "bool" },
			{ path = "AutoUpgradeRace", label = "Auto Upgrade Race", kind = "bool" },
			{ path = "HelpGhoulV3", label = "Help Ghoul V3", kind = "bool" },
			{ path = "trainingAreas", label = "Training Area", kind = "select", options = { "Bone", "Cake" } },
			{ path = "HopNear", label = "Hop Near", kind = "bool" },
			{ path = "HopFullMoon", label = "Hop Full Moon", kind = "bool" },
			{ path = "Main.Account", label = "Main Account(s)", kind = "list" },
			{ path = "Main.Tier", label = "Main Tier", kind = "number", min = 1, max = 10 },
			{ path = "Main.Gear", label = "Main Gear", kind = "select", options = { "A-B-A", "B-A-B" } },
			{ path = "Help.Account", label = "Help Account(s)", kind = "list" },
			{ path = "Help.Reset", label = "Help Reset", kind = "bool" },
			{ path = "Fruit.Random", label = "Fruit Random", kind = "bool" },
			{ path = "Fruit.Store", label = "Fruit Store", kind = "bool" },
			{ path = "Webhook.Enabled", label = "Webhook Enabled", kind = "bool" },
			{ path = "Webhook.Url", label = "Webhook Url", kind = "text" },
			{ path = "Webhook.PingMode", label = "Webhook Ping Mode", kind = "select", options = { "Không ping", "Ping" } },
			{ path = "Webhook.UserId", label = "Webhook UserId", kind = "text" },
		},
	},
	kaitunlevi = {
		var = "Configs", root = true,
		fields = {
			{ path = "Key", label = "Key", kind = "text" },
			{ path = "Quest.Evo Race V1", label = "Quest: Evo Race V1", kind = "bool" },
			{ path = "Quest.Evo Race V2", label = "Quest: Evo Race V2", kind = "bool" },
			{ path = "Quest.RGB Haki", label = "Quest: RGB Haki", kind = "bool" },
			{ path = "Quest.Pull Lerver", label = "Quest: Pull Lever", kind = "bool" },
			{ path = "GetMelee", label = "Get Melee (buy + mastery)", kind = "bool" },
			{ path = "Sword", label = "Swords (one per line)", kind = "list" },
			{ path = "Gun", label = "Guns (one per line)", kind = "list" },
			{ path = "Auto Active Race V4", label = "Auto Activate Race V4", kind = "bool" },
			{ path = "FPS Limit", label = "FPS Limit", kind = "number", min = 30, max = 240 },
			{ path = "Auto Load", label = "Auto Load", kind = "bool" },
			{ path = "Boost FPS", label = "Boost FPS", kind = "bool" },
			{ path = "Hop Fruits", label = "Hop Fruits", kind = "bool" },
			{ path = "Hop Near.Enabled", label = "Hop Near: Enabled", kind = "bool" },
			{ path = "Hop Near.Distance", label = "Hop Near: Distance", kind = "number", min = 100, max = 2000 },
			{ path = "Webhook.URL", label = "Webhook URL", kind = "text" },
			{ path = "Webhook.Interval", label = "Webhook Interval", kind = "number", min = 30, max = 3600 },
		},
	},
	kaitunmax = {
		var = "Key", root = false,
		fields = {
			{ path = "Key", label = "Key", kind = "text", value = true },
		},
	},
	hop = {
		var = "Key", root = false,
		fields = {
			{ path = "Key", label = "Key", kind = "text", value = true },
		},
	},
	main = {
		var = "Key", root = false,
		fields = {
			{ path = "Key", label = "Key", kind = "text", value = true },
		},
	},
}

local function splitPath(path)
	local out = {}
	for part in tostring(path):gmatch("[^%.]+") do out[#out + 1] = part end
	return out
end

local function deepFind(t, path, create)
	local cur = t
	local parts = splitPath(path)
	for i, k in ipairs(parts) do
		if type(cur) ~= "table" then return nil end
		if i == #parts then return cur[k] end
		if cur[k] == nil then
			if not create then return nil end
			cur[k] = {}
		end
		cur = cur[k]
	end
	return nil
end

local function deepSet(t, path, value)
	local cur = t
	local parts = splitPath(path)
	for i = 1, #parts - 1 do
		local k = parts[i]
		if type(cur[k]) ~= "table" then cur[k] = {} end
		cur = cur[k]
	end
	cur[parts[#parts]] = value
end

local function configOf(build)
	local schema = SCHEMAS[build.id]
	if not schema then return nil, nil end
	if schema.root then
		if type(env[schema.var]) ~= "table" then env[schema.var] = {} end
		return env[schema.var], schema
	end
	return nil, schema
end

local function readValue(build, schema, field)
	if schema.root then
		local t = env[schema.var]
		if type(t) == "table" then
			local v = deepFind(t, field.path, false)
			if v ~= nil then return v end
		end
		local root = BUILD_DEFAULTS and BUILD_DEFAULTS[build.id]
		if type(root) == "table" then
			local v = deepFind(root, field.path, false)
			if v ~= nil then return v end
		end
		return nil
	end
	if env.Key ~= nil then return env.Key end
	return ""
end

local function writeValue(build, schema, field, value)
	if schema.root then
		if type(env[schema.var]) ~= "table" then env[schema.var] = {} end
		deepSet(env[schema.var], field.path, value)
	else
		env.Key = tostring(value or "")
	end
end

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

local THEME = {
	bg = Color3.fromRGB(18, 20, 28),
	row = Color3.fromRGB(28, 32, 44),
	rowHi = Color3.fromRGB(34, 40, 56),
	accent = Color3.fromRGB(0, 170, 255),
	text = Color3.fromRGB(232, 238, 250),
	dim = Color3.fromRGB(130, 148, 184),
	input = Color3.fromRGB(12, 14, 20),
	ok = Color3.fromRGB(60, 200, 130),
}

local function corner(parent, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 8)
	c.Parent = parent
	return c
end

local function label(parent, text, size, color, bold)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
	l.TextSize = size
	l.TextColor3 = color
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Text = text
	l.Parent = parent
	return l
end

local function newGui(name)
	local Players = game:GetService("Players")
	local okC, cg = pcall(function() return game:GetService("CoreGui") end)
	local host = okC and cg or Players.LocalPlayer:WaitForChild("PlayerGui", 5)
	if not host then return nil end
	local gui = Instance.new("ScreenGui")
	gui.Name = name
	gui.ResetOnSpawn = false
	if okC and cg then gui.Parent = cg else gui.Parent = host end
	return gui
end

local function buildShell(titleText, subText, height)
	local gui = newGui("RealKidHubPicker")
	if not gui then return nil end

	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(0, 420, 0, height)
	frame.Position = UDim2.new(0.5, -210, 0.5, -height / 2)
	frame.BackgroundColor3 = THEME.bg
	frame.BackgroundTransparency = 0.04
	frame.BorderSizePixel = 0
	frame.Active = true
	frame.Draggable = true
	frame.Parent = gui
	corner(frame, 12)

	local accent = Instance.new("Frame")
	accent.Size = UDim2.new(1, -32, 0, 2)
	accent.Position = UDim2.new(0, 16, 0, 0)
	accent.BackgroundColor3 = THEME.accent
	accent.BorderSizePixel = 0
	accent.Parent = frame

	local title = label(frame, titleText, 20, THEME.text, true)
	title.Size = UDim2.new(1, -48, 0, 44)
	title.Position = UDim2.new(0, 16, 0, 8)

	local sub = label(frame, subText, 12, THEME.dim)
	sub.Size = UDim2.new(1, -48, 0, 16)
	sub.Position = UDim2.new(0, 16, 0, 44)

	local close = Instance.new("TextButton")
	close.Size = UDim2.new(0, 28, 0, 28)
	close.Position = UDim2.new(1, -40, 0, 12)
	close.BackgroundColor3 = THEME.rowHi
	close.BorderSizePixel = 0
	close.Font = Enum.Font.GothamBold
	close.TextSize = 16
	close.TextColor3 = THEME.text
	close.Text = "x"
	close.Parent = frame
	corner(close, 8)

	local scope = { destroyed = false }
	local function kill()
		if scope.destroyed then return end
		scope.destroyed = true
		gui:Destroy()
	end
	env.__rk_hub_menu = kill
	close.MouseButton1Click:Connect(kill)
	return frame, kill
end

-- ------------------------------------------------------------------ picker
local function openPicker()
	local height = 66 + #BUILD_LIST * 44 + 12
	local frame, kill = buildShell("REALKID HUB", "chọn bản - keyless, không cần key", height)
	if not frame then return end

	for i, build in ipairs(BUILD_LIST) do
		local row = Instance.new("TextButton")
		row.Size = UDim2.new(1, -32, 0, 38)
		row.Position = UDim2.new(0, 16, 0, 66 + (i - 1) * 44)
		row.BackgroundColor3 = THEME.row
		row.BorderSizePixel = 0
		row.AutoButtonColor = true
		row.Text = ""
		row.Parent = frame
		corner(row, 8)

		local name = label(row, build.label, 14, THEME.text, false)
		name.Font = Enum.Font.GothamMedium
		name.Size = UDim2.new(0.7, 0, 1, 0)
		name.Position = UDim2.new(0, 12, 0, 0)

		local hint = label(row, build.hint, 11, THEME.dim)
		hint.Size = UDim2.new(0.3, 0, 1, 0)
		hint.Position = UDim2.new(0.7, -12, 0, 0)
		hint.TextXAlignment = Enum.TextXAlignment.Right

		row.MouseButton1Click:Connect(function()
			kill()
			if SCHEMAS[build.id] then
				openConfig(build)
			else
				launch(build)
			end
		end)
	end
end

-- ------------------------------------------------------------ config screen
local function openConfig(build)
	local schema = SCHEMAS[build.id]
	if not schema then return end

	local ROOT_H = 590
	local TOP = 66
	local BOTTOM = 64

	local frame, kill = buildShell(build.label, "config loader - chỉnh xong bấm LƯU & CHẠY", ROOT_H)
	if not frame then return end

	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, -32, 1, -(TOP + BOTTOM))
	scroll.Position = UDim2.new(0, 16, 0, TOP)
	scroll.BackgroundColor3 = THEME.input
	scroll.BackgroundTransparency = 0.35
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 4
	scroll.ScrollBarImageColor3 = THEME.accent
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.Parent = frame
	corner(scroll, 8)

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = scroll

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 8)
	padding.PaddingRight = UDim.new(0, 8)
	padding.PaddingTop = UDim.new(0, 8)
	padding.PaddingBottom = UDim.new(0, 8)
	padding.Parent = scroll

	local function addRow(h)
		local r = Instance.new("Frame")
		r.Size = UDim2.new(1, -6, 0, h)
		r.BackgroundColor3 = THEME.row
		r.BackgroundTransparency = 0.35
		r.BorderSizePixel = 0
		r.Parent = scroll
		corner(r, 6)
		return r
	end

	local order = 0
	local function nextOrder()
		order = order + 1
		return order
	end

	for _, field in ipairs(schema.fields) do
		local kind = field.kind or "text"
		local value = readValue(build, schema, field)

		if kind == "bool" then
			local r = addRow(34)
			r.LayoutOrder = nextOrder()
			local name = label(r, field.label, 13, THEME.text)
			name.Size = UDim2.new(1, -76, 1, 0)
			name.Position = UDim2.new(0, 10, 0, 0)

			local on = value == true
			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(0, 52, 0, 22)
			btn.Position = UDim2.new(1, -62, 0.5, -11)
			btn.BorderSizePixel = 0
			btn.Font = Enum.Font.GothamBold
			btn.TextSize = 11
			btn.TextColor3 = THEME.text
			btn.Text = on and "ON" or "OFF"
			btn.BackgroundColor3 = on and THEME.ok or THEME.rowHi
			btn.Parent = r
			corner(btn, 6)
			btn.MouseButton1Click:Connect(function()
				on = not on
				btn.Text = on and "ON" or "OFF"
				btn.BackgroundColor3 = on and THEME.ok or THEME.rowHi
				writeValue(build, schema, field, on)
			end)

		elseif kind == "number" then
			local r = addRow(34)
			r.LayoutOrder = nextOrder()
			local name = label(r, field.label, 13, THEME.text)
			name.Size = UDim2.new(1, -126, 1, 0)
			name.Position = UDim2.new(0, 10, 0, 0)

			local box = Instance.new("TextBox")
			box.Size = UDim2.new(0, 76, 0, 22)
			box.Position = UDim2.new(1, -86, 0.5, -11)
			box.BackgroundColor3 = THEME.input
			box.BorderSizePixel = 0
			box.Font = Enum.Font.Gotham
			box.TextSize = 12
			box.TextColor3 = THEME.text
			box.Text = tostring(value ~= nil and value or 0)
			box.Parent = r
			corner(box, 6)
			box.FocusLost:Connect(function()
				local n = tonumber(box.Text) or tonumber(value) or 0
				if field.min and n < field.min then n = field.min end
				if field.max and n > field.max then n = field.max end
				if n ~= math.floor(n) and (field.min == nil or field.min >= 1) then n = math.floor(n) end
				value = n
				box.Text = tostring(n)
				writeValue(build, schema, field, n)
			end)

		elseif kind == "select" then
			local r = addRow(34)
			r.LayoutOrder = nextOrder()
			local name = label(r, field.label, 13, THEME.text)
			name.Size = UDim2.new(1, -156, 1, 0)
			name.Position = UDim2.new(0, 10, 0, 0)

			local idx = 1
			for i, opt in ipairs(field.options) do
				if opt == value then idx = i break end
			end
			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(0, 136, 0, 22)
			btn.Position = UDim2.new(1, -146, 0.5, -11)
			btn.BackgroundColor3 = THEME.input
			btn.BorderSizePixel = 0
			btn.Font = Enum.Font.Gotham
			btn.TextSize = 12
			btn.TextColor3 = THEME.text
			btn.Text = tostring(field.options[idx])
			btn.Parent = r
			corner(btn, 6)
			btn.MouseButton1Click:Connect(function()
				idx = idx % #field.options + 1
				btn.Text = tostring(field.options[idx])
				writeValue(build, schema, field, field.options[idx])
			end)

		elseif kind == "list" then
			local r = addRow(96)
			r.LayoutOrder = nextOrder()
			local name = label(r, field.label, 12, THEME.dim)
			name.Size = UDim2.new(1, -20, 0, 18)
			name.Position = UDim2.new(0, 10, 0, 6)

			local box = Instance.new("TextBox")
			box.Size = UDim2.new(1, -20, 0, 62)
			box.Position = UDim2.new(0, 10, 0, 26)
			box.BackgroundColor3 = THEME.input
			box.BorderSizePixel = 0
			box.Font = Enum.Font.Gotham
			box.TextSize = 11
			box.TextColor3 = THEME.text
			box.TextXAlignment = Enum.TextXAlignment.Left
			box.TextYAlignment = Enum.TextYAlignment.Top
			box.ClearTextOnFocus = false
			box.MultiLine = true
			box.Text = type(value) == "table" and table.concat(value, "\n") or tostring(value or "")
			box.Parent = r
			corner(box, 6)
			local function commit()
				local out = {}
				for line in (box.Text .. "\n"):gmatch("(.-)\r?\n") do
					local t = line:match("^%s*(.-)%s*$")
					if t ~= "" then out[#out + 1] = t end
				end
				writeValue(build, schema, field, out)
			end
			box.FocusLost:Connect(commit)

		else -- text / key
			local r = addRow(34)
			r.LayoutOrder = nextOrder()
			local name = label(r, field.label, 13, THEME.text)
			name.Size = UDim2.new(1, -156, 1, 0)
			name.Position = UDim2.new(0, 10, 0, 0)

			local box = Instance.new("TextBox")
			box.Size = UDim2.new(0, 136, 0, 22)
			box.Position = UDim2.new(1, -146, 0.5, -11)
			box.BackgroundColor3 = THEME.input
			box.BorderSizePixel = 0
			box.Font = Enum.Font.Gotham
			box.TextSize = 12
			box.TextColor3 = THEME.text
			box.ClearTextOnFocus = false
			box.Text = tostring(value ~= nil and value or "")
			box.PlaceholderText = field.label
			box.Parent = r
			corner(box, 6)
			box.FocusLost:Connect(function()
				local v = box.Text
				if field.path == "Key" and v == "" and box.PlaceholderText ~= "" then
					-- empty key is fine: keyless shim answers the server anyway
				end
				writeValue(build, schema, field, v)
			end)
		end
	end

	local note = label(frame, "field trống sẽ dùng mặc định của bản; Key để trống vẫn vào được nhờ keyless", 11, THEME.dim)
	note.Size = UDim2.new(1, -32, 0, 18)
	note.Position = UDim2.new(0, 16, 1, -46)
	note.TextWrapped = true

	local loadBtn = Instance.new("TextButton")
	loadBtn.Size = UDim2.new(1, -140, 0, 36)
	loadBtn.Position = UDim2.new(0, 16, 1, -40)
	loadBtn.BackgroundColor3 = THEME.accent
	loadBtn.BorderSizePixel = 0
	loadBtn.Font = Enum.Font.GothamBold
	loadBtn.TextSize = 14
	loadBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	loadBtn.Text = "LƯU & CHẠY"
	loadBtn.Parent = frame
	corner(loadBtn, 8)
	loadBtn.MouseButton1Click:Connect(function()
		kill()
		launch(build)
	end)

	local back = Instance.new("TextButton")
	back.Size = UDim2.new(0, 108, 0, 36)
	back.Position = UDim2.new(1, -124, 1, -40)
	back.BackgroundColor3 = THEME.rowHi
	back.BorderSizePixel = 0
	back.Font = Enum.Font.GothamBold
	back.TextSize = 13
	back.TextColor3 = THEME.text
	back.Text = "QUAY LẠI"
	back.Parent = frame
	corner(back, 8)
	back.MouseButton1Click:Connect(function()
		kill()
		openPicker()
	end)
end

task.spawn(function()
	local ok, err = pcall(openPicker)
	if not ok then warn("[rk-hub] menu error: " .. tostring(err)) end
end)
