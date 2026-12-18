--!nocheck
-- RealKid sibling script loader
-- Keyless: answers the auth handshake, patches the decoded payload after the
-- signature check, and falls back to filling any key panel with an arbitrary key.

-- --------------------------------------------------------------- branding
local DISCORD = "https://discord.gg/VGbMGQbhUf"
local DISCORD_LABEL = "discord.gg/VGbMGQbhUf"

task.spawn(function()
	pcall(function()
		local Players = game:GetService("Players")
		local TweenService = game:GetService("TweenService")

		local DURATION = 14
		local W, H = 440, 140

		local hosts = {}
		local okC, cg = pcall(function() return game:GetService("CoreGui") end)
		if okC and cg then hosts[#hosts + 1] = cg end
		local okP, pg = pcall(function() return Players.LocalPlayer:WaitForChild("PlayerGui", 5) end)
		if okP and pg then hosts[#hosts + 1] = pg end

		local gui
		for _, h in ipairs(hosts) do
			pcall(function()
				local old = h:FindFirstChild("KhangCracked")
				if old then old:Destroy() end
				local g = Instance.new("ScreenGui")
				g.Name = "KhangCracked"
				g.ResetOnSpawn = false
				g.IgnoreGuiInset = true
				g.DisplayOrder = 999
				g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
				g.Parent = h
				gui = g
			end)
			if gui then break end
		end
		if not gui then return end

		-- soft glow behind the card
		local glow = Instance.new("Frame")
		glow.Name = "Glow"
		glow.AnchorPoint = Vector2.new(0.5, 0)
		glow.Position = UDim2.new(0.5, 0, 0, -190)
		glow.Size = UDim2.new(0, W + 14, 0, H + 14)
		glow.BackgroundColor3 = Color3.fromRGB(84, 110, 255)
		glow.BackgroundTransparency = 0.86
		glow.BorderSizePixel = 0
		glow.Parent = gui
		local glowCorner = Instance.new("UICorner")
		glowCorner.CornerRadius = UDim.new(0, 21)
		glowCorner.Parent = glow

		local card = Instance.new("Frame")
		card.Name = "Card"
		card.AnchorPoint = Vector2.new(0.5, 0)
		card.Position = UDim2.new(0.5, 0, 0, -190)
		card.Size = UDim2.new(0, W, 0, H)
		card.BackgroundColor3 = Color3.fromRGB(16, 16, 28)
		card.BackgroundTransparency = 0.02
		card.BorderSizePixel = 0
		card.ClipsDescendants = true
		card.Parent = gui

		local cardCorner = Instance.new("UICorner")
		cardCorner.CornerRadius = UDim.new(0, 16)
		cardCorner.Parent = card

		local bgGrad = Instance.new("UIGradient")
		bgGrad.Rotation = 35
		bgGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(17, 18, 34)),
			ColorSequenceKeypoint.new(0.55, Color3.fromRGB(24, 22, 46)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(38, 22, 68)),
		})
		bgGrad.Parent = card

		-- decorative blobs
		local blobA = Instance.new("Frame")
		blobA.Size = UDim2.new(0, 170, 0, 170)
		blobA.Position = UDim2.new(1, -85, 0, -100)
		blobA.BackgroundColor3 = Color3.fromRGB(112, 76, 255)
		blobA.BackgroundTransparency = 0.88
		blobA.BorderSizePixel = 0
		blobA.Parent = card
		local blobACorner = Instance.new("UICorner")
		blobACorner.CornerRadius = UDim.new(1, 0)
		blobACorner.Parent = blobA

		local blobB = Instance.new("Frame")
		blobB.Size = UDim2.new(0, 150, 0, 150)
		blobB.Position = UDim2.new(0, -70, 1, -60)
		blobB.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
		blobB.BackgroundTransparency = 0.9
		blobB.BorderSizePixel = 0
		blobB.Parent = card
		local blobBCorner = Instance.new("UICorner")
		blobBCorner.CornerRadius = UDim.new(1, 0)
		blobBCorner.Parent = blobB

		-- gradient border
		local stroke = Instance.new("UIStroke")
		stroke.Thickness = 1.5
		stroke.Transparency = 0.45
		stroke.Parent = card
		local strokeGrad = Instance.new("UIGradient")
		strokeGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 190, 255)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(150, 120, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 90, 190)),
		})
		strokeGrad.Parent = stroke

		-- K badge
		local badge = Instance.new("Frame")
		badge.Name = "Badge"
		badge.Position = UDim2.new(0, 18, 0, 16)
		badge.Size = UDim2.new(0, 46, 0, 46)
		badge.BackgroundColor3 = Color3.fromRGB(80, 90, 255)
		badge.BorderSizePixel = 0
		badge.Parent = card
		local badgeCorner = Instance.new("UICorner")
		badgeCorner.CornerRadius = UDim.new(0, 13)
		badgeCorner.Parent = badge
		local badgeGrad = Instance.new("UIGradient")
		badgeGrad.Rotation = 45
		badgeGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 200, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(140, 80, 255)),
		})
		badgeGrad.Parent = badge
		local badgeStroke = Instance.new("UIStroke")
		badgeStroke.Thickness = 1
		badgeStroke.Color = Color3.fromRGB(255, 255, 255)
		badgeStroke.Transparency = 0.55
		badgeStroke.Parent = badge
		local badgeText = Instance.new("TextLabel")
		badgeText.Size = UDim2.new(1, 0, 1, 0)
		badgeText.BackgroundTransparency = 1
		badgeText.Font = Enum.Font.GothamBlack
		badgeText.Text = "K"
		badgeText.TextColor3 = Color3.fromRGB(255, 255, 255)
		badgeText.TextSize = 24
		badgeText.Parent = badge

		local title = Instance.new("TextLabel")
		title.Name = "Title"
		title.Position = UDim2.new(0, 78, 0, 9)
		title.Size = UDim2.new(1, -180, 0, 26)
		title.BackgroundTransparency = 1
		title.Font = Enum.Font.GothamBlack
		title.Text = "CRACKED BY KHANG"
		title.TextColor3 = Color3.fromRGB(255, 255, 255)
		title.TextSize = 18
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.Parent = card

		local sub = Instance.new("TextLabel")
		sub.Name = "Subtitle"
		sub.Position = UDim2.new(0, 78, 0, 35)
		sub.Size = UDim2.new(1, -100, 0, 18)
		sub.BackgroundTransparency = 1
		sub.Font = Enum.Font.GothamMedium
		sub.Text = "Discord  •  " .. DISCORD_LABEL
		sub.TextColor3 = Color3.fromRGB(150, 200, 255)
		sub.TextSize = 13
		sub.TextXAlignment = Enum.TextXAlignment.Left
		sub.Parent = card

		-- keyless pill
		local pill = Instance.new("Frame")
		pill.Name = "Pill"
		pill.AnchorPoint = Vector2.new(1, 0)
		pill.Position = UDim2.new(1, -18, 0, 14)
		pill.Size = UDim2.new(0, 78, 0, 20)
		pill.BackgroundColor3 = Color3.fromRGB(16, 52, 38)
		pill.BackgroundTransparency = 0.15
		pill.BorderSizePixel = 0
		pill.Parent = card
		local pillCorner = Instance.new("UICorner")
		pillCorner.CornerRadius = UDim.new(1, 0)
		pillCorner.Parent = pill
		local pillStroke = Instance.new("UIStroke")
		pillStroke.Thickness = 1
		pillStroke.Color = Color3.fromRGB(60, 220, 140)
		pillStroke.Transparency = 0.55
		pillStroke.Parent = pill
		local dot = Instance.new("Frame")
		dot.Size = UDim2.new(0, 6, 0, 6)
		dot.Position = UDim2.new(0, 9, 0.5, -3)
		dot.BackgroundColor3 = Color3.fromRGB(60, 230, 140)
		dot.BorderSizePixel = 0
		dot.Parent = pill
		local dotCorner = Instance.new("UICorner")
		dotCorner.CornerRadius = UDim.new(1, 0)
		dotCorner.Parent = dot
		local pillText = Instance.new("TextLabel")
		pillText.Position = UDim2.new(0, 20, 0, 0)
		pillText.Size = UDim2.new(1, -24, 1, 0)
		pillText.BackgroundTransparency = 1
		pillText.Font = Enum.Font.GothamBold
		pillText.Text = "KEYLESS"
		pillText.TextColor3 = Color3.fromRGB(120, 240, 170)
		pillText.TextSize = 10
		pillText.TextXAlignment = Enum.TextXAlignment.Left
		pillText.Parent = pill

		local divider = Instance.new("Frame")
		divider.Position = UDim2.new(0, 18, 0, 66)
		divider.Size = UDim2.new(1, -36, 0, 1)
		divider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		divider.BackgroundTransparency = 0.88
		divider.BorderSizePixel = 0
		divider.Parent = card

		local function copyLink()
			pcall(function()
				if type(setclipboard) == "function" then
					setclipboard(DISCORD)
				elseif type(toclipboard) == "function" then
					toclipboard(DISCORD)
				end
			end)
		end

		local function makeBtn(name, text, cx, w, h, gradient)
			local b = Instance.new("TextButton")
			b.Name = name
			b.AnchorPoint = Vector2.new(0.5, 0.5)
			b.Position = UDim2.new(0, cx, 0, 98)
			b.Size = UDim2.new(0, w, 0, h)
			b.BackgroundColor3 = gradient and Color3.fromRGB(90, 96, 245) or Color3.fromRGB(34, 38, 62)
			b.BorderSizePixel = 0
			b.AutoButtonColor = false
			b.Font = Enum.Font.GothamBold
			b.Text = text
			b.TextColor3 = Color3.fromRGB(255, 255, 255)
			b.TextSize = 13
			b.Parent = card

			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0, 10)
			c.Parent = b

			if gradient then
				local g = Instance.new("UIGradient")
				g.Rotation = 20
				g.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(88, 101, 242)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(140, 82, 255)),
				})
				g.Parent = b
			end

			local s = Instance.new("UIStroke")
			s.Thickness = 1
			s.Color = gradient and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(120, 140, 210)
			s.Transparency = gradient and 0.7 or 0.55
			s.Parent = b

			b.MouseEnter:Connect(function()
				TweenService:Create(b, TweenInfo.new(0.15, Enum.EasingStyle.Quad), {
					Size = UDim2.new(0, w + 4, 0, h + 2),
				}):Play()
				s.Transparency = gradient and 0.35 or 0.15
			end)
			b.MouseLeave:Connect(function()
				TweenService:Create(b, TweenInfo.new(0.15, Enum.EasingStyle.Quad), {
					Size = UDim2.new(0, w, 0, h),
				}):Play()
				s.Transparency = gradient and 0.7 or 0.55
			end)

			return b
		end

		local copyBtn = makeBtn("CopyBtn", "Copy Link", 107, 178, 40, false)
		local joinBtn = makeBtn("JoinBtn", "Join Discord", 314, 216, 40, true)

		local function flash(btn, text, done)
			btn.Text = text
			if done then return end
			task.delay(1.8, function()
				if btn.Parent then btn.Text = text == "Copied!" and "Copy Link" or "Join Discord" end
			end)
		end

		copyBtn.MouseButton1Click:Connect(function()
			copyLink()
			copyBtn.Text = "Copied!"
			task.delay(1.8, function()
				if copyBtn.Parent then copyBtn.Text = "Copy Link" end
			end)
		end)

		joinBtn.MouseButton1Click:Connect(function()
			copyLink()
			joinBtn.Text = "Copied! Paste in browser"
			task.delay(2.4, function()
				if joinBtn.Parent then joinBtn.Text = "Join Discord" end
			end)
		end)

		-- countdown bar
		local barBg = Instance.new("Frame")
		barBg.Position = UDim2.new(0, 0, 1, -3)
		barBg.Size = UDim2.new(1, 0, 0, 3)
		barBg.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		barBg.BackgroundTransparency = 0.9
		barBg.BorderSizePixel = 0
		barBg.Parent = card
		local barFill = Instance.new("Frame")
		barFill.Position = UDim2.new(0, 0, 0, 0)
		barFill.Size = UDim2.new(1, 0, 1, 0)
		barFill.BackgroundColor3 = Color3.fromRGB(90, 200, 255)
		barFill.BorderSizePixel = 0
		barFill.Parent = barBg
		local barGrad = Instance.new("UIGradient")
		barGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 210, 255)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(140, 110, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 90, 190)),
		})
		barGrad.Parent = barFill

		-- gloss sweep
		local sheen = Instance.new("Frame")
		sheen.Name = "Sheen"
		sheen.Size = UDim2.new(0, 90, 1, 0)
		sheen.Position = UDim2.new(0, -130, 0, 0)
		sheen.Rotation = 16
		sheen.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		sheen.BackgroundTransparency = 0.82
		sheen.BorderSizePixel = 0
		sheen.Parent = card
		local sheenGrad = Instance.new("UIGradient")
		sheenGrad.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0),
			NumberSequenceKeypoint.new(1, 1),
		})
		sheenGrad.Parent = sheen

		local alive = true

		-- entrance
		local enterInfo = TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		TweenService:Create(card, enterInfo, { Position = UDim2.new(0.5, 0, 0, 18) }):Play()
		TweenService:Create(glow, enterInfo, { Position = UDim2.new(0.5, 0, 0, 14) }):Play()

		-- countdown
		TweenService:Create(barFill, TweenInfo.new(DURATION, Enum.EasingStyle.Linear), {
			Size = UDim2.new(0, 0, 1, 0),
		}):Play()

		-- ambient pulse on the glow
		task.spawn(function()
			while alive do
				local up = TweenService:Create(glow, TweenInfo.new(1.8, Enum.EasingStyle.Sine), { BackgroundTransparency = 0.78 })
				up:Play()
				up.Completed:Wait()
				if not alive then break end
				local down = TweenService:Create(glow, TweenInfo.new(1.8, Enum.EasingStyle.Sine), { BackgroundTransparency = 0.9 })
				down:Play()
				down.Completed:Wait()
			end
		end)

		-- periodic gloss sweep
		task.spawn(function()
			task.wait(0.7)
			while alive do
				local sweep = TweenService:Create(sheen, TweenInfo.new(1.05, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
					Position = UDim2.new(1, 140, 0, 0),
				})
				sweep:Play()
				sweep.Completed:Wait()
				if not alive then break end
				sheen.Position = UDim2.new(0, -130, 0, 0)
				task.wait(3.2)
			end
		end)

		task.delay(DURATION, function()
			alive = false
			local outInfo = TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			TweenService:Create(card, outInfo, { Position = UDim2.new(0.5, 0, 0, -190) }):Play()
			TweenService:Create(glow, outInfo, { Position = UDim2.new(0.5, 0, 0, -190) }):Play()
			task.wait(0.45)
			gui:Destroy()
		end)
	end)
