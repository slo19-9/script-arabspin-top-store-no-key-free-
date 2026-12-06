--=====================================================================
--  TOP STORE  ·  VENICE EDITION      [ ARABSPIN ]
--  Executor: Solara v3      Menu Key: F1 (أو أي زر تختاره)
--=====================================================================
local Players      = game:GetService("Players")
local RS           = game:GetService("ReplicatedStorage")
local RunService   = game:GetService("RunService")
local UIS          = game:GetService("UserInputService")
local Lighting     = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local VIM          = game:GetService("VirtualInputManager")
local TS           = game:GetService("TeleportService")

local LP   = Players.LocalPlayer
local HOST = (gethui and gethui()) or game:GetService("CoreGui")

if HOST:FindFirstChild("TopStoreArabSpin") then HOST.TopStoreArabSpin:Destroy() end

--============================ PALETTE ===============================
local C = {
	bg      = Color3.fromRGB(8, 10, 15),
	panel   = Color3.fromRGB(13, 16, 23),
	card    = Color3.fromRGB(19, 23, 32),
	cardHi  = Color3.fromRGB(26, 32, 44),
	line    = Color3.fromRGB(34, 42, 58),
	accent  = Color3.fromRGB(70, 130, 255),
	accent2 = Color3.fromRGB(150, 190, 255),
	text    = Color3.fromRGB(232, 238, 248),
	sub     = Color3.fromRGB(118, 132, 155),
	off     = Color3.fromRGB(42, 49, 63),
	ok      = Color3.fromRGB(46, 200, 130),
}

local Config = {
	MenuKey = { t = "Key", v = Enum.KeyCode.F1 },
	AimKey  = { t = "Key", v = Enum.KeyCode.E },
	Aim = false, AimMode = "Hold", AimPart = "Head",
	FOV = 140, Smooth = 0.30, Prediction = 0.10, Sticky = true, StickyTime = 0.35,
	TeamCheck = true, WallCheck = false, PlayersAim = true, NPCAim = true, FOVCircle = true,
	ESPPlayers = false, ESPNPCs = false, ESPBox = true, ESPName = true,
	ESPHealth = true, ESPDist = true, ESPTracer = false,
	Speed = 16, SpeedOn = false, JumpPower = 50, InfJump = false,
	Fly = false, NoClip = false, NoRecoil = false, AntiAFK = true,
	Farm = {}, FarmDelay = 0.35, FarmRange = 400, Sell = false,
	MoneyAmount = 100000, AutoMoney = false,
}

--============================ UTILS =================================
local function inst(class, props, parent)
	local o = Instance.new(class)
	if props then for k, v in pairs(props) do o[k] = v end end
	if parent then o.Parent = parent end
	return o
end
local function getChar() return LP.Character end
local function getHRP()
	local c = getChar()
	return c and c:FindFirstChild("HumanoidRootPart")
end
local function getHum()
	local c = getChar()
	return c and c:FindFirstChildOfClass("Humanoid")
end
local function low(s) return string.lower(tostring(s)) end
local function kw(s, list)
	s = low(s)
	for _, k in ipairs(list) do
		if s:find(k, 1, true) then return true end
	end
	return false
end
local function bindName(b)
	if b.t == "Mouse" then
		return ({ [Enum.UserInputType.MouseButton1] = "LMB", [Enum.UserInputType.MouseButton2] = "RMB", [Enum.UserInputType.MouseButton3] = "MMB" })[b.v] or "MB"
	end
	return b.v.Name
end
local function matches(i, b)
	if b.t == "Key" then return i.KeyCode == b.v end
	return i.UserInputType == b.v
end

local running, aimHeld, firing, recoilRot = true, false, false, nil
local startFly, stopFly, unload

--============================ REMOTES ===============================
local remoteCache = {}
local function cacheRemotes()
	table.clear(remoteCache)
	for _, d in ipairs(RS:GetDescendants()) do
		if d:IsA("RemoteEvent") then table.insert(remoteCache, d) end
	end
end
cacheRemotes()

local MONEY = { "cash", "money", "coin", "dinar", "riyal", "wallet", "balance", "gem", "token", "credit", "$" }

local function moneyValues()
	local out, seen = {}, {}
	local function scan(container)
		if not container then return end
		for _, v in ipairs(container:GetChildren()) do
			if v:IsA("ValueBase") and not seen[v] and kw(v.Name, MONEY) then
				seen[v] = true
				table.insert(out, v)
			end
		end
	end
	scan(LP:FindFirstChild("leaderstats"))
	scan(LP)
	scan(LP:FindFirstChild("PlayerGui") and LP.PlayerGui:FindFirstChild("Currencies"))
	return out
end

local function setMoney(n)
	for _, v in ipairs(moneyValues()) do
		pcall(function()
			if v:IsA("IntValue") then
				v.Value = math.floor(n)
			elseif v:IsA("NumberValue") then
				v.Value = n
			elseif v:IsA("StringValue") then
				v.Value = tostring(math.floor(n))
			end
		end)
	end
end

local function grantMoney(n)
	local int = math.floor(n)
	for _, r in ipairs(remoteCache) do
		if kw(r.Name, MONEY) then
			pcall(function() r:FireServer(int) end)
			pcall(function() r:FireServer("add", int) end)
			pcall(function() r:FireServer(int, "cash") end)
			pcall(function() r:FireServer(LP, int) end)
			pcall(function() r:FireServer("money", int) end)
		end
	end
end

--============================ GUI ===================================
local gui = inst("ScreenGui", {
	Name = "TopStoreArabSpin", ResetOnSpawn = false, IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999, Parent = HOST,
})

local W, H = 800, 540
local win = inst("Frame", {
	Size = UDim2.fromOffset(W, H),
	Position = UDim2.new(0.5, -W / 2, 0.5, -H / 2),
	BackgroundColor3 = C.bg, BorderSizePixel = 0, Parent = gui,
})
inst("UICorner", { CornerRadius = UDim.new(0, 14) }, win)
local winStroke = inst("UIStroke", { Color = C.line, Thickness = 1 }, win)
inst("UIShadow", {}, win)

