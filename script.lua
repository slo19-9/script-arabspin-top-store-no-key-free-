--===================================================================
--  TOP STORE V3  ·  VENICE      [ Aim · ESP · Settings ]
--===================================================================
local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LP   = Players.LocalPlayer
local HOST = (gethui and gethui()) or game:GetService("CoreGui")
if HOST:FindFirstChild("TopStoreV3") then HOST.TopStoreV3:Destroy() end

local C = {
	bg=Color3.fromRGB(10,13,19), bar=Color3.fromRGB(17,22,32), card=Color3.fromRGB(26,32,45),
	card2=Color3.fromRGB(34,41,57), line=Color3.fromRGB(46,56,76),
	accent=Color3.fromRGB(70,130,255), accent2=Color3.fromRGB(150,190,255),
	text=Color3.fromRGB(237,241,248), sub=Color3.fromRGB(140,153,175),
	off=Color3.fromRGB(54,63,83), ok=Color3.fromRGB(46,200,130), warn=Color3.fromRGB(255,196,84),
}

local Config = {
	MenuKey={t="Key",v=Enum.KeyCode.F1}, AimKey={t="Key",v=Enum.KeyCode.E},
	Aim=false, Mode="Hold", Method="Camera", FOV=150, Speed=14, Sens=1,
	Part="Head", TeamCheck=true, WallCheck=false, NPCAim=true,
	Circle=true, MaxDist=900,
	ESPPlayers=false, ESPNPCs=false, Box=true, Name=true, HP=true, Dist=true, Glow=true, Weapon=true,
}

local function inst(c,p,par) local o=Instance.new(c); if p then for k,v in pairs(p) do o[k]=v end end; if par then o.Parent=par end; return o end
local function getChar() return LP.Character end
local function getHRP() local c=getChar(); return c and c:FindFirstChild("HumanoidRootPart") end
local function bindName(b) if b.t=="Mouse" then return ({[Enum.UserInputType.MouseButton1]="LMB",[Enum.UserInputType.MouseButton2]="RMB",[Enum.UserInputType.MouseButton3]="MMB"})[b.v] or "MB" end return b.v.Name end
local function matches(i,b) if b.t=="Key" then return i.KeyCode==b.v end return i.UserInputType==b.v end

local running, aimHeld = true, false

--=============================== ROOT ===============================
local gui = inst("ScreenGui",{Name="TopStoreV3",ResetOnSpawn=false,IgnoreGuiInset=true,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,DisplayOrder=999,Parent=HOST})
local W,H = 700,500

local shadow = inst("Frame",{Size=UDim2.fromOffset(W,H),Position=UDim2.new(0.5,-W/2+8,0.5,-H/2+10),BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=0.45,BorderSizePixel=0,Parent=gui})
inst("UICorner",{CornerRadius=UDim.new(0,16)},shadow)

local win = inst("Frame",{Size=UDim2.fromOffset(W,H),Position=UDim2.new(0.5,-W/2,0.5,-H/2),BackgroundColor3=C.bg,BorderSizePixel=0,Parent=gui})
inst("UICorner",{CornerRadius=UDim.new(0,14)},win)
inst("UIStroke",{Color=C.line,Thickness=1},win)

-- هيدر
local top = inst("Frame",{Size=UDim2.new(1,0,0,54),BackgroundColor3=C.bar,BorderSizePixel=0,Parent=win})
inst("UICorner",{CornerRadius=UDim.new(0,14)},top)
inst("Frame",{Size=UDim2.new(1,0,0,14),Position=UDim2.new(0,0,1,-14),BackgroundColor3=C.bar,BorderSizePixel=0,Parent=top})

local logo = inst("Frame",{Size=UDim2.fromOffset(32,32),Position=UDim2.fromOffset(16,11),BackgroundColor3=C.accent,BorderSizePixel=0,Parent=top})
inst("UICorner",{CornerRadius=UDim.new(0,8)},logo)
inst("TextLabel",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Font=Enum.Font.GothamBlack,TextSize=17,TextColor3=Color3.new(1,1,1),Text="V",Parent=logo})

