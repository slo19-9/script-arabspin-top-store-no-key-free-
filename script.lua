--=====================================================================
--  TOP STORE V3  ·  VENICE EDITION     [ ARABSPIN ]
--  Executor: Solara v3     Menu Key: F1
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

local C = {
	bg=Color3.fromRGB(8,10,15), panel=Color3.fromRGB(13,16,23), card=Color3.fromRGB(19,23,32),
	line=Color3.fromRGB(34,42,58), accent=Color3.fromRGB(70,130,255), accent2=Color3.fromRGB(150,190,255),
	text=Color3.fromRGB(232,238,248), sub=Color3.fromRGB(118,132,155), off=Color3.fromRGB(42,49,63),
	ok=Color3.fromRGB(46,200,130),
}

local Config = {
	MenuKey={t="Key",v=Enum.KeyCode.F1}, AimKey={t="Key",v=Enum.KeyCode.E},
	Aim=false, AimMode="Hold", AimPart="Head", FOV=150, Smooth=0.45, Prediction=0.10,
	Sticky=true, StickyTime=0.4, MaxDist=800,
	TeamCheck=true, WallCheck=false, PlayersAim=true, NPCAim=true, FOVCircle=true,
	ESPPlayers=false, ESPNPCs=false, ESPBox=true, ESPName=true, ESPHealth=true, ESPDist=true, ESPTracer=false,
	Speed=16, SpeedOn=false, JumpPower=50, InfJump=false, Fly=false, NoClip=false,
	NoRecoil=false, AntiAFK=true, Farm={}, FarmDelay=0.3, FarmRange=400, Sell=false,
	MoneyAmount=100000, AutoMoney=false,
}

--=========================== UTILS ==================================
local function inst(c,p,par) local o=Instance.new(c); if p then for k,v in pairs(p) do o[k]=v end end; if par then o.Parent=par end; return o end
local function getChar() return LP.Character end
local function getHRP() local c=getChar(); return c and c:FindFirstChild("HumanoidRootPart") end
local function getHum() local c=getChar(); return c and c:FindFirstChildOfClass("Humanoid") end
local function low(s) return string.lower(tostring(s)) end
local function kw(s,l) s=low(s); for _,k in ipairs(l) do if s:find(k,1,true) then return true end end; return false end
local function bindName(b)
	if b.t=="Mouse" then
		return ({[Enum.UserInputType.MouseButton1]="LMB",[Enum.UserInputType.MouseButton2]="RMB",[Enum.UserInputType.MouseButton3]="MMB"})[b.v] or "MB"
	end
	return b.v.Name
end
local function matches(i,b) if b.t=="Key" then return i.KeyCode==b.v end; return i.UserInputType==b.v end

local running, aimHeld, firing, recoilRot = true, false, false, nil
local startFly, stopFly, unload, goToKeyword

--=========================== REMOTES ================================
local remoteCache = {}
local function cacheRemotes()
	table.clear(remoteCache)
	for _,d in ipairs(RS:GetDescendants()) do
		if d:IsA("RemoteEvent") then table.insert(remoteCache,d) end
	end
end
cacheRemotes()

local MONEY = {"cash","money","coin","dinar","riyal","wallet","balance","gem","token","credit","bank","$","currency"}

local function moneyValues()
	local out,seen={},{}
	local function scan(c) if not c then return end
		for _,v in ipairs(c:GetChildren()) do
			if v:IsA("ValueBase") and not seen[v] and kw(v.Name,MONEY) then seen[v]=true; table.insert(out,v) end
		end
	end
	scan(LP:FindFirstChild("leaderstats")); scan(LP)
	return out
end
local function setMoney(n)
	for _,v in ipairs(moneyValues()) do
		pcall(function()
			if v:IsA("IntValue") then v.Value=math.floor(n)
			elseif v:IsA("NumberValue") then v.Value=n
			elseif v:IsA("StringValue") then v.Value=tostring(math.floor(n)) end
		end)
	end
end
local function grantMoney(n, onlyName)
	local i = math.floor(n)
	local function tryRemote(r)
		pcall(function() r:FireServer(i) end)
		pcall(function() r:FireServer("add",i) end)
		pcall(function() r:FireServer(i,"cash") end)
		pcall(function() r:FireServer("money",i) end)
		pcall(function() r:FireServer(LP,i) end)
		pcall(function() r:FireServer("AddCash",i) end)
		pcall(function() r:FireServer({Amount=i}) end)
	end
	for _,r in ipairs(remoteCache) do
		if onlyName and onlyName ~= "" then
			if low(r.Name):find(low(onlyName),1,true) then tryRemote(r) end
		elseif kw(r.Name,MONEY) then
			tryRemote(r)
		end
	end
	for _,d in ipairs(RS:GetDescendants()) do
		if d:IsA("RemoteFunction") and kw(d.Name,MONEY) then
			pcall(function() d:InvokeServer(i) end)
		end
	end
end

--=========================== GUI ====================================
local gui = inst("ScreenGui",{Name="TopStoreArabSpin",ResetOnSpawn=false,IgnoreGuiInset=true,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,DisplayOrder=999,Parent=HOST})
local W,H = 800,540
local win = inst("Frame",{Size=UDim2.fromOffset(W,H),Position=UDim2.new(0.5,-W/2,0.5,-H/2),BackgroundColor3=C.bg,BorderSizePixel=0,Parent=gui})
inst("UICorner",{CornerRadius=UDim.new(0,14)},win)
inst("UIStroke",{Color=C.line,Thickness=1},win)

local header = inst("Frame",{Size=UDim2.new(1,0,0,96),BackgroundColor3=Color3.fromRGB(12,15,24),BorderSizePixel=0,Parent=win})
inst("UICorner",{CornerRadius=UDim.new(0,14)},header)
inst("Frame",{Size=UDim2.new(1,0,0,14),Position=UDim2.new(0,0,1,-14),BackgroundColor3=Color3.fromRGB(12,15,24),BorderSizePixel=0,Parent=header})
local hg = inst("UIGradient",{},header)
hg.Color = ColorSequence.new(ColorSequenceKeypoint.new(0,Color3.fromRGB(14,22,42)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(30,20,56)),ColorSequenceKeypoint.new(1,Color3.fromRGB(12,18,34)))
hg.Rotation = 20