-- الهيدر
local header = inst("Frame", {
	Size = UDim2.new(1, 0, 0, 96), BackgroundColor3 = Color3.fromRGB(12, 15, 24),
	BorderSizePixel = 0, Parent = win,
})
inst("UICorner", { CornerRadius = UDim.new(0, 14) }, header)
inst("Frame", {
	Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 1, -14),
	BackgroundColor3 = Color3.fromRGB(12, 15, 24), BorderSizePixel = 0, Parent = header,
})
local grad = inst("UIGradient", {}, header)
grad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(14, 22, 42)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(28, 20, 52)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 18, 34)),
})
grad.Rotation = 20

inst("TextLabel", {
	Size = UDim2.new(1, -220, 0, 20), Position = UDim2.fromOffset(22, 12),
	BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 10,
	TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left,
	Text = "ARABSPIN  ·  VENICE EDITION", Parent = header,
})
local brand = inst("TextLabel", {
	Size = UDim2.new(1, -220, 0, 42), Position = UDim2.fromOffset(20, 30),
	BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 38,
	TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left,
	Text = "TOP STORE", Parent = header,
})
inst("UIStroke", { Color = Color3.fromRGB(90, 140, 255), Thickness = 1.4 }, brand)
local bg2 = inst("UIGradient", {}, brand)
bg2.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(150, 185, 255))
inst("Frame", {
	Size = UDim2.new(1, -44, 0, 2), Position = UDim2.fromOffset(22, 80),
	BackgroundColor3 = C.accent, BorderSizePixel = 0, Parent = header,
})

local chip = inst("Frame", {
	Size = UDim2.fromOffset(178, 34), Position = UDim2.new(1, -200, 0, 26),
	BackgroundColor3 = Color3.fromRGB(18, 23, 36), BorderSizePixel = 0, Parent = header,
})
inst("UICorner", { CornerRadius = UDim.new(0, 8) }, chip)
inst("UIStroke", { Color = C.line, Thickness = 1 }, chip)
inst("TextLabel", {
	Size = UDim2.new(1, -12, 1, 0), Position = UDim2.fromOffset(10, 0),
	BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 11,
	TextColor3 = C.accent2, TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd, Text = "👤  " .. LP.Name, Parent = chip,
})

-- سحب النافذة
do
	local d, s0, p0
	header.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			d, s0, p0 = true, i.Position, win.Position
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if not d then return end
		if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
			local m = i.Position - s0
			win.Position = UDim2.new(p0.X.Scale, p0.X.Offset + m.X, p0.Y.Scale, p0.Y.Offset + m.Y)
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then d = false end
	end)
end

-- الشريط الجانبي
local side = inst("Frame", {
	Size = UDim2.new(0, 170, 1, -116), Position = UDim2.fromOffset(12, 104),
	BackgroundColor3 = C.panel, BorderSizePixel = 0, Parent = win,
})
inst("UICorner", { CornerRadius = UDim.new(0, 10) }, side)
inst("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, side)
inst("UIPadding", { PaddingTop = UDim.new(0, 8) }, side)

local content = inst("Frame", {
	Size = UDim2.new(1, -206, 1, -122), Position = UDim2.fromOffset(192, 104),
	BackgroundTransparency = 1, Parent = win,
})

local pages, current = {}, nil

local function makePage(name)
	local p = inst("ScrollingFrame", {
		Name = name, Size = UDim2.new(1, -14, 1, 0), BackgroundTransparency = 1,
		BorderSizePixel = 0, ScrollBarThickness = 0, ScrollingEnabled = true,
		CanvasSize = UDim2.new(), Visible = false, Parent = content,
	})
	inst("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, p)
	inst("UIPadding", { PaddingRight = UDim.new(0, 4), PaddingBottom = UDim.new(0, 20) }, p)
	pages[name] = p
	return p
end

-- سكرول بار يمين
local track = inst("Frame", {
	Size = UDim2.new(0, 6, 1, 0), Position = UDim2.new(1, -8, 0, 0),
	BackgroundColor3 = C.off, BorderSizePixel = 0, Visible = false, Parent = content,
})
inst("UICorner", { CornerRadius = UDim.new(1, 0) }, track)
local thumb = inst("Frame", {
	Size = UDim2.new(1, 0, 0.3, 0), BackgroundColor3 = C.accent, BorderSizePixel = 0, Parent = track,
})
inst("UICorner", { CornerRadius = UDim.new(1, 0) }, thumb)

local function syncScroll()
	local p = current
	if not p then return end
	local canvas = p.AbsoluteCanvasSize.Y
	local view = p.AbsoluteWindowSize.Y
	if canvas <= view + 4 then
		track.Visible = false
		return
	end
	track.Visible = true
	local ratio = math.clamp(view / canvas, 0.1, 1)
	thumb.Size = UDim2.new(1, 0, ratio, 0)
	thumb.Position = UDim2.new(0, 0, (p.CanvasPosition.Y / canvas), 0)
end

do
	local dragging = false
	local function moveTo(y)
		local p = current
		if not p then return end
		local rel = math.clamp((y - track.AbsolutePosition.Y) / track.AbsoluteSize.Y, 0, 1)
		local max = math.max(p.AbsoluteCanvasSize.Y - p.AbsoluteWindowSize.Y, 0)
		p.CanvasPosition = Vector2.new(0, rel * max)
		syncScroll()
	end
	track.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moveTo(i.Position.Y)
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			moveTo(i.Position.Y)
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
	end)
end

local function switch(name)
	if current then current.Visible = false end
	current = pages[name]
	if current then
		current.Visible = true
		current.CanvasPosition = Vector2.new()
	end
	for _, b in ipairs(side:GetChildren()) do
		if b:IsA("TextButton") then
			local on = b.Name == name
			b.BackgroundColor3 = on and C.accent or C.card
			b.TextColor3 = on and Color3.new(1, 1, 1) or C.sub
		end
	end
	task.defer(syncScroll)
end

local function addTab(name, label)
	local b = inst("TextButton", {
		Name = name, Size = UDim2.new(1, -16, 0, 31), Position = UDim2.fromOffset(8, 0),
		BackgroundColor3 = C.card, BorderSizePixel = 0, Font = Enum.Font.GothamMedium,
		TextSize = 12, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left,
		Text = "   " .. label, AutoButtonColor = false, Parent = side,
	})
	inst("UICorner", { CornerRadius = UDim.new(0, 7) }, b)
	b.MouseButton1Click:Connect(function() switch(name) end)
	local p = makePage(name)
	p:GetPropertyChangedSignal("CanvasPosition"):Connect(syncScroll)
	p:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(syncScroll)

	-- سحب بالإصبع/الماوس داخل الصفحة
	local sp, startY, startCanvas
	p.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			sp, startY, startCanvas = true, i.Position.Y, p.CanvasPosition.Y
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if not sp then return end
		if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
			p.CanvasPosition = Vector2.new(0, math.max(startCanvas - (i.Position.Y - startY), 0))
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then sp = false end
	end)
