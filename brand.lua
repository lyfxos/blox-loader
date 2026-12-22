--!nocheck
-- RealKid menu branding: wallpaper logo + Discord tab.
-- Load this file, then call getgenv().rk_brand.start(). It watches CoreGui and
-- PlayerGui for the RealKid hub ScreenGui, swaps the top-bar logo and floating
-- open button to the embedded black-and-white wallpaper, and grafts a Discord
-- tab onto the hub's own tab bar. The tab page carries the invite link with
-- copy / join buttons.

local DISCORD = "https://discord.gg/f6cDFTp3Mu"
local DISCORD_LABEL = "discord.gg/f6cDFTp3Mu"
local MENU_IMAGE_FILE = "RealKidMenuImage.jpg"
local OLD_LOGO_ASSETS = { "96220014754961" }
local TAB_NAME = "RkDiscordTab"
local PAGE_NAME = "RkDiscordPage"
local HUB_NAMES = { "RealKid Hub", "RealKidHub", "RealKid", "RealKid Hub V5" }
local SKIP_GUIS = { RealKidHubPicker = true, KhangCracked = true, TrauHubKeySystem = true }

local env = _G
if type(getgenv) == "function" then
	local ok, g = pcall(getgenv)
	if ok and type(g) == "table" then env = g end
end

local B64_CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local B64_MAP = {}
for i = 1, #B64_CHARS do
	B64_MAP[B64_CHARS:byte(i)] = i - 1
end