end)

-- ---------------------------------------------------------- executor compat
if type(hookfunction) ~= "function" then
	hookfunction = hookfunc
end
if type(hookfunction) ~= "function" then
	error("[Khang] executor missing hookfunction - use Real / Solara / Delta / Xeno", 0)
end


-- ------------------------------------------------------------------- config
do
	local g = getgenv()
	if type(g.Key) ~= "string" or g.Key == "" then g.Key = "realkid" end
	
	if type(g.config) ~= "table" then
		g.config = {
			Key = g.Key,
			Language = "vi",
			Enabled = true,
			["Auto Load"] = true,
			FPS = 60,
			TweenSpeed = 200,
			Team = "Marines",
			AutoTrial = true,
			AutoUpgradeRace = true,
			HelpGhoulV3 = false,
			Main = { Account = {}, Tier = 6, Gear = "A-B-A" },
			Help = { Account = { "", "" }, Reset = true },
			Fruit = { Random = false, Store = false },
			Webhook = { Enabled = false, Url = "", PingMode = "Không ping", UserId = "" },
			trainingAreas = "Bone",
			HopNear = false,
			HopFullMoon = true,
		}
	elseif type(g.config.Key) ~= "string" or g.config.Key == "" then
		g.config.Key = g.Key
	end

end

