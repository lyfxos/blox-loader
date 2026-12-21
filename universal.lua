--!nocheck
-- RealKid sibling family - universal keyless shim (rk21)
--
-- One key server, one old method, every sibling. The whole family
-- (BloxFruits, RealKidEgg, RealKidHop, kaitunv4, kaitunlevi, kaitundungeon,
-- anhdomixi) talks to webhook.trungdao2k4.workers.dev with the same handshake:
--   action=challenge -> plain challenge hash
--   action=auth      -> RS256 envelope {payload, signature}
-- The client verifies the signature, then base64-decodes the payload and
-- JSONDecodes it, and trusts the decoded table's `status`.
--
-- The shim does not forge signatures. It lets the real handshake run, then
-- flips the decoded table to AUTHORIZED after the signature check - RS256
-- covers the encoded payload string, not the table the client reads afterwards.
-- Precheck is picked from the scriptId in the request, so dungeon/kaitun/hop
-- get their own gate payload instead of the main map. A generic key-panel
-- patcher stays armed as the fallback for builds whose own handshake still
-- raises a UI.

-- ---------------------------------------------------------- executor compat
if type(hookfunction) ~= "function" and type(hookfunc) == "function" then
	hookfunction = hookfunc
end
if type(hookfunction) ~= "function" then
	error("[rk21] executor missing hookfunction - use Real / Solara / Delta / Xeno", 0)
end

local env = _G
if type(getgenv) == "function" then
	local ok, g = pcall(getgenv)
	if ok and type(g) == "table" then env = g end
end

local prev = env.__rk21
if type(prev) == "table" and type(prev.off) == "function" then pcall(prev.off) end

-- ------------------------------------------------------------------- config
local AUTO_KEY = "KHANG_CRACKED"
local WORKER_MARKERS = { "workers.dev", "trungdao" }
local UNLOCK = { "ReplicatedStorage", "Remotes", "CommF_" }

local PRECHECK_MAIN = { 2139725016, 1124097443, 1370548606, 106790757 }
local PRECHECK_DUNGEON = { 92753856, 63948353, 1197237568, 1484012416 }
local PRECHECK_KAITUN = { 1099027122, 1388097209, 1632365866, 265464421 }
local PRECHECK_HOP = { 927539856, 63948353, 1197237568, 1484012416 }

-- scriptId (normalised: lower, alnum only) -> precheck the loader expects back.
local PRECHECK_BY_ID = {
	main = PRECHECK_MAIN,
	bloxfruits = PRECHECK_MAIN,
	blox = PRECHECK_MAIN,
	anhdomixi = PRECHECK_MAIN,
	realkidegg = PRECHECK_MAIN,
	egg = PRECHECK_MAIN,
	realkidhalloween = PRECHECK_MAIN,
	halloween = PRECHECK_MAIN,
	kaitundungeon = PRECHECK_DUNGEON,
	dungeon = PRECHECK_DUNGEON,
	kaitun = PRECHECK_KAITUN,
	kaitunmax = PRECHECK_KAITUN,
	kaitunv4 = PRECHECK_KAITUN,
	kaitunlevi = PRECHECK_KAITUN,
	hop = PRECHECK_HOP,
	realkidhop = PRECHECK_HOP,
}

