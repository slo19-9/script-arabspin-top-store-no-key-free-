--[[  Venice Hub  —  Unlock + Predicted Parry  ]]
if game.PlaceId ~= 13772394625 then return warn("داخل Blade Ball فقط") end

local Players, RS, RunService = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("RunService")
local LP = Players.LocalPlayer
local Remotes = RS:WaitForChild("Remotes", 10)
local ParryRemote = Remotes and Remotes:WaitForChild("ParryButtonPress", 10)

local CFG = {
    Parry = false, TTA = 0.18, PingOff = 0.02, Dot = 0.55,
    Spam = 3, SpamGap = 0.03, OnlyMe = true,
    Ability = false, AbilityTTA = 0.5,
    BallESP = false, LineESP = false,
    AutoUnlock = false,
}

local SW, EM, AB = {}, {}, {}

-- ============ أدوات ============
local function log(t) if _G.__VH_LOG then _G.__VH_LOG("• "..tostring(t)) end print("[VH]", t) end

local function findRemote(pats)
    for _, o in ipairs(RS:GetDescendants()) do
        if (o:IsA("RemoteEvent") or o:IsA("RemoteFunction")) and o.Name ~= "ParryButtonPress" then
            local n = o.Name:lower()
            for _, p in ipairs(pats) do if n:find(p) then return o end end
        end
    end
end

local function collect(pats, bag)
    table.clear(bag)
    for _, o in ipairs(RS:GetDescendants()) do
        if o:IsA("Folder") or o:IsA("Configuration") then
            local n = o.Name:lower()
            for _, p in ipairs(pats) do
                if n:find(p) then
                    for _, c in ipairs(o:GetChildren()) do
                        if #bag < 600 and #c.Name > 2 then bag[c.Name] = true end
                    end
                    break
                end
            end
        end
    end
end

local function fire(remote, ...)
    if not remote then return false end
    local ok = pcall(function() remote:FireServer(...) end)
    if not ok then pcall(function() remote:InvokeServer(...) end) end
    return ok
end

local function hrp() local c = LP.Character; return c and c:FindFirstChild("HumanoidRootPart") end

-- ============ الواجهة ============
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
local Window = Rayfield:CreateWindow({
    Name = "Venice Hub  •  Blade Ball",
    LoadingTitle = "Venice Hub", LoadingSubtitle = "Parry + Unlock",
    Theme = "Amethyst",
    ConfigurationSaving = { Enabled = true, FolderName = "VeniceHub", FileName = "Main" },
    KeySystem = false,
})
local function note(a, b) Rayfield:Notify({ Title = a, Content = b, Duration = 4, Image = 4483362458 }) end

local Fight = Window:CreateTab("القتال", 4483362458)
local Unlock = Window:CreateTab("الفتح", 4483362458)
local Vis = Window:CreateTab("الرؤية", 4483362458)
local ThemeTab = Window:CreateTab("الثيمات", 4483362458)
local Diag = Window:CreateTab("تشخيص", 4483362458)

-- ---------- القتال ----------
Fight:CreateSection("Auto Parry")
Fight:CreateToggle({ Name = "تشغيل الصدّ التلقائي", CurrentValue = false, Flag = "p",
    Callback = function(v) CFG.Parry = v end })

Fight:CreateKeybind({ Name = "كيبايند تشغيل/إيقاف", CurrentKeybind = "Q", HoldToInteract = false, Flag = "pk",
    Callback = function() CFG.Parry = not CFG.Parry; note("Parry", CFG.Parry and "شغّال" or "متوقف") end })

Fight:CreateSlider({ Name = "نافذة الصدّ (ثانية قبل الوصول)", Range = {0.05, 0.6}, Increment = 0.01, Suffix = "s",
    CurrentValue = 0.18, Flag = "tta", Callback = function(v) CFG.TTA = v end })

Fight:CreateSlider({ Name = "عدد ضغطات السبام", Range = {1, 6}, Increment = 1, Suffix = "x",
    CurrentValue = 3, Flag = "sp", Callback = function(v) CFG.Spam = v end })

Fight:CreateSlider({ Name = "الفاصل بين الضغطات", Range = {0.01, 0.1}, Increment = 0.01, Suffix = "s",
    CurrentValue = 0.03, Flag = "sg", Callback = function(v) CFG.SpamGap = v end })