-- ------------------------------------------------------ auth responder (rk14)
-- Nothing is replayed from a fixed capture: the real handshake runs, the worker
-- signs its own reply, the client verifies that signature, and only then is the
-- decoded table flipped to AUTHORIZED.  Signature stays valid because RS256
-- covers the encoded payload string, not the table the client reads afterwards.
local env = getgenv and getgenv() or _G
local prev = env.__rk14
if type(prev) == "table" and type(prev.off) == "function" then pcall(prev.off) end

local S = { old = {}, envelope = nil, lastReq = nil, patched = 0, seen = {} }
env.__rk14 = S

local FALLBACK_CHALLENGE = "15ab08dac609798153f79bd1344b0c8ff7ced869b1246f6711816639b228a446"
local FALLBACK_ENVELOPE = '{"version":4,"alg":"RS256","kid":"a987fcfbfc8fc7e5","payload":"eyJ2ZXJzaW9uIjo0LCJhdWRpZW5jZSI6InJlYWxraWQtYXV0aCIsIm5vbmNlIjoiQkE0OEREQTUtRkRENi00REI5LUJDMUItNDJBQzU0QzM3RUE2IiwiaHdpZCI6IjM2MDk0YTY3NmE2NjNkZGU4MDc5ZjFmOTFhMGVjZWIwMDVkOTI3MGI0Njc3YzFkZTgwMzlmMDc0ZDNlMjJkMTkiLCJod2lkMiI6IkFDN0E2NTA5LTdEQzMtNEYzQS04QjM0LTI4OENBQTg0QkQ3MSIsImtleUhhc2giOiI5NmQ3MTBhMGM4M2ExYmM4YjRiZTljMDUyZDlmOTI0Zjk3MzkwZGQ4N2FjM2IyNTdkNmQ2ZWFjMjZkNjAyMzc3Iiwic2NyaXB0SWQiOiJtYWluIiwiam9iSWQiOiI3NTg2OGFhZS1lMGJhLTQxOTItODE5Yi04NmZkNjdjYzg0YjAiLCJjaGFsbGVuZ2UiOiIxNWFiMDhkYWM2MDk3OTgxNTNmNzliZDEzNDRiMGM4ZmY3Y2VkODY5YjEyNDZmNjcxMTgxNjYzOWIyMjhhNDQ2Iiwic3RhdHVzIjoiSU5WQUxJRCJ9","signature":"HskTr-74kmiLYvguQh5QGP7rkqz1KqqEo5Qf5t7oIl86q-WVL7cJqVuU06-aqfY-Lo-XtxxgEv2k62Bt5OjMxbDHiMkYuHnS2jSh783xAbZRtaVFnrbi_FhjGs6-3Us_X6cJs17Z3HjJOxk-H-HUDtATPCaOBASt_exa-hqWxtz1cLS1gCxHQj23gi03uAiLv1DivpXj0wtIQCE09Su7BV39tputPWnWcsGqeSW_jt3IzxSaOP8L7aUD2UolNqF2MKDKXnDpT1wvIjxr8_503K5AT2XefKU4qoq0tEAPV_Yx5-_smRlmBa1jWG5Q36vEyifg5pIaywMk0BoLgKe5DA"}'