end

--============================ WIDGETS ==============================
local function section(page, text)
	inst("TextLabel", {
		Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.accent2,
		TextXAlignment = Enum.TextXAlignment.Left, Text = string.upper(text), Parent = page,
	})
end

local function card(page, h)
	local r = inst("Frame", {
		Size = UDim2.new(1, 0, 0, h or 32), BackgroundColor3 = C.card,
		BorderSizePixel = 0, Parent = page,
	})
	inst("UICorner", { CornerRadius = UDim.new(0, 7) }, r)
	inst("UIStroke", { Color = C.line, Thickness = 1 }, r)
	return r
end

local function toggle(page, label, default, cb)
	local r = card(page, 32)
	inst("TextLabel", {
		Size = UDim2.new(1, -58, 1, 0), Position = UDim2.fromOffset(12, 0),
		BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 12,
		TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, Text = label, Parent = r,
	})
	local sw = inst("Frame", {
		Size = UDim2.fromOffset(40, 20), Position = UDim2.new(1, -52, 0.5, -10),
		BackgroundColor3 = C.off, BorderSizePixel = 0, Parent = r,
	})
	inst("UICorner", { CornerRadius = UDim.new(1, 0) }, sw)
	local dot = inst("Frame", {
		Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(2, 2),
		BackgroundColor3 = Color3.fromRGB(200, 210, 225), BorderSizePixel = 0, Parent = sw,
	})
	inst("UICorner", { CornerRadius = UDim.new(1, 0) }, dot)
	local state = default
	local function render()
		TweenService:Create(dot, TweenInfo.new(0.1), {
			Position = state and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2),
		}):Play()
		TweenService:Create(sw, TweenInfo.new(0.1), {
			BackgroundColor3 = state and C.ok or C.off,
		}):Play()
	end
	inst("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Parent = r })
		.MouseButton1Click:Connect(function()
			state = not state
			render()
			cb(state)
		end)
	render()
	return { set = function(v) state = v; render(); cb(v) end }
end

local function slider(page, label, min, max, default, dec, cb)
	local r = card(page, 46)
	inst("TextLabel", {
		Size = UDim2.new(1, -70, 0, 22), Position = UDim2.fromOffset(12, 2),
		BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 12,
		TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, Text = label, Parent = r,
	})
	local val = inst("TextLabel", {
		Size = UDim2.fromOffset(56, 22), Position = UDim2.new(1, -62, 0, 2),
		BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 12,
		TextColor3 = C.accent2, TextXAlignment = Enum.TextXAlignment.Right,
		Text = string.format("%." .. dec .. "f", default), Parent = r,
	})
	local trk = inst("Frame", {
		Size = UDim2.new(1, -24, 0, 5), Position = UDim2.new(0, 12, 0, 32),
		BackgroundColor3 = C.off, BorderSizePixel = 0, Parent = r,
	})
	inst("UICorner", { CornerRadius = UDim.new(1, 0) }, trk)
	local fill = inst("Frame", {
		Size = UDim2.new((default - min) / (max - min), 0, 1, 0),
		BackgroundColor3 = C.accent, BorderSizePixel = 0, Parent = trk,
	})
	inst("UICorner", { CornerRadius = UDim.new(1, 0) }, fill)
	local v = default
	local function set(n)
		v = math.clamp(n, min, max)
		fill.Size = UDim2.new((v - min) / (max - min), 0, 1, 0)
		val.Text = string.format("%." .. dec .. "f", v)
		cb(v)
	end
	local drag = false
	local function move(i)
		local rel = math.clamp((i.Position.X - trk.AbsolutePosition.X) / trk.AbsoluteSize.X, 0, 1)
		set(min + (max - min) * rel)
	end
	trk.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			drag = true
			move(i)
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then move(i) end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end
	end)
	set(default)
	return { set = set }
end