inst("TextLabel",{Size=UDim2.new(1,-240,0,20),Position=UDim2.fromOffset(22,12),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=10,TextColor3=C.sub,TextXAlignment=Enum.TextXAlignment.Left,Text="ARABSPIN · VENICE EDITION",Parent=header})
local brand = inst("TextLabel",{Size=UDim2.new(0,250,0,42),Position=UDim2.fromOffset(20,30),BackgroundTransparency=1,Font=Enum.Font.GothamBlack,TextSize=36,TextColor3=Color3.new(1,1,1),TextXAlignment=Enum.TextXAlignment.Left,Text="TOP STORE",Parent=header})
inst("UIStroke",{Color=Color3.fromRGB(90,140,255),Thickness=1.3},brand)
local bg2 = inst("UIGradient",{},brand)
bg2.Color = ColorSequence.new(Color33 and Color3.new(1,1,1) or Color3.new(1,1,1), Color3.fromRGB(150,185,255))

local ver = inst("TextLabel",{Size=UDim2.fromOffset(44,24),Position=UDim2.fromOffset(272,44),BackgroundColor3=C.accent,BorderSizePixel=0,Font=Enum.Font.GothamBlack,TextSize=13,TextColor3=Color3.new(1,1,1),Text="V3",Parent=header})
inst("UICorner",{CornerRadius=UDim.new(0,6)},ver)
inst("UIStroke",{Color=Color3.fromRGB(160,200,255),Thickness=1},ver)

inst("Frame",{Size=UDim2.new(1,-44,0,2),Position=UDim2.fromOffset(22,80),BackgroundColor3=C.accent,BorderSizePixel=0,Parent=header})

local chip = inst("Frame",{Size=UDim2.fromOffset(178,34),Position=UDim2.new(1,-200,0,26),BackgroundColor3=Color3.fromRGB(18,23,36),BorderSizePixel=0,Parent=header})
inst("UICorner",{CornerRadius=UDim.new(0,8)},chip)
inst("UIStroke",{Color=C.line,Thickness=1},chip)
inst("TextLabel",{Size=UDim2.new(1,-12,1,0),Position=UDim2.fromOffset(10,0),BackgroundTransparency=1,Font=Enum.Font.GothamMedium,TextSize=11,TextColor3=C.accent2,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd,Text="👤 "..LP.Name,Parent=chip})

do
	local d,s0,p0
	header.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then d,s0,p0=true,i.Position,win.Position end end)
	UIS.InputChanged:Connect(function(i) if d and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then local m=i.Position-s0; win.Position=UDim2.new(p0.X.Scale,p0.X.Offset+m.X,p0.Y.Scale,p0.Y.Offset+m.Y) end end)
	UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then d=false end end)
end

local side = inst("Frame",{Size=UDim2.new(0,170,1,-116),Position=UDim2.fromOffset(12,104),BackgroundColor3=C.panel,BorderSizePixel=0,Parent=win})
inst("UICorner",{CornerRadius=UDim.new(0,10)},side)
inst("UIListLayout",{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder},side)
inst("UIPadding",{PaddingTop=UDim.new(0,8)},side)

local content = inst("Frame",{Size=UDim2.new(1,-206,1,-122),Position=UDim2.fromOffset(192,104),BackgroundTransparency=1,Parent=win})
local pages,current = {},nil

local function makePage(n)
	local p = inst("ScrollingFrame",{Name=n,Size=UDim2.new(1,-14,1,0),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=0,ScrollingEnabled=true,CanvasSize=UDim2.new(),Visible=false,Parent=content})
	inst("UIListLayout",{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder},p)
	inst("UIPadding",{PaddingRight=UDim.new(0,4),PaddingBottom=UDim.new(0,20)},p)
	pages[n]=p
	return p
end

local track = inst("Frame",{Size=UDim2.new(0,6,1,0),Position=UDim2.new(1,-8,0,0),BackgroundColor3=C.off,BorderSizePixel=0,Visible=false,Parent=content})
inst("UICorner",{CornerRadius=UDim.new(1,0)},track)
local thumb = inst("Frame",{Size=UDim2.new(1,0,0.3,0),BackgroundColor3=C.accent,BorderSizePixel=0,Parent=track})
inst("UICorner",{CornerRadius=UDim.new(1,0)},thumb)

local function syncScroll()
	local p=current; if not p then return end
	local cv,vw = p.AbsoluteCanvasSize.Y, p.AbsoluteWindowSize.Y
	if cv<=vw+4 then track.Visible=false; return end
	track.Visible=true
	local r = math.clamp(vw/cv,0.1,1)
	thumb.Size = UDim2.new(1,0,r,0)
	thumb.Position = UDim2.new(0,0,(p.CanvasPosition.Y/cv),0)
end
do
	local dr=false
	local function move(y)
		local p=current; if not p then return end
		local rel = math.clamp((y-track.AbsolutePosition.Y)/track.AbsoluteSize.Y,0,1)
		local mx = math.max(p.AbsoluteCanvasSize.Y-p.AbsoluteWindowSize.Y,0)
		p.CanvasPosition = Vector2.new(0,rel*mx)
		syncScroll()
	end
	track.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dr=true; move(i.Position.Y) end end)
	UIS.InputChanged:Connect(function(i) if dr and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then move(i.Position.Y) end end)
	UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dr=false end end)
end

local function switch(n)
	if current then current.Visible=false end
	current = pages[n]
	if current then current.Visible=true; current.CanvasPosition=Vector2.new() end
	for _,b in ipairs(side:GetChildren()) do
		if b:IsA("TextButton") then
			local on = b.Name==n
			b.BackgroundColor3 = on and C.accent or C.card
			b.TextColor3 = on and Color3.new(1,1,1) or C.sub
		end
	end
	task.defer(syncScroll)
