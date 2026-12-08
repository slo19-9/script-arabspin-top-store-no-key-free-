--[[  Venice Hub — نسخة مستقلة بلا مكتبات  ]]
if game.PlaceId ~= 13772394625 then return warn("داخل Blade Ball فقط") end

local Players, RS, RunService, UIS = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("RunService"), game:GetService("UserInputService")
local LP = Players.LocalPlayer
local Remotes = RS:WaitForChild("Remotes", 10)
local ParryRemote = Remotes and Remotes:WaitForChild("ParryButtonPress", 10)

local CFG = { Parry=false, TTA=0.18, PingOff=0.02, Dot=0.55, Spam=3, SpamGap=0.03, OnlyMe=true, Ability=false, AbilityTTA=0.5, BallESP=false, LineESP=false, AutoUnlock=false }
local SW, SWs, EM, EMs, AB, ABs = {},{},{},{},{},{}
local R = {}
local themeParts, acc = {}, Color3.fromRGB(160,90,255)

-- ===== أدوات =====
local function findRemote(pats, excl)
    for _, o in ipairs(RS:GetDescendants()) do
        if (o:IsA("RemoteEvent") or o:IsA("RemoteFunction")) and o.Name ~= "ParryButtonPress" then
            local n = o.Name:lower(); local skip = false
            if excl then for _, e in ipairs(excl) do if n:find(e) then skip = true break end end end
            if not skip then for _, p in ipairs(pats) do if n:find(p) then return o end end end
        end
    end
end
local function resolve()
    R.sword = findRemote({"equipsword","equip_sword","swordskin"}, {"abilitybutton"})
    R.emote = findRemote({"equipemote","playemote","emote","dance"}, {"abilitybutton"})
    R.ability = findRemote({"equipabilit","equip_abilit"}, {"abilitybutton"})
    R.btn = findRemote({"abilitybutton","useabilit"})
    return (R.sword or R.emote or R.ability) ~= nil
end
local function collect(pats, arr, seen)
    for _, o in ipairs(RS:GetDescendants()) do
        if o:IsA("Folder") then
            local n = o.Name:lower()
            for _, p in ipairs(pats) do
                if n:find(p) then
                    for _, c in ipairs(o:GetChildren()) do
                        if #arr < 600 and not seen[c.Name] and #c.Name > 2 then seen[c.Name] = true; arr[#arr+1] = c.Name end
                    end
                    break
                end
            end
        end
    end
end
local function fire(r, ...) if not r then return false end; local ok = pcall(function() r:FireServer(...) end); if not ok then pcall(function() r:InvokeServer(...) end) end; return ok end
local function root() local c = LP.Character; return c and c:FindFirstChild("HumanoidRootPart") end

-- ===== بناء الواجهة =====
local C = { bg=Color3.fromRGB(16,14,22), pan=Color3.fromRGB(24,21,33), row=Color3.fromRGB(31,27,43), txt=Color3.fromRGB(235,232,245), dim=Color3.fromRGB(150,145,170) }
local function mk(cl, pr, pa) local o = Instance.new(cl); for k,v in pairs(pr) do o[k]=v end; o.Parent = pa; return o end
local function corner(o,r) mk("UICorner",{CornerRadius=UDim.new(0,r)},o) end

local holder = (gethui and gethui()) or LP:WaitForChild("PlayerGui")
local gui = mk("ScreenGui", {Name="VeniceHub", ResetOnSpawn=false, IgnoreGuiInset=true, ZIndexBehavior=Enum.ZIndexBehavior.Sibling}, holder)

local main = mk("Frame", {Size=UDim2.new(0,470,0,330), Position=UDim2.new(0.5,-235,0.5,-165), BackgroundColor3=C.bg, BorderSizePixel=0}, gui)
corner(main,12)
mk("UIStroke", {Color=Color3.fromRGB(60,50,85), Thickness=1}, main)

local top = mk("Frame", {Size=UDim2.new(1,0,0,38), BackgroundColor3=C.pan, BorderSizePixel=0}, main)
corner(top,12)
mk("Frame", {Size=UDim2.new(1,0,0,1), Position=UDim2.new(0,0,1,-1), BackgroundColor3=acc, BorderSizePixel=0}, top)
mk("TextLabel", {Text="VENICE HUB", Size=UDim2.new(1,-90,1,0), Position=UDim2.new(0,14,0,0), BackgroundTransparency=1, Font=Enum.Font.GothamBlack, TextSize=14, TextColor3=C.txt, TextXAlignment=Enum.TextXAlignment.Left}, top)
local wm = mk("TextLabel", {Text="blade ball", Size=UDim2.new(0,80,0,16), Position=UDim2.new(1,-150,0,11), BackgroundTransparency=1, Font=Enum.Font.Gotham, TextSize=11, TextColor3=acc}, top)
local closeB = mk("TextButton", {Text="✕", Size=UDim2.new(0,28,0,22), Position=UDim2.new(1,-34,0,8), BackgroundColor3=C.row, TextColor3=C.txt, Font=Enum.Font.GothamBold, TextSize=13, AutoButtonColor=false}, top)
corner(closeB,6)