local function decodeBase64(s)
	local out = {}
	local buf, bits = 0, 0
	for i = 1, #s do
		local v = B64_MAP[s:byte(i)]
		if v then
			buf = buf * 64 + v
			bits = bits + 6
			if bits >= 8 then
				bits = bits - 8
				local div = 2 ^ bits
				out[#out + 1] = string.char(math.floor(buf / div) % 256)
				buf = buf % div
			end
		end
	end
	return table.concat(out)
end

local function log(msg)
	pcall(function() print("[rk-brand] " .. tostring(msg)) end)
end

local function sleep(sec)
	if type(task) == "table" and type(task.wait) == "function" then
		pcall(task.wait, sec)
	elseif type(wait) == "function" then
		pcall(wait, sec)
	end
end

local function copyDiscord()
	pcall(function()
		if type(setclipboard) == "function" then
			setclipboard(DISCORD)
		elseif type(toclipboard) == "function" then
			toclipboard(DISCORD)
		end
	end)
end

local function normalizeAssetRef(v)
	if type(v) ~= "string" then return nil end
	v = v:match("^%s*(.-)%s*$")
	if v == "" then return nil end
	if v:match("^%d+$") then return "rbxassetid://" .. v end
	if v:find("^rbxasset", 1) or v:find("^https?://", 1) then return v end
	return nil
end

-- Embedded black-and-white wallpaper JPEG (20,264 bytes), assigned below.
local MENU_IMAGE_B64

local cachedImage
local function resolveImage()
	if cachedImage then return cachedImage end
	local custom = env.RealKidMenuImage
	if type(custom) == "string" and custom ~= "" then
		local direct = normalizeAssetRef(custom)
		if direct then
			cachedImage = direct
			return cachedImage
		end
		if type(getcustomasset) == "function" then
			local ok, path = pcall(getcustomasset, custom)
			if ok and type(path) == "string" and #path > 0 then
				cachedImage = path
				return cachedImage
			end
		end
	end
	if type(writefile) == "function" and type(getcustomasset) == "function" and type(MENU_IMAGE_B64) == "string" then
		local bytes = decodeBase64(MENU_IMAGE_B64)
		if #bytes > 100 then
			local okW = pcall(writefile, MENU_IMAGE_FILE, bytes)
			if okW then
				local okG, path = pcall(getcustomasset, MENU_IMAGE_FILE)
				if okG and type(path) == "string" and #path > 0 then
					cachedImage = path
					return cachedImage
				end
			end
		end
	end
	cachedImage = ""
	return cachedImage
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

local function isButton(d)
	local ok, cls = pcall(function() return d.ClassName end)
	return ok and (cls == "TextButton" or cls == "ImageButton")
end

local function buttonLabel(btn)
	local t = nil
	pcall(function()
		if type(btn.Text) == "string" and btn.Text ~= "" then t = btn.Text end
	end)
	if t then return t end
	local ok, kids = pcall(function() return btn:GetChildren() end)
	if ok then
		for _, c in ipairs(kids) do
			local cls = nil
			pcall(function() cls = c.ClassName end)
			if cls == "TextLabel" then
				pcall(function()
					if type(c.Text) == "string" and c.Text ~= "" and not t then t = c.Text end
				end)
			end
		end
	end
	return t or ""
end

-- The hub's tab bar is the one parent holding a run of same-size buttons.
local function findTabBar(gui)
	local groups = {}
	local ok, desc = pcall(function() return gui:GetDescendants() end)
	if not ok or type(desc) ~= "table" then return nil end
	for _, d in ipairs(desc) do
		if isButton(d) then
			local p = nil
			pcall(function() p = d.Parent end)
			if p and p ~= gui then
				local g = groups[p]
				if not g then
					g = {}
					groups[p] = g
				end
				g[#g + 1] = d
			end
		end
	end
	local best, bestScore = nil, 0
	for parent, btns in pairs(groups) do
		if #btns >= 3 and #btns <= 48 then
			local w0, h0 = 0, 0
			pcall(function()
				w0 = btns[1].AbsoluteSize.X
				h0 = btns[1].AbsoluteSize.Y
			end)
			local uniform = 0
			for _, b in ipairs(btns) do
				local w, h = 0, 0
				pcall(function()
					w = b.AbsoluteSize.X
					h = b.AbsoluteSize.Y
				end)
				if w > 0 and h > 0 and math.abs(w - w0) <= math.max(10, w0 * 0.4) and math.abs(h - h0) <= math.max(10, h0 * 0.4) then
					uniform = uniform + 1
				end
			end
			if uniform >= #btns - 1 and #btns > bestScore then
				best, bestScore = parent, #btns
			end
		end
	end
	return best
end

local function isOldLogo(img)
	if type(img) ~= "string" then return false end
	for i = 1, #OLD_LOGO_ASSETS do
		if img:find(OLD_LOGO_ASSETS[i], 1, true) then return true end
	end
	return false
end

local function setLabel(inst, text)
	pcall(function()
		if inst.Text ~= nil then inst.Text = text end
	end)
	local ok, kids = pcall(function() return inst:GetDescendants() end)
	if ok then
		for _, c in ipairs(kids) do
			local cls = nil
			pcall(function() cls = c.ClassName end)
			if cls == "TextLabel" then
				local cur = nil
				pcall(function() cur = c.Text end)
				if type(cur) == "string" and cur ~= "" then
					pcall(function() c.Text = text end)
				end
			end
		end
	end
end

local function buildPage(gui, mainFrame, image)
	local page = Instance.new("Frame")
	page.Name = PAGE_NAME
	page.Size = UDim2.fromScale(1, 1)
	page.Position = UDim2.fromOffset(0, 0)
	page.BackgroundColor3 = Color3.fromRGB(10, 12, 18)
	page.BackgroundTransparency = 0.02
	page.BorderSizePixel = 0
	page.Visible = false
	page.ZIndex = 120
	page.ClipsDescendants = true
	page.Parent = mainFrame

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = page

	if type(image) == "string" and image ~= "" then
		local art = Instance.new("ImageLabel")
		art.Name = "Wallpaper"
		art.Size = UDim2.fromScale(1, 1)
		art.BackgroundTransparency = 1
		art.Image = image
		art.ImageTransparency = 0.42
		art.ScaleType = Enum.ScaleType.Crop
		art.ZIndex = 120
		art.Parent = page
	end

	local scrim = Instance.new("Frame")
	scrim.Name = "Scrim"
	scrim.Size = UDim2.fromScale(1, 1)
	scrim.BackgroundColor3 = Color3.fromRGB(6, 8, 14)
	scrim.BackgroundTransparency = 0.3
	scrim.BorderSizePixel = 0
	scrim.ZIndex = 121
	scrim.Parent = page

	local line = Instance.new("Frame")
	line.Name = "AccentLine"
	line.Size = UDim2.new(1, 0, 0, 2)
	line.Position = UDim2.fromOffset(0, 0)
	line.BackgroundColor3 = Color3.fromRGB(0, 195, 255)
	line.BorderSizePixel = 0
	line.ZIndex = 122
	line.Parent = page
	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 195, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(150, 100, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 80, 180)),
	})
	grad.Parent = line

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.AnchorPoint = Vector2.new(0.5, 0)
	title.Position = UDim2.new(0.5, 0, 0, 54)
	title.Size = UDim2.new(1, -32, 0, 40)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBlack
	title.TextSize = 28
	title.TextColor3 = Color3.fromRGB(245, 248, 255)
	title.Text = "REALKID HUB"
	title.ZIndex = 123
	title.Parent = page

	local sub = Instance.new("TextLabel")
	sub.Name = "Sub"
	sub.AnchorPoint = Vector2.new(0.5, 0)
	sub.Position = UDim2.new(0.5, 0, 0, 96)
	sub.Size = UDim2.new(1, -32, 0, 18)
	sub.BackgroundTransparency = 1
	sub.Font = Enum.Font.GothamMedium
	sub.TextSize = 12
	sub.TextColor3 = Color3.fromRGB(150, 190, 235)
	sub.Text = "CỘNG ĐỒNG REALKID  •  DISCORD"
	sub.ZIndex = 123
	sub.Parent = page

	local card = Instance.new("Frame")
	card.Name = "Card"
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.new(0.5, 0, 0.54, 0)
	card.Size = UDim2.new(0, 360, 0, 190)
	card.BackgroundColor3 = Color3.fromRGB(16, 20, 32)
	card.BackgroundTransparency = 0.12
	card.BorderSizePixel = 0
	card.ZIndex = 123
	card.Parent = page
	local cardCorner = Instance.new("UICorner")
	cardCorner.CornerRadius = UDim.new(0, 14)
	cardCorner.Parent = card
	local cardStroke = Instance.new("UIStroke")
	cardStroke.Thickness = 1.2
	cardStroke.Color = Color3.fromRGB(110, 140, 220)
	cardStroke.Transparency = 0.45
	cardStroke.Parent = card

	local cardTitle = Instance.new("TextLabel")
	cardTitle.Position = UDim2.new(0, 20, 0, 16)
	cardTitle.Size = UDim2.new(1, -40, 0, 26)
	cardTitle.BackgroundTransparency = 1
	cardTitle.Font = Enum.Font.GothamBold
	cardTitle.TextSize = 16
	cardTitle.TextColor3 = Color3.fromRGB(240, 245, 255)
	cardTitle.TextXAlignment = Enum.TextXAlignment.Left
	cardTitle.Text = "Tham gia Discord RealKid"
	cardTitle.ZIndex = 124
	cardTitle.Parent = card

	local link = Instance.new("TextLabel")
	link.Name = "Link"
	link.Position = UDim2.new(0, 20, 0, 48)
	link.Size = UDim2.new(1, -40, 0, 24)
	link.BackgroundTransparency = 1
	link.Font = Enum.Font.GothamBold
	link.TextSize = 17
	link.TextColor3 = Color3.fromRGB(0, 210, 255)
	link.TextXAlignment = Enum.TextXAlignment.Left
	link.Text = DISCORD_LABEL
	link.ZIndex = 124
	link.Parent = card

	local join = Instance.new("TextButton")
	join.Name = "JoinBtn"
	join.Position = UDim2.new(0, 20, 0, 88)
	join.Size = UDim2.new(1, -40, 0, 42)
	join.BorderSizePixel = 0
	join.Font = Enum.Font.GothamBold
	join.TextSize = 14
	join.TextColor3 = Color3.fromRGB(255, 255, 255)
	join.Text = "THAM GIA DISCORD"
	join.ZIndex = 124
	join.Parent = card
	local joinCorner = Instance.new("UICorner")
	joinCorner.CornerRadius = UDim.new(0, 10)
	joinCorner.Parent = join
	local joinGrad = Instance.new("UIGradient")
	joinGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(70, 110, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 80, 255)),
	})
	joinGrad.Parent = join

	local copy = Instance.new("TextButton")
	copy.Name = "CopyBtn"
	copy.Position = UDim2.new(0, 20, 0, 138)
	copy.Size = UDim2.new(1, -40, 0, 34)
	copy.BackgroundColor3 = Color3.fromRGB(30, 36, 54)
	copy.BorderSizePixel = 0
	copy.Font = Enum.Font.GothamBold
	copy.TextSize = 12
	copy.TextColor3 = Color3.fromRGB(210, 220, 240)
	copy.Text = "SAO CHÉP LINK"
	copy.ZIndex = 124
	copy.Parent = card
	local copyCorner = Instance.new("UICorner")
	copyCorner.CornerRadius = UDim.new(0, 9)
	copyCorner.Parent = copy

	local function flashCopied(btn, normal)
		btn.Text = "ĐÃ SAO CHÉP LINK ✓"
		task.delay(1.6, function()
			pcall(function()
				if btn and btn.Parent then btn.Text = normal end
			end)
		end)
	end

	join.MouseButton1Click:Connect(function()
		copyDiscord()
		flashCopied(join, "THAM GIA DISCORD")
	end)
	copy.MouseButton1Click:Connect(function()
		copyDiscord()
		flashCopied(copy, "SAO CHÉP LINK")
	end)

	return page