local function dropdown(page, label, opts, default, cb)
	local r = card(page, 32)
	local head = inst("TextButton", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left, Text = "  " .. label .. ":  " .. default, Parent = r,
	})
	local holder = inst("Frame", {
		Size = UDim2.new(1, 0, 0, 0), BackgroundColor3 = C.panel, BorderSizePixel = 0,
		ClipsDescendants = true, Parent = page,
	})
	inst("UICorner", { CornerRadius = UDim.new(0, 7) }, holder)
	inst("UIListLayout", { Padding = UDim.new(0, 2) }, holder)
	local open = false
	head.MouseButton1Click:Connect(function()
		open = not open
		holder:ClearAllChildren()
		inst("UIListLayout", { Padding = UDim.new(0, 2) }, holder)
		if not open then
			holder.Size = UDim2.new()
			return
		end
		for _, o in ipairs(opts) do
			local ob = inst("TextButton", {
				Size = UDim2.new(1, -10, 0, 25), BackgroundColor3 = C.card,
				BorderSizePixel = 0, Font = Enum.Font.Gotham, TextSize = 12,
				TextColor3 = C.sub, Text = o, Parent = holder,
			})
			inst("UICorner", { CornerRadius = UDim.new(0, 5) }, ob)
			ob.MouseButton1Click:Connect(function()
				head.Text = "  " .. label .. ":  " .. o
				open = false
				holder:ClearAllChildren()
				inst("UIListLayout", { Padding = UDim.new(0, 2) }, holder)
				holder.Size = UDim2.new()
				cb(o)
			end)
		end
		holder.Size = UDim2.new(1, 0, 0, #opts * 27)
	end)
end

local function keybind(page, label, default, cb)
	local r = card(page, 32)
	inst("TextLabel", {
		Size = UDim2.new(1, -90, 1, 0), Position = UDim2.fromOffset(12, 0),
		BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 12,
		TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, Text = label, Parent = r,
	})
	local b = inst("TextButton", {
		Size = UDim2.fromOffset(70, 23), Position = UDim2.new(1, -80, 0.5, -11),
		BackgroundColor3 = C.accent, BorderSizePixel = 0, Font = Enum.Font.GothamBold,
		TextSize = 11, TextColor3 = Color3.new(1, 1, 1), Text = bindName(default), Parent = r,
	})
	inst("UICorner", { CornerRadius = UDim.new(0, 6) }, b)
	local armed = false
	b.MouseButton1Click:Connect(function()
		b.Text = "..."
		task.delay(0.2, function() armed = true end)
	end)
	UIS.InputBegan:Connect(function(i)
		if not armed then return end
		local bind
		if i.UserInputType == Enum.UserInputType.MouseButton1
			or i.UserInputType == Enum.UserInputType.MouseButton2
			or i.UserInputType == Enum.UserInputType.MouseButton3 then
			bind = { t = "Mouse", v = i.UserInputType }
		elseif i.KeyCode ~= Enum.KeyCode.Unknown then
			bind = { t = "Key", v = i.KeyCode }
		end
		if not bind then return end
		armed = false
		b.Text = bindName(bind)
		cb(bind)
	end)
end

local function button(page, label, cb, accent)
	local b = inst("TextButton", {
		Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = accent and C.accent or C.card,
		BorderSizePixel = 0, Font = Enum.Font.GothamMedium, TextSize = 12,
		TextColor3 = accent and Color3.new(1, 1, 1) or C.text, Text = label,
		AutoButtonColor = true, Parent = page,
	})
	inst("UICorner", { CornerRadius = UDim.new(0, 7) }, b)
	inst("UIStroke", { Color = C.line, Thickness = 1 }, b)
	b.MouseButton1Click:Connect(cb)
	return b
end

local function textbox(page, placeholder, default, cb)
	local r = card(page, 34)
	local tb = inst("TextBox", {
		Size = UDim2.new(1, -24, 1, -8), Position = UDim2.fromOffset(12, 4),
		BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 13,
		TextColor3 = C.text, PlaceholderText = placeholder, Text = default or "",
		TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, Parent = r,
	})
	tb.FocusLost:Connect(function()
		cb(tb.Text)
	end)
	return tb
end

--============================ TABS ==================================
addTab("Aim", "Aim Bot")
addTab("ESP", "ESP")
addTab("Money", "Money")
addTab("Farm", "Auto Farm")
addTab("Player", "Player")
addTab("TP", "Teleport")
addTab("World", "World")
addTab("Misc", "Misc")
addTab("Settings", "Settings")

local P = pages

section(P.Aim, "Aimbot")
toggle(P.Aim, "Enable Aimbot", false, function(v) Config.Aim = v end)
keybind(P.Aim, "Aim Key (keyboard / mouse)", Config.AimKey, function(b) Config.AimKey = b end)
dropdown(P.Aim, "Activation", { "Hold", "Toggle" }, "Hold", function(v) Config.AimMode = v end)
dropdown(P.Aim, "Target Part", { "Head", "HumanoidRootPart", "UpperTorso" }, "Head", function(v) Config.AimPart = v end)
slider(P.Aim, "FOV Radius", 30, 500, 140, 0, function(v) Config.FOV = v end)
slider(P.Aim, "Smooth Speed", 0.05, 1, 0.30, 2, function(v) Config.Smooth = v end)
slider(P.Aim, "Prediction", 0, 0.35, 0.10, 2, function(v) Config.Prediction = v end)
section(P.Aim, "Behaviour")
toggle(P.Aim, "Sticky Target (لا يقفز بين الأهداف)", true, function(v) Config.Sticky = v end)
slider(P.Aim, "Sticky Hold Time", 0.05, 1, 0.35, 2, function(v) Config.StickyTime = v end)
toggle(P.Aim, "FOV Circle", true, function(v) Config.FOVCircle = v end)
toggle(P.Aim, "Team Check", true, function(v) Config.TeamCheck = v end)
toggle(P.Aim, "Wall Check", false, function(v) Config.WallCheck = v end)
toggle(P.Aim, "Aim at Players", true, function(v) Config.PlayersAim = v end)
toggle(P.Aim, "Aim at NPCs", true, function(v) Config.NPCAim = v end)
section(P.Aim, "Recoil")
toggle(P.Aim, "No Recoil", false, function(v) Config.NoRecoil = v end)

section(P.ESP, "ESP")
toggle(P.ESP, "Players", false, function(v) Config.ESPPlayers = v end)
toggle(P.ESP, "NPCs / Mobs", false, function(v) Config.ESPNPCs = v end)
section(P.ESP, "Elements")
toggle(P.ESP, "Box", true, function(v) Config.ESPBox = v end)
toggle(P.ESP, "Name", true, function(v) Config.ESPName = v end)
toggle(P.ESP, "Health Bar", true, function(v) Config.ESPHealth = v end)
toggle(P.ESP, "Distance", true, function(v) Config.ESPDist = v end)
toggle(P.ESP, "Tracer", false, function(v) Config.ESPTracer = v end)

section(P.Money, "Currency")
local moneyLabel = inst("TextLabel", {
	Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.panel, BorderSizePixel = 0,
	Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.accent2,
	Text = "Detecting...", Parent = P.Money,
})
inst("UICorner", { CornerRadius = UDim.new(0, 7) }, moneyLabel)
inst("UIStroke", { Color = C.line, Thickness = 1 }, moneyLabel)

local function refreshMoneyLabel()
	local vals = moneyValues()
	if #vals == 0 then
		moneyLabel.Text = "  لا توجد عملة مكتشفة — اضغط Refresh"
		moneyLabel.TextColor3 = C.sub
	else
		local parts = {}
		for _, v in ipairs(vals) do
			table.insert(parts, v.Name .. ": " .. tostring(v.Value))
		end
		moneyLabel.Text = "  " .. table.concat(parts, "   |   ")
		moneyLabel.TextColor3 = C.ok
	end
end
task.spawn(function()
	while running do
		task.wait(1)
		if P.Money.Visible then pcall(refreshMoneyLabel) end
	end
end)

section(P.Money, "Amount")
local amountBox = textbox(P.Money, "اكتب المبلغ هنا", tostring(Config.MoneyAmount), function(txt)
	local n = tonumber((txt or ""):gsub("[^%d%.]", ""))
	if n then Config.MoneyAmount = n end
end)

local presetRow = inst("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Parent = P.Money })
inst("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5) }, presetRow)
for _, p in ipairs({ 1000, 10000, 100000, 1000000, 1000000000 }) do
	local pb = inst("TextButton", {
		Size = UDim2.new(0.2, -4, 1, 0), BackgroundColor3 = C.card, BorderSizePixel = 0,
		Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text,
		Text = (p >= 1e9 and "1B") or (p >= 1e6 and "1M") or (p >= 1e3 and tostring(p // 1000) .. "K") or tostring(p),
		Parent = presetRow,
	})
	inst("UICorner", { CornerRadius = UDim.new(0, 6) }, pb)
	pb.MouseButton1Click:Connect(function()
		Config.MoneyAmount = p
		amountBox.Text = tostring(p)
	end)
end

section(P.Money, "Actions")
button(P.Money, "SET MONEY (تغيير فوري)", function()
	pcall(setMoney, Config.MoneyAmount)
	pcall(refreshMoneyLabel)
end, true)
button(P.Money, "GRANT VIA REMOTE (محاولة)", function()
	pcall(grantMoney, Config.MoneyAmount)
	task.delay(1, function() pcall(refreshMoneyLabel) end)
end)
toggle(P.Money, "Auto Money (يعيد التطبيق كل ثانية)", false, function(v) Config.AutoMoney = v end)
button(P.Money, "Refresh Currency + Remotes", function()
	cacheRemotes()
	pcall(refreshMoneyLabel)
end)

section(P.Farm, "Auto Farm")
local Jobs = {
	{ id = "stick",    label = "Auto Farm Stick / Wood", st = { "tree", "stick", "wood", "log", "branch", "chop" }, pr = { "chop", "cut", "harvest", "collect" }, rm = { "chop", "cut", "harvest", "stick", "wood", "log" }, tl = { "axe", "stick", "wood" } },
	{ id = "hotel",    label = "Auto Farm Hotel",        st = { "hotel", "bed", "room", "desk", "reception" },  pr = { "clean", "work", "hotel", "bed", "serve" }, rm = { "hotel", "clean", "bed" }, tl = { "broom", "rag" } },
	{ id = "fish",     label = "Auto Farm Fish",         st = { "fish", "pond", "lake", "rod", "dock", "water" }, pr = { "fish", "cast", "reel", "catch" }, rm = { "fish", "cast", "reel", "catch" }, tl = { "rod" } },
	{ id = "laundry",  label = "Auto Farm Laundry",      st = { "laundry", "washer", "dryer", "basket", "cloth" }, pr = { "wash", "dry", "laundry", "fold" }, rm = { "laundry", "wash", "dry" }, tl = { "basket" } },
	{ id = "hotelwin", label = "Auto Farm Hotel Window", st = { "window", "glass", "pane" }, pr = { "clean", "window", "wipe" }, rm = { "window", "glass", "clean" }, tl = { "rag", "squeegee" } },
}
for _, j in ipairs(Jobs) do
	toggle(P.Farm, j.label, false, function(v) Config.Farm[j.id] = v end)
end
section(P.Farm, "Selling")
toggle(P.Farm, "Auto Sell", false, function(v) Config.Sell = v end)
section(P.Farm, "Tuning")
slider(P.Farm, "Farm Delay", 0.1, 1.5, 0.35, 2, function(v) Config.FarmDelay = v end)
slider(P.Farm, "Search Radius", 60, 900, 400, 0, function(v) Config.FarmRange = v end)

section(P.Player, "Movement")
toggle(P.Player, "Custom Speed", false, function(v)
	Config.SpeedOn = v
	local h = getHum()
	if h then h.WalkSpeed = v and Config.Speed or 16 end
end)
slider(P.Player, "Speed Value", 16, 300, 16, 0, function(v)
	Config.Speed = v
	local h = getHum()
	if h and Config.SpeedOn then h.WalkSpeed = v end
end)
toggle(P.Player, "Infinite Jump", false, function(v) Config.InfJump = v end)
slider(P.Player, "Jump Power", 50, 250, 50, 0, function(v)
	Config.JumpPower = v
	local h = getHum()
	if h then h.UseJumpPower = true; h.JumpPower = v end
end)
toggle(P.Player, "Fly (WASD / Space / Ctrl)", false, function(v)
	Config.Fly = v
	if v then startFly() else stopFly() end
end)
toggle(P.Player, "No Clip", false, function(v) Config.NoClip = v end)
section(P.Player, "Character")
button(P.Player, "Respawn", function()
	local h = getHum()
	if h then h.Health = 0 end
end)

section(P.TP, "Jobs")
for _, j in ipairs(Jobs) do
	button(P.TP, (j.label:gsub("Auto Farm ", "Go: ")), function() goToKeyword(j.st) end)
end
section(P.TP, "Utility")
button(P.TP, "Back to Spawn", function()
	local hrp, sp = getHRP(), workspace:FindFirstChildOfClass("SpawnLocation")
	if hrp and sp then hrp.CFrame = sp.CFrame + Vector3.new(0, 4, 0) end
end)
button(P.TP, "Teleport to Mouse", function()
	local hrp = getHRP()
	local cam = workspace.CurrentCamera
	local m = UIS:GetMouseLocation()
	local ray = cam:ViewportPointToRay(m.X, m.Y)
	local rp = RaycastParams.new()
	rp.FilterDescendantsInstances = { getChar() }
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 3000, rp)
	if hrp and hit then hrp.CFrame = CFrame.new(hit.Position + Vector3.new(0, 4, 0)) end
end)

section(P.World, "Lighting")
toggle(P.World, "Fullbright", false, function(v)
	if v then
		Lighting.Brightness = 3
		Lighting.ClockTime = 14
		Lighting.Ambient = Color3.fromRGB(165, 165, 165)
		Lighting.OutdoorAmbient = Color3.fromRGB(165, 165, 165)
		Lighting.FogEnd = 1e5
	else
		Lighting.Brightness = 2
		Lighting.ClockTime = 15
		Lighting.Ambient = Color3.fromRGB(70, 70, 70)
		Lighting.OutdoorAmbient = Color3.fromRGB(70, 70, 70)
		Lighting.FogEnd = 3000
	end
end)
slider(P.World, "Time of Day", 0, 24, 14, 0, function(v) Lighting.ClockTime = v end)
button(P.World, "Remove Fog", function()
	Lighting.FogEnd = 1e5
	Lighting.FogStart = 0
end)

section(P.Misc, "Misc")
toggle(P.Misc, "Anti AFK", true, function(v) Config.AntiAFK = v end)
button(P.Misc, "Refresh Remote Cache", cacheRemotes)
button(P.Misc, "Rejoin Server", function() TS:Teleport(game.PlaceId, LP) end)
button(P.Misc, "Copy Game ID", function()
	if setclipboard then setclipboard(tostring(game.PlaceId)) end
end)

section(P.Settings, "Menu")
keybind(P.Settings, "Menu Key (أي زر)", Config.MenuKey, function(b) Config.MenuKey = b end)
slider(P.Settings, "UI Transparency", 0, 0.6, 0, 2, function(v)
	win.BackgroundTransparency = v
end)
button(P.Settings, "Unload (إيقاف الهاك)", function() unload() end, true)
section(P.Settings, "About")
inst("TextLabel", {
	Size = UDim2.new(1, 0, 0, 70), BackgroundTransparency = 1, Font = Enum.Font.Gotham,
	TextSize = 11, TextColor3 = C.sub, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
	Text = "TOP STORE · VENICE EDITION\nSolara v3 — no key system.\nAim locks only on targets inside the FOV circle.\nMoney: SET = فوري على العميل، GRANT = يحاول عبر الريموتات.",
	Parent = P.Settings,
})

switch("Aim")

--============================ FOV CIRCLE ============================
local fovCircle
pcall(function()
	fovCircle = Drawing.new("Circle")
	fovCircle.Thickness = 1.6
	fovCircle.NumSides = 80
	fovCircle.Filled = false
	fovCircle.Color = C.accent
	fovCircle.Transparency = 0.85
	fovCircle.Visible = false
end)

--============================ AIMBOT ================================
local stickyTarget, stickyUntil = nil, 0

local function targetPart(m)
	return m:FindFirstChild(Config.AimPart) or m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
end

local function collectTargets()
	local list = {}
	if Config.PlayersAim then
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LP and p.Character then
				local hum = p.Character:FindFirstChildOfClass("Humanoid")
				if hum and hum.Health > 0 and (not Config.TeamCheck or p.Team ~= LP.Team) then
					table.insert(list, p.Character)
				end
			end
		end
	end
	if Config.NPCAim then
		for _, m in ipairs(workspace:GetDescendants()) do
			if m:IsA("Model") then
				local hum = m:FindFirstChildOfClass("Humanoid")
				if hum and hum.Health > 0 and not Players:GetPlayerFromCharacter(m) then
					table.insert(list, m)
				end
			end
		end
	end
	return list
end

local function inFOV(part)
	local cam = workspace.CurrentCamera
	if not cam then return false, math.huge end
	local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
	local sp, on = cam:WorldToViewportPoint(part.Position)
	if not on or sp.Z <= 0 then return false, math.huge end
	local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
	return d <= Config.FOV, d
end

local function visible(part, model)
	local cam = workspace.CurrentCamera
	local rp = RaycastParams.new()
	rp.FilterDescendantsInstances = { getChar(), model }
	rp.FilterType = Enum.RaycastFilterType.Exclude
	return workspace:Raycast(cam.CFrame.Position, part.Position - cam.CFrame.Position, rp) == nil
end

local function pickTarget()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local myPos = getHRP() and getHRP().Position or cam.CFrame.Position

	-- الستيكي: يبقى على نفس الهدف لين يخرج من الفوف أو ينتهي الوقت
	if Config.Sticky and stickyTarget and stickyUntil > os.clock() then
		local part = targetPart(stickyTarget)
		if part and stickyTarget.Parent and (part.Position - myPos).Magnitude < 600 then
			local ok = inFOV(part)
			if ok and (not Config.WallCheck or visible(part, stickyTarget)) then
				return part
			end
		end
		stickyTarget = nil
	end

	local best, bestScore, bestModel
	for _, m in ipairs(collectTargets()) do
		local part = targetPart(m)
		if part then
			local ok, screenDist = inFOV(part)
			if ok and (not Config.WallCheck or visible(part, m)) then
				local worldDist = (part.Position - myPos).Magnitude
				-- ترجيح: الأقرب للمنتصف + الأقرب مسافة
				local score = screenDist + worldDist * 0.06
				if not bestScore or score < bestScore then
					best, bestScore, bestModel = part, score, m
				end
			end
		end
	end
	if bestModel then
		stickyTarget = bestModel
		stickyUntil = os.clock() + Config.StickyTime
	end
	return best
end

--============================ ESP ===================================
local espCache = {}

local function killESP(m)
	local d = espCache[m]
	if d then
		for _, o in pairs(d) do
			if typeof(o) == "Drawing" then pcall(function() o:Remove() end) end
		end
		espCache[m] = nil
	end
end
local function clearESP()
	for m in pairs(espCache) do killESP(m) end
	table.clear(espCache)
end
local function ensureESP(m)
	local d = espCache[m]
	if d then return d end
	d = {}
	local function mk(class, col)
		local o = Drawing.new(class)
		o.Visible = false
		o.Thickness = 1
		o.Color = col or C.accent
		return o
	end
	if Config.ESPBox then
		d.box = mk("Square")
		d.box.Thickness = 1.2
	end
	if Config.ESPName then
		d.name = mk("Text")
		d.name.Size = 13
		d.name.Center = true
		d.name.Outline = true
	end
	if Config.ESPHealth then
		d.hp = mk("Square")
		d.hp.Filled = true
		d.hp.Thickness = 0
	end
	if Config.ESPDist then
		d.dist = mk("Text")
		d.dist.Size = 12
		d.dist.Center = true
		d.dist.Outline = true
	end
	if Config.ESPTracer then
		d.tracer = mk("Line")
		d.tracer.Thickness = 1
	end
	d.pos, d.size = nil, nil
	espCache[m] = d
	return d
end

local function updateESP(dt)
	local cam = workspace.CurrentCamera
	if not cam then return end
	local models, seen = {}, {}
	if Config.ESPPlayers then
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LP and p.Character then table.insert(models, p.Character) end
		end
	end
	if Config.ESPNPCs then
		for _, m in ipairs(workspace:GetDescendants()) do
			if m:IsA("Model") then
				local hum = m:FindFirstChildOfClass("Humanoid")
				if hum and hum.Health > 0 and not Players:GetPlayerFromCharacter(m) then
					table.insert(models, m)
				end
			end
		end
	end
	local myPos = getHRP() and getHRP().Position or Vector3.zero
	local a = math.clamp(dt * 22, 0, 1)

	for _, m in ipairs(models) do
		local head = m:FindFirstChild("Head") or m.PrimaryPart
		local root = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
		if head and root then
			local hs, hOn = cam:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
			local rs, rOn = cam:WorldToViewportPoint(root.Position - Vector3.new(0, 2.7, 0))
			if hOn and rOn then
				seen[m] = true
				local d = ensureESP(m)
				local top, bot = hs.Y, rs.Y
				local height = math.max(math.abs(bot - top), 10)
				local width = height * 0.42
				local goalPos = Vector2.new(hs.X - width / 2, top)
				local goalSize = Vector2.new(width, height)
				d.pos = d.pos and d.pos:Lerp(goalPos, a) or goalPos
				d.size = d.size and d.size:Lerp(goalSize, a) or goalSize
				local hum = m:FindFirstChildOfClass("Humanoid")
				local isPlayer = Players:GetPlayerFromCharacter(m) ~= nil
				local col = isPlayer and Color3.fromRGB(80, 210, 255) or Color3.fromRGB(255, 95, 95)

				if d.box then
					d.box.Visible = true
					d.box.Color = col
					d.box.Size = d.size
					d.box.Position = d.pos
				end
				if d.name then
					d.name.Visible = true
					d.name.Color = col
					d.name.Position = Vector2.new(d.pos.X + d.size.X / 2, d.pos.Y - 15)
					d.name.Text = m.Name
				end
				if d.hp and hum then
					d.hp.Visible = true
					local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
					d.hp.Size = Vector2.new(3, d.size.Y * pct)
					d.hp.Position = Vector2.new(d.pos.X - 6, d.pos.Y + d.size.Y * (1 - pct))
					d.hp.Color = Color3.fromRGB(255 * (1 - pct), 220 * pct, 70)
				end
				if d.dist then
					d.dist.Visible = true
					d.dist.Color = col
					d.dist.Position = Vector2.new(d.pos.X + d.size.X / 2, d.pos.Y + d.size.Y + 3)
					d.dist.Text = string.format("%d m", (root.Position - myPos).Magnitude)
				end
				if d.tracer then
					d.tracer.Visible = true
					d.tracer.Color = col
					d.tracer.From = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y)
					d.tracer.To = Vector2.new(d.pos.X + d.size.X / 2, d.pos.Y)
				end
			end
		end
	end
	for m in pairs(espCache) do
		if not seen[m] then killESP(m) end
	end
end

--============================ FLY ===================================
local bv, bg
function stopFly()
	local hrp, h = getHRP(), getHum()
	if h then h.PlatformStand = false end
	if hrp then
		for _, n in ipairs({ "VeniceBV", "VeniceBG" }) do
			local o = hrp:FindFirstChild(n)
			if o then o:Destroy() end
		end
	end
	bv, bg = nil, nil
end
function startFly()
	local hrp, h = getHRP(), getHum()
	if not hrp then return end
	if h then h.PlatformStand = true end
	bv = inst("BodyVelocity", { Name = "VeniceBV", MaxForce = Vector3.new(1e5, 1e5, 1e5), Velocity = Vector3.zero }, hrp)
	bg = inst("BodyGyro", { Name = "VeniceBG", MaxTorque = Vector3.new(1e5, 1e5, 1e5), P = 1e4, CFrame = hrp.CFrame }, hrp)
end

--============================ FARM ==================================
local function fireRemotes(list)
	for _, r in ipairs(remoteCache) do
		if kw(r.Name, list) then pcall(function() r:FireServer() end) end
	end
end

local function nearestPart(list, maxDist)
	local hrp = getHRP()
	if not hrp then return end
	local best, bestD = nil, maxDist or Config.FarmRange
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("BasePart") and kw(d.Name, list) then
			local dist = (d.Position - hrp.Position).Magnitude
			if dist < bestD then best, bestD = d, dist end
		end
	end
	return best
end

local function firePrompts(pos, radius, list)
	for _, p in ipairs(workspace:GetDescendants()) do
		if p:IsA("ProximityPrompt") and p.Enabled then
			local part = p.Parent
			if part and part:IsA("BasePart") and (part.Position - pos).Magnitude <= radius
				and (kw(p.ActionText, list) or kw(p.ObjectText, list) or kw(part.Name, list)) then
				if fireproximityprompt then
					pcall(fireproximityprompt, p)
				else
					pcall(function() p:InputHoldBegin() end)
					task.wait(0.08)
					pcall(function() p:InputHoldEnd() end)
				end
			end
		end
	end
end

local function equipTool(list)
	local char, hum = getChar(), getHum()
	if not char or not hum then return end
	for _, cont in ipairs({ char, LP:FindFirstChildOfClass("Backpack") }) do
		if cont then
			for _, t in ipairs(cont:GetChildren()) do
				if t:IsA("Tool") and kw(t.Name, list) and t.Parent ~= char then
					hum:EquipTool(t)
					return
				end
			end
		end
	end
end

function goToKeyword(list)
	local part, hrp = nearestPart(list, 5000), getHRP()
	if part and hrp then hrp.CFrame = CFrame.new(part.Position + Vector3.new(0, 4, 0)) end
end

local function farmJob(job)
	local hrp = getHRP()
	if not hrp then return end
	equipTool(job.tl)
	local st = nearestPart(job.st)
	if st and (st.Position - hrp.Position).Magnitude > 14 then
		hrp.CFrame = CFrame.new(st.Position + Vector3.new(0, 4, 0))
		task.wait(0.2)
	end
	firePrompts(hrp.Position, 18, job.pr)
	fireRemotes(job.rm)
end

local SELL = { "sell", "shop", "market", "cashier", "trader" }
local function doSell()
	local hrp = getHRP()
	if not hrp then return end
	local part = nearestPart(SELL, 5000)
	if part then
		if (part.Position - hrp.Position).Magnitude > 12 then
			hrp.CFrame = CFrame.new(part.Position + Vector3.new(0, 4, 0))
			task.wait(0.25)
		end
		firePrompts(hrp.Position, 20, SELL)
		fireRemotes(SELL)
	end
end

--============================ LOOPS =================================
RunService.RenderStepped:Connect(function(dt)
	if not running then return end
	local cam = workspace.CurrentCamera
	if not cam then return end

	if Config.NoRecoil and firing and recoilRot then
		local d = UIS:GetMouseDelta()
		recoilRot = recoilRot * CFrame.Angles(-d.Y * 0.0022, -d.X * 0.0022, 0)
		cam.CFrame = CFrame.new(cam.CFrame.Position) * recoilRot
	end

	if fovCircle then
		fovCircle.Visible = Config.Aim and Config.FOVCircle
		fovCircle.Position = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
		fovCircle.Radius = Config.FOV
		fovCircle.Color = Color3.fromRGB(70, 130, 255)
	end

	if Config.Aim and aimHeld then
		local part = pickTarget()
		if part then
			if fovCircle then fovCircle.Color = Color3.fromRGB(255, 90, 90) end
			local pos = part.Position
			if Config.Prediction > 0 then
				pos = pos + part.AssemblyLinearVelocity * Config.Prediction
			end
			local goal = CFrame.lookAt(cam.CFrame.Position, pos)
			local a = 1 - math.exp(-Config.Smooth * 45 * dt)
			if a > 0.9 then
				cam.CFrame = goal
			else
				cam.CFrame = cam.CFrame:Lerp(goal, a)
			end
		end
	end

	if Config.Fly and bv and bg then
		local dir = Vector3.zero
		if UIS:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
		if UIS:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
		if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
		if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
		bv.Velocity = dir.Magnitude > 0 and dir.Unit * 80 or Vector3.zero
		bg.CFrame = cam.CFrame
	end

	if Config.ESPPlayers or Config.ESPNPCs then
		pcall(updateESP, dt)
	elseif next(espCache) then
		clearESP()
	end
end)

RunService.Stepped:Connect(function()
	if not running then return end
	if Config.NoClip then
		local c = getChar()
		if c then
			for _, p in ipairs(c:GetDescendants()) do
				if p:IsA("BasePart") then p.CanCollide = false end
			end
		end
	end
end)

task.spawn(function()
	while running do
		local any = false
		for _, j in ipairs(Jobs) do
			if Config.Farm[j.id] then
				any = true
				pcall(farmJob, j)
				task.wait(Config.FarmDelay)
			end
		end
		if Config.Sell then
			any = true
			pcall(doSell)
			task.wait(1)
		end
		if not any then task.wait(0.35) end
	end
end)

task.spawn(function()
	while running do
		task.wait(1)
		if Config.AutoMoney then pcall(setMoney, Config.MoneyAmount) end
	end
end)

task.spawn(function()
	while running do
		task.wait(58)
		if Config.AntiAFK then
			pcall(function()
				VIM:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
				VIM:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
			end)
		end
	end
end)

--============================ INPUT =================================
UIS.InputBegan:Connect(function(i, gp)
	if gp then return end
	if matches(i, Config.MenuKey) then
		win.Visible = not win.Visible
	end
	if matches(i, Config.AimKey) then
		if Config.AimMode == "Hold" then
			aimHeld = true
		else
			aimHeld = not aimHeld
		end
	end
	if i.UserInputType == Enum.UserInputType.MouseButton1 then
		firing = true
		local cam = workspace.CurrentCamera
		if cam then recoilRot = cam.CFrame.Rotation end
	end
end)

UIS.InputEnded:Connect(function(i)
	if matches(i, Config.AimKey) and Config.AimMode == "Hold" then aimHeld = false end
	if i.UserInputType == Enum.UserInputType.MouseButton1 then firing = false end
end)

UIS.JumpRequest:Connect(function()
	if Config.InfJump then
		local h = getHum()
		if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end)

LP.CharacterAdded:Connect(function()
	task.wait(0.7)
	local h = getHum()
	if h then
		h.WalkSpeed = Config.SpeedOn and Config.Speed or 16
		h.UseJumpPower = true
		h.JumpPower = Config.JumpPower
	end
	if Config.Fly then startFly() end
end)

--============================ UNLOAD ================================
function unload()
	running = false
	pcall(stopFly)
	if fovCircle then pcall(function() fovCircle:Remove() end) end
	clearESP()
	pcall(function() gui:Destroy() end)
	print("[TOP STORE] unloaded")
end

print("[TOP STORE] loaded — F1 to toggle")