local function say(...)
	local n = select("#", ...)
	local parts = table.create(n)
	for i = 1, n do parts[i] = tostring((select(i, ...))) end
	print("[rk14] " .. table.concat(parts, " "))
end

local function field(src, name)
	if type(src) ~= "string" then return nil end
	return src:match('"' .. name .. '"%s*:%s*"([^"]*)"')
end

local function actionOf(body)
	return field(body, "action")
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

local function note(label, action, url)
	local key = label .. ":" .. tostring(action)
	if S.seen[key] then return end
	S.seen[key] = true
	say("req " .. key .. " " .. tostring(url):sub(1, 90))
end

local function wireRequest(label, fn)
	if type(fn) ~= "function" then return end
	local old
	old = hookfunction(fn, function(opts, ...)
		local url = type(opts) == "table" and (opts.Url or opts.url) or tostring(opts)
		local body = type(opts) == "table" and (opts.Body or opts.body) or nil
		local action = actionOf(body)
		if action == "auth" then S.lastReq = body end
		if action then note(label, action, url) end

		local ok, res = pcall(old, opts, ...)
		if not ok then
			if action == "challenge" then return synthetic(FALLBACK_CHALLENGE, "text/plain") end
			if action == "auth" then return synthetic(S.envelope or FALLBACK_ENVELOPE, "application/json") end
			return { StatusCode = 500, StatusMessage = "ERR", Headers = {}, Body = "", Success = false }
		end

		if hasSignature(res) then
			S.envelope = res.Body
		elseif action == "auth" then
			say("worker reply had no envelope, serving cached")
			return synthetic(S.envelope or FALLBACK_ENVELOPE, "application/json")
		elseif action == "challenge" then
			local b = type(res) == "table" and res.Body or nil
			if type(b) ~= "string" or #b < 32 then
				return synthetic(FALLBACK_CHALLENGE, "text/plain")
			end
		end
		return res
	end)
	S.old[label] = old
	say("hook " .. label)