end

local function ensurePage(gui, mainFrame, image)
	local ok, page = pcall(function() return gui:FindFirstChild(PAGE_NAME, true) end)
	if ok and page then return page end
	return buildPage(gui, mainFrame, image)
end

local function addDiscordTab(gui, image)
	local okE, existing = pcall(function() return gui:FindFirstChild(TAB_NAME, true) end)
	if okE and existing then return existing end

	local tabBar = findTabBar(gui)
	if not tabBar then return nil end

	local okC, kids = pcall(function() return tabBar:GetChildren() end)
	if not okC or type(kids) ~= "table" or #kids == 0 then return nil end
	local src = nil
	for i = #kids, 1, -1 do
		if isButton(kids[i]) then
			src = kids[i]
			break
		end
	end
	if not src then return nil end

	local okClone, tab = pcall(function() return src:Clone() end)
	if not okClone or not tab then return nil end
	tab.Name = TAB_NAME
	pcall(function()
		tab.LayoutOrder = (tonumber(src.LayoutOrder) or 0) + 1000
	end)
	pcall(function() tab.Visible = true end)
	pcall(function() tab.Active = true end)
	setLabel(tab, "Discord")
	-- Give the tab the wallpaper as its icon when it carries an ImageLabel.
	pcall(function()
		for _, c in ipairs(tab:GetDescendants()) do
			if c.ClassName == "ImageLabel" and type(image) == "string" and image ~= "" then
				c.Image = image
				c.ScaleType = Enum.ScaleType.Crop
				c.ImageTransparency = 0
				break
			end
		end
	end)
	tab.Parent = tabBar

	-- Walk up to the window frame that owns the tab bar; the Discord page
	-- covers that frame and sits above the hub's own pages.
	local mainFrame = tabBar
	local guard = 0
	while guard < 8 do
		guard = guard + 1
		local p = nil
		pcall(function() p = mainFrame.Parent end)
		if not p or p == gui then break end
		mainFrame = p
	end

	local function hidePage()
		local ok, page = pcall(function() return gui:FindFirstChild(PAGE_NAME, true) end)
		if ok and page then
			pcall(function() page.Visible = false end)
		end
	end

	pcall(function()
		tab.MouseButton1Click:Connect(function()
			local page = ensurePage(gui, mainFrame, image)
			pcall(function() page.Visible = true end)
		end)
	end)

	for _, b in ipairs(kids) do
		if isButton(b) and b ~= tab then
			pcall(function()
				b.MouseButton1Click:Connect(hidePage)
			end)
		end
	end

	return tab
