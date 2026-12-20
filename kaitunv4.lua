--!nocheck
-- RealKid sibling script loader
-- Keyless: answers the auth handshake, patches the decoded payload after the
-- signature check, and bypasses any remaining key panel by patching its auth
-- closure in memory (any key gets in) with direct callback invocation.

-- --------------------------------------------------------------- branding
local DISCORD = "https://discord.gg/VGbMGQbhUf"
local DISCORD_LABEL = "discord.gg/VGbMGQbhUf"

task.spawn(function()
	pcall(function()
		local Players = game:GetService("Players")
		local TweenService = game:GetService("TweenService")

		local DURATION = 14
		local W, H = 460, 148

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

		local function rgb(r, g, b)
			return Color3.fromRGB(r, g, b)
		end

		local function corner(inst, radius)
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0, radius)
			c.Parent = inst
			return c
		end

		local function stroke(inst, thickness, color, transparency)
			local s = Instance.new("UIStroke")
			s.Thickness = thickness
			s.Color = color
			s.Transparency = transparency
			s.Parent = inst
			return s
		end

		-- soft outer glow
		local glow = Instance.new("Frame")
		glow.Name = "Glow"
		glow.AnchorPoint = Vector2.new(0.5, 0)
		glow.Position = UDim2.new(0.5, 0, 0, -220)
		glow.Size = UDim2.new(0, W + 20, 0, H + 20)
		glow.BackgroundColor3 = rgb(74, 88, 255)
		glow.BackgroundTransparency = 0.9
		glow.BorderSizePixel = 0
		glow.Parent = gui
		corner(glow, 24)

		local card = Instance.new("Frame")
		card.Name = "Card"
		card.AnchorPoint = Vector2.new(0.5, 0)
		card.Position = UDim2.new(0.5, 0, 0, -220)
		card.Size = UDim2.new(0, W, 0, H)
		card.BackgroundColor3 = rgb(12, 13, 25)
		card.BackgroundTransparency = 0.02
		card.BorderSizePixel = 0
		card.ClipsDescendants = true
		card.Parent = gui
		corner(card, 18)

		local bgGrad = Instance.new("UIGradient")
		bgGrad.Rotation = 32
		bgGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, rgb(12, 13, 24)),
			ColorSequenceKeypoint.new(0.56, rgb(18, 16, 38)),
			ColorSequenceKeypoint.new(1, rgb(33, 20, 62)),
		})
		bgGrad.Parent = card

		-- ambient colour blobs
		local blobA = Instance.new("Frame")
		blobA.Size = UDim2.new(0, 190, 0, 190)
		blobA.Position = UDim2.new(1, -100, 0, -112)
		blobA.BackgroundColor3 = rgb(96, 72, 255)
		blobA.BackgroundTransparency = 0.88
		blobA.BorderSizePixel = 0
		blobA.Parent = card
		corner(blobA, 999)

		local blobB = Instance.new("Frame")
		blobB.Size = UDim2.new(0, 170, 0, 170)
		blobB.Position = UDim2.new(0, -82, 1, -74)
		blobB.BackgroundColor3 = rgb(0, 170, 255)
		blobB.BackgroundTransparency = 0.91
		blobB.BorderSizePixel = 0
		blobB.Parent = card
		corner(blobB, 999)

		-- gradient rim
		local rim = stroke(card, 1.5, rgb(255, 255, 255), 0.35)
		local rimGrad = Instance.new("UIGradient")
		rimGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, rgb(0, 195, 255)),
			ColorSequenceKeypoint.new(0.5, rgb(148, 122, 255)),
			ColorSequenceKeypoint.new(1, rgb(255, 95, 190)),
		})
		rimGrad.Parent = rim

		local topLine = Instance.new("Frame")
		topLine.Position = UDim2.new(0, 16, 0, 0)
		topLine.Size = UDim2.new(1, -32, 0, 1)
		topLine.BackgroundColor3 = rgb(255, 255, 255)
		topLine.BackgroundTransparency = 0.88
		topLine.BorderSizePixel = 0
		topLine.Parent = card

		-- K badge
		local badge = Instance.new("Frame")
		badge.Name = "Badge"
		badge.Position = UDim2.new(0, 18, 0, 18)
		badge.Size = UDim2.new(0, 46, 0, 46)
		badge.BackgroundColor3 = rgb(82, 92, 248)
		badge.BorderSizePixel = 0
		badge.Parent = card
		corner(badge, 14)

		local badgeGrad = Instance.new("UIGradient")
		badgeGrad.Rotation = 45
		badgeGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, rgb(0, 200, 255)),
			ColorSequenceKeypoint.new(1, rgb(144, 84, 255)),
		})
		badgeGrad.Parent = badge
		stroke(badge, 1, rgb(255, 255, 255), 0.62)

		local badgeText = Instance.new("TextLabel")
		badgeText.Size = UDim2.new(1, 0, 1, 0)
		badgeText.BackgroundTransparency = 1
		badgeText.Font = Enum.Font.GothamBlack
		badgeText.Text = "K"
		badgeText.TextColor3 = rgb(255, 255, 255)
		badgeText.TextSize = 23
		badgeText.Parent = badge

		local title = Instance.new("TextLabel")
		title.Name = "Title"
		title.Position = UDim2.new(0, 78, 0, 13)
		title.Size = UDim2.new(1, -190, 0, 25)
		title.BackgroundTransparency = 1
		title.Font = Enum.Font.GothamBlack
		title.Text = "CRACKED BY KHANG"
		title.TextColor3 = rgb(255, 255, 255)
		title.TextSize = 17
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.Parent = card

		local sub = Instance.new("TextLabel")
		sub.Name = "Subtitle"
		sub.Position = UDim2.new(0, 78, 0, 38)
		sub.Size = UDim2.new(1, -160, 0, 18)
		sub.BackgroundTransparency = 1
		sub.Font = Enum.Font.GothamMedium
		sub.Text = "Discord  •  " .. DISCORD_LABEL
		sub.TextColor3 = rgb(148, 190, 250)
		sub.TextSize = 12
		sub.TextXAlignment = Enum.TextXAlignment.Left
		sub.Parent = card

		-- keyless pill
		local pill = Instance.new("Frame")
		pill.Name = "Pill"
		pill.AnchorPoint = Vector2.new(1, 0)
		pill.Position = UDim2.new(1, -18, 0, 20)
		pill.Size = UDim2.new(0, 84, 0, 22)
		pill.BackgroundColor3 = rgb(12, 42, 34)
		pill.BackgroundTransparency = 0.08
		pill.BorderSizePixel = 0
		pill.Parent = card
		corner(pill, 999)
		stroke(pill, 1, rgb(64, 225, 150), 0.5)

		local dot = Instance.new("Frame")
		dot.Size = UDim2.new(0, 6, 0, 6)
		dot.Position = UDim2.new(0, 10, 0.5, -3)
		dot.BackgroundColor3 = rgb(64, 235, 155)
		dot.BorderSizePixel = 0
		dot.Parent = pill
		corner(dot, 999)

		local pillText = Instance.new("TextLabel")
		pillText.Position = UDim2.new(0, 22, 0, 0)
		pillText.Size = UDim2.new(1, -26, 1, 0)
		pillText.BackgroundTransparency = 1
		pillText.Font = Enum.Font.GothamBold
		pillText.Text = "KEYLESS"
		pillText.TextColor3 = rgb(132, 246, 182)
		pillText.TextSize = 10
		pillText.TextXAlignment = Enum.TextXAlignment.Left
		pillText.Parent = pill

		local divider = Instance.new("Frame")
		divider.Position = UDim2.new(0, 18, 0, 76)
		divider.Size = UDim2.new(1, -36, 0, 1)
		divider.BackgroundColor3 = rgb(255, 255, 255)
		divider.BackgroundTransparency = 0.9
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

		local function makeBtn(name, text, cx, w, primary)
			local h = 40
			local b = Instance.new("TextButton")
			b.Name = name
			b.AnchorPoint = Vector2.new(0.5, 0.5)
			b.Position = UDim2.new(0, cx, 0, 108)
			b.Size = UDim2.new(0, w, 0, h)
			b.BackgroundColor3 = primary and rgb(86, 104, 246) or rgb(24, 29, 52)
			b.BackgroundTransparency = primary and 0 or 0.04
			b.BorderSizePixel = 0
			b.AutoButtonColor = false
			b.Font = Enum.Font.GothamBold
			b.Text = text
			b.TextColor3 = rgb(255, 255, 255)
			b.TextSize = 13
			b.Parent = card
			corner(b, 11)

			local g = Instance.new("UIGradient")
			g.Rotation = 18
			if primary then
				g.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, rgb(78, 112, 255)),
					ColorSequenceKeypoint.new(1, rgb(150, 84, 255)),
				})
			else
				g.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, rgb(30, 36, 64)),
					ColorSequenceKeypoint.new(1, rgb(21, 25, 46)),
				})
			end
			g.Parent = b

			local s = stroke(b, 1, primary and rgb(255, 255, 255) or rgb(120, 145, 220), primary and 0.68 or 0.5)

			b.MouseEnter:Connect(function()
				pcall(function()
					TweenService:Create(b, TweenInfo.new(0.14, Enum.EasingStyle.Quad), {
						BackgroundTransparency = primary and 0.06 or 0.1,
					}):Play()
					s.Transparency = primary and 0.35 or 0.18
				end)
			end)
			b.MouseLeave:Connect(function()
				pcall(function()
					TweenService:Create(b, TweenInfo.new(0.14, Enum.EasingStyle.Quad), {
						BackgroundTransparency = primary and 0 or 0.04,
					}):Play()
					s.Transparency = primary and 0.68 or 0.5
				end)
			end)

			return b
		end

		local copyBtn = makeBtn("CopyBtn", "Copy Link", 101, 166, false)
		local joinBtn = makeBtn("JoinBtn", "Join Discord", 318, 248, true)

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

		-- thin countdown bar
		local barBg = Instance.new("Frame")
		barBg.Position = UDim2.new(0, 0, 1, -2)
		barBg.Size = UDim2.new(1, 0, 0, 2)
		barBg.BackgroundColor3 = rgb(255, 255, 255)
		barBg.BackgroundTransparency = 0.92
		barBg.BorderSizePixel = 0
		barBg.Parent = card
		local barFill = Instance.new("Frame")
		barFill.Size = UDim2.new(1, 0, 1, 0)
		barFill.BackgroundColor3 = rgb(90, 200, 255)
		barFill.BorderSizePixel = 0
		barFill.Parent = barBg
		local barGrad = Instance.new("UIGradient")
		barGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, rgb(0, 210, 255)),
			ColorSequenceKeypoint.new(0.5, rgb(140, 110, 255)),
			ColorSequenceKeypoint.new(1, rgb(255, 90, 190)),
		})
		barGrad.Parent = barFill

		-- subtle gloss sweep
		local sheen = Instance.new("Frame")
		sheen.Name = "Sheen"
		sheen.Size = UDim2.new(0, 110, 1, 0)
		sheen.Position = UDim2.new(0, -160, 0, 0)
		sheen.Rotation = 18
		sheen.BackgroundColor3 = rgb(255, 255, 255)
		sheen.BackgroundTransparency = 0.92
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

		local enterInfo = TweenInfo.new(0.52, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		TweenService:Create(card, enterInfo, { Position = UDim2.new(0.5, 0, 0, 24) }):Play()
		TweenService:Create(glow, enterInfo, { Position = UDim2.new(0.5, 0, 0, 18) }):Play()

		TweenService:Create(barFill, TweenInfo.new(DURATION, Enum.EasingStyle.Linear), {
			Size = UDim2.new(0, 0, 1, 0),
		}):Play()

		task.spawn(function()
			while alive do
				local up = TweenService:Create(glow, TweenInfo.new(1.9, Enum.EasingStyle.Sine), {
					BackgroundTransparency = 0.84,
				})
				up:Play()
				up.Completed:Wait()
				if not alive then break end
				local down = TweenService:Create(glow, TweenInfo.new(1.9, Enum.EasingStyle.Sine), {
					BackgroundTransparency = 0.92,
				})
				down:Play()
				down.Completed:Wait()
			end
		end)

		task.spawn(function()
			task.wait(0.8)
			while alive do
				local sweep = TweenService:Create(sheen, TweenInfo.new(1.15, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
					Position = UDim2.new(1, 160, 0, 0),
				})
				sweep:Play()
				sweep.Completed:Wait()
				if not alive then break end
				sheen.Position = UDim2.new(0, -160, 0, 0)
				task.wait(4.0)
			end
		end)

		task.delay(DURATION, function()
			alive = false
			local outInfo = TweenInfo.new(0.36, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			TweenService:Create(card, outInfo, { Position = UDim2.new(0.5, 0, 0, -220) }):Play()
			TweenService:Create(glow, outInfo, { Position = UDim2.new(0.5, 0, 0, -226) }):Play()
			task.wait(0.4)
			gui:Destroy()
		end)
	end)
end)