end

local function wireGet(label, fn)
	if type(fn) ~= "function" then return end
	local old
	old = hookfunction(fn, function(self, url, ...)
		local ok, res = pcall(old, self, url, ...)
		if not ok then
			if type(url) == "string" and url:find("challenge", 1, true) then
				return FALLBACK_CHALLENGE
			end
			error(res, 0)
		end
		return res
	end)
	S.old[label] = old
	say("hook " .. label)
end

wireRequest("env.request", env.request)
wireRequest("env.http_request", env.http_request)
if type(http) == "table" then wireRequest("http.request", http.request) end
if type(syn) == "table" then wireRequest("syn.request", syn.request) end

do
	local ok, hg = pcall(function() return game.HttpGet end)
	if ok then wireGet("game.HttpGet", hg) end
end

do
	local ok, getAsync = pcall(function() return game:GetService("HttpService").GetAsync end)
	if ok then wireGet("HttpService.GetAsync", getAsync) end
end

-- ------------------------------------------------------------------- patch
do
	local HS = game:GetService("HttpService")
	local jd = HS.JSONDecode
	local old
	old = hookfunction(jd, function(self, body, ...)
		local out = old(self, body, ...)
		if type(out) == "table"
			and type(out.audience) == "string"
			and (out.status ~= nil or out.keyHash ~= nil or out.authorized ~= nil) then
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
			out.precheck = { 2139725016, 1124097443, 1370548606, 106790757 }
			S.patched = S.patched + 1
			say("payload patched #" .. S.patched)
		end
		return out
	end)
	S.old.jsondecode = old
	say("hook JSONDecode")