inst("TextLabel",{Size=UDim2.fromOffset(150,22),Position=UDim2.fromOffset(58,10),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=18,TextColor3=Color3.new(1,1,1),TextXAlignment=Enum.TextXAlignment.Left,Text="TOP STORE",Parent=top})
local v3 = inst("TextLabel",{Size=UDim2.fromOffset(34,18),Position=UDim2.fromOffset(168,14),BackgroundColor3=C.accent,BorderSizePixel=0,Font=Enum.Font.GothamBold,TextSize=11,TextColor3=Color3.new(1,1,1),Text="V3",Parent=top})
inst("UICorner",{CornerRadius=UDim.new(0,4)},v3)
inst("TextLabel",{Size=UDim2.fromOffset(230,16),Position=UDim2.fromOffset(58,32),BackgroundTransparency=1,Font=Enum.Font.Gotham,TextSize=11,TextColor3=C.sub,TextXAlignment=Enum.TextXAlignment.Left,Text="VENICE EDITION · ARABSPIN",Parent=top})

local plabel = inst("TextLabel",{Size=UDim2.fromOffset(180,20),Position=UDim2.new(1,-250,0,10),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=12,TextColor3=C.accent2,TextXAlignment=Enum.TextXAlignment.Right,Text=LP.Name,Parent=top})

local closeB = inst("TextButton",{Size=UDim2.fromOffset(28,28),Position=UDim2.new(1,-40,0,13),BackgroundColor3=C.card2,BorderSizePixel=0,Font=Enum.Font.GothamBold,TextSize=14,TextColor3=C.sub,Text="×",Parent=top})
inst("UICorner",{CornerRadius=UDim.new(0,8)},closeB)
closeB.MouseButton1Click:Connect(function() win.Visible=false end)

do
	local d,s0,p0
	top.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then d,s0,p0=true,i.Position,win.Position end end)
	UIS.InputChanged:Connect(function(i) if d and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then local m=i.Position-s0; win.Position=UDim2.new(p0.X.Scale,p0.X.Offset+m.X,p0.Y.Scale,p0.Y.Offset+m.Y); shadow.Position=win.Position+UDim2.fromOffset(8,10) end end)
	UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then d=false end end)
end