-- ---------------------------------------------------- key hint popup (glass)
-- Bottom-center hint card shown once when a RealKid sibling loader raises its
-- key panel. Same dark-glass design language as the KhangCracked banner:
-- gradient rim, ambient blobs, K badge, thin countdown bar, sheen sweep, glow.
local function showKeyHint()
	local g = _G
	if type(getgenv) == "function" then
		local ok, shared = pcall(getgenv)
		if ok and type(shared) == "table" then g = shared end
	end
	if g.__rkKeyHintShown then return end
	g.__rkKeyHintShown = true

	task.spawn(function()
		pcall(function()
			local Players = game:GetService("Players")
			local TweenService = game:GetService("TweenService")

			local DURATION = 8
			local W, H = 460, 112

			local hosts = {}
			local okC, cg = pcall(function() return game:GetService("CoreGui") end)
			if okC and cg then hosts[#hosts + 1] = cg end
			local okP, pg = pcall(function() return Players.LocalPlayer:WaitForChild("PlayerGui", 5) end)
			if okP and pg then hosts[#hosts + 1] = pg end

			local gui
			for _, h in ipairs(hosts) do
				pcall(function()
					local old = h:FindFirstChild("KhangKeyHint")
					if old then old:Destroy() end
					local s = Instance.new("ScreenGui")
					s.Name = "KhangKeyHint"
					s.ResetOnSpawn = false
					s.IgnoreGuiInset = true
					s.DisplayOrder = 998
					s.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
					s.Parent = h
					gui = s
				end)
				if gui then break end
			end
			if not gui then return end

			local function rgb(r, gr, b)
				return Color3.fromRGB(r, gr, b)
			end

			local function corner(inst, radius)
				local c = Instance.new("UICorner")
				c.CornerRadius = UDim.new(0, radius)
				c.Parent = inst
				return c
			end

			local function stroke(inst, thickness, color, transparency)
				local s = Instance.new("UIStroke")
				s.Thickness = thickness
				s.Color = color
				s.Transparency = transparency
				s.Parent = inst
				return s
			end

			-- soft outer glow
			local glow = Instance.new("Frame")
			glow.Name = "Glow"
			glow.AnchorPoint = Vector2.new(0.5, 1)
			glow.Position = UDim2.new(0.5, 0, 1, 188)
			glow.Size = UDim2.new(0, W + 20, 0, H + 20)
			glow.BackgroundColor3 = rgb(74, 88, 255)
			glow.BackgroundTransparency = 0.9
			glow.BorderSizePixel = 0
			glow.Parent = gui
			corner(glow, 22)

			local card = Instance.new("Frame")
			card.Name = "Card"
			card.AnchorPoint = Vector2.new(0.5, 1)
			card.Position = UDim2.new(0.5, 0, 1, 180)
			card.Size = UDim2.new(0, W, 0, H)
			card.BackgroundColor3 = rgb(12, 13, 25)
			card.BackgroundTransparency = 0.02
			card.BorderSizePixel = 0
			card.ClipsDescendants = true
			card.Parent = gui
			corner(card, 16)

			local bgGrad = Instance.new("UIGradient")
			bgGrad.Rotation = 24
			bgGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, rgb(12, 13, 24)),
				ColorSequenceKeypoint.new(0.55, rgb(18, 16, 38)),
				ColorSequenceKeypoint.new(1, rgb(33, 20, 62)),
			})
			bgGrad.Parent = card

			-- ambient colour blobs
			local blobA = Instance.new("Frame")
			blobA.Size = UDim2.new(0, 170, 0, 170)
			blobA.Position = UDim2.new(1, -90, 0, -100)
			blobA.BackgroundColor3 = rgb(96, 72, 255)
			blobA.BackgroundTransparency = 0.88
			blobA.BorderSizePixel = 0
			blobA.Parent = card
			corner(blobA, 999)

			local blobB = Instance.new("Frame")
			blobB.Size = UDim2.new(0, 150, 0, 150)
			blobB.Position = UDim2.new(0, -76, 1, -70)
			blobB.BackgroundColor3 = rgb(0, 170, 255)
			blobB.BackgroundTransparency = 0.91
			blobB.BorderSizePixel = 0
			blobB.Parent = card
			corner(blobB, 999)

			-- gradient rim
			local rim = stroke(card, 1.5, rgb(255, 255, 255), 0.35)
			local rimGrad = Instance.new("UIGradient")
			rimGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, rgb(0, 195, 255)),
				ColorSequenceKeypoint.new(0.5, rgb(148, 122, 255)),
				ColorSequenceKeypoint.new(1, rgb(255, 95, 190)),
			})
			rimGrad.Parent = rim

			local topLine = Instance.new("Frame")
			topLine.Position = UDim2.new(0, 14, 0, 0)
			topLine.Size = UDim2.new(1, -28, 0, 1)
			topLine.BackgroundColor3 = rgb(255, 255, 255)
			topLine.BackgroundTransparency = 0.88
			topLine.BorderSizePixel = 0
			topLine.Parent = card

			-- K badge
			local badge = Instance.new("Frame")
			badge.Name = "Badge"
			badge.Position = UDim2.new(0, 18, 0, 32)
			badge.Size = UDim2.new(0, 46, 0, 46)
			badge.BackgroundColor3 = rgb(82, 92, 248)
			badge.BorderSizePixel = 0
			badge.Parent = card
			corner(badge, 14)

			local badgeGrad = Instance.new("UIGradient")
			badgeGrad.Rotation = 45
			badgeGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, rgb(0, 200, 255)),
				ColorSequenceKeypoint.new(1, rgb(144, 84, 255)),
			})
			badgeGrad.Parent = badge
			stroke(badge, 1, rgb(255, 255, 255), 0.62)

			local badgeText = Instance.new("TextLabel")
			badgeText.Size = UDim2.new(1, 0, 1, 0)
			badgeText.BackgroundTransparency = 1
			badgeText.Font = Enum.Font.GothamBlack
			badgeText.Text = "K"
			badgeText.TextColor3 = rgb(255, 255, 255)
			badgeText.TextSize = 23
			badgeText.Parent = badge

			local title = Instance.new("TextLabel")
			title.Name = "Title"
			title.Position = UDim2.new(0, 78, 0, 25)
			title.Size = UDim2.new(1, -210, 0, 24)
			title.BackgroundTransparency = 1
			title.Font = Enum.Font.GothamBold
			title.Text = "Nhập bất cứ gì để đăng nhập"
			title.TextColor3 = rgb(255, 255, 255)
			title.TextSize = 16
			title.TextXAlignment = Enum.TextXAlignment.Left
			title.Parent = card

			local sub = Instance.new("TextLabel")
			sub.Name = "Subtitle"
			sub.Position = UDim2.new(0, 78, 0, 51)
			sub.Size = UDim2.new(1, -190, 0, 20)
			sub.BackgroundTransparency = 1
			sub.Font = Enum.Font.GothamMedium
			sub.Text = "Type anything in the box to log in"
			sub.TextColor3 = rgb(148, 190, 250)
			sub.TextSize = 13
			sub.TextXAlignment = Enum.TextXAlignment.Left
			sub.Parent = card

			-- keyless pill
			local pill = Instance.new("Frame")
			pill.Name = "Pill"
			pill.AnchorPoint = Vector2.new(1, 0.5)
			pill.Position = UDim2.new(1, -18, 0.5, 0)
			pill.Size = UDim2.new(0, 78, 0, 22)
			pill.BackgroundColor3 = rgb(12, 42, 34)
			pill.BackgroundTransparency = 0.08
			pill.BorderSizePixel = 0
			pill.Parent = card
			corner(pill, 999)
			stroke(pill, 1, rgb(64, 225, 150), 0.5)

			local dot = Instance.new("Frame")
			dot.Size = UDim2.new(0, 6, 0, 6)
			dot.Position = UDim2.new(0, 10, 0.5, -3)
			dot.BackgroundColor3 = rgb(64, 235, 155)
			dot.BorderSizePixel = 0
			dot.Parent = pill
			corner(dot, 999)

			local pillText = Instance.new("TextLabel")
			pillText.Position = UDim2.new(0, 22, 0, 0)
			pillText.Size = UDim2.new(1, -26, 1, 0)
			pillText.BackgroundTransparency = 1
			pillText.Font = Enum.Font.GothamBold
			pillText.Text = "KEYLESS"
			pillText.TextColor3 = rgb(132, 246, 182)
			pillText.TextSize = 10
			pillText.TextXAlignment = Enum.TextXAlignment.Left
			pillText.Parent = pill

			-- thin countdown bar
			local barBg = Instance.new("Frame")
			barBg.Position = UDim2.new(0, 0, 1, -2)
			barBg.Size = UDim2.new(1, 0, 0, 2)
			barBg.BackgroundColor3 = rgb(255, 255, 255)
			barBg.BackgroundTransparency = 0.92
			barBg.BorderSizePixel = 0
			barBg.Parent = card
			local barFill = Instance.new("Frame")
			barFill.Size = UDim2.new(1, 0, 1, 0)
			barFill.BackgroundColor3 = rgb(90, 200, 255)
			barFill.BorderSizePixel = 0
			barFill.Parent = barBg
			local barGrad = Instance.new("UIGradient")
			barGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, rgb(0, 210, 255)),
				ColorSequenceKeypoint.new(0.5, rgb(140, 110, 255)),
				ColorSequenceKeypoint.new(1, rgb(255, 90, 190)),
			})
			barGrad.Parent = barFill

			-- subtle gloss sweep
			local sheen = Instance.new("Frame")
			sheen.Name = "Sheen"
			sheen.Size = UDim2.new(0, 100, 1, 0)
			sheen.Position = UDim2.new(0, -150, 0, 0)
			sheen.Rotation = 18
			sheen.BackgroundColor3 = rgb(255, 255, 255)
			sheen.BackgroundTransparency = 0.92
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

			local enterInfo = TweenInfo.new(0.46, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			TweenService:Create(card, enterInfo, { Position = UDim2.new(0.5, 0, 1, -32) }):Play()
			TweenService:Create(glow, enterInfo, { Position = UDim2.new(0.5, 0, 1, -24) }):Play()

			TweenService:Create(barFill, TweenInfo.new(DURATION, Enum.EasingStyle.Linear), {
				Size = UDim2.new(0, 0, 1, 0),
			}):Play()

			task.spawn(function()
				while alive do
					local up = TweenService:Create(glow, TweenInfo.new(1.7, Enum.EasingStyle.Sine), {
						BackgroundTransparency = 0.84,
					})
					up:Play()
					up.Completed:Wait()
					if not alive then break end
					local down = TweenService:Create(glow, TweenInfo.new(1.7, Enum.EasingStyle.Sine), {
						BackgroundTransparency = 0.92,
					})
					down:Play()
					down.Completed:Wait()
				end
			end)

			task.spawn(function()
				task.wait(0.6)
				while alive do
					local sweep = TweenService:Create(sheen, TweenInfo.new(1.0, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
						Position = UDim2.new(1, 150, 0, 0),
					})
					sweep:Play()
					sweep.Completed:Wait()
					if not alive then break end
					sheen.Position = UDim2.new(0, -150, 0, 0)
					task.wait(2.6)
				end
			end)

			task.delay(DURATION, function()
				alive = false
				local outInfo = TweenInfo.new(0.34, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
				TweenService:Create(card, outInfo, { Position = UDim2.new(0.5, 0, 1, 180) }):Play()
				TweenService:Create(glow, outInfo, { Position = UDim2.new(0.5, 0, 1, 188) }):Play()
				task.wait(0.38)
				gui:Destroy()
			end)
		end)
	end)
