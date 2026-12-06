--=====================================================================
--  ARABSPIN  |  VENICE MENU v3        Executor: Solara v3
--  Menu Key: F1  (قابل للتغيير من Settings)   |   No key system
--=====================================================================
local Players      = game:GetService("Players")
local RS           = game:GetService("ReplicatedStorage")
local RunService   = game:GetService("RunService")
local UIS          = game:GetService("UserInputService")
local Lighting     = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local VIM          = game:GetService("VirtualInputManager")

local LP  = Players.LocalPlayer
local HOST = (gethui and gethui()) or game:GetService("CoreGui")

if HOST:FindFirstChild("VeniceArabSpin") then HOST.VeniceArabSpin:Destroy() end

--========================== CONFIG ==================================
local C = {
	bg      = Color3.fromRGB(10, 12, 17),
	panel   = Color3.fromRGB(15, 18, 25),
	row     = Color3.fromRGB(20, 24, 33),
	rowHi   = Color3.fromRGB(27, 33, 45),
	accent  = Color3.fromRGB(76, 141, 255),
	accent2 = Color3.fromRGB(120, 200, 255),
	text    = Color3.fromRGB(228, 233, 242),
	sub     = Color3.fromRGB(120, 132, 152),
	off     = Color3.fromRGB(45, 52, 66),
	green   = Color3.fromRGB(58, 200, 130),
}

local Config = {
	MenuKey = Enum.KeyCode.F1,
	Aim = false, AimKey = Enum.KeyCode.E, AimMode = "Hold", AimPart = "Head",
	FOV = 130, Smooth = 0.25, Prediction = 0.12,
	TeamCheck = true, WallCheck = false, PlayersAim = true, NPCAim = true, FOVCircle = true,
	ESPPlayers = false, ESPNPCs = false, ESPBox = true, ESPName = true,
	ESPHealth = true, ESPDist = true, ESPTracer = false,
	Speed = 16, SpeedOn = false, JumpPower = 50, InfJump = false,
	Fly = false, NoClip = false, NoRecoil = false, AntiAFK = true,
	Farm = {}, FarmDelay = 0.35, FarmRange = 400,
	Sell = false,
}

--========================== HELPERS =================================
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
local function lower(s) return string.lower(tostring(s)) end
local function kw(s, list)
	s = lower(s)
	for _, k in ipairs(list) do
		if s:find(k, 1, true) then return true end
	end
	return false
end

local running = true
local aimHeld = false
local firing = false
local recoilRot = nil

--========================== GUI =====================================
local gui = inst("ScreenGui", {
	Name = "VeniceArabSpin", ResetOnSpawn = false,
	IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 999, Parent = HOST,
})

local win = inst("Frame", {
	Size = UDim2.fromOffset(650, 440),
	Position = UDim2.new(0.5, -325, 0.5, -220),
	BackgroundColor3 = C.bg, BorderSizePixel = 0, Parent = gui,
})
inst("UICorner", { CornerRadius = UDim.new(0, 12) }, win)
inst("UIStroke", { Color = Color3.fromRGB(38, 48, 66), Thickness = 1 }, win)

-- الشريط العلوي
local bar = inst("Frame", {
	Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = C.panel,
	BorderSizePixel = 0, Parent = win,
})
inst("UICorner", { CornerRadius = UDim.new(0, 12) }, bar)
inst("Frame", {
	Size = UDim2.new(1, 0, 0, 12), Position = UDim2.new(0, 0, 1, -12),
	BackgroundColor3 = C.panel, BorderSizePixel = 0, Parent = bar,
})
inst("TextLabel", {
	Size = UDim2.new(1, -200, 1, 0), Position = UDim2.fromOffset(16, 0),
	BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 14,
	TextColor3 = C.accent2, TextXAlignment = Enum.TextXAlignment.Left,
	Text = "VENICE  ·  ARABSPIN", Parent = bar,
})
local wm = inst("TextLabel", {
	Size = UDim2.fromOffset(180, 38), Position = UDim2.new(1, -200, 0, 0),
	BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 11,
	TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Right,
	Text = LP.Name, Parent = bar,
})

-- سحب النافذة
do
	local drag, s0, p0
	bar.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			drag, s0, p0 = true, i.Position, win.Position
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if not drag then return end
		if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
			local d = i.Position - s0
			win.Position = UDim2.new(p0.X.Scale, p0.X.Offset + d.X, p0.Y.Scale, p0.Y.Offset + d.Y)
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end
	end)