end

function S.off()
	for label, orig in pairs(S.old) do
		if type(orig) == "function" then pcall(restorefunction, orig) end
	end
	say("restored")
end

say("armed  patched=" .. S.patched)

-- ------------------------------------------------------------------- target
local SOURCES = {
	"https://cdn.jsdelivr.net/gh/lyfxos/blox-loader@main/src_kaitunv4.lua",
	"https://raw.githubusercontent.com/lyfxos/blox-loader/main/src_kaitunv4.lua",
	"https://cdnrealkidhub.pages.dev/kaitunv4.lua",
}

local function httpGet(url)
	local ok, body = pcall(function() return game:HttpGet(url) end)
	if ok and type(body) == "string" and #body > 0 then return body end
	if type(request) == "function" then
		local ok2, res = pcall(request, { Url = url, Method = "GET" })
		if ok2 and type(res) == "table" and type(res.Body) == "string" and #res.Body > 0 then
			return res.Body
		end
	end
	return nil
end

task.spawn(function()
	for i, url in ipairs(SOURCES) do
		local src = httpGet(url)
		if src then
			local fn, cerr = loadstring(src)
			if type(fn) == "function" then
				local ok, err = pcall(fn)
				if ok then return end
				print("[rk14] run failed (" .. i .. "): " .. tostring(err))
			else
				print("[rk14] compile failed (" .. i .. "): " .. tostring(cerr))
			end
		else
			print("[rk14] fetch failed (" .. i .. ")")
		end
	end
end)
local function showKeyHint()
	task.spawn(function()
		pcall(function()
			local Players = game:GetService("Players")
			local TweenService = game:GetService("TweenService")
			local hosts = {}
			local okC, cg = pcall(function() return game:GetService("CoreGui") end)
			if okC and cg then hosts[#hosts + 1] = cg end
			local okP, pg = pcall(function() return Players.LocalPlayer:WaitForChild("PlayerGui", 5) end)
			if okP and pg then hosts[#hosts + 1] = pg end

			local sg
			for _, h in ipairs(hosts) do
				pcall(function()
					local old = h:FindFirstChild("KhangKeyHint")
					if old then old:Destroy() end
					local g = Instance.new("ScreenGui")
					g.Name = "KhangKeyHint"
					g.ResetOnSpawn = false
					g.IgnoreGuiInset = true
					g.DisplayOrder = 998
					g.Parent = h
					sg = g
				end)
				if sg then break end
			end
			if not sg then return end

			local box = Instance.new("Frame")
			box.Name = "Box"
			box.AnchorPoint = Vector2.new(0.5, 1)
			box.Position = UDim2.new(0.5, 0, 1, 130)
			box.Size = UDim2.new(0, 480, 0, 62)
			box.BackgroundColor3 = Color3.fromRGB(14, 16, 28)
			box.BackgroundTransparency = 0.08
			box.BorderSizePixel = 0
			box.Parent = sg
			local bc = Instance.new("UICorner")
			bc.CornerRadius = UDim.new(0, 14)
			bc.Parent = box
			local bs = Instance.new("UIStroke")
			bs.Thickness = 1.5
			bs.Transparency = 0.4
			bs.Parent = box
			local bsg = Instance.new("UIGradient")
			bsg.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 190, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(140, 90, 255)),
			})
			bsg.Parent = bs

			local line1 = Instance.new("TextLabel")
			line1.Position = UDim2.new(0, 16, 0, 10)
			line1.Size = UDim2.new(1, -32, 0, 22)
			line1.BackgroundTransparency = 1
			line1.Font = Enum.Font.GothamBold
			line1.Text = "Nhập bất kỳ cái gì vào ô để đăng nhập"
			line1.TextColor3 = Color3.fromRGB(255, 255, 255)
			line1.TextSize = 14
			line1.Parent = box

			local line2 = Instance.new("TextLabel")
			line2.Position = UDim2.new(0, 16, 0, 32)
			line2.Size = UDim2.new(1, -32, 0, 20)
			line2.BackgroundTransparency = 1
			line2.Font = Enum.Font.GothamMedium
			line2.Text = "Type anything in the box to log in"
			line2.TextColor3 = Color3.fromRGB(150, 200, 255)
			line2.TextSize = 12
			line2.Parent = box

			local enterInfo = TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			TweenService:Create(box, enterInfo, { Position = UDim2.new(0.5, 0, 1, -36) }):Play()

			task.delay(8, function()
				local outInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
				TweenService:Create(box, outInfo, { Position = UDim2.new(0.5, 0, 1, 120) }):Play()
				task.wait(0.4)
				if sg.Parent then sg:Destroy() end
			end)
		end)
	end)