-- تابات
local tabBar = inst("Frame",{Size=UDim2.new(1,-24,0,34),Position=UDim2.fromOffset(12,62),BackgroundTransparency=1,Parent=win})
inst("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,6)},tabBar)

local content = inst("Frame",{Size=UDim2.new(1,-24,1,-134),Position=UDim2.fromOffset(12,102),BackgroundTransparency=1,Parent=win})
local pages,current = {},nil

local function makePage(n)
	local p=inst("ScrollingFrame",{Name=n,Size=UDim2.new(1,-10,1,0),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=C.accent,CanvasSize=UDim2.new(),Visible=false,Parent=content})
	inst("UIListLayout",{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder},p)
	p:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(function()
		p.CanvasSize=UDim2.fromOffset(0,p.UIListLayout.AbsoluteContentSize.Y+16)
	end)
	pages[n]=p
	return p
end

local function switch(n)
	if current then current.Visible=false end
	current=pages[n]
	if current then current.Visible=true; current.CanvasPosition=Vector2.new() end
	for _,b in ipairs(tabBar:GetChildren()) do
		if b:IsA("TextButton") then
			b.BackgroundColor3 = b.Name==n and C.accent or C.card
			b.TextColor3 = b.Name==n and Color3.new(1,1,1) or C.sub
		end
	end
end

local function addTab(n,label)
	local b=inst("TextButton",{Name=n,Size=UDim2.fromOffset(104,32),BackgroundColor3=C.card,BorderSizePixel=0,Font=Enum.Font.GothamBold,TextSize=12,TextColor3=C.sub,Text=label,AutoButtonColor=false,Parent=tabBar})
	inst("UICorner",{CornerRadius=UDim.new(0,8)},b)
	b.MouseButton1Click:Connect(function() switch(n) end)
	makePage(n)
end

-- فوتر
local footer = inst("Frame",{Size=UDim2.new(1,0,0,26),Position=UDim2.new(0,0,1,-26),BackgroundColor3=C.bar,BorderSizePixel=0,Parent=win})
inst("UICorner",{CornerRadius=UDim.new(0,14)},footer)
inst("Frame",{Size=UDim2.new(1,0,0,14),Position=UDim2.new(0,0,0,0),BackgroundColor3=C.bar,BorderSizePixel=0,Parent=footer})
inst("TextLabel",{Size=UDim2.fromOffset(220,26),Position=UDim2.fromOffset(14,0),BackgroundTransparency=1,Font=Enum.Font.Gotham,TextSize=11,TextColor3=C.sub,TextXAlignment=Enum.TextXAlignment.Left,Text="TOP STORE V3 · VENICE",Parent=footer})
local fstatus = inst("TextLabel",{Size=UDim2.fromOffset(300,26),Position=UDim2.new(1,-314,0,0),BackgroundTransparency=1,Font=Enum.Font.Gotham,TextSize=11,TextColor3=C.sub,TextXAlignment=Enum.TextXAlignment.Right,Text="idle",Parent=footer})

--============================== WIDGETS =============================
local function section(p,t)
	inst("Frame",{Size=UDim2.new(1,0,0,1),BackgroundColor3=C.line,BorderSizePixel=0,Parent=p})
	inst("TextLabel",{Size=UDim2.new(1,0,0,20),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=11,TextColor3=C.accent2,TextXAlignment=Enum.TextXAlignment.Left,Text=string.upper(t),Parent=p})
end
local function card(p,h) local r=inst("Frame",{Size=UDim2.new(1,0,0,h or 34),BackgroundColor3=C.card,BorderSizePixel=0,Parent=p}); inst("UICorner",{CornerRadius=UDim.new(0,8)},r); inst("UIStroke",{Color=C.line,Thickness=1},r); return r end

local function toggle(p,label,def,cb)
	local r=card(p,34)
	inst("TextLabel",{Size=UDim2.new(1,-60,1,0),Position=UDim2.fromOffset(12,0),BackgroundTransparency=1,Font=Enum.Font.Gotham,TextSize=13,TextColor3=C.text,TextXAlignment=Enum.TextXAlignment.Left,Text=label,Parent=r})
	local sw=inst("Frame",{Size=UDim2.fromOffset(42,22),Position=UDim2.new(1,-54,0.5,-11),BackgroundColor3=C.off,BorderSizePixel=0,Parent=r})
	inst("UICorner",{CornerRadius=UDim.new(1,0)},sw)
	local dot=inst("Frame",{Size=UDim2.fromOffset(18,18),Position=UDim2.fromOffset(2,2),BackgroundColor3=Color3.fromRGB(228,234,244),BorderSizePixel=0,Parent=sw})
	inst("UICorner",{CornerRadius=UDim.new(1,0)},dot)
	local st=def
	local function render()
		TweenService:Create(dot,TweenInfo.new(0.1),{Position=st and UDim2.fromOffset(22,2) or UDim2.fromOffset(2,2)}):Play()
		TweenService:Create(sw,TweenInfo.new(0.1),{BackgroundColor3=st and C.ok or C.off}):Play()
	end
	inst("TextButton",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text="",Parent=r}).MouseButton1Click:Connect(function() st=not st; render(); cb(st) end)
	render()
end