end

-- الشريط الجانبي
local side = inst("Frame", {
	Size = UDim2.new(0, 152, 1, -46), Position = UDim2.fromOffset(6, 44),
	BackgroundColor3 = C.panel, BorderSizePixel = 0, Parent = win,
})
inst("UICorner", { CornerRadius = UDim.new(0, 9) }, side)
local sideList = inst("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, side)
inst("UIPadding", { PaddingTop = UDim.new(0, 6) }, side)

local content = inst("Frame", {
	Size = UDim2.new(1, -166, 1, -50), Position = UDim2.fromOffset(160, 44),
	BackgroundTransparency = 1, Parent = win,
})

local pages = {}
local current = nil
local function makePage(name)
	local p = inst("ScrollingFrame", {
		Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
		BorderSizePixel = 0, ScrollBarThickness = 3,
		ScrollBarImageColor3 = C.accent, CanvasSize = UDim2.new(),
		Visible = false, Parent = content,
	})
	inst("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, p)
	inst("UIPadding", { PaddingRight = UDim.new(0, 8) }, p)
	pages[name] = p
	return p
end

local function switch(name)
	if current then current.Visible = false end
	current = pages[name]
	if current then current.Visible = true end
	for _, b in ipairs(side:GetChildren()) do
		if b:IsA("TextButton") then
			b.BackgroundColor3 = (b.Name == name) and C.accent or C.row
			b.TextColor3 = (b.Name == name) and Color3.new(1, 1, 1) or C.sub
		end
	end
end

local function addTab(name, label)
	local b = inst("TextButton", {
		Name = name, Size = UDim2.new(1, -12, 0, 29), Position = UDim2.fromOffset(6, 0),
		BackgroundColor3 = C.row, BorderSizePixel = 0, Font = Enum.Font.GothamMedium,
		TextSize = 12, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left,
		Text = "  " .. label, Parent = side,
	})
	inst("UICorner", { CornerRadius = UDim.new(0, 6) }, b)
	b.MouseButton1Click:Connect(function() switch(name) end)
	makePage(name)
end

--========================== WIDGETS =================================
local function section(page, text)
	local l = inst("TextLabel", {
		Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.accent,
		TextXAlignment = Enum.TextXAlignment.Left, Text = string.upper(text), Parent = page,
	})
	return l
end

local function rowFrame(page, h)
	local r = inst("Frame", {
		Size = UDim2.new(1, 0, 0, h or 30), BackgroundColor3 = C.row,
		BorderSizePixel = 0, Parent = page,
	})
	inst("UICorner", { CornerRadius = UDim.new(0, 6) }, r)
	return r
end

local function toggle(page, label, default, callback)
	local r = rowFrame(page, 30)
	inst("TextLabel", {
		Size = UDim2.new(1, -56, 1, 0), Position = UDim2.fromOffset(10, 0),
		BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 12,
		TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, Text = label, Parent = r,
	})
	local sw = inst("Frame", {
		Size = UDim2.fromOffset(38, 18), Position = UDim2.new(1, -48, 0.5, -9),
		BackgroundColor3 = C.off, BorderSizePixel = 0, Parent = r,
	})
	inst("UICorner", { CornerRadius = UDim.new(1, 0) }, sw)
	local dot = inst("Frame", {
		Size = UDim2.fromOffset(14, 14), Position = UDim2.fromOffset(2, 2),
		BackgroundColor3 = C.text, BorderSizePixel = 0, Parent = sw,
	})
	inst("UICorner", { CornerRadius = UDim.new(1, 0) }, dot)
	local state = default
	local function render()
		TweenService:Create(dot, TweenInfo.new(0.12), {
			Position = state and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2),
			BackgroundColor3 = state and Color3.new(1, 1, 1) or C.text,
		}):Play()
		TweenService:Create(sw, TweenInfo.new(0.12), {
			BackgroundColor3 = state and C.accent or C.off,
		}):Play()
	end
	local btn = inst("TextButton", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Parent = r,
	})
	btn.MouseButton1Click:Connect(function()
		state = not state
		render()
		callback(state)
	end)
	render()
	return { set = function(v) state = v; render() end }
end