end


-- ------------------------------------------------- generic key panel fallback
-- If the auth responder never fires (custom JSON parser inside the chunk), this
-- fills any key-looking text box and presses the matching button.
local function press(sig)
	if type(sig) == "nil" then return false end
	if type(firesignal) == "function" then
		local ok = pcall(firesignal, sig)
		if ok then return true end
	end
	if type(getconnections) == "function" then
		local ok, list = pcall(getconnections, sig)
		if ok and type(list) == "table" and #list > 0 then
			for _, c in ipairs(list) do pcall(function() c:Fire() end) end
			return true
		end
	end
	return false
end

local function buttonWanted(text)
	local t = tostring(text or ""):lower()
	for _, needle in ipairs({ "kiểm tra", "kiem tra", "check", "login", "đăng nhập", "dang nhap",
		"xác nhận", "xac nhan", "submit", "continue", "enter", "lấy key", "lay key",
		"nhận key", "nhan key", "bắt đầu", "bat dau", "start", "key" }) do
		if t:find(needle, 1, true) then return true end
	end
	return false
end

local function guiLooksKey(gui)
	local name = tostring(gui.Name or ""):lower()
	if name:find("key", 1, true) or name:find("khóa", 1, true) or name:find("khoa", 1, true) then
		return true
	end
	for _, d in ipairs(gui:GetDescendants()) do
		if d:IsA("TextLabel") or d:IsA("TextButton") then
			local t = tostring(d.Text or ""):lower()
			if t:find("key", 1, true) or t:find("khóa", 1, true) or t:find("khoa", 1, true)
				or t:find("đăng nhập", 1, true) or t:find("dang nhap", 1, true) then
				return true
			end
		end
	end
	return false