Fight:CreateSlider({ Name = "تعويض البنق", Range = {0, 0.12}, Increment = 0.01, Suffix = "s",
    CurrentValue = 0.02, Flag = "po", Callback = function(v) CFG.PingOff = v end })

Fight:CreateSlider({ Name = "فلتر اتجاه الكرة (Dot)", Range = {0.2, 0.95}, Increment = 0.05, Suffix = "",
    CurrentValue = 0.55, Flag = "dt", Callback = function(v) CFG.Dot = v end })

Fight:CreateToggle({ Name = "فقط الكرات المتجهة لي", CurrentValue = true, Flag = "om",
    Callback = function(v) CFG.OnlyMe = v end })

Fight:CreateSection("مساعدات")
Fight:CreateToggle({ Name = "Auto Ability", CurrentValue = false, Flag = "ab",
    Callback = function(v) CFG.Ability = v end })

-- ---------- الفتح ----------
Unlock:CreateParagraph({ Title = "تنبيه",
    Content = "الفتح محلي: تشوفه أنت وتقدر تستخدمه، لكن غيرك ما يشوفه وما يدخل مخزونك. إذا فشل زر، شغّل «كشف الريموتات» في تاب التشخيص." })

local lbl = Unlock:CreateLabel("السيوف: 0 • الرقصات: 0 • القدرات: 0")