end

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
	if type(g.Key) ~= "string" or g.Key == "" then g.Key = "KHANG_CRACKED" end
	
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
-- -------------------------------------------- generic key panel bypass (v6)
-- For sibling loaders whose own auth handshake still raises the key panel:
-- locate the panel's check-button connections, walk the Lua callback upvalues
-- for the auth state table (the one holding the worker URL), and replace the
-- server verification closure with a stub returning AUTHORIZED plus the
-- target's precheck/unlock payload. Connections are invoked directly because
-- Real's firesignal / Connection:Fire are no-ops.
local AUTO_KEY = "KHANG_CRACKED"
local PREFERRED_SLOT = 19
local PRECHECK = { 2139725016, 1124097443, 1370548606, 106790757 }
local UNLOCK = { "ReplicatedStorage", "Remotes", "CommF_" }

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

local function isWorkerValue(v)
	return type(v) == "string"
		and (v:find("workers.dev", 1, true) ~= nil or v:find("trungdao", 1, true) ~= nil)
end

local function tableHasWorker(t)
	if type(t) ~= "table" then return false end
	for _, v in pairs(t) do
		if isWorkerValue(v) then return true end
	end
	return false
end

local function isVerifyClosure(v)
	if type(v) ~= "function" then return false end
	local ups = upvaluesOf(v)
	return ups ~= nil and #ups == 29