end

local function addTab(n,label)
	local b = inst("TextButton",{Name=n,Size=UDim2.new(1,-16,0,31),Position=UDim2.fromOffset(8,0),BackgroundColor3=C.card,BorderSizePixel=0,Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=C.sub,TextXAlignment=Enum.TextXAlignment.Left,Text="   "..label,AutoButtonColor=false,Parent=side})
	inst("UICorner",{CornerRadius=UDim.new(0,7)},b)
	b.MouseButton1Click:Connect(function() switch(n) end)
	local p = makePage(n)
	p:GetPropertyChangedSignal("CanvasPosition"):Connect(syncScroll)
	p:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(syncScroll)
	local sp,sy,sc
	p.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then sp,sy,sc=true,i.Position.Y,p.CanvasPosition.Y end end)
	UIS.InputChanged:Connect(function(i) if sp and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then p.CanvasPosition=Vector2.new(0,math.max(sc-(i.Position.Y-sy),0)) end end)
	UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then sp=false end end)
end

--=========================== WIDGETS ================================
local function section(p,t) inst("TextLabel",{Size=UDim2.new(1,0,0,24),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=11,TextColor3=C.accent2,TextXAlignment=Enum.TextXAlignment.Left,Text=string.upper(t),Parent=p}) end
local function card(p,h) local r=inst("Frame",{Size=UDim2.new(1,0,0,h or 32),BackgroundColor3=C.card,BorderSizePixel=0,Parent=p}); inst("UICorner",{CornerRadius=UDim.new(0,7)},r); inst("UIStroke",{Color=C.line,Thickness=1},r); return r end

local function toggle(p,label,def,cb)
	local r=card(p,32)
	inst("TextLabel",{Size=UDim2.new(1,-58,1,0),Position=UDim2.fromOffset(12,0),BackgroundTransparency=1,Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=C.text,TextXAlignment=Enum.TextXAlignment.Left,Text=label,Parent=r})
	local sw=inst("Frame",{Size=UDim2.fromOffset(40,20),Position=UDim2.new(1,-52,0.5,-10),BackgroundColor3=C.off,BorderSizePixel=0,Parent=r})
	inst("UICorner",{CornerRadius=UDim.new(1,0)},sw)
	local dot=inst("Frame",{Size=UDim2.fromOffset(16,16),Position=UDim2.fromOffset(2,2),BackgroundColor3=Color3.fromRGB(200,210,225),BorderSizePixel=0,Parent=sw})
	inst("UICorner",{CornerRadius=UDim.new(1,0)},dot)
	local st=def
	local function render()
		TweenService:Create(dot,TweenInfo.new(0.1),{Position=st and UDim2.fromOffset(22,2) or UDim2.fromOffset(2,2)}):Play()
		TweenService:Create(sw,TweenInfo.new(0.1),{BackgroundColor3=st and C.ok or C.off}):Play()
	end
	inst("TextButton",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text="",Parent=r}).MouseButton1Click:Connect(function() st=not st; render(); cb(st) end)
	render()
	return {set=function(v) st=v; render(); cb(v) end}
end

local function slider(p,label,mn,mx,def,dec,cb)
	local r=card(p,46)
	inst("TextLabel",{Size=UDim2.new(1,-70,0,22),Position=UDim2.fromOffset(12,2),BackgroundTransparency=1,Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=C.text,TextXAlignment=Enum.TextXAlignment.Left,Text=label,Parent=r})
	local vl=inst("TextLabel",{Size=UDim2.fromOffset(56,22),Position=UDim2.new(1,-62,0,2),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=12,TextColor3=C.accent2,TextXAlignment=Enum.TextXAlignment.Right,Text=string.format("%."..dec.."f",def),Parent=r})
	local tk=inst("Frame",{Size=UDim2.new(1,-24,0,5),Position=UDim2.new(0,12,0,32),BackgroundColor3=C.off,BorderSizePixel=0,Parent=r})
	inst("UICorner",{CornerRadius=UDim.new(1,0)},tk)
	local fl=inst("Frame",{Size=UDim2.new((def-mn)/(mx-mn),0,1,0),BackgroundColor3=C.accent,BorderSizePixel=0,Parent=tk})
	inst("UICorner",{CornerRadius=UDim.new(1,0)},fl)
	local v=def
	local function set(n) v=math.clamp(n,mn,mx); fl.Size=UDim2.new((v-mn)/(mx-mn),0,1,0); vl.Text=string.format("%."..dec.."f",v); cb(v) end
	local dr=false
	local function mv(i) local rel=math.clamp((i.Position.X-tk.AbsolutePosition.X)/tk.AbsoluteSize.X,0,1); set(mn+(mx-mn)*rel) end
	tk.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dr=true; mv(i) end end)
	UIS.InputChanged:Connect(function(i) if dr and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then mv(i) end end)
	UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dr=false end end)
	set(def)
	return {set=set}
end