local function slider(page, label, min, max, default, decimals, callback)
	local r = rowFrame(page, 44)
	local name = inst("TextLabel", {
		Size = UDim2.new(1, -60, 0, 20), Position = UDim2.fromOffset(10, 2),
		BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 12,
		TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, Text = label, Parent = r,
	})
	local val = inst("TextLabel", {
		Size = UDim2.fromOffset(50, 20), Position = UDim2.new(1, -58, 0, 2),
		BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 12,
		TextColor3 = C.accent2, TextXAlignment = Enum.TextXAlignment.Right,
		Text = tostring(default), Parent = r,
	})
	local track = inst("Frame", {
		Size = UDim2.new(1, -20, 0, 6), Position = UDim2.new(0, 10, 0, 30),
		BackgroundColor3 = C.off, BorderSizePixel = 0, Parent = r,
	})
	inst("UICorner", { CornerRadius = UDim.new(1, 0) }, track)
	local fill = inst("Frame", {
		Size = UDim2.new((default - min) / (max - min), 0, 1, 0),
		BackgroundColor3 = C.accent, BorderSizePixel = 0, Parent = track,
	})
	inst("UICorner", { CornerRadius = UDim.new(1, 0) }, fill)
	local value = default
	local function set(v)
		value = math.clamp(v, min, max)
		fill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
		val.Text = string.format("%." .. decimals .. "f", value)
		callback(value)
	end
	local dragging = false
	local function move(input)
		local rel = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
		set(min + (max - min) * rel)
	end
	track.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			move(i)
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			move(i)
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	set(default)
	return { set = set }
end

