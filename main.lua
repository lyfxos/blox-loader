--!nocheck
-- RealKid main loader - BloxFruits via the universal keyless shim.
-- No picker: one build, its config screen, then run. Sub builds live in
-- hub.lua and never load from here.

local REPO_RAW = "https://raw.githubusercontent.com/lyfxos/blox-loader/main/"
local REPO_JSD = "https://cdn.jsdelivr.net/gh/lyfxos/blox-loader@main/"
local cfgURLs = { REPO_RAW .. "Config_UI.lua", REPO_JSD .. "Config_UI.lua" }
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
	if not ok then warn("[rk-main] shim load error: " .. tostring(err)) end
	if type(env.__rk21) == "table" then return env.__rk21 end
	return nil
end

local function launch()
	local shim = getShim()
	if not shim then
		warn("[rk-main] shim unreachable")
		return false
	end
	if env.Key == nil then env.Key = "" end
	local ok = shim.run("main")
	print("[rk-main] launch main ok=" .. tostring(ok))
	return ok
end

env.RealKidLoader = { launch = launch }

if type(env.__rk_hub_menu) == "function" then pcall(env.__rk_hub_menu) end

task.spawn(function()
	local ok, err = pcall(function()
		if not ensureConfigUI() then
			warn("[rk-main] config screen unreachable")
			return
		end
		env.rkcfg_open({
			title = "REALKID MAIN",
			subtitle = "BloxFruits - keyless, không cần key",
			fields = {
				{ label = "Key", kind = "text",
					get = function() return env.Key or "" end,
					set = function(v) env.Key = tostring(v or "") end },
			},
			onRun = launch,
			backLabel = "ĐÓNG",
		})
	end)
	if not ok then warn("[rk-main] menu error: " .. tostring(err)) end
end)