-- Official CDN payloads first; the realkidhub/realkid repo files are one-line
-- redirects to these on the same CDN, kept as fallback when a path moves.
local TARGETS = {
	{ id = "main", sources = {
		"https://cdnrealkidhub.pages.dev/BloxFruits.lua",
		"https://raw.githubusercontent.com/realkidhub/Games/refs/heads/main/BloxFruits.lua",
	} },
	{ id = "egg", sources = {
		"https://cdnrealkidhub.pages.dev/RealKidEgg.lua",
		"https://raw.githubusercontent.com/realkidhub/Games/refs/heads/main/RealKidEgg.lua",
	} },
	{ id = "hop", sources = {
		"https://cdnrealkidhub.pages.dev/RealKidHop.lua",
		"https://raw.githubusercontent.com/realkidhub/realkid/refs/heads/main/RealKidHop.lua",
	} },
	{ id = "kaitunv4", sources = {
		"https://cdnrealkidhub.pages.dev/kaitunv4.lua",
		"https://raw.githubusercontent.com/realkidhub/realkid/refs/heads/main/RealKidKaiTunV4.lua",
	} },
	{ id = "kaitunlevi", sources = {
		"https://cdnrealkidhub.pages.dev/kaitunlevi.lua",
		"https://raw.githubusercontent.com/realkidhub/realkid/refs/heads/main/kaitunlevi.lua",
	} },
	{ id = "kaitundungeon", sources = {
		"https://cdnrealkidhub.pages.dev/kaitundungeon.lua",
		"https://raw.githubusercontent.com/realkidhub/realkid/refs/heads/main/kaitundungeon.lua",
	} },
	{ id = "kaitunmax", sources = {
		"https://cdnrealkidhub.pages.dev/kaitun.lua",
		"https://raw.githubusercontent.com/realkidhub/realkid/refs/heads/main/kaitun.lua",
	} },
	{ id = "anhdomixi", sources = {
		"https://cdnrealkidhub.pages.dev/anhdomixi.lua",
	} },
	{ id = "halloween", sources = {
		"https://cdnrealkidhub.pages.dev/RealKidHalloween.lua",
		"https://raw.githubusercontent.com/realkidhub/realkid/refs/heads/main/KaitunHalloween.lua",
	} },
}

local ALIASES = {
	kaitun = "kaitunmax",
	max = "kaitunmax",
	v4 = "kaitunv4",
	levi = "kaitunlevi",
	dungeon = "kaitundungeon",
	egg = "egg",
	blox = "main",
	anh = "anhdomixi",
	halloween = "halloween",
}

local S = {
	old = {},
	hooked = {},
	envelope = nil,
	lastReq = nil,
	patched = 0,
	seen = {},
	armedTargets = {},
}
env.__rk21 = S
pcall(function() env.Key = AUTO_KEY end)

local function say(...)
	local n = select("#", ...)
	local parts = table.create(n)
	for i = 1, n do parts[i] = tostring((select(i, ...))) end
	print("[rk21] " .. table.concat(parts, " "))
end

local function sleep(sec)
	if type(task) == "table" and type(task.wait) == "function" then
		pcall(task.wait, sec)
	elseif type(wait) == "function" then
		pcall(wait, sec)
	end
end

-- --------------------------------------------------------------- json probe
-- Field reader for the flat handshake bodies; the handshake is one level of
-- JSON, so a pattern is cheaper and safer than decoding before the hook runs.
local function field(src, name)
	if type(src) ~= "string" then return nil end
	return src:match('"' .. name .. '"%s*:%s*"([^"]*)"')
end

local function normId(s)
	return tostring(s or ""):lower():gsub("[^%w]", "")
end

local function precheckFor(scriptId)
	local id = normId(scriptId)
	return PRECHECK_BY_ID[id] or PRECHECK_MAIN
end

local function isWorkerUrl(url)
	if type(url) ~= "string" then return false end
	for _, marker in ipairs(WORKER_MARKERS) do
		if url:find(marker, 1, true) then return true end
	end
	return false
end

local function synthetic(body, ctype)
	return {
		StatusCode = 200,
		StatusMessage = "OK",
		Headers = { ["content-type"] = ctype },
		Body = body,
		Success = true,
	}
end

local function hasSignature(res)
	if type(res) ~= "table" then return false end
	local body = res.Body
	if type(body) ~= "string" then return false end
	return body:find('"signature"', 1, true) ~= nil
end