local function slider(p,label,mn,mx,def,dec,cb)
	local r=card(p,46)
	inst("TextLabel",{Size=UDim2.new(1,-70,0,20),Position=UDim2.fromOffset(12,2),BackgroundTransparency=1,Font=Enum.Font.Gotham,TextSize=13,TextColor3=C.text,TextXAlignment=Enum.TextXAlignment.Left,Text=label,Parent=r})
	local vl=inst("TextLabel",{Size=UDim2.fromOffset(56,20),Position=UDim2.new(1,-62,0,2),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=13,TextColor3=C.accent2,TextXAlignment=Enum.TextXAlignment.Right,Text=string.format("%."..dec.."f",def),Parent=r})
	local tk=inst("Frame",{Size=UDim2.new(1,-24,0,6),Position=UDim2.new(0,12,0,32),BackgroundColor3=C.off,BorderSizePixel=0,Parent=r})
	inst("UICorner",{CornerRadius=UDim.new(1,0)},tk)
	local fl=inst("Frame",{Size=UDim2.new((def-mn)/(mx-mn),0,1,0),BackgroundColor3=C.accent,BorderSizePixel=0,Parent=tk})
	inst("UICorner",{CornerRadius=UDim.new(1,0)},fl)
	local v=def
	local function set(n) v=math.clamp(n,mn,mx); fl.Size=UDim2.new((v-mn)/(mx-mn),0,1,0); vl.Text=string.format("%."..dec.."f",v); cb(v) end
	local dr=false
	local function mv(i) set(mn+(mx-mn)*math.clamp((i.Position.X-tk.AbsolutePosition.X)/tk.AbsoluteSize.X,0,1)) end
	tk.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dr=true; mv(i) end end)
	UIS.InputChanged:Connect(function(i) if dr and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then mv(i) end end)
	UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dr=false end end)
	set(def)
end