end

local function applyLogo(gui, image)
	if type(image) ~= "string" or image == "" then return 0 end
	local ok, desc = pcall(function() return gui:GetDescendants() end)
	if not ok or type(desc) ~= "table" then return 0 end
	local changed = 0
	for _, d in ipairs(desc) do
		local cls = nil
		pcall(function() cls = d.ClassName end)
		if cls == "ImageLabel" or cls == "ImageButton" then
			local cur = nil
			pcall(function() cur = d.Image end)
			if cur ~= image then
				local hit = isOldLogo(cur)
				if not hit then
					-- Top-bar logo heuristic: square-ish image 28..128 px near
					-- the top edge of the window; window control icons are smaller.
					pcall(function()
						local parent = d.Parent
						local underPage = false
						while parent and parent ~= gui do
							if parent.Name == PAGE_NAME or parent.Name == TAB_NAME then underPage = true break end
							parent = parent.Parent
						end
						if underPage then return end
						local s = d.AbsoluteSize
						local p = d.AbsolutePosition
						local gs = gui.AbsoluteSize
						local gp = gui.AbsolutePosition
						if s.X >= 28 and s.Y >= 28 and s.X <= 128 and s.Y <= 128 and math.abs(s.X - s.Y) <= 24 then
							if p.Y <= gp.Y + 110 and gs.X > 0 and gs.Y > 0 then
								hit = true
							end
						end
					end)
				end
				if hit then
					local okS = pcall(function()
						d.Image = image
						d.ScaleType = Enum.ScaleType.Crop
					end)
					if okS then changed = changed + 1 end
				end
			end
		end
	end
	return changed