local function dropdown(p,label,opts,def,cb)
	local r=card(p,32)
	local hd=inst("TextButton",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=C.text,TextXAlignment=Enum.TextXAlignment.Left,Text="  "..label..":  "..def,Parent=r})
	local hl=inst("Frame",{Size=UDim2.new(1,0,0,0),BackgroundColor3=C.panel,BorderSizePixel=0,ClipsDescendants=true,Parent=p})
	inst("UICorner",{CornerRadius=UDim.new(0,7)},hl)
	inst("UIListLayout",{Padding=UDim.new(0,2)},hl)
	local op=false
	hd.MouseButton1Click:Connect(function()
		op=not op; hl:ClearAllChildren(); inst("UIListLayout",{Padding=UDim.new(0,2)},hl)
		if not op then hl.Size=UDim2.new(); return end
		for _,o in ipairs(opts) do
			local ob=inst("TextButton",{Size=UDim2.new(1,-10,0,25),BackgroundColor3=C.card,BorderSizePixel=0,Font=Enum.Font.Gotham,TextSize=12,TextColor3=C.sub,Text=o,Parent=hl})
			inst("UICorner",{CornerRadius=UDim.new(0,5)},ob)
			ob.MouseButton1Click:Connect(function()
				hd.Text="  "..label..":  "..o; op=false; hl:ClearAllChildren(); inst("UIListLayout",{Padding=UDim.new(0,2)},hl); hl.Size=UDim2.new(); cb(o)
			end)
		end
		hl.Size=UDim2.new(1,0,0,#opts*27)
	end)
end

local function keybind(p,label,def,cb)
	local r=card(p,32)
	inst("TextLabel",{Size=UDim2.new(1,-90,1,0),Position=UDim2.fromOffset(12,0),BackgroundTransparency=1,Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=C.text,TextXAlignment=Enum.TextXAlignment.Left,Text=label,Parent=r})
	local b=inst("TextButton",{Size=UDim2.fromOffset(70,23),Position=UDim2.new(1,-80,0.5,-11),BackgroundColor3=C.accent,BorderSizePixel=0,Font=Enum.Font.GothamBold,TextSize=11,TextColor3=Color3.new(1,1,1),Text=bindName(def),Parent=r})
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
	local b=inst("TextButton",{Size=UDim2.new(1,0,0,30),BackgroundColor3=acc and C.accent or C.card,BorderSizePixel=0,Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=acc and Color3.new(1,1,1) or C.text,Text=label,Parent=p})
	inst("UICorner",{CornerRadius=UDim.new(0,7)},b)
	inst("UIStroke",{Color=C.line,Thickness=1},b)
	b.MouseButton1Click:Connect(cb)
	return b
end

local function textbox(p,ph,def,cb,readonly)
	local r=card(p,34)
	local tb=inst("TextBox",{Size=UDim2.new(1,-24,1,-8),Position=UDim2.fromOffset(12,4),BackgroundTransparency=1,Font=Enum.Font.Gotham,TextSize=12,TextColor3=C.text,PlaceholderText=ph,Text=def or "",TextXAlignment=Enum.TextXAlignment.Left,ClearTextOnFocus=false,Parent=r})
	if readonly then tb.TextEditable=false end
	tb.FocusLost:Connect(function() cb(tb.Text) end)
	return tb
end

--=========================== TABS ===================================
addTab("Aim","Aim Bot")
addTab("ESP","ESP")
addTab("Money","Money")
addTab("Farm","Auto Farm")
addTab("Player","Player")
addTab("TP","Teleport")
addTab("World","World")
addTab("Misc","Misc")
addTab("Settings","Settings")
local P = pages

section(P.Aim,"Aimbot")
toggle(P.Aim,"Enable Aimbot",false,function(v) Config.Aim=v end)
keybind(P.Aim,"Aim Key (keyboard / mouse)",Config.AimKey,function(b) Config.AimKey=b end)
dropdown(P.Aim,"Activation",{"Hold","Toggle"},"Hold",function(v) Config.AimMode=v end)
dropdown(P.Aim,"Target Part",{"Head","HumanoidRootPart","UpperTorso"},"Head",function(v) Config.AimPart=v end)
slider(P.Aim,"FOV Radius",30,500,150,0,function(v) Config.FOV=v end)
slider(P.Aim,"Aim Speed",0.05,1,0.45,2,function(v) Config.Smooth=v end)
slider(P.Aim,"Prediction",0,0.35,0.10,2,function(v) Config.Prediction=v end)
slider(P.Aim,"Max Distance",50,2000,800,0,function(v) Config.MaxDist=v end)
section(P.Aim,"Behaviour")
toggle(P.Aim,"Sticky Target",true,function(v) Config.Sticky=v end)
toggle(P.Aim,"FOV Circle",true,function(v) Config.FOVCircle=v end)
toggle(P.Aim,"Team Check",true,function(v) Config.TeamCheck=v end)
toggle(P.Aim,"Wall Check",false,function(v) Config.WallCheck=v end)
toggle(P.Aim,"Aim at Players",true,function(v) Config.PlayersAim=v end)
toggle(P.Aim,"Aim at NPCs",true,function(v) Config.NPCAim=v end)
section(P.Aim,"Status")
local aimStatus = inst("TextLabel",{Size=UDim2.new(1,0,0,28),BackgroundColor3=C.panel,BorderSizePixel=0,Font=Enum.Font.GothamMedium,TextSize=11,TextColor3=C.sub,Text="Target: —",Parent=P.Aim})
inst("UICorner",{CornerRadius=UDim.new(0,7)},aimStatus)

section(P.ESP,"ESP")
toggle(P.ESP,"Players",false,function(v) Config.ESPPlayers=v end)
toggle(P.ESP,"NPCs / Mobs",false,function(v) Config.ESPNPCs=v end)
section(P.ESP,"Elements")
toggle(P.ESP,"Box",true,function(v) Config.ESPBox=v end)
toggle(P.ESP,"Name",true,function(v) Config.ESPName=v end)
toggle(P.ESP,"Health Bar",true,function(v) Config.ESPHealth=v end)
toggle(P.ESP,"Distance",true,function(v) Config.ESPDist=v end)
toggle(P.ESP,"Tracer",false,function(v) Config.ESPTracer=v end)

section(P.Money,"Currency")
local moneyLabel = inst("TextLabel",{Size=UDim2.new(1,0,0,30),BackgroundColor3=C.panel,BorderSizePixel=0,Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=C.sub,Text="Detecting...",Parent=P.Money})
inst("UICorner",{CornerRadius=UDim.new(0,7)},moneyLabel)
inst("UIStroke",{Color=C.line,Thickness=1},moneyLabel)
local function refreshMoneyLabel()
	local v = moneyValues()
	if #v==0 then moneyLabel.Text="  لا توجد عملة مكتشفة — Refresh"; moneyLabel.TextColor3=C.sub
	else local t={} for _,x in ipairs(v) do table.insert(t,x.Name..": "..tostring(x.Value)) end
		moneyLabel.Text="  "..table.concat(t,"  |  "); moneyLabel.TextColor3=C.ok end
end

section(P.Money,"Amount")
local amountBox = textbox(P.Money,"اكتب المبلغ",tostring(Config.MoneyAmount),function(txt) local n=tonumber((txt or ""):gsub("[^%d%.]","")); if n then Config.MoneyAmount=n end end)
local pr = inst("Frame",{Size=UDim2.new(1,0,0,30),BackgroundTransparency=1,Parent=P.Money})
inst("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,5)},pr)
for _,pv in ipairs({1000,10000,100000,1000000,1000000000}) do
	local pb=inst("TextButton",{Size=UDim2.new(0.2,-4,1,0),BackgroundColor3=C.card,BorderSizePixel=0,Font=Enum.Font.GothamBold,TextSize=11,TextColor3=C.text,Text=(pv>=1e9 and "1B") or (pv>=1e6 and "1M") or (pv>=1e3 and tostring(pv//1000).."K") or tostring(pv),Parent=pr})
	inst("UICorner",{CornerRadius=UDim.new(0,6)},pb)
	pb.MouseButton1Click:Connect(function() Config.MoneyAmount=pv; amountBox.Text=tostring(pv) end)
end
section(P.Money,"Actions")
button(P.Money,"SET MONEY (فوري)",function() pcall(setMoney,Config.MoneyAmount); pcall(refreshMoneyLabel) end,true)
button(P.Money,"GRANT (عبر كل الريموتات)",function() pcall(grantMoney,Config.MoneyAmount); task.delay(1,function() pcall(refreshMoneyLabel) end) end)
section(P.Money,"Manual Remote")
local rname = textbox(P.Money,"اكتب اسم الريموت (مثال: Cash)","",function() end)
button(P.Money,"GRANT بالريموت المكتوب",function() pcall(grantMoney,Config.MoneyAmount,rname.Text) end)
toggle(P.Money,"Auto Money",false,function(v) Config.AutoMoney=v end)
button(P.Money,"Refresh Currency + Remotes",function() cacheRemotes(); pcall(refreshMoneyLabel) end)

section(P.Farm,"Auto Farm")
local Jobs = {
	{id="stick",label="Stick / Wood",st={"tree","stick","wood","log","branch","chop","lumber"},pr={"chop","cut","harvest","collect","gather"},rm={"chop","cut","harvest","stick","wood","log"},tl={"axe","stick","wood"}},
	{id="hotel",label="Hotel",st={"hotel","bed","room","desk","reception","lobby"},pr={"clean","work","hotel","bed","serve","tidy"},rm={"hotel","clean","bed","tidy"},tl={"broom","rag","vacuum"}},
	{id="fish",label="Fish",st={"fish","pond","lake","rod","dock","water","sea"},pr={"fish","cast","reel","catch"},rm={"fish","cast","reel","catch"},tl={"rod","net"}},
	{id="laundry",label="Laundry",st={"laundry","washer","dryer","basket","cloth"},pr={"wash","dry","laundry","fold"},rm={"laundry","wash","dry","fold"},tl={"basket","cloth"}},
	{id="hotelwin",label="Hotel Window",st={"window","glass","pane"},pr={"clean","window","wipe"},rm={"window","glass","clean","wipe"},tl={"rag","squeegee"}},
}
toggle(P.Farm,"AUTO FARM ALL",false,function(v) for _,j in ipairs(Jobs) do Config.Farm[j.id]=v end; for _,c in ipairs(P.Farm:GetChildren()) do if c:IsA("Frame") then end end end)
for _,j in ipairs(Jobs) do toggle(P.Farm,"Auto "..j.label,false,function(v) Config.Farm[j.id]=v end) end
section(P.Farm,"Selling")
toggle(P.Farm,"Auto Sell",false,function(v) Config.Sell=v end)
section(P.Farm,"Tuning")
slider(P.Farm,"Farm Delay",0.1,1.5,0.3,2,function(v) Config.FarmDelay=v end)
slider(P.Farm,"Search Radius",60,900,400,0,function(v) Config.FarmRange=v end)
section(P.Farm,"Scanner")
local scanOut = textbox(P.Farm,"نتائج الفحص تطلع هنا","",function() end,true)
button(P.Farm,"SCAN (فحص الشغلات بالخريطة)",function()
	task.spawn(function()
		local lines = {"--- Prompts ---"}
		for _,d in ipairs(workspace:GetDescendants()) do
			if d:IsA("ProximityPrompt") then
				table.insert(lines,"P: "..tostring(d.ActionText).." | "..tostring(d.ObjectText).." | "..d.Parent.Name)
				if #lines>60 then break end
			end
		end
		table.insert(lines,"--- Remotes ---")
		for _,r in ipairs(remoteCache) do
			table.insert(lines,"R: "..r.Name)
			if #lines>120 then break end
		end
		scanOut.Text = table.concat(lines,"\n")
	end)
end)

section(P.Player,"Movement")
toggle(P.Player,"Custom Speed",false,function(v) Config.SpeedOn=v; local h=getHum(); if h then h.WalkSpeed=v and Config.Speed or 16 end end)
slider(P.Player,"Speed Value",16,300,16,0,function(v) Config.Speed=v; local h=getHum(); if h and Config.SpeedOn then h.WalkSpeed=v end end)
toggle(P.Player,"Infinite Jump",false,function(v) Config.InfJump=v end)
slider(P.Player,"Jump Power",50,250,50,0,function(v) Config.JumpPower=v; local h=getHum(); if h then h.UseJumpPower=true; h.JumpPower=v end end)
toggle(P.Player,"Fly (WASD/Space/Ctrl)",false,function(v) Config.Fly=v; if v then startFly() else stopFly() end end)
toggle(P.Player,"No Clip",false,function(v) Config.NoClip=v end)
section(P.Player,"Character")
button(P.Player,"Respawn",function() local h=getHum(); if h then h.Health=0 end end)

section(P.TP,"Jobs")
for _,j in ipairs(Jobs) do button(P.TP,"Go: "..j.label,function() goToKeyword(j.st) end) end
section(P.TP,"Utility")
button(P.TP,"Back to Spawn",function() local hrp,sp=getHRP(),workspace:FindFirstChildOfClass("SpawnLocation"); if hrp and sp then hrp.CFrame=sp.CFrame+Vector3.new(0,4,0) end end)
button(P.TP,"Teleport to Mouse",function()
	local hrp=getHRP(); local cam=workspace.CurrentCamera; local m=UIS:GetMouseLocation()
	local ray=cam:ViewportPointToRay(m.X,m.Y); local rp=RaycastParams.new(); rp.FilterDescendantsInstances={getChar()}
	local hit=workspace:Raycast(ray.Origin,ray.Direction*3000,rp)
	if hrp and hit then hrp.CFrame=CFrame.new(hit.Position+Vector3.new(0,4,0)) end
end)

section(P.World,"Lighting")
toggle(P.World,"Fullbright",false,function(v)
	if v then Lighting.Brightness=3; Lighting.ClockTime=14; Lighting.Ambient=Color3.fromRGB(165,165,165); Lighting.OutdoorAmbient=Color3.fromRGB(165,165,165); Lighting.FogEnd=1e5
	else Lighting.Brightness=2; Lighting.ClockTime=15; Lighting.Ambient=Color3.fromRGB(70,70,70); Lighting.OutdoorAmbient=Color3.fromRGB(70,70,70); Lighting.FogEnd=3000 end
end)
slider(P.World,"Time of Day",0,24,14,0,function(v) Lighting.ClockTime=v end)
button(P.World,"Remove Fog",function() Lighting.FogEnd=1e5; Lighting.FogStart=0 end)

section(P.Misc,"Misc")
toggle(P.Misc,"Anti AFK",true,function(v) Config.AntiAFK=v end)
toggle(P.Misc,"No Recoil (يشيل الارتداد)",false,function(v) Config.NoRecoil=v end)
button(P.Misc,"Refresh Remote Cache",cacheRemotes)
button(P.Misc,"Rejoin Server",function() TS:Teleport(game.PlaceId,LP) end)

section(P.Settings,"Menu")
keybind(P.Settings,"Menu Key",Config.MenuKey,function(b) Config.MenuKey=b end)
slider(P.Settings,"UI Transparency",0,0.6,0,2,function(v) win.BackgroundTransparency=v end)
button(P.Settings,"Unload",function() unload() end,true)

switch("Aim")

--=========================== FOV ====================================
local fovCircle
pcall(function()
	fovCircle = Drawing.new("Circle")
	fovCircle.Thickness=1.6; fovCircle.NumSides=80; fovCircle.Filled=false
	fovCircle.Color=C.accent; fovCircle.Transparency=0.85; fovCircle.Visible=false
end)

--=========================== AIM ====================================
local sticky, stickyUntil = nil, 0
local function targetPart(m) return m:FindFirstChild(Config.AimPart) or m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart end

local function collectTargets()
	local l={}
	if Config.PlayersAim then
		for _,p in ipairs(Players:GetPlayers()) do
			if p~=LP and p.Character then
				local h=p.Character:FindFirstChildOfClass("Humanoid")
				if h and h.Health>0 and (not Config.TeamCheck or p.Team~=LP.Team) then table.insert(l,p.Character) end
			end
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

local function screenDist(part)
	local cam=workspace.CurrentCamera
	if not cam then return false,math.huge end
	local ctr=Vector2.new(cam.ViewportSize.X/2,cam.ViewportSize.Y/2)
	local sp,on=cam:WorldToViewportPoint(part.Position)
	if not on or sp.Z<=0 then return false,math.huge end
	return (Vector2.new(sp.X,sp.Y)-ctr).Magnitude<=Config.FOV,(Vector2.new(sp.X,sp.Y)-ctr).Magnitude
end

local function isVisible(part,model)
	local cam=workspace.CurrentCamera
	local rp=RaycastParams.new()
	rp.FilterDescendantsInstances={getChar(),model}
	rp.FilterType=Enum.RaycastFilterType.Exclude
	return workspace:Raycast(cam.CFrame.Position,part.Position-cam.CFrame.Position,rp)==nil
end

local function pickTarget()
	local cam=workspace.CurrentCamera
	if not cam then return end
	local my=getHRP() and getHRP().Position or cam.CFrame.Position

	if Config.Sticky and sticky and stickyUntil>os.clock() then
		local part=targetPart(sticky)
		if part and sticky.Parent and (part.Position-my).Magnitude<Config.MaxDist then
			local ok=screenDist(part)
			if ok and (not Config.WallCheck or isVisible(part,sticky)) then return part end
		end
		sticky=nil
	end

	local best,bestS,bestM
	for _,m in ipairs(collectTargets()) do
		local part=targetPart(m)
		if part and (part.Position-my).Magnitude<Config.MaxDist then
			local ok,sd=screenDist(part)
			if ok and (not Config.WallCheck or isVisible(part,m)) then
				local score=sd+(part.Position-my).Magnitude*0.05
				if not bestS or score<bestS then best,bestS,bestM=part,score,m end
			end
		end
	end
	if bestM then sticky=bestM; stickyUntil=os.clock()+Config.StickyTime end
	return best
end

--=========================== ESP ====================================
local espCache={}
local function killESP(m)
	local d=espCache[m]
	if d then for _,o in pairs(d) do if typeof(o)=="Drawing" then pcall(function() o:Remove() end) end end; espCache[m]=nil end
end
local function clearESP() for m in pairs(espCache) do killESP(m) end; table.clear(espCache) end
local function ensureESP(m)
	local d=espCache[m]; if d then return d end
	d={}
	local function mk(cl,col) local o=Drawing.new(cl); o.Visible=false; o.Thickness=1; o.Color=col or C.accent; return o end
	if Config.ESPBox then d.box=mk("Square"); d.box.Thickness=1.2 end
	if Config.ESPName then d.name=mk("Text"); d.name.Size=13; d.name.Center=true; d.name.Outline=true end
	if Config.ESPHealth then d.hp=mk("Square"); d.hp.Filled=true; d.hp.Thickness=0 end
	if Config.ESPDist then d.dist=mk("Text"); d.dist.Size=12; d.dist.Center=true; d.dist.Outline=true end
	if Config.ESPTracer then d.tracer=mk("Line") end
	espCache[m]=d
	return d
end

local function updateESP()
	local cam=workspace.CurrentCamera
	if not cam then return end
	local models,seen={},{}
	if Config.ESPPlayers then for _,p in ipairs(Players:GetPlayers()) do if p~=LP and p.Character then table.insert(models,p.Character) end end end
	if Config.ESPNPCs then
		for _,m in ipairs(workspace:GetDescendants()) do
			if m:IsA("Model") then
				local h=m:FindFirstChildOfClass("Humanoid")
				if h and h.Health>0 and not Players:GetPlayerFromCharacter(m) then table.insert(models,m) end
			end
		end
	end
	local my=getHRP() and getHRP().Position or Vector3.zero
	for _,m in ipairs(models) do
		local head=m:FindFirstChild("Head") or m.PrimaryPart
		local root=m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
		if head and root then
			local hs,hOn=cam:WorldToViewportPoint(head.Position+Vector3.new(0,0.5,0))
			local rs,rOn=cam:WorldToViewportPoint(root.Position-Vector3.new(0,2.7,0))
			if hOn and rOn and hs.Z>0 then
				seen[m]=true
				local d=ensureESP(m)
				local height=math.max(math.abs(rs.Y-hs.Y),10)
				local width=height*0.42
				local px,py=hs.X-width/2,hs.Y
				local hum=m:FindFirstChildOfClass("Humanoid")
				local col = Players:GetPlayerFromCharacter(m) and Color3.fromRGB(80,210,255) or Color3.fromRGB(255,95,95)
				if d.box then d.box.Visible=true; d.box.Color=col; d.box.Size=Vector2.new(width,height); d.box.Position=Vector2.new(px,py) end
				if d.name then d.name.Visible=true; d.name.Color=col; d.name.Text=m.Name; d.name.Position=Vector2.new(hs.X,py-15) end
				if d.hp and hum then
					local pct=math.clamp(hum.Health/math.max(hum.MaxHealth,1),0,1)
					d.hp.Visible=true; d.hp.Size=Vector2.new(3,height*pct); d.hp.Position=Vector2.new(px-6,py+height*(1-pct))
					d.hp.Color=Color3.fromRGB(255*(1-pct),220*pct,70)
				end
				if d.dist then d.dist.Visible=true; d.dist.Color=col; d.dist.Text=string.format("%d m",(root.Position-my).Magnitude); d.dist.Position=Vector2.new(hs.X,py+height+3) end
				if d.tracer then d.tracer.Visible=true; d.tracer.Color=col; d.tracer.From=Vector2.new(cam.ViewportSize.X/2,cam.ViewportSize.Y); d.tracer.To=Vector2.new(hs.X,py) end
			end
		end
	end
	for m in pairs(espCache) do if not seen[m] then killESP(m) end end
end

--=========================== FLY ====================================
local bv,bg
function stopFly()
	local hrp,h=getHRP(),getHum()
	if h then h.PlatformStand=false end
	if hrp then for _,n in ipairs({"VeniceBV","VeniceBG"}) do local o=hrp:FindFirstChild(n); if o then o:Destroy() end end end
	bv,bg=nil,nil
end
function startFly()
	local hrp,h=getHRP(),getHum(); if not hrp then return end
	if h then h.PlatformStand=true end
	bv=inst("BodyVelocity",{Name="VeniceBV",MaxForce=Vector3.new(1e5,1e5,1e5),Velocity=Vector3.zero},hrp)
	bg=inst("BodyGyro",{Name="VeniceBG",MaxTorque=Vector3.new(1e5,1e5,1e5),P=1e4,CFrame=hrp.CFrame},hrp)
end

--=========================== FARM ===================================
local function fireRemotes(list) for _,r in ipairs(remoteCache) do if kw(r.Name,list) then pcall(function() r:FireServer() end) end end end
local function nearestPart(list,maxD)
	local hrp=getHRP(); if not hrp then return end
	local best,bd=nil,maxD or Config.FarmRange
	for _,d in ipairs(workspace:GetDescendants()) do
		if d:IsA("BasePart") and kw(d.Name,list) then
			local dist=(d.Position-hrp.Position).Magnitude
			if dist<bd then best,bd=d,dist end
		end
	end
	return best
end
local function firePrompts(pos,radius,list)
	for _,p in ipairs(workspace:GetDescendants()) do
		if p:IsA("ProximityPrompt") and p.Enabled then
			local part=p.Parent
			if part and part:IsA("BasePart") and (part.Position-pos).Magnitude<=radius and (kw(p.ActionText,list) or kw(p.ObjectText,list) or kw(part.Name,list)) then
				if fireproximityprompt then pcall(fireproximityprompt,p)
				else pcall(function() p:InputHoldBegin() end); task.wait(0.08); pcall(function() p:InputHoldEnd() end) end
			end
		end
	end
end
local function equipTool(list)
	local ch,h=getChar(),getHum(); if not ch or not h then return end
	for _,cont in ipairs({ch,LP:FindFirstChildOfClass("Backpack")}) do
		if cont then for _,t in ipairs(cont:GetChildren()) do
			if t:IsA("Tool") and kw(t.Name,list) and t.Parent~=ch then h:EquipTool(t); return end
		end end
	end
end
function goToKeyword(list) local p,hrp=nearestPart(list,5000),getHRP(); if p and hrp then hrp.CFrame=CFrame.new(p.Position+Vector3.new(0,4,0)) end end

local function farmJob(job)
	local hrp=getHRP(); if not hrp then return end
	equipTool(job.tl)
	local st=nearestPart(job.st)
	if st and (st.Position-hrp.Position).Magnitude>14 then hrp.CFrame=CFrame.new(st.Position+Vector3.new(0,4,0)); task.wait(0.2) end
	firePrompts(hrp.Position,20,job.pr)
	fireRemotes(job.rm)
end
local SELL={"sell","shop","market","cashier","trader"}
local function doSell()
	local hrp=getHRP(); if not hrp then return end
	local part=nearestPart(SELL,5000)
	if part then
		if (part.Position-hrp.Position).Magnitude>12 then hrp.CFrame=CFrame.new(part.Position+Vector3.new(0,4,0)); task.wait(0.25) end
		firePrompts(hrp.Position,22,SELL); fireRemotes(SELL)
	end
end

--=========================== CAMERA BIND ============================
local bindName = "VeniceCam"..tostring(math.random(1,999999))
RunService:BindToRenderStep(bindName, Enum.RenderPriority.Camera.Value + 1, function(dt)
	if not running then return end
	local cam=workspace.CurrentCamera; if not cam then return end

	if Config.NoRecoil and firing and recoilRot then
		local d=UIS:GetMouseDelta()
		recoilRot = recoilRot * CFrame.Angles(-d.Y*0.0022, -d.X*0.0022, 0)
		cam.CFrame = CFrame.new(cam.CFrame.Position) * recoilRot
	end

	if fovCircle then
		fovCircle.Visible = Config.Aim and Config.FOVCircle
		fovCircle.Position = Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y/2)
		fovCircle.Radius = Config.FOV
		fovCircle.Color = Color3.fromRGB(70,130,255)
	end

	if Config.Aim and aimHeld then
		local part=pickTarget()
		if part then
			if fovCircle then fovCircle.Color=Color3.fromRGB(255,90,90) end
			local pos=part.Position
			if Config.Prediction>0 then pos=pos+part.AssemblyLinearVelocity*Config.Prediction end
			local goal=CFrame.lookAt(cam.CFrame.Position,pos)
			local a=1-math.exp(-Config.Smooth*55*dt)
			if a>=0.95 then cam.CFrame=goal else cam.CFrame=cam.CFrame:Lerp(goal,a) end
			if aimStatus then aimStatus.Text="Target: "..(part.Parent and part.Parent.Name or "—"); aimStatus.TextColor3=C.ok end
		elseif aimStatus then
			aimStatus.Text="Target: —"; aimStatus.TextColor3=C.sub
		end
	end
end)

local espBind = "VeniceESP"..tostring(math.random(1,999999))
RunService:BindToRenderStep(espBind, Enum.RenderPriority.Camera.Value + 2, function()
	if not running then return end
	if Config.ESPPlayers or Config.ESPNPCs then pcall(updateESP) elseif next(espCache) then clearESP() end
end)

RunService.Stepped:Connect(function()
	if not running then return end
	if Config.NoClip then
		local c=getChar()
		if c then for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false end end end
	end
	if Config.Fly and bv and bg then
		local cam=workspace.CurrentCamera; if not cam then return end
		local dir=Vector3.zero
		if UIS:IsKeyDown(Enum.KeyCode.W) then dir+=cam.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.S) then dir-=cam.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.A) then dir-=cam.CFrame.RightVector end
		if UIS:IsKeyDown(Enum.KeyCode.D) then dir+=cam.CFrame.RightVector end
		if UIS:IsKeyDown(Enum.KeyCode.Space) then dir+=Vector3.yAxis end
		if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir-=Vector3.yAxis end
		bv.Velocity = dir.Magnitude>0 and dir.Unit*80 or Vector3.zero
		bg.CFrame = cam.CFrame
	end
end)

--=========================== LOOPS ==================================
task.spawn(function()
	while running do
		local any=false
		for _,j in ipairs(Jobs) do
			if Config.Farm[j.id] then any=true; pcall(farmJob,j); task.wait(Config.FarmDelay) end
		end
		if Config.Sell then any=true; pcall(doSell); task.wait(1) end
		if not any then task.wait(0.35) end
	end
end)
task.spawn(function() while running do task.wait(1); if Config.AutoMoney then pcall(setMoney,Config.MoneyAmount) end end end)
task.spawn(function()
	while running do
		task.wait(58)
		if Config.AntiAFK then pcall(function() VIM:SendKeyEvent(true,Enum.KeyCode.Space,false,game); VIM:SendKeyEvent(false,Enum.KeyCode.Space,false,game) end) end
	end
end)
task.spawn(function() while running do task.wait(1); if P.Money.Visible then pcall(refreshMoneyLabel) end end end)

--=========================== INPUT ==================================
UIS.InputBegan:Connect(function(i,gp)
	if gp then return end
	if matches(i,Config.MenuKey) then win.Visible = not win.Visible end
	if matches(i,Config.AimKey) then
		if Config.AimMode=="Hold" then aimHeld=true else aimHeld=not aimHeld end
	end
	if i.UserInputType==Enum.UserInputType.MouseButton1 then
		firing=true
		local cam=workspace.CurrentCamera
		if cam then recoilRot=cam.CFrame.Rotation end
	end
end)
UIS.InputEnded:Connect(function(i)
	if matches(i,Config.AimKey) and Config.AimMode=="Hold" then aimHeld=false end
	if i.UserInputType==Enum.UserInputType.MouseButton1 then firing=false end
end)
UIS.JumpRequest:Connect(function()
	if Config.InfJump then local h=getHum(); if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end
end)
LP.CharacterAdded:Connect(function()
	task.wait(0.7)
	local h=getHum()
	if h then h.WalkSpeed=Config.SpeedOn and Config.Speed or 16; h.UseJumpPower=true; h.JumpPower=Config.JumpPower end
	if Config.Fly then startFly() end
end)

--=========================== UNLOAD =================================
function unload()
	running=false
	pcall(function() RunService:UnbindFromRenderStep(bindName) end)
	pcall(function() RunService:UnbindFromRenderStep(espBind) end)
	pcall(stopFly)
	if fovCircle then pcall(function() fovCircle:Remove() end) end
	clearESP()
	pcall(function() gui:Destroy() end)
	print("[TOP STORE V3] unloaded")
end

print("[TOP STORE V3] loaded — F1")