local function dropdown(p,label,opts,def,cb)
	local r=card(p,34)
	local hd=inst("TextButton",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Font=Enum.Font.Gotham,TextSize=13,TextColor3=C.text,TextXAlignment=Enum.TextXAlignment.Left,Text="  "..label..":  "..def,Parent=r})
	local hl=inst("Frame",{Size=UDim2.new(1,0,0,0),BackgroundColor3=C.bar,BorderSizePixel=0,ClipsDescendants=true,Parent=p})
	inst("UICorner",{CornerRadius=UDim.new(0,8)},hl)
	inst("UIListLayout",{Padding=UDim.new(0,2)},hl)
	local op=false
	hd.MouseButton1Click:Connect(function()
		op=not op; hl:ClearAllChildren(); inst("UIListLayout",{Padding=UDim.new(0,2)},hl)
		if not op then hl.Size=UDim2.new(); return end
		for _,o in ipairs(opts) do
			local ob=inst("TextButton",{Size=UDim2.new(1,-10,0,26),BackgroundColor3=C.card,BorderSizePixel=0,Font=Enum.Font.Gotham,TextSize=13,TextColor3=C.sub,Text=o,Parent=hl})
			inst("UICorner",{CornerRadius=UDim.new(0,5)},ob)
			ob.MouseButton1Click:Connect(function()
				hd.Text="  "..label..":  "..o; op=false; hl:ClearAllChildren(); inst("UIListLayout",{Padding=UDim.new(0,2)},hl); hl.Size=UDim2.new(); cb(o)
			end)
		end
		hl.Size=UDim2.new(1,0,0,#opts*28)
	end)
end

local function keybind(p,label,def,cb)
	local r=card(p,34)
	inst("TextLabel",{Size=UDim2.new(1,-92,1,0),Position=UDim2.fromOffset(12,0),BackgroundTransparency=1,Font=Enum.Font.Gotham,TextSize=13,TextColor3=C.text,TextXAlignment=Enum.TextXAlignment.Left,Text=label,Parent=r})
	local b=inst("TextButton",{Size=UDim2.fromOffset(72,24),Position=UDim2.new(1,-82,0.5,-12),BackgroundColor3=C.accent,BorderSizePixel=0,Font=Enum.Font.GothamBold,TextSize=12,TextColor3=Color3.new(1,1,1),Text=bindName(def),Parent=r})
	inst("UICorner",{CornerRadius=UDim.new(0,6)},b)
	local armed=false
	b.MouseButton1Click:Connect(function() b.Text="..."; task.delay(0.2,function() armed=true end) end)
	UIS.InputBegan:Connect(function(i)
		if not armed then return end
		local bd
		if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.MouseButton2 or i.UserInputType==Enum.UserInputType.MouseButton3 then bd={t="Mouse",v=i.UserInputType}
		elseif i.KeyCode~=Enum.KeyCode.Unknown then bd={t="Key",v=i.KeyCode} end
		if not bd then return end
		armed=false; b.Text=bindName(bd); cb(bd)
	end)
end

local function button(p,label,cb,acc)
	local b=inst("TextButton",{Size=UDim2.new(1,0,0,32),BackgroundColor3=acc and C.accent or C.card,BorderSizePixel=0,Font=Enum.Font.GothamBold,TextSize=13,TextColor3=acc and Color3.new(1,1,1) or C.text,Text=label,Parent=p})
	inst("UICorner",{CornerRadius=UDim.new(0,8)},b)
	inst("UIStroke",{Color=C.line,Thickness=1},b)
	b.MouseButton1Click:Connect(cb)
end

--============================== TABS ================================
addTab("Aim","AIM BOT")
addTab("ESP","ESP")
addTab("Settings","SETTINGS")
local P=pages

section(P.Aim,"Aimbot")
toggle(P.Aim,"Enable Aimbot",false,function(v) Config.Aim=v end)
keybind(P.Aim,"Aim Key",Config.AimKey,function(b) Config.AimKey=b end)
dropdown(P.Aim,"Activation",{"Hold","Toggle","Always"},"Hold",function(v) Config.Mode=v end)
dropdown(P.Aim,"Method",{"Camera","Mouse"},"Camera",function(v) Config.Method=v end)
dropdown(P.Aim,"Target Part",{"Head","HumanoidRootPart","UpperTorso"},"Head",function(v) Config.Part=v end)
section(P.Aim,"Tuning")
slider(P.Aim,"FOV Radius",20,500,150,0,function(v) Config.FOV=v end)
slider(P.Aim,"Aim Speed",1,30,14,0,function(v) Config.Speed=v end)
slider(P.Aim,"Mouse Sens",0.2,3,1,2,function(v) Config.Sens=v end)
slider(P.Aim,"Max Distance",50,2500,900,0,function(v) Config.MaxDist=v end)
section(P.Aim,"Filters")
toggle(P.Aim,"FOV Circle",true,function(v) Config.Circle=v end)
toggle(P.Aim,"Team Check",true,function(v) Config.TeamCheck=v end)
toggle(P.Aim,"Wall Check",false,function(v) Config.WallCheck=v end)
toggle(P.Aim,"Aim at NPCs",true,function(v) Config.NPCAim=v end)
section(P.Aim,"Status")
local status=inst("TextLabel",{Size=UDim2.new(1,0,0,30),BackgroundColor3=C.bar,BorderSizePixel=0,Font=Enum.Font.Gotham,TextSize=12,TextColor3=C.sub,Text="Target: —",Parent=P.Aim})
inst("UICorner",{CornerRadius=UDim.new(0,8)},status)

section(P.ESP,"ESP")
toggle(P.ESP,"Players",false,function(v) Config.ESPPlayers=v; refreshAllESP() end)
toggle(P.ESP,"NPCs",false,function(v) Config.ESPNPCs=v; refreshAllESP() end)
section(P.ESP,"Elements")
toggle(P.ESP,"Box",true,function(v) Config.Box=v end)
toggle(P.ESP,"Name",true,function(v) Config.Name=v end)
toggle(P.ESP,"Weapon",true,function(v) Config.Weapon=v end)
toggle(P.ESP,"Health",true,function(v) Config.HP=v end)
toggle(P.ESP,"Distance",true,function(v) Config.Dist=v end)
toggle(P.ESP,"Glow",true,function(v) Config.Glow=v; refreshAllESP() end)

section(P.Settings,"Menu")
keybind(P.Settings,"Menu Key",Config.MenuKey,function(b) Config.MenuKey=b end)
slider(P.Settings,"Transparency",0,0.6,0,2,function(v) win.BackgroundTransparency=v end)
button(P.Settings,"Unload",function() unload() end,true)
section(P.Settings,"Info")
inst("TextLabel",{Size=UDim2.new(1,0,0,56),BackgroundTransparency=1,Font=Enum.Font.Gotham,TextSize=12,TextColor3=C.sub,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,Text="TOP STORE V3 · VENICE\nAim يقفل على الأقرب داخل دائرة FOV.\nلو Method=Camera ما نفع، بدّله إلى Mouse.",Parent=P.Settings})

switch("Aim")

--============================== FOV =================================
local circle
pcall(function()
	circle=Drawing.new("Circle")
	circle.Thickness=1.5; circle.NumSides=90; circle.Filled=false
	circle.Color=C.accent; circle.Transparency=0.85; circle.Visible=false
end)

--============================== ESP =================================
local bills={}

local function removeESP(ch)
	local b=bills[ch]
	if b then pcall(function() b:Destroy() end); bills[ch]=nil end
	local hl=ch and ch:FindFirstChild("VESP")
	if hl then hl:Destroy() end
end
local function clearESP() for ch in pairs(bills) do removeESP(ch) end end

local function createESP(ch,isPlayer)
	if bills[ch] then return end
	local head=ch:FindFirstChild("Head") or ch.PrimaryPart
	if not head then return end
	local col = isPlayer and Color3.fromRGB(90,190,255) or Color3.fromRGB(255,95,95)

	local bill=inst("BillboardGui",{Name="VESP",Size=UDim2.fromOffset(120,164),StudsOffset=Vector3.new(0,0.7,0),AlwaysOnTop=true,MaxDistance=3000,Adornee=head,Parent=head})

	inst("TextLabel",{Name="Name",Size=UDim2.fromOffset(120,18),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=14,TextColor3=col,TextStrokeTransparency=0.25,TextScaled=true,Text=ch.Name,Parent=bill})
	inst("TextLabel",{Name="Weapon",Size=UDim2.fromOffset(120,14),Position=UDim2.fromOffset(0,19),BackgroundTransparency=1,Font=Enum.Font.Gotham,TextSize=11,TextColor3=C.warn,TextStrokeTransparency=0.25,TextScaled=true,Text="",Parent=bill})

	local box=inst("Frame",{Name="Box",Size=UDim2.fromOffset(120,100),Position=UDim2.fromOffset(0,36),BackgroundTransparency=1,Parent=bill})
	local function line(nm,x,y,w,h)
		inst("Frame",{Name=nm,Size=UDim2.fromOffset(w,h),Position=UDim2.fromOffset(x,y),BackgroundColor3=col,BorderSizePixel=0,Parent=box})
	end
	line("L1",0,0,120,2)
	line("L2",0,98,120,2)
	line("L3",0,0,2,100)
	line("L4",118,0,2,100)

	inst("Frame",{Name="HPBack",Size=UDim2.fromOffset(5,100),Position=UDim2.fromOffset(-8,0),BackgroundColor3=Color3.fromRGB(30,30,36),BorderSizePixel=0,Parent=box})
	inst("Frame",{Name="HP",Size=UDim2.fromOffset(5,100),Position=UDim2.fromOffset(-8,0),BackgroundColor3=Color3.fromRGB(70,220,110),BorderSizePixel=0,Parent=box})

	inst("TextLabel",{Name="Dist",Size=UDim2.fromOffset(120,16),Position=UDim2.fromOffset(0,140),BackgroundTransparency=1,Font=Enum.Font.Gotham,TextSize=12,TextColor3=col,TextStrokeTransparency=0.25,TextScaled=true,Text="",Parent=bill})

	if Config.Glow then
		local hl=inst("Highlight",{Name="VESP",FillColor=col,FillTransparency=0.78,OutlineColor=col,DepthMode=Enum.HighlightDepthMode.AlwaysOnTop},ch)
		hl.Adornee=ch
	end
	bills[ch]=bill
end

function refreshAllESP()
	clearESP()
	if not (Config.ESPPlayers or Config.ESPNPCs) then return end
	if Config.ESPPlayers then
		for _,p in ipairs(Players:GetPlayers()) do
			if p~=LP and p.Character then createESP(p.Character,true) end
		end
	end
	if Config.ESPNPCs then
		for _,m in ipairs(workspace:GetDescendants()) do
			if m:IsA("Model") then
				local h=m:FindFirstChildOfClass("Humanoid")
				if h and h.Health>0 and not Players:GetPlayerFromCharacter(m) then createESP(m,false) end
			end
		end
	end
end

task.spawn(function()
	while running do
		task.wait(0.4)
		if Config.ESPPlayers or Config.ESPNPCs then
			if Config.ESPPlayers then
				for _,p in ipairs(Players:GetPlayers()) do
					if p~=LP and p.Character and not bills[p.Character] then createESP(p.Character,true) end
				end
			end
			if Config.ESPNPCs then
				for _,m in ipairs(workspace:GetDescendants()) do
					if m:IsA("Model") then
						local h=m:FindFirstChildOfClass("Humanoid")
						if h and h.Health>0 and not Players:GetPlayerFromCharacter(m) and not bills[m] then createESP(m,false) end
					end
				end
			end
			for ch,b in pairs(bills) do
				if not ch.Parent then removeESP(ch) else
					local box=b:FindFirstChild("Box")
					local nm=b:FindFirstChild("Name")
					local wp=b:FindFirstChild("Weapon")
					local ds=b:FindFirstChild("Dist")
					local hum=ch:FindFirstChildOfClass("Humanoid")
					local root=ch:FindFirstChild("HumanoidRootPart")

					if box then
						box.Visible=Config.Box
						local hb=box:FindFirstChild("HPBack")
						local hp=box:FindFirstChild("HP")
						if hb then hb.Visible=Config.HP end
						if hp and hum then
							hp.Visible=Config.HP
							local pct=math.clamp(hum.Health/math.max(hum.MaxHealth,1),0,1)
							hp.Size=UDim2.fromOffset(5,math.max(100*pct,1))
							hp.Position=UDim2.fromOffset(-8,100-(100*pct))
							hp.BackgroundColor3=Color3.fromRGB(255*(1-pct),220*pct,70)
						end
					end

					if nm then nm.Visible=Config.Name end

					if wp then
						local tool=ch:FindFirstChildOfClass("Tool")
						wp.Visible = Config.Weapon and tool ~= nil
						wp.Text = tool and tool.Name or ""
					end

					if ds and root then
						ds.Visible=Config.Dist
						local my=getHRP()
						if my then ds.Text=string.format("%d m",(root.Position-my.Position).Magnitude) end
					end

					local hl=ch:FindFirstChild("VESP")
					if hl then hl.Enabled=Config.Glow end
				end
			end
		elseif next(bills) then clearESP() end
	end
end)

for _,p in ipairs(Players:GetPlayers()) do
	p.CharacterAdded:Connect(function(c) task.wait(0.8); if Config.ESPPlayers then createESP(c,true) end end)
end
Players.PlayerAdded:Connect(function(p)
	p.CharacterAdded:Connect(function(c) task.wait(0.8); if Config.ESPPlayers then createESP(c,true) end end)
end)

--============================== AIM =================================
local function partOf(m) return m:FindFirstChild(Config.Part) or m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart end

local function candidates()
	local l={}
	for _,p in ipairs(Players:GetPlayers()) do
		if p~=LP and p.Character then
			local h=p.Character:FindFirstChildOfClass("Humanoid")
			if h and h.Health>0 and (not Config.TeamCheck or p.Team~=LP.Team) then table.insert(l,p.Character) end
		end
	end
	if Config.NPCAim then
		for _,m in ipairs(workspace:GetDescendants()) do
			if m:IsA("Model") then
				local h=m:FindFirstChildOfClass("Humanoid")
				if h and h.Health>0 and not Players:GetPlayerFromCharacter(m) then table.insert(l,m) end
			end
		end
	end
	return l
end

local function bestTarget()
	local cam=workspace.CurrentCamera; if not cam then return end
	local vp=cam.ViewportSize; local ctr=Vector2.new(vp.X/2,vp.Y/2)
	local my=getHRP() and getHRP().Position or cam.CFrame.Position
	local best,bd
	for _,m in ipairs(candidates()) do
		local part=partOf(m)
		if part and (part.Position-my).Magnitude<Config.MaxDist then
			local sp,on=cam:WorldToViewportPoint(part.Position)
			if on and sp.Z>0 then
				local d=(Vector2.new(sp.X,sp.Y)-ctr).Magnitude
				if d<=Config.FOV and (not bd or d<bd) then
					local ok=true
					if Config.WallCheck then
						local rp=RaycastParams.new()
						rp.FilterDescendantsInstances={getChar(),m}
						rp.FilterType=Enum.RaycastFilterType.Exclude
						ok=workspace:Raycast(cam.CFrame.Position,part.Position-cam.CFrame.Position,rp)==nil
					end
					if ok then best,bd=part,d end
				end
			end
		end
	end
	return best
end

local aimBind="V3Aim"..tostring(math.random(1,999999))
RunService:BindToRenderStep(aimBind, Enum.RenderPriority.Camera.Value + 1000, function(dt)
	if not running then return end
	local cam=workspace.CurrentCamera; if not cam then return end
	if circle then
		circle.Visible=Config.Aim and Config.Circle
		circle.Position=Vector2.new(cam.ViewportSize.X/2,cam.ViewportSize.Y/2)
		circle.Radius=Config.FOV
		circle.Color=C.accent
	end
	if not (Config.Aim and (Config.Mode=="Always" or aimHeld)) then return end
	local part=bestTarget()
	if not part then
		if status then status.Text="Target: —"; status.TextColor3=C.sub end
		fstatus.Text="aim: no target"
		return
	end
	if circle then circle.Color=Color3.fromRGB(255,85,85) end
	if status then status.Text="Target: "..(part.Parent and part.Parent.Name or "—"); status.TextColor3=C.ok end
	fstatus.Text="locked · "..(part.Parent and part.Parent.Name or "")
	if Config.Method=="Mouse" then
		local sp=cam:WorldToViewportPoint(part.Position)
		if mousemoverel then
			mousemoverel((sp.X-cam.ViewportSize.X/2)*Config.Sens*0.5,(sp.Y-cam.ViewportSize.Y/2)*Config.Sens*0.5)
		end
	else
		local goal=CFrame.lookAt(cam.CFrame.Position,part.Position)
		cam.CFrame=cam.CFrame:Lerp(goal,math.clamp(1-math.exp(-Config.Speed*dt),0,1))
	end
end)

--============================== INPUT ===============================
UIS.InputBegan:Connect(function(i,gp)
	if gp then return end
	if matches(i,Config.MenuKey) then
		win.Visible=not win.Visible
		shadow.Visible=win.Visible
	end
	if matches(i,Config.AimKey) then
		if Config.Mode=="Toggle" then aimHeld=not aimHeld else aimHeld=true end
	end
end)
UIS.InputEnded:Connect(function(i)
	if matches(i,Config.AimKey) and Config.Mode=="Hold" then aimHeld=false end
end)

--============================== UNLOAD ==============================
function unload()
	running=false
	pcall(function() RunService:UnbindFromRenderStep(aimBind) end)
	if circle then pcall(function() circle:Remove() end) end
	clearESP()
	pcall(function() gui:Destroy() end)
	print("[TOP STORE V3] unloaded")
end

print("[TOP STORE V3] loaded — F1")