local side = mk("Frame", {Size=UDim2.new(0,110,1,-46), Position=UDim2.new(0,8,0,42), BackgroundColor3=C.pan, BorderSizePixel=0}, main)
corner(side,8)
local content = mk("Frame", {Size=UDim2.new(1,-126,1,-46), Position=UDim2.new(0,118,0,42), BackgroundColor3=C.pan, BorderSizePixel=0}, main)
corner(content,8)
local scroll = mk("ScrollingFrame", {Size=UDim2.new(1,-8,1,-8), Position=UDim2.new(0,4,0,4), BackgroundTransparency=1, BorderSizePixel=0, ScrollBarThickness=3, CanvasSize=UDim2.new(0,0,0,0), AutomaticCanvasSize=Enum.AutomaticSize.Y}, content)

local pages, tabs = {}, {}
local order = {"القتال","الفتح","الرؤية","الثيمات","تشخيص"}
for i, name in ipairs(order) do
    local p = mk("ScrollingFrame", {Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, BorderSizePixel=0, ScrollBarThickness=3, AutomaticCanvasSize=Enum.AutomaticSize.Y, Visible=(i==1), CanvasSize=UDim2.new(0,0,0,0)}, scroll)
    p.Parent = content
    p.Size = UDim2.new(1,-8,1,-8); p.Position = UDim2.new(0,4,0,4)
    pages[name] = p
    local t = mk("TextButton", {Text=name, Size=UDim2.new(1,-12,0,32), Position=UDim2.new(0,6,0,6+(i-1)*36), BackgroundColor3=(i==1 and acc or C.row), TextColor3=C.txt, Font=Enum.Font.GothamBold, TextSize=12, AutoButtonColor=false}, side)
    corner(t,6)
    if i==1 then table.insert(themeParts,t) end
    tabs[name] = t
    t.Activated:Connect(function()
        for n, pg in pairs(pages) do pg.Visible = (n==name) end
        for n, tb in pairs(tabs) do tb.BackgroundColor3 = (n==name and acc or C.row) end
    end)
end

-- سحب
local drag, ds, sp
top.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag=true; ds=i.Position; sp=main.Position end end)
UIS.InputChanged:Connect(function(i) if drag and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then local d=i.Position-ds; main.Position=UDim2.new(sp.X.Scale,sp.X.Offset+d.X,sp.Y.Scale,sp.Y.Offset+d.Y) end end)
UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag=false end end)

local float = mk("TextButton", {Text="V", Size=UDim2.new(0,38,0,38), Position=UDim2.new(0,20,0,110), BackgroundColor3=acc, TextColor3=Color3.new(1,1,1), Font=Enum.Font.GothamBlack, TextSize=15, Visible=false, AutoButtonColor=false}, gui)
corner(float,19)
closeB.Activated:Connect(function() main.Visible=false; float.Visible=true end)
float.Activated:Connect(function() main.Visible=true; float.Visible=false end)

-- عناصر
local function head(p, t)
    local l = mk("TextLabel", {Text=t, Size=UDim2.new(1,-16,0,22), Position=UDim2.new(0,8,0,0), BackgroundTransparency=1, Font=Enum.Font.GothamBold, TextSize=11, TextColor3=acc, TextXAlignment=Enum.TextXAlignment.Left}, p)
    return l
end
local function addLabel(p, t)
    return mk("TextLabel", {Text=t, Size=UDim2.new(1,-16,0,34), BackgroundTransparency=1, Font=Enum.Font.Gotham, TextSize=11, TextColor3=C.dim, TextWrapped=true, TextXAlignment=Enum.TextXAlignment.Left}, p)
end
local function addButton(p, t, cb)
    local b = mk("TextButton", {Text=t, Size=UDim2.new(1,-16,0,32), BackgroundColor3=C.row, TextColor3=C.txt, Font=Enum.Font.GothamBold, TextSize=12, AutoButtonColor=false}, p)
    corner(b,6); b.Activated:Connect(cb); return b
end
local function addToggle(p, t, def, cb)
    local row = mk("Frame", {Size=UDim2.new(1,-16,0,34), BackgroundColor3=C.row, BorderSizePixel=0}, p)
    corner(row,6)
    mk("TextLabel", {Text=t, Size=UDim2.new(1,-60,1,0), Position=UDim2.new(0,10,0,0), BackgroundTransparency=1, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.txt, TextXAlignment=Enum.TextXAlignment.Left}, row)
    local pill = mk("TextButton", {Text="", Size=UDim2.new(0,40,0,20), Position=UDim2.new(1,-50,0.5,-10), BackgroundColor3=(def and acc or Color3.fromRGB(50,45,65)), AutoButtonColor=false}, row)
    corner(pill,10)
    local dot = mk("Frame", {Size=UDim2.new(0,14,0,14), Position=(def and UDim2.new(1,-17,0.5,-7) or UDim2.new(0,3,0.5,-7)), BackgroundColor3=Color3.new(1,1,1), BorderSizePixel=0}, pill)
    corner(dot,7)
    local on = def
    local function paint() pill.BackgroundColor3 = on and acc or Color3.fromRGB(50,45,65); dot.Position = on and UDim2.new(1,-17,0.5,-7) or UDim2.new(0,3,0.5,-7) end
    if def then table.insert(themeParts, pill) end
    pill.Activated:Connect(function() on = not on; paint(); cb(on) end)
    return {set=function(v) on=v; paint(); cb(v) end}
end
local function addSlider(p, t, mn, mx, inc, def, cb)
    local row = mk("Frame", {Size=UDim2.new(1,-16,0,