local function dropdown(page, label, options, default, callback)
	local r = rowFrame(page, 30)
	local head = inst("TextButton", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left, Text = "  " .. label .. ":  " .. default, Parent = r,
	})
	local holder = inst("Frame", {
		Size = UDim2.new(1, 0, 0, 0), BackgroundColor3 = C.panel,
		BorderSizePixel = 0, ClipsDescendants = true, Parent = page,
	})
	inst("UICorner", { CornerRadius = UDim.new(0, 6) }, holder)
	inst("UIListLayout", { Padding = UDim.new(0, 2) }, holder)
	local open = false
	head.MouseButton1Click:Connect(function()
		open = not open
		if open then
			for _, o in ipairs(options) do
				local ob = inst("TextButton", {
					Size = UDim2.new(1, -8, 0, 24), BackgroundColor3 = C.row,
					BorderSizePixel = 0, Font = Enum.Font.Gotham, TextSize = 12,
					TextColor3 = C.sub, Text = o, Parent = holder,
				})
				inst("UICorner", { CornerRadius = UDim.new(0, 4) }, ob)
				ob.MouseButton1Click:Connect(function()
					head.Text = "  " .. label .. ":  " .. o
					open = false
					holder.Size = UDim2.new(1, 0, 0, 0)
					holder:ClearAllChildren()
					inst("UIListLayout", { Padding = UDim.new(0, 2) }, holder)
					callback(o)
				end)
			end
			holder.Size = UDim2.new(1, 0, 0, #options * 26)
		else
			holder.Size = UDim2.new(1, 0, 0, 0)
			holder:ClearAllChildren()
			inst("UIListLayout", { Padding = UDim.new(0, 2) }, holder)
		end
	end)
end

local function keybind(page, label, default, callback)
	local r = rowFrame(page, 30)
	inst("TextLabel", {
		Size = UDim2.new(1, -80, 1, 0), Position = UDim2.fromOffset(10, 0),
		BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 12,
		TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, Text = label, Parent = r,
	})
	local b = inst("TextButton", {
		Size = UDim2.fromOffset(62, 22), Position = UDim2.new(1, -72, 0.5, -11),
		BackgroundColor3 = C.accent, BorderSizePixel = 0, Font = Enum.Font.GothamBold,
		TextSize = 11, TextColor3 = Color3.new(1, 1, 1), Text = default.Name, Parent = r,
	})
	inst("UICorner", { CornerRadius = UDim.new(0, 5) }, b)
	local waiting = false
	b.MouseButton1Click:Connect(function()
		waiting = true
		b.Text = "..."
	end)
	UIS.InputBegan:Connect(function(i)
		if not waiting then return end
		if i.KeyCode == Enum.KeyCode.Unknown then return end
		waiting = false
		b.Text = i.KeyCode.Name
		callback(i.KeyCode)
	end)
	return b
end

local function button(page, label, callback)
	local b = inst("TextButton", {
		Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.row,
		BorderSizePixel = 0, Font = Enum.Font.GothamMedium, TextSize = 12,
		TextColor3 = C.text, Text = label, Parent = page,
	})
	inst("UICorner", { CornerRadius = UDim.new(0, 6) }, b)
	b.MouseButton1Click:Connect(callback)
	return b
end

--========================== TABS ====================================
addTab("Aim", "Aim Bot")
addTab("ESP", "ESP")
addTab("Farm", "Auto Farm")
addTab("Player", "Player")
addTab("TP", "Teleport")
addTab("World", "World")
addTab("Misc", "Misc")
addTab("Settings", "Settings")

local P = pages
section(P.Aim, "Aimbot")
toggle(P.Aim, "Enable Aimbot", false, function(v) Config.Aim = v end)
keybind(P.Aim, "Aim Key", Enum.KeyCode.E, function(k) Config.AimKey = k end)
dropdown(P.Aim, "Activation", { "Hold", "Toggle" }, "Hold", function(v) Config.AimMode = v end)
dropdown(P.Aim, "Target Part", { "Head", "HumanoidRootPart", "UpperTorso" }, "Head", function(v) Config.AimPart = v end)
slider(P.Aim, "FOV Radius", 20, 400, 130, 0, function(v) Config.FOV = v end)
slider(P.Aim, "Smoothness (higher = faster)", 0.03, 1, 0.25, 2, function(v) Config.Smooth = v end)
slider(P.Aim, "Prediction", 0, 0.4, 0.12, 2, function(v) Config.Prediction = v end)
section(P.Aim, "Filters")
toggle(P.Aim, "FOV Circle", true, function(v) Config.FOVCircle = v end)
toggle(P.Aim, "Team Check", true, function(v) Config.TeamCheck = v end)
toggle(P.Aim, "Wall Check", false, function(v) Config.WallCheck = v end)
toggle(P.Aim, "Aim at Players", true, function(v) Config.PlayersAim = v end)
toggle(P.Aim, "Aim at NPCs / Mobs", true, function(v) Config.NPCAim = v end)
section(P.Aim, "Recoil")
toggle(P.Aim, "No Recoil", false, function(v) Config.NoRecoil = v end)

section(P.ESP, "ESP")
toggle(P.ESP, "Players", false, function(v) Config.ESPPlayers = v end)
toggle(P.ESP, "NPCs / Mobs", false, function(v) Config.ESPNPCs = v end)
section(P.ESP, "Elements")
toggle(P.ESP, "Box", true, function(v) Config.ESPBox = v end)
toggle(P.ESP, "Name", true, function(v) Config.ESPName = v end)
toggle(P.ESP, "Health", true, function(v) Config.ESPHealth = v end)
toggle(P.ESP, "Distance", true, function(v) Config.ESPDist = v end)
toggle(P.ESP, "Tracer", false, function(v) Config.ESPTracer = v end)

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
toggle(P.Farm, "Auto Sell (nearest shop)", false, function(v) Config.Sell = v end)
section(P.Farm, "Tuning")
slider(P.Farm, "Farm Delay", 0.1, 1.5, 0.35, 2, function(v) Config.FarmDelay = v end)
slider(P.Farm, "Search Radius", 60, 900, 400, 0, function(v) Config.FarmRange = v end)

section(P.Player, "Movement")
toggle(P.Player, "Custom Speed", false, function(v) Config.SpeedOn = v; local h = getHum(); if h then h.WalkSpeed = v and Config.Speed or 16 end end)
slider(P.Player, "Speed Value", 16, 250, 16, 0, function(v)
	Config.Speed = v
	local h = getHum()
	if h and Config.SpeedOn then h.WalkSpeed = v end
end)
toggle(P.Player, "Infinite Jump", false, function(v) Config.InfJump = v end)
slider(P.Player, "Jump Power", 50, 200, 50, 0, function(v)
	Config.JumpPower = v
	local h = getHum()
	if h then h.UseJumpPower = true; h.JumpPower = v end
end)
toggle(P.Player, "Fly (WASD / Space / Ctrl)", false, function(v) Config.Fly = v; if not v then stopFly() else startFly() end end)
toggle(P.Player, "No Clip", false, function(v) Config.NoClip = v end)
section(P.Player, "Character")
button(P.Player, "Respawn", function()
	local h = getHum()
	if h then h.Health = 0 end
end)

section(P.TP, "Job Locations")
for _, j in ipairs(Jobs) do
	button(P.TP, j.label:gsub("Auto Farm ", "Go to "), function() goToKeyword(j.st) end)
end
section(P.TP, "Utility")
button(P.TP, "Back to Spawn", function()
	local hrp = getHRP()
	local sp = workspace:FindFirstChildOfClass("SpawnLocation")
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
		Lighting.Ambient = Color3.fromRGB(160, 160, 160)
		Lighting.OutdoorAmbient = Color3.fromRGB(160, 160, 160)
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
button(P.World, "Remove Fog", function() Lighting.FogEnd = 1e5; Lighting.FogStart = 0 end)

section(P.Misc, "Misc")
toggle(P.Misc, "Anti AFK", true, function(v) Config.AntiAFK = v end)
button(P.Misc, "Refresh Remote Cache", function() cacheRemotes() end)
button(P.Misc, "Rejoin Server", function()
	game:GetService("TeleportService"):Teleport(game.PlaceId, LP)
end)
button(P.Misc, "Copy Game ID", function()
	if setclipboard then setclipboard(tostring(game.PlaceId)) end
end)

section(P.Settings, "Menu")
keybind(P.Settings, "Menu Toggle Key", Enum.KeyCode.F1, function(k) Config.MenuKey = k end)
button(P.Settings, "Unload Menu / Stop Hack", function() unload() end)
section(P.Settings, "Info")
inst("TextLabel", {
	Size = UDim2.new(1, 0, 0, 60), BackgroundTransparency = 1, Font = Enum.Font.Gotham,
	TextSize = 11, TextColor3 = C.sub, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
	Text = "Venice Menu v3 — Solara v3\nPress the menu key to toggle the UI.\nAim key works only while a target is inside the FOV circle.",
	Parent = P.Settings,
})

switch("Aim")

--========================== FOV CIRCLE ==============================
local fovCircle
pcall(function()
	fovCircle = Drawing.new("Circle")
	fovCircle.Thickness = 1.6
	fovCircle.NumSides = 72
	fovCircle.Filled = false
	fovCircle.Color = Color3.fromRGB(90, 160, 255)
	fovCircle.Transparency = 0.9
	fovCircle.Visible = false
end)

--========================== AIMBOT ==================================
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

local function getTarget()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
	local best, bestScore
	for _, m in ipairs(collectTargets()) do
		local part = targetPart(m)
		if part then
			local sp, onScreen = cam:WorldToViewportPoint(part.Position)
			if onScreen and sp.Z > 0 then
				local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
				if d <= Config.FOV and (not bestScore or d < bestScore) then
					local ok = true
					if Config.WallCheck then
						local rp = RaycastParams.new()
						rp.FilterDescendantsInstances = { getChar(), m }
						rp.FilterType = Enum.RaycastFilterType.Exclude
						ok = workspace:Raycast(cam.CFrame.Position, part.Position - cam.CFrame.Position, rp) == nil
					end
					if ok then
						best, bestScore = part, d
					end
				end
			end
		end
	end
	return best
end

--========================== ESP =====================================
local espCache = {}
local function killESP(model)
	local d = espCache[model]
	if d then
		for _, o in pairs(d) do pcall(function() o:Remove() end) end
		espCache[model] = nil
	end
end
local function clearESP()
	for m in pairs(espCache) do killESP(m) end
	table.clear(espCache)
end
local function ensureESP(model)
	local d = espCache[model]
	if d then return d end
	d = {}
	local function mk(class)
		local o = Drawing.new(class)
		o.Visible = false
		o.Thickness = 1
		o.Color = Color3.fromRGB(90, 160, 255)
		return o
	end
	if Config.ESPBox then d.box = mk("Square"); d.box.Thickness = 1 end
	if Config.ESPName then d.name = mk("Text"); d.name.Size = 13; d.name.Center = true; d.name.Outline = true end
	if Config.ESPHealth then d.hp = mk("Square"); d.hp.Filled = true; d.hp.Thickness = 0 end
	if Config.ESPDist then d.dist = mk("Text"); d.dist.Size = 12; d.dist.Center = true; d.dist.Outline = true end
	if Config.ESPTracer then d.tracer = mk("Line"); d.tracer.Thickness = 1 end
	espCache[model] = d
	return d
end

local function updateESP()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local seen = {}
	local models = {}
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
	for _, m in ipairs(models) do
		local head = m:FindFirstChild("Head") or m.PrimaryPart
		local root = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
		if head and root then
			local hs, hOn = cam:WorldToViewportPoint(head.Position + Vector3.new(0, 0.6, 0))
			local rs, rOn = cam:WorldToViewportPoint(root.Position - Vector3.new(0, 2.6, 0))
			if hOn and rOn then
				seen[m] = true
				local d = ensureESP(m)
				local top, bot = hs.Y, rs.Y
				local height = math.max(math.abs(bot - top), 8)
				local width = height * 0.45
				local x = hs.X - width / 2
				local hum = m:FindFirstChildOfClass("Humanoid")
				if d.box then
					d.box.Visible = true
					d.box.Size = Vector2.new(width, height)
					d.box.Position = Vector2.new(x, top)
				end
				if d.name then
					d.name.Visible = true
					d.name.Position = Vector2.new(hs.X, top - 14)
					d.name.Text = m.Name
				end
				if d.hp and hum then
					d.hp.Visible = true
					local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
					d.hp.Size = Vector2.new(3, height * pct)
					d.hp.Position = Vector2.new(x - 6, top + height * (1 - pct))
					d.hp.Color = Color3.fromRGB(255 * (1 - pct), 255 * pct, 60)
				end
				if d.dist then
					d.dist.Visible = true
					d.dist.Position = Vector2.new(hs.X, bot + 4)
					d.dist.Text = string.format("%d m", (root.Position - myPos).Magnitude)
				end
				if d.tracer then
					d.tracer.Visible = true
					d.tracer.From = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y)
					d.tracer.To = Vector2.new(hs.X, top)
				end
			end
		end
	end
	for m in pairs(espCache) do
		if not seen[m] then killESP(m) end
	end
end

--========================== FLY / MOVE ==============================
local bv, bg
function stopFly()
	local hrp = getHRP()
	local h = getHum()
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
	local hrp = getHRP()
	if not hrp then return end
	local h = getHum()
	if h then h.PlatformStand = true end
	bv = inst("BodyVelocity", { Name = "VeniceBV", MaxForce = Vector3.new(1e5, 1e5, 1e5), Velocity = Vector3.zero }, hrp)
	bg = inst("BodyGyro", { Name = "VeniceBG", MaxTorque = Vector3.new(1e5, 1e5, 1e5), P = 1e4, CFrame = hrp.CFrame }, hrp)
end

--========================== FARM ====================================
local remoteCache = {}
function cacheRemotes()
	table.clear(remoteCache)
	for _, d in ipairs(RS:GetDescendants()) do
		if d:IsA("RemoteEvent") then table.insert(remoteCache, d) end
	end
end
cacheRemotes()

local function fireRemotes(list)
	for _, r in ipairs(remoteCache) do
		if kw(r.Name, list) then
			pcall(function() r:FireServer() end)
		end
	end
end

local function nearestKeywordPart(list, maxDist)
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

local function firePromptsNear(pos, radius, list)
	for _, p in ipairs(workspace:GetDescendants()) do
		if p:IsA("ProximityPrompt") and p.Enabled then
			local part = p.Parent
			if part and part:IsA("BasePart") and (part.Position - pos).Magnitude <= radius then
				if kw(p.ActionText, list) or kw(p.ObjectText, list) or kw(part.Name, list) then
					if fireproximityprompt then
						pcall(fireproximityprompt, p)
					else
						pcall(function() p:InputHoldBegin() end)
						task.wait(0.1)
						pcall(function() p:InputHoldEnd() end)
					end
				end
			end
		end
	end
end

local function equipTool(list)
	local char, hum = getChar(), getHum()
	if not char or not hum then return end
	for _, c in ipairs({ char, LP:FindFirstChildOfClass("Backpack") }) do
		if c then
			for _, t in ipairs(c:GetChildren()) do
				if t:IsA("Tool") and kw(t.Name, list) and t.Parent ~= char then
					hum:EquipTool(t)
					return
				end
			end
		end
	end
end

function goToKeyword(list)
	local part = nearestKeywordPart(list, 5000)
	local hrp = getHRP()
	if part and hrp then hrp.CFrame = CFrame.new(part.Position + Vector3.new(0, 4, 0)) end
end

local function farmJob(job)
	local hrp = getHRP()
	if not hrp then return end
	equipTool(job.tl)
	local station = nearestKeywordPart(job.st)
	if station and (station.Position - hrp.Position).Magnitude > 14 then
		hrp.CFrame = CFrame.new(station.Position + Vector3.new(0, 4, 0))
		task.wait(0.2)
	end
	firePromptsNear(hrp.Position, 18, job.pr)
	fireRemotes(job.rm)
end

local function doSell()
	local hrp = getHRP()
	if not hrp then return end
	local sellKeys = { "sell", "shop", "market", "cashier", "trader" }
	local part = nearestKeywordPart(sellKeys, 5000)
	if part then
		if (part.Position - hrp.Position).Magnitude > 12 then
			hrp.CFrame = CFrame.new(part.Position + Vector3.new(0, 4, 0))
			task.wait(0.25)
		end
		firePromptsNear(hrp.Position, 20, sellKeys)
		fireRemotes(sellKeys)
	end
end

--========================== LOOPS ===================================
RunService.RenderStepped:Connect(function(dt)
	if not running then return end
	local cam = workspace.CurrentCamera
	if not cam then return end

	-- no recoil
	if Config.NoRecoil and firing and recoilRot then
		local d = UIS:GetMouseDelta()
		recoilRot = recoilRot * CFrame.Angles(-d.Y * 0.0022, -d.X * 0.0022, 0)
		cam.CFrame = CFrame.new(cam.CFrame.Position) * recoilRot
	end

	-- fov
	if fovCircle then
		fovCircle.Visible = Config.Aim and Config.FOVCircle
		fovCircle.Position = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
		fovCircle.Radius = Config.FOV
		fovCircle.Color = Color3.fromRGB(90, 160, 255)
	end

	-- aim
	if Config.Aim and aimHeld then
		local part = getTarget()
		if part then
			if fovCircle then fovCircle.Color = Color3.fromRGB(255, 90, 90) end
			local pos = part.Position
			if Config.Prediction > 0 then
				pos = pos + part.AssemblyLinearVelocity * Config.Prediction
			end
			local goal = CFrame.lookAt(cam.CFrame.Position, pos)
			local a = 1 - math.exp(-Config.Smooth * 60 * dt)
			cam.CFrame = cam.CFrame:Lerp(goal, a)
		end
	end

	-- fly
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
		task.wait(0.1)
		if Config.ESPPlayers or Config.ESPNPCs then
			pcall(updateESP)
		elseif next(espCache) then
			clearESP()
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
		task.wait(58)
		if Config.AntiAFK then
			pcall(function()
				VIM:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
				VIM:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
			end)
		end
	end
end)

--========================== INPUT ===================================
UIS.InputBegan:Connect(function(i, gp)
	if gp then return end
	if i.KeyCode == Config.MenuKey then
		win.Visible = not win.Visible
	end
	if i.KeyCode == Config.AimKey then
		if Config.AimMode == "Hold" then aimHeld = true else aimHeld = not aimHeld end
	end
	if i.UserInputType == Enum.UserInputType.MouseButton1 then
		firing = true
		local cam = workspace.CurrentCamera
		if cam then recoilRot = cam.CFrame.Rotation end
	end
end)

UIS.InputEnded:Connect(function(i)
	if i.KeyCode == Config.AimKey and Config.AimMode == "Hold" then aimHeld = false end
	if i.UserInputType == Enum.UserInputType.MouseButton1 then firing = false end
end)

UIS.JumpRequest:Connect(function()
	if Config.InfJump then
		local h = getHum()
		if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end)

LP.CharacterAdded:Connect(function()
	task.wait(0.6)
	local h = getHum()
	if h then
		h.WalkSpeed = Config.SpeedOn and Config.Speed or 16
		h.UseJumpPower = true
		h.JumpPower = Config.JumpPower
	end
	if Config.Fly then startFly() end
end)

--========================== UNLOAD ==================================
function unload()
	running = false
	pcall(stopFly)
	if fovCircle then pcall(function() fovCircle:Remove() end) end
	clearESP()
	pcall(function() gui:Destroy() end)
	print("[Venice] unloaded")
end

print("[Venice] ARABSPIN menu loaded — F1 to toggle")