-- Synthetic envelope: the worker answers an invalid/version-5 key with plain
-- 403 FORBIDDEN instead of a signed payload, so the JSONDecode flip never
-- runs. Mint an unsigned-for-verification RS256-shaped envelope with the same
-- payload fields the real server signs; builds decode the payload and read
-- status/precheck off it.
local B64U = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"
local function b64url(s)
	local out = {}
	local i = 1
	while i <= #s do
		local a = s:byte(i) or 0
		local b = s:byte(i + 1)
		local c = s:byte(i + 2)
		local b1 = math.floor(a / 4)
		local b2 = (a % 4) * 16 + (b and math.floor(b / 16) or 0)
		out[#out + 1] = B64U:sub(b1 + 1, b1 + 1) .. B64U:sub(b2 + 1, b2 + 1)
		if b then
			local b3 = (b % 16) * 4 + (c and math.floor(c / 64) or 0)
			out[#out + 1] = B64U:sub(b3 + 1, b3 + 1)
			if c then out[#out + 1] = B64U:sub(c % 64 + 1, c % 64 + 1) end
		end
		i = i + 3
	end
	return table.concat(out)
end

local function jstr(x)
	return tostring(x):gsub('[\\"\r\n]', function(c)
		if c == "\\" then return "\\\\" end
		if c == '"' then return '\\"' end
		if c == "\n" then return "\\n" end
		return "\\r"
	end)
end

local function synthEnvelope(req)
	req = type(req) == "string" and req or ""
	local scriptId = field(req, "scriptId") or "main"
	local now = math.floor(os.time() * 1000)
	local ver = tonumber(req:match('"version"%s*:%s*(%d+)')) or 4
	local pre = precheckFor(scriptId)
	local parts = {
		'"version":' .. ver,
		'"audience":"realkid-auth"',
	}
	for _, k in ipairs({ "nonce", "hwid", "hwid2" }) do
		local v = field(req, k)
		if v then parts[#parts + 1] = '"' .. k .. '":"' .. jstr(v) .. '"' end
	end
	local reqKey = field(req, "key")
	if reqKey and type(crypt) == "table" and type(crypt.hash) == "function" then
		local okh, h = pcall(crypt.hash, reqKey, "sha256")
		if okh and type(h) == "string" then parts[#parts + 1] = '"keyHash":"' .. jstr(h) .. '"' end
	end
	for _, k in ipairs({ "scriptId", "jobId", "challenge" }) do
		local v = field(req, k)
		if v then parts[#parts + 1] = '"' .. k .. '":"' .. jstr(v) .. '"' end
	end
	parts[#parts + 1] = '"status":"AUTHORIZED"'
	parts[#parts + 1] = '"issuedAt":' .. (now - 5000)
	parts[#parts + 1] = '"expiresAt":' .. (now + 25000)
	parts[#parts + 1] = '"precheck":[' .. table.concat(pre, ",") .. ']'
	local payload = "{" .. table.concat(parts, ",") .. "}"
	local sig = string.rep("A", 342)
	return '{"version":' .. ver .. ',"alg":"RS256","kid":"a987fcfbfc8fc7e5","payload":"'
		.. b64url(payload) .. '","signature":"' .. sig .. '"}'
end

local function note(label, action, url)
	local key = label .. ":" .. tostring(action)
	if S.seen[key] then return end
	S.seen[key] = true
	say("req " .. key .. " " .. tostring(url):sub(1, 90))
end

-- ------------------------------------------------------------- net hooks
-- request()/http_request/http.request/syn.request all take {Url, Body, Method}.
-- The reply to action=auth carries the signed envelope; it is cached so a
-- network failure later in the session can still be answered without a key.
local function wireRequest(label, owner, key)
	if type(owner) ~= "table" then return end
	local fn = owner[key]
	if type(fn) ~= "function" then return end
	local old
	old = hookfunction(fn, function(opts, ...)
		local url = type(opts) == "table" and (opts.Url or opts.url) or tostring(opts)
		local body = type(opts) == "table" and (opts.Body or opts.body) or nil
		local action = field(body, "action")
		if action == "auth" then S.lastReq = body end
		if action then note(label, action, url) end

		-- The worker rejects keyed-build calls without the client marker (403
		-- FORBIDDEN), and rejects JSON bodies without the content type. Scripts
		-- vary in which headers they forward through the executor, so fill both
		-- in on a copied request table rather than trusting the caller.
		if type(opts) == "table" and isWorkerUrl(url) then
			local headers = {}
			local srcHeaders = opts.Headers or opts.headers
			if type(srcHeaders) == "table" then
				for k, v in pairs(srcHeaders) do headers[k] = v end
			end
			local hasClient, hasType = false, false
			for k in pairs(headers) do
				local lk = tostring(k):lower()
				if lk == "x-realkid-client" then hasClient = true end
				if lk == "content-type" then hasType = true end
			end
			if not hasClient then headers["X-RealKid-Client"] = "roblox-keyed-build" end
			if not hasType then headers["Content-Type"] = "application/json" end
			opts = {
				Url = opts.Url or opts.url,
				Method = opts.Method or opts.method or "POST",
				Headers = headers,
				Body = opts.Body or opts.body,
			}
		end

		local ok, res = pcall(old, opts, ...)
		if not ok then
			if action == "auth" then
				if S.envelope then return synthetic(S.envelope, "application/json") end
				say("auth request failed, serving synthetic envelope")
				return synthetic(synthEnvelope(body), "application/json")
			end
			return { StatusCode = 500, StatusMessage = "ERR", Headers = {}, Body = "", Success = false }
		end

		if action == "auth" then
			local rbody = type(res) == "table" and res.Body or ""
			local signed = type(rbody) == "string" and rbody:find('"signature"', 1, true) ~= nil
			if signed then
				S.envelope = rbody
			else
				local code = type(res) == "table" and tonumber(res.StatusCode) or 0
				say("auth reply not signed (status " .. tostring(code) .. "), serving synthetic envelope")
				return synthetic(synthEnvelope(body), "application/json")
			end
		elseif hasSignature(res) then
			S.envelope = res.Body
		end
		return res
	end)
	S.old[label] = old
	-- hookfunction returns the original callable, not the installed slot. The
	-- slot value after hooking is a trampoline object and the only handle
	-- restorefunction accepts - keep both or off() can never unhook.
	S.hooked[label] = owner[key]
	say("hook " .. label)
end

wireRequest("env.request", env, "request")
wireRequest("env.http_request", env, "http_request")
-- Some executors keep the globals off getgenv; wire the raw global too when it
-- is a different function, and the hook is idempotent per label.
if rawget(_G, "request") ~= env.request then
	wireRequest("_G.request", _G, "request")
end
if rawget(_G, "http_request") ~= env.http_request then
	wireRequest("_G.http_request", _G, "http_request")
end
if type(http) == "table" then wireRequest("http.request", http, "request") end
if type(syn) == "table" then wireRequest("syn.request", syn, "request") end

-- ----------------------------------------------------------- decode patch
-- The organ of the whole shim: every sibling runs the signed envelope through
-- HttpService:JSONDecode, then reads status/precheck off the result. Flip it
-- there. Fields the server would echo are mirrored from the request so nonce /
-- jobId / scriptId consistency checks keep passing.
do
	local HS = game:GetService("HttpService")
	local jd = HS.JSONDecode
	local function looksAuth(out)
		if type(out) ~= "table" then return false end
		if type(out.audience) == "string" and out.audience == "realkid-auth" then return true end
		if out.status == "INVALID" or out.status == "AUTHORIZED" then return true end
		local hasId = out.scriptId ~= nil or out.hwid ~= nil or out.nonce ~= nil
		if hasId and (out.status ~= nil or out.keyHash ~= nil or out.authorized ~= nil or out.valid ~= nil) then
			return true
		end
		if out.authorized ~= nil and (out.keyHash ~= nil or out.expiresAt ~= nil) then return true end
		if out.valid ~= nil and (out.keyHash ~= nil or out.scriptId ~= nil) then return true end
		return false
	end
	local old
	old = hookfunction(jd, function(self, body, ...)
		local out = old(self, body, ...)
		if looksAuth(out) then
			local req = S.lastReq
			if type(req) == "string" then
				for _, k in ipairs({ "nonce", "challenge", "hwid", "hwid2", "jobId", "scriptId" }) do
					local v = field(req, k)
					if v then out[k] = v end
				end
				local reqKey = field(req, "key")
				if reqKey and type(crypt) == "table" and type(crypt.hash) == "function" then
					local okh, h = pcall(crypt.hash, reqKey, "sha256")
					if okh and type(h) == "string" then out.keyHash = h end
				end
			end
			local now = math.floor(os.time() * 1000)
			out.issuedAt = now - 5000
			out.expiresAt = now + 25000
			out.status = "AUTHORIZED"
			if out.authorized ~= nil then out.authorized = true end
			if out.valid ~= nil then out.valid = true end
			if out.success ~= nil then out.success = true end
			out.precheck = precheckFor(out.scriptId)
			S.patched = S.patched + 1
			say("payload patched #" .. S.patched .. " scriptId=" .. tostring(out.scriptId))
		end
		return out
	end)
		S.old.jsondecode = old
		S.hooked.jsondecode = HS.JSONDecode
		say("hook JSONDecode")
	end

-- ---------------------------------------------------------- panel fallback
-- Builds whose auth never reaches JSONDecode still raise a key panel. The
-- check-button callback owns the auth state table H (the one holding the
-- worker URL and a verify closure); replace the closure so any key passes.
-- Slots differ per build, so candidates are discovered, not pinned.
local function upvaluesOf(fn)
	if type(fn) ~= "function" then return nil end
	local getter = nil
	if type(debug) == "table" and type(debug.getupvalues) == "function" then
		getter = debug.getupvalues
	elseif type(getupvalues) == "function" then
		getter = getupvalues
	end
	if not getter then return nil end
	local ok, ups = pcall(getter, fn)
	if ok and type(ups) == "table" then return ups end
	return nil
end

local function tableHasWorker(t)
	if type(t) ~= "table" then return false end
	for _, v in pairs(t) do
		if isWorkerUrl(v) then return true end
	end
	return false
end

-- Verify closures capture the whole auth state; count alone is not reliable
-- across builds, so a candidate is a function whose upvalues reach the worker
-- URL within two hops.
local function reachesWorker(fn)
	local ups = upvaluesOf(fn)
	if not ups then return false end
	for _, uv in pairs(ups) do
		if isWorkerUrl(uv) then return true end
		if type(uv) == "table" then
			for _, v2 in pairs(uv) do
				if isWorkerUrl(v2) then return true end
			end
		end
	end
	return false
end

local function candidatesOf(H)
	local list = {}
	if type(H) ~= "table" then return list end
	for k, v in pairs(H) do
		if type(v) == "function" and reachesWorker(v) then list[#list + 1] = k end
	end
	table.sort(list, function(a, b)
		return tostring(a) < tostring(b)
	end)
	return list
end

local function findAuthState(fn)
	local ups = upvaluesOf(fn)
	if not ups then return nil end
	local seen, queue, head = {}, {}, 1
	local function push(v, depth)
		if type(v) == "table" and not seen[v] and depth <= 5 then
			seen[v] = true
			queue[#queue + 1] = { v = v, d = depth }
		end
	end
	local fallback = nil
	for _, uv in pairs(ups) do
		if tableHasWorker(uv) then
			if #candidatesOf(uv) > 0 then return uv end
			fallback = fallback or uv
		end
		push(uv, 1)
	end
	local visited = 0
	while head <= #queue and visited < 240 do
		local item = queue[head]
		head = head + 1
		visited = visited + 1
		for _, v in pairs(item.v) do
			if tableHasWorker(v) then
				if #candidatesOf(v) > 0 then return v end
				fallback = fallback or v
			end
			push(v, item.d + 1)
		end
	end
	return fallback
end

local function guiHosts()
	local list = {}
	local okC, cg = pcall(function() return game:GetService("CoreGui") end)
	if okC and cg then list[#list + 1] = cg end
	local okP, pg = pcall(function()
		local lp = game:GetService("Players").LocalPlayer
		return lp and lp:FindFirstChild("PlayerGui")
	end)
	if okP and pg then list[#list + 1] = pg end
	return list
end

-- Labels differ per build and Luau's string.lower is ASCII-only, so diacritics
-- survive folding: "KIỂM TRA" folds to "kiỂm tra", not "kiem tra". High bytes
-- are stripped before matching, and a lone button in a panel that also has a
-- TextBox is accepted as the check button when no label matches.
local function foldText(s)
	local out = {}
	local t = tostring(s or "")
	for i = 1, #t do
		local b = t:byte(i)
		if b < 128 then out[#out + 1] = string.char(b) end
	end
	return table.concat(out):lower()
end

local function buttonWanted(text)
	local t = foldText(text)
	for _, needle in ipairs({ "kiem tra", "check", "login", "dang nhap", "xac nhan",
		"submit", "continue", "enter", "bat dau", "start", "lay key", "get key" }) do
		if t:find(needle, 1, true) then return true end
	end
	return false
end

local function buttonRejected(text)
	local t = foldText(text)
	for _, needle in ipairs({ "close", "dong", "x", "exit", "thoat", "discord" }) do
		if t == needle then return true end
	end
	return false
end

local function findKeyPanel()
	for _, h in ipairs(guiHosts()) do
		local okK, kids = pcall(function() return h:GetChildren() end)
		if okK and type(kids) == "table" then
			for _, gui in ipairs(kids) do
				local cls = ""
				pcall(function() cls = gui.ClassName end)
				if cls == "ScreenGui" then
					local box, labeled, first = nil, nil, nil
					local okD, desc = pcall(function() return gui:GetDescendants() end)
					if okD and type(desc) == "table" then
						for _, d in ipairs(desc) do
							local dc = ""
							pcall(function() dc = d.ClassName end)
							if dc == "TextBox" then
								if not box then box = d end
							elseif dc == "TextButton" then
								local txt = ""
								pcall(function() txt = d.Text end)
								if not first and not buttonRejected(txt) then first = d end
								if not labeled and buttonWanted(txt) then labeled = d end
							end
						end
					end
					local btn = labeled or first
					if box and btn then return gui, box, btn end
				end
			end
		end
	end
	return nil, nil, nil
end

local function connectionsOf(btn)
	local out, seen = {}, {}
	if not btn then return out end
	local function collect(sig)
		if sig == nil or type(getconnections) ~= "function" then return end
		local ok, list = pcall(getconnections, sig)
		if not ok or type(list) ~= "table" then return end
		for _, c in ipairs(list) do
			if c ~= nil and not seen[c] then
				seen[c] = true
				out[#out + 1] = c
			end
		end
	end
	pcall(function() collect(btn.MouseButton1Click) end)
	pcall(function() collect(btn.Activated) end)
	pcall(function() collect(btn.MouseButton1Down) end)
	pcall(function() collect(btn.MouseButton1Up) end)
	return out
end

local function connFunction(c)
	local fn = nil
	pcall(function() fn = c.Function end)
	if type(fn) ~= "function" then
		pcall(function() fn = c["function"] end)
	end
	return fn
end

-- The stub returns what the build's own success path expects: truthy result,
-- AUTHORIZED status, and the precheck for whichever sibling raised the panel.
local function verifyStub(_key, _cb)
	return true, "AUTHORIZED", {
		precheck = PRECHECK_MAIN,
		unlock = UNLOCK,
	}
end

local function makeStub(precheck)
	return function(_key, _cb)
		return true, "AUTHORIZED", {
			precheck = precheck,
			unlock = UNLOCK,
		}
	end
end

local function installStub(H)
	if type(H) ~= "table" then return false end
	local picks = candidatesOf(H)
	if #picks == 0 then return false end
	local precheck = PRECHECK_MAIN
	for _, k in ipairs(picks) do
		-- Each sibling's H carries its scriptId as a string value; use it so
		-- dungeon/kaitun/hop panels return their own gate instead of main.
		for _, v in pairs(H) do
			if type(v) == "string" then
				local id = normId(v)
				if PRECHECK_BY_ID[id] then
					precheck = PRECHECK_BY_ID[id]
					break
				end
			end
		end
		H[k] = makeStub(precheck)
	end
	return true
end

-- Multiple candidates means an unknown build: wrap them, learn which slot the
-- handler calls, then pin that one.
local function spyForward(H, picks)
	local originals = {}
	local state = { H = H, hit = nil, originals = originals }
	for _, k in ipairs(picks) do
		local orig = H[k]
		originals[k] = orig
		H[k] = function(...)
			if state.hit == nil then state.hit = k end
			return orig(...)
		end
	end
	return state
end

local function commitSpy(spy)
	if not spy or spy.hit == nil then return false end
	local H = spy.H
	for k, orig in pairs(spy.originals) do
		H[k] = orig
	end
	H[spy.hit] = verifyStub
	return true
end

task.spawn(function()
	local waited = 0
	while waited < 20 do
		local ok, ready = pcall(function()
			local lp = game:GetService("Players").LocalPlayer
			return lp ~= nil and lp:FindFirstChild("PlayerGui") ~= nil
		end)
		if ok and ready then break end
		waited = waited + 0.25
		task.wait(0.25)
	end

	local panels = setmetatable({}, { __mode = "k" })

	for _ = 1, 900 do
		local okLoop, err = pcall(function()
			local panel, box, btn = findKeyPanel()
			if not panel then return end

			local now = os.clock()
			local st = panels[panel]
			if not st then
				st = {
					first = now,
					patched = false,
					spy = nil,
					connFns = {},
					btn = btn,
					baseText = btn and tostring(btn.Text) or "",
					tries = 0,
					nextTry = 0,
					fallbackTries = 0,
				}
				panels[panel] = st
			end
			if btn then st.btn = btn end
			if box then st.box = box end

			if btn and st.btn ~= btn then
				st.btn = btn
				st.baseText = tostring(btn.Text or "")
				st.patched = false
				st.spy = nil
			end

			if st.btn then
				local conns = connectionsOf(st.btn)
				local fns = {}
				for _, c in ipairs(conns) do
					local fn = connFunction(c)
					if fn then fns[#fns + 1] = fn end
				end
				if #fns > 0 then st.connFns = fns end
			end

			if not st.patched then
				for _, fn in ipairs(st.connFns) do
					local H = findAuthState(fn)
					if H then
						local picks = candidatesOf(H)
						if #picks > 0 then
							if installStub(H) then
								st.patched = true
								say("panel auth patched")
								break
							end
						end
					end
				end
			end

			if not st.patched and st.spy and st.spy.hit ~= nil then
				if commitSpy(st.spy) then
					st.spy = nil
					st.patched = true
					st.nextTry = now + 1.2
					say("spy pinned verify slot")
				end
			end

			if st.patched then
				if now >= st.first + 0.8 and now >= st.nextTry and st.tries < 8 then
					local cur = ""
					if st.btn then pcall(function() cur = tostring(st.btn.Text) end) end
					if cur ~= st.baseText then
						st.nextTry = now + 0.8
					else
						st.tries = st.tries + 1
						st.nextTry = now + 2.2
						if st.box then pcall(function() st.box.Text = AUTO_KEY end) end
						for _, fn in ipairs(st.connFns) do
							task.spawn(function() pcall(fn) end)
						end
					end
				end
			elseif st.spy ~= nil and st.spy.hit == nil then
				if now >= st.first + 0.8 and now >= st.nextTry and st.tries < 3 then
					st.tries = st.tries + 1
					st.nextTry = now + 2.2
					if st.box then pcall(function() st.box.Text = AUTO_KEY end) end
					for _, fn in ipairs(st.connFns) do
						task.spawn(function() pcall(fn) end)
					end
				end
			elseif not st.patched and st.spy == nil then
				if #st.connFns > 0 and now >= st.first + 2.0 and now >= st.nextTry and st.fallbackTries < 2 then
					st.fallbackTries = st.fallbackTries + 1
					st.nextTry = now + 3.0
					if st.box then pcall(function() st.box.Text = AUTO_KEY end) end
					for _, fn in ipairs(st.connFns) do
						task.spawn(function() pcall(fn) end)
					end
				end
			end
		end)
		if not okLoop then
			say("panel loop error: " .. tostring(err):sub(1, 120))
		end
		task.wait(0.2)
	end
end)

-- ------------------------------------------------------------------ runner
local function httpGet(url)
	local ok, body = pcall(function() return game:HttpGet(url) end)
	if ok and type(body) == "string" and #body > 0 then return body end
	if type(request) == "function" then
		local ok2, res = pcall(request, { Url = url, Method = "GET" })
		if ok2 and type(res) == "table" then
			local b = res.Body or res.body
			if type(b) == "string" and #b > 0 then return b end
		end
	end
	return nil
end

local function runTarget(target)
	local flag = "__rk21_" .. target.id
	if env[flag] then
		say(target.id .. " already armed this session")
		return true
	end
	for _, url in ipairs(target.sources) do
		local src = httpGet(url)
		if type(src) == "string" and #src > 0 then
			local fn, cerr = loadstring(src, "rk21-" .. target.id)
			if type(fn) == "function" then
				env[flag] = true
				S.armedTargets[#S.armedTargets + 1] = target.id
				task.spawn(function()
					local ok, err = pcall(fn)
					if not ok then
						say(target.id .. " run error: " .. tostring(err):sub(1, 160))
					end
				end)
				say(target.id .. " loaded (" .. #src .. " bytes)")
				return true
			end
			say(target.id .. " compile failed: " .. tostring(cerr):sub(1, 140))
		end
	end
	say(target.id .. " unreachable")
	return false
end

-- One hub at a time. The shim arms every sibling, but a run loads a single
-- target so seven UIs do not stack on top of each other. Call S.run(id) from
-- the executor to switch, or set __rk21_auto = {"main","dungeon"} to chain.
local function targetById(id)
	local want = normId(id)
	want = ALIASES[want] or want
	for _, t in ipairs(TARGETS) do
		if normId(t.id) == want then return t end
	end
	return nil
end

S.run = function(id)
	local t = targetById(id)
	if not t then
		say("unknown target " .. tostring(id) .. " - have: " .. table.concat((function()
			local ids = {}
			for _, x in ipairs(TARGETS) do ids[#ids + 1] = x.id end
			return ids
		end)(), ","))
		return false
	end
	return runTarget(t)
end

task.spawn(function()
	sleep(0.25)
	local queue = env.__rk21_auto
	if queue == nil then
		queue = { "main" }
	elseif type(queue) ~= "table" then
		queue = {}
	end
	for _, id in ipairs(queue) do
		S.run(id)
		sleep(1.2)
	end
	say("armed targets: " .. table.concat(S.armedTargets, ","))
end)

function S.off()
	for _, hooked in pairs(S.hooked) do
		if type(hooked) == "function" and type(restorefunction) == "function" then
			pcall(restorefunction, hooked)
		end
	end
	say("restored")
end

say("shim armed - " .. #TARGETS .. " siblings, key server shared")
