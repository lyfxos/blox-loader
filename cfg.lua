--!nocheck
-- Shared config screen for the RealKid loaders (main + sub).
-- Defines getgenv().rkcfg_open(opts) and returns nothing.

local env = _G
if type(getgenv) == "function" then
	local ok, g = pcall(getgenv)
	if ok and type(g) == "table" then env = g end
end

if type(env.rkcfg_open) == "function" then return end

-- fields: { label, kind = bool|number|text|select|list, options, min, max,
-- get(), set(v) }; callbacks onRun / onBack / runLabel / backLabel.
function env.rkcfg_open(opts)
	local Players = game:GetService("Players")
	local okC, cg = pcall(function() return game:GetService("CoreGui") end)
	local host = okC and cg or Players.LocalPlayer:WaitForChild("PlayerGui", 5)
	if not host then return nil end

	local gui = Instance.new("ScreenGui")
	gui.Name = "RealKidHubPicker"
	gui.ResetOnSpawn = false
	if okC and cg then gui.Parent = cg else gui.Parent = host end

	local T = {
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

	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(0, 420, 0, 590)
	frame.Position = UDim2.new(0.5, -210, 0.5, -295)
	frame.BackgroundColor3 = T.bg
	frame.BackgroundTransparency = 0.04
	frame.BorderSizePixel = 0
	frame.Active = true
	frame.Draggable = true
	frame.Parent = gui
	corner(frame, 12)

	local accent = Instance.new("Frame")
	accent.Size = UDim2.new(1, -32, 0, 2)
	accent.Position = UDim2.new(0, 16, 0, 0)
	accent.BackgroundColor3 = T.accent
	accent.BorderSizePixel = 0
	accent.Parent = frame

	local title = label(frame, opts.title or "REALKID HUB", 20, T.text, true)
	title.Size = UDim2.new(1, -48, 0, 44)
	title.Position = UDim2.new(0, 16, 0, 8)

	local sub = label(frame, opts.subtitle or "", 12, T.dim)
	sub.Size = UDim2.new(1, -48, 0, 16)
	sub.Position = UDim2.new(0, 16, 0, 44)

	local close = Instance.new("TextButton")
	close.Size = UDim2.new(0, 28, 0, 28)
	close.Position = UDim2.new(1, -40, 0, 12)
	close.BackgroundColor3 = T.rowHi
	close.BorderSizePixel = 0
	close.Font = Enum.Font.GothamBold
	close.TextSize = 16
	close.TextColor3 = T.text
	close.Text = "x"
	close.Parent = frame
	corner(close, 8)

	local scope = { destroyed = false }
	local function kill()
		if scope.destroyed then return end
		scope.destroyed = true
		gui:Destroy()
		if type(env.__rk_hub_menu) == "function" and env.__rk_hub_menu == kill then
			env.__rk_hub_menu = nil
		end
	end
	env.__rk_hub_menu = kill
	close.MouseButton1Click:Connect(kill)

	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, -32, 1, -130)
	scroll.Position = UDim2.new(0, 16, 0, 66)
	scroll.BackgroundColor3 = T.input
	scroll.BackgroundTransparency = 0.35
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 4
	scroll.ScrollBarImageColor3 = T.accent
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.Parent = frame
	corner(scroll, 8)

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = scroll

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingRight = UDim.new(0, 8)
	pad.PaddingTop = UDim.new(0, 8)
	pad.PaddingBottom = UDim.new(0, 8)
	pad.Parent = scroll

	local order = 0
	local function addRow(h)
		order = order + 1
		local r = Instance.new("Frame")
		r.Size = UDim2.new(1, -6, 0, h)
		r.BackgroundColor3 = T.row
		r.BackgroundTransparency = 0.35
		r.BorderSizePixel = 0
		r.LayoutOrder = order
		r.Parent = scroll
		corner(r, 6)
		return r
	end

	local api = { kill = kill, frame = frame, gui = gui }

	for _, field in ipairs(opts.fields or {}) do
		local kind = field.kind or "text"
		local value = field.get()

		if kind == "bool" then
			local r = addRow(34)
			local name = label(r, field.label, 13, T.text)
			name.Size = UDim2.new(1, -76, 1, 0)
			name.Position = UDim2.new(0, 10, 0, 0)

			local on = value == true
			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(0, 52, 0, 22)
			btn.Position = UDim2.new(1, -62, 0.5, -11)
			btn.BorderSizePixel = 0
			btn.Font = Enum.Font.GothamBold
			btn.TextSize = 11
			btn.TextColor3 = T.text
			btn.Text = on and "ON" or "OFF"
			btn.BackgroundColor3 = on and T.ok or T.rowHi
			btn.Parent = r
			corner(btn, 6)
			btn.MouseButton1Click:Connect(function()
				on = not on
				btn.Text = on and "ON" or "OFF"
				btn.BackgroundColor3 = on and T.ok or T.rowHi
				field.set(on)
			end)

		elseif kind == "number" then
			local r = addRow(34)
			local name = label(r, field.label, 13, T.text)
			name.Size = UDim2.new(1, -126, 1, 0)
			name.Position = UDim2.new(0, 10, 0, 0)

			local box = Instance.new("TextBox")
			box.Size = UDim2.new(0, 76, 0, 22)
			box.Position = UDim2.new(1, -86, 0.5, -11)
			box.BackgroundColor3 = T.input
			box.BorderSizePixel = 0
			box.Font = Enum.Font.Gotham
			box.TextSize = 12
			box.TextColor3 = T.text
			box.Text = tostring(value ~= nil and value or 0)
			box.Parent = r
			corner(box, 6)
			box.FocusLost:Connect(function()
				local n = tonumber(box.Text) or tonumber(value) or 0
				if field.min and n < field.min then n = field.min end
				if field.max and n > field.max then n = field.max end
				if field.integer ~= false then n = math.floor(n) end
				value = n
				box.Text = tostring(n)
				field.set(n)
			end)

		elseif kind == "select" then
			local r = addRow(34)
			local name = label(r, field.label, 13, T.text)
			name.Size = UDim2.new(1, -156, 1, 0)
			name.Position = UDim2.new(0, 10, 0, 0)

			local idx = 1
			for i, opt in ipairs(field.options) do
				if opt == value then idx = i break end
			end
			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(0, 136, 0, 22)
			btn.Position = UDim2.new(1, -146, 0.5, -11)
			btn.BackgroundColor3 = T.input
			btn.BorderSizePixel = 0
			btn.Font = Enum.Font.Gotham
			btn.TextSize = 12
			btn.TextColor3 = T.text
			btn.Text = tostring(field.options[idx])
			btn.Parent = r
			corner(btn, 6)
			btn.MouseButton1Click:Connect(function()
				idx = idx % #field.options + 1
				btn.Text = tostring(field.options[idx])
				field.set(field.options[idx])
			end)

		elseif kind == "list" then
			local r = addRow(96)
			local name = label(r, field.label, 12, T.dim)
			name.Size = UDim2.new(1, -20, 0, 18)
			name.Position = UDim2.new(0, 10, 0, 6)

			local box = Instance.new("TextBox")
			box.Size = UDim2.new(1, -20, 0, 62)
			box.Position = UDim2.new(0, 10, 0, 26)
			box.BackgroundColor3 = T.input
			box.BorderSizePixel = 0
			box.Font = Enum.Font.Gotham
			box.TextSize = 11
			box.TextColor3 = T.text
			box.TextXAlignment = Enum.TextXAlignment.Left
			box.TextYAlignment = Enum.TextYAlignment.Top
			box.ClearTextOnFocus = false
			box.MultiLine = true
			box.Text = type(value) == "table" and table.concat(value, "\n") or tostring(value or "")
			box.Parent = r
			corner(box, 6)
			box.FocusLost:Connect(function()
				local out = {}
				for line in (box.Text .. "\n"):gmatch("(.-)\r?\n") do
					local t = line:match("^%s*(.-)%s*$")
					if t ~= "" then out[#out + 1] = t end
				end
				field.set(out)
			end)

		else
			local r = addRow(34)
			local name = label(r, field.label, 13, T.text)
			name.Size = UDim2.new(1, -156, 1, 0)
			name.Position = UDim2.new(0, 10, 0, 0)

			local box = Instance.new("TextBox")
			box.Size = UDim2.new(0, 136, 0, 22)
			box.Position = UDim2.new(1, -146, 0.5, -11)
			box.BackgroundColor3 = T.input
			box.BorderSizePixel = 0
			box.Font = Enum.Font.Gotham
			box.TextSize = 12
			box.TextColor3 = T.text
			box.ClearTextOnFocus = false
			box.Text = tostring(value ~= nil and value or "")
			box.PlaceholderText = field.label
			box.Parent = r
			corner(box, 6)
			box.FocusLost:Connect(function()
				field.set(box.Text)
			end)
		end
	end

	local note = label(frame, opts.note or "field trống sẽ dùng mặc định của bản; Key để trống vẫn vào được nhờ keyless", 11, T.dim)
	note.Size = UDim2.new(1, -32, 0, 18)
	note.Position = UDim2.new(0, 16, 1, -46)
	note.TextWrapped = true

	local runBtn = Instance.new("TextButton")
	runBtn.Size = UDim2.new(1, -140, 0, 36)
	runBtn.Position = UDim2.new(0, 16, 1, -40)
	runBtn.BackgroundColor3 = T.accent
	runBtn.BorderSizePixel = 0
	runBtn.Font = Enum.Font.GothamBold
	runBtn.TextSize = 14
	runBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	runBtn.Text = opts.runLabel or "LƯU & CHẠY"
	runBtn.Parent = frame
	corner(runBtn, 8)
	runBtn.MouseButton1Click:Connect(function()
		kill()
		if type(opts.onRun) == "function" then opts.onRun() end
	end)

	local secondary = Instance.new("TextButton")
	secondary.Size = UDim2.new(0, 108, 0, 36)
	secondary.Position = UDim2.new(1, -124, 1, -40)
	secondary.BackgroundColor3 = T.rowHi
	secondary.BorderSizePixel = 0
	secondary.Font = Enum.Font.GothamBold
	secondary.TextSize = 13
	secondary.TextColor3 = T.text
	secondary.Text = opts.backLabel or "ĐÓNG"
	secondary.Parent = frame
	corner(secondary, 8)
	secondary.MouseButton1Click:Connect(function()
		kill()
		if type(opts.onBack) == "function" then opts.onBack() end
	end)

	return api
end