end

local function tryKeyPanels(used, key)
	local Players = game:GetService("Players")
	local hosts = {}
	local okC, cg = pcall(function() return game:GetService("CoreGui") end)
	if okC and cg then hosts[#hosts + 1] = cg end
	local plr = Players.LocalPlayer
	local pg = plr and plr:FindFirstChild("PlayerGui")
	if pg then hosts[#hosts + 1] = pg end

	local acted = false
	for _, host in ipairs(hosts) do
		for _, gui in ipairs(host:GetChildren()) do
			if gui:IsA("ScreenGui") and guiLooksKey(gui) then
				local box, btn
				for _, d in ipairs(gui:GetDescendants()) do
					if not box and d:IsA("TextBox") then box = d end
					if not btn and d:IsA("TextButton") and buttonWanted(d.Text) then btn = d end
				end
				if box then
					if box.Text == "" then
						box.Text = key
						acted = true
					end
					if btn and not used[btn] then
						used[btn] = true
						local fired = press(btn.MouseButton1Click)
						if not fired then fired = press(btn.Activated) end
						if fired then
							print("[rk14] key panel pressed (" .. tostring(gui.Name) .. ")")
							acted = true
						end
					end
				end
			end
		end
	end
	return acted
end

task.spawn(function()
	local Players = game:GetService("Players")
	local plr = Players.LocalPlayer
	for _ = 1, 150 do
		if plr then break end
		task.wait(0.1)
		plr = Players.LocalPlayer
	end
	if not plr then return end
	local key = "realkid"
	local canHash = type(crypt) == "table" and type(crypt.hash) == "function"
	if canHash then
		local okh = pcall(crypt.hash, key, "sha256")
		canHash = okh
	end
	if not canHash then key = "REALKIDFREE" end

	local used = {}
	for _ = 1, 180 do
		local ok, acted = pcall(tryKeyPanels, used, key)
		if ok and acted then showKeyHint() end
		task.wait(1)
	end
end)