Unlock:CreateButton({ Name = "كشف الكتالوج", Callback = function()
    collect({"sword","blade","skin"}, SW)
    collect({"emote","dance"}, EM)
    collect({"abilit","power"}, AB)
    lbl:Set(("السيوف: %d • الرقصات: %d • القدرات: %d"):format(#SW, #EM, #AB))
    note("كشف", "لقيت " .. (#SW + #EM + #AB) .. " عنصر.")
end })

Unlock:CreateButton({ Name = "فتح كل السيوف", Callback = function()
    local r = findRemote({"equipsword","sword"})
    if not r then return note("فشل", "ما لقيت ريموت السيوف.") end
    local i = 0
    for name in pairs(SW) do
        fire(r, name); i += 1; if i % 20 == 0 then task.wait(0.2) end
    end
    note("تم", ("جرّبت تجهيز %d سيف."):format(i))
end })

Unlock:CreateButton({ Name = "فتح كل الرقصات", Callback = function()
    local r = findRemote({"emote","dance"})
    if not r then return note("فشل", "ما لقيت ريموت الرقصات.") end
    local i = 0
    for name in pairs(EM) do
        fire(r, name); i += 1; if i % 20 == 0 then task.wait(0.2) end
    end
    note("تم", ("جرّبت %d رقصة."):format(i))
end })

Unlock:CreateButton({ Name = "فتح كل القدرات", Callback = function()
    local r = findRemote({"equipabilit","abilit"})
    if not r then return note("فشل", "ما لقيت ريموت القدرات.") end
    local i = 0
    for name in pairs(AB) do
        fire(r, name); i += 1; if i % 10 == 0 then task.wait(0.2) end
    end
    note("تم", ("جرّبت %d قدرة."):format(i))
end })

Unlock:CreateToggle({ Name = "فتح تلقائي بعد كل جولة", CurrentValue = false, Flag = "au",
    Callback = function(v) CFG.AutoUnlock = v end })

Unlock:CreateInput({ Name = "تجهيز سيف بالاسم", CurrentValue = "", PlaceholderText = "اكتب اسم السيف",
    RemoveTextAfterFocusLost = false, Callback = function(v)
        local r = findRemote({"equipsword","sword"})
        if r and v ~= "" then fire(r, v); note("تجهيز", v) end
    end })

Unlock:CreateInput({ Name = "تشغيل رقصة بالاسم", CurrentValue = "", PlaceholderText = "اكتب اسم الرقصة",
    RemoveTextAfterFocusLost = false, Callback = function(v)
        local r = findRemote({"emote","dance"})
        if r and v ~= "" then fire(r, v); note("رقصة", v) end
    end })

-- ---------- الرؤية ----------
Vis:CreateToggle({ Name = "توهج الكرة", CurrentValue = false, Flag = "be",
    Callback = function(v) CFG.BallESP = v end })
Vis:CreateToggle({ Name = "خط على مسار الكرة", CurrentValue = false, Flag = "le",
    Callback = function(v) CFG.LineESP = v end })
Vis:CreateButton({ Name = "مسح الرؤية", Callback = function()
    for _, o in ipairs(workspace:GetDescendants()) do
        if o.Name == "VH" and (o:IsA("Highlight") or o:IsA("BillboardGui")) then o:Destroy() end
    end
end })

-- ---------- الثيمات ----------
local themes = {"Amethyst","DarkBlue","Green","Material","Ocean","Serenity","Vaporwave","Bloom","Light","Default"}
ThemeTab:CreateDropdown({ Name = "اختر الثيم", Options = themes, CurrentOption = "Amethyst",
    Callback = function(o) pcall(function() Rayfield:ChangeTheme(o) end) end })

-- ---------- التشخيص ----------
Diag:CreateButton({ Name = "كشف الريموتات", Callback = function()
    local out = {}
    for _, o in ipairs(RS:GetDescendants()) do
        if (o:IsA("RemoteEvent") or o:IsA("RemoteFunction")) and (o.Name:lower():find("equip") or o.Name:lower():find("emote") or o.Name:lower():find("sword")) then
            table.insert(out, o:GetFullName())
        end
    end
    print("=== ريموتات محتملة ===")
    print(#out > 0 and table.concat(out, "\n") or "ما لقيت شي")
    note("تم", #out .. " نتيجة في الكونسول (F9).")
end })

-- ============ محرك الصدّ ============
local function timeToArrive(ball, root)
    local rel = ball.Position - root.Position
    local v = ball.AssemblyLinearVelocity
    if v.Magnitude < 5 then return math.huge end
    local closing = -rel:Dot(v.Unit)
    if closing <= 0 then return math.huge end
    return rel.Magnitude / closing
end

local lastBurst = 0
RunService.Heartbeat:Connect(function()
    local root = hrp(); if not root then return end
    local f = workspace:FindFirstChild("Balls"); if not f then return end

    local best, bestT = nil, math.huge
    for _, b in ipairs(f:GetChildren()) do
        if b:IsA("BasePart") then
            if CFG.BallESP and not b:FindFirstChild("VH") then
                local h = Instance.new("Highlight"); h.Name = "VH"
                h.FillColor = Color3.fromRGB(255,60,80); h.Parent = b
            end
            local t = timeToArrive(b, root)
            if t < bestT then best, bestT = b, t end
        end
    end
    if not best then return end

    local dirOk = (hrp().Position - best.Position).Unit:Dot(best.AssemblyLinearVelocity.Unit) >= CFG.Dot
    local targetOk = (not CFG.OnlyMe) or dirOk

    if CFG.Parry and targetOk and bestT <= (CFG.TTA + CFG.PingOff) and tick() - lastBurst > 0.14 then
        lastBurst = tick()
        task.spawn(function()
            for _ = 1, CFG.Spam do
                if ParryRemote then pcall(function() ParryRemote:FireServer() end) end
                task.wait(CFG.SpamGap)
            end
        end)
    end

    if CFG.Ability and bestT <= CFG.AbilityTTA then
        local ar = findRemote({"abilitybutton","useabilit"})
        if ar then pcall(function() ar:FireServer() end) end
    end
end)

-- مسار الكرة (خط)
local lines = {}
RunService.RenderStepped:Connect(function()
    if not CFG.LineESP then
        for _, l in pairs(lines) do pcall(function() l:Remove() end) end
        table.clear(lines)
        return
    end
    local f = workspace:FindFirstChild("Balls"); if not f then return end
    for _, b in ipairs(f:GetChildren()) do
        if b:IsA("BasePart") and not lines[b] and Drawing then
            local ok, l = pcall(function()
                local d = Drawing.new("Line")
                d.Thickness = 2; d.Color = Color3.fromRGB(255,80,100); d.Transparency = 1
                return d
            end)
            if ok then lines[b] = l end
        end
        local l = lines[b]
        if l then
            local root = hrp()
            if root then
                l.From = b.Position
                l.To = root.Position
                l.Visible = true
            end
        end
    end
end)

-- فتح تلقائي
task.spawn(function()
    while true do
        task.wait(8)
        if CFG.AutoUnlock then
            collect({"sword","blade"}, SW); collect({"emote","dance"}, EM); collect({"abilit"}, AB)
            local r = findRemote({"equipsword","sword"})
            local n = 0
            for name in pairs(SW) do if n < 60 then fire(r, name); n += 1 end end
        end
    end
end)

note("Venice Hub", "اضغط كشف الكتالوج أول، بعدها أزرار الفتح. واضبط نافذة الصدّ 0.18 للبداية.")