end

local function candidatesOf(H)
	local list = {}
	if type(H) ~= "table" then return list end
	for k, v in pairs(H) do
		if isVerifyClosure(v) then list[#list + 1] = k end
	end
	table.sort(list, function(a, b)
		return tostring(a) < tostring(b)
	end)
	return list
end

local function qualifies(H)
	if type(H) ~= "table" then return false end
	if type(H[PREFERRED_SLOT]) == "function" and isVerifyClosure(H[PREFERRED_SLOT]) then
		return true
	end
	return #candidatesOf(H) > 0
end

-- Breadth-first walk over the callback's upvalue tables; the auth state H is
-- the nearest table that directly owns the worker URL and a verify closure.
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
			if qualifies(uv) then return uv end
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
				if qualifies(v) then return v end
				fallback = fallback or v
			end
			push(v, item.d + 1)
		end
	end
	return fallback
end

local function verifyStub(_key, _cb)
	return true, "AUTHORIZED", {
		precheck = PRECHECK,
		unlock = UNLOCK,
	}
end

local function installStub(H)
	if type(H) ~= "table" then return false end
	if type(H[PREFERRED_SLOT]) == "function" and isVerifyClosure(H[PREFERRED_SLOT]) then
		H[PREFERRED_SLOT] = verifyStub
		return true
	end
	local picks = candidatesOf(H)
	if #picks == 1 then
		H[picks[1]] = verifyStub
		return true
	end
	return false
end

-- Multiple 29-upvalue candidates (unknown build): wrap them with spy-forwarders
-- so the first auto-submit records which slot the handler actually calls.
local function spyForward(H, picks)
	local originals = {}
	local state = { H = H, hit = nil, picks = picks, originals = originals }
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

local function buttonWanted(text)
	local t = tostring(text or ""):lower()
	for _, needle in ipairs({ "kiểm tra", "kiem tra", "check", "login", "đăng nhập", "dang nhap",
		"xác nhận", "xac nhan", "submit", "continue", "enter", "lấy key", "lay key",
		"nhận key", "nhan key", "bắt đầu", "bat dau", "start", "key" }) do
		if t:find(needle, 1, true) then return true end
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
					local box, btn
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
								if not btn and buttonWanted(txt) then btn = d end
							end
						end
					end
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

	local hinted = false
	local panels = setmetatable({}, { __mode = "k" })

	for _ = 1, 900 do
		local okLoop, err = pcall(function()
			local panel, box, btn = findKeyPanel()
			if not panel then return end

			if not hinted then
				hinted = true
				pcall(function() showKeyHint() end)
			end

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

			if box and st.box ~= box then st.box = box end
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

			-- 1) patch verify slot (preferred, unique candidate) or arm spies
			if not st.patched then
				for _, fn in ipairs(st.connFns) do
					local H = findAuthState(fn)
					if H then
						if installStub(H) then
							st.patched = true
							break
						end
						if not st.spy then
							local picks = candidatesOf(H)
							if #picks > 1 then
								st.spy = spyForward(H, picks)
							end
						end
					end
				end
			end

			-- 2) a spy recorded which candidate ran; swap that slot to the stub
			if not st.patched and st.spy and st.spy.hit ~= nil then
				if commitSpy(st.spy) then
					st.spy = nil
					st.patched = true
					st.nextTry = now + 1.2
				end
			end

			-- 3) auto-submit through the real callbacks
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
						print("[rk-sub] auto-submit try " .. tostring(st.tries))
					end
				end
			elseif st.spy ~= nil and st.spy.hit == nil then
				-- 4) spy armed: click once so the handler calls the real verify
				if now >= st.first + 0.8 and now >= st.nextTry and st.tries < 3 then
					st.tries = st.tries + 1
					st.nextTry = now + 2.2
					if st.box then pcall(function() st.box.Text = AUTO_KEY end) end
					for _, fn in ipairs(st.connFns) do
						task.spawn(function() pcall(fn) end)
					end
					print("[rk-sub] spy probe try " .. tostring(st.tries))
				end
			elseif not st.patched and st.spy == nil then
				-- 5) no auth table found: direct press fallback through callbacks
				if #st.connFns > 0 and now >= st.first + 2.0 and now >= st.nextTry and st.fallbackTries < 2 then
					st.fallbackTries = st.fallbackTries + 1
					st.nextTry = now + 3.0
					if st.box then pcall(function() st.box.Text = AUTO_KEY end) end
					for _, fn in ipairs(st.connFns) do
						task.spawn(function() pcall(fn) end)
					end
					print("[rk-sub] direct press fallback " .. tostring(st.fallbackTries))
				end
			end
		end)
		if not okLoop then
			print("[rk-sub] loop error: " .. tostring(err):sub(1, 120))
		end
		task.wait(0.2)
	end
end)