end

local function findHubGui()
	local fallback = nil
	for _, host in ipairs(guiHosts()) do
		local ok, kids = pcall(function() return host:GetChildren() end)
		if ok and type(kids) == "table" then
			for _, g in ipairs(kids) do
				local cls, name = nil, nil
				pcall(function()
					cls = g.ClassName
					name = g.Name
				end)
				if cls == "ScreenGui" and name and not SKIP_GUIS[name] then
					for _, hubName in ipairs(HUB_NAMES) do
						if name == hubName then return g end
					end
					if not fallback and findTabBar(g) then fallback = g end
				end
			end
		end
	end
	return fallback
end

local function applyAll(gui, image)
	local logo = applyLogo(gui, image)
	local tab = addDiscordTab(gui, image)
	return logo, tab ~= nil
end

local S = {
	DISCORD = DISCORD,
	DISCORD_LABEL = DISCORD_LABEL,
	applyAll = applyAll,
	findHubGui = findHubGui,
	resolveImage = resolveImage,
}

function S.applyNow()
	local gui = findHubGui()
	if not gui then return false end
	local image = resolveImage()
	local logo, tab = applyAll(gui, image)
	return true, logo, tab
end

function S.start()
	local gen = (tonumber(env.__rkBrandGen) or 0) + 1
	env.__rkBrandGen = gen
	local image = resolveImage()
	task.spawn(function()
		local absent = 0
		local logged = false
		while env.__rkBrandGen == gen do
			local gui = findHubGui()
			if gui then
				absent = 0
				local logo, tab = applyAll(gui, image)
				if not logged and (logo > 0 or tab) then
					log("applied logo=" .. tostring(logo) .. " tab=" .. tostring(tab))
					logged = true
				end
				sleep(0.4)
			else
				absent = absent + 1
				if absent > 900 then break end
				sleep(1.0)
			end
		end
	end)
end

function S.stop()
	env.__rkBrandGen = (tonumber(env.__rkBrandGen) or 0) + 1
end

env.rk_brand = S

MENU_IMAGE_B64 = [==[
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
hDYGcZIxjPlWVlB//9k=
]==]

return S
