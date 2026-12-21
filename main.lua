--!nocheck
-- RealKid main loader - BloxFruits via the universal keyless shim.
-- Keyless: no key box, no config screen - load once, run main.
-- Sub builds live in sub.lua and never load from here.

local REPO_RAW = "https://raw.githubusercontent.com/lyfxos/blox-loader/main/"
local REPO_JSD = "https://cdn.jsdelivr.net/gh/lyfxos/blox-loader@main/"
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
	local ok = shim.run("main")
	print("[rk-main] launch main ok=" .. tostring(ok))
	return ok
end

env.RealKidLoader = { launch = launch }

if type(env.__rk_hub_menu) == "function" then pcall(env.__rk_hub_menu) end

task.spawn(launch)
