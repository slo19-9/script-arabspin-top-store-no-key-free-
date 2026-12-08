--[[  Venice Hub  —  نسخة مصححة  ]]
if game.PlaceId ~= 13772394625 then return warn("داخل Blade Ball فقط") end

local Players, RS, RunService = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("RunService")
local LP = Players.LocalPlayer
local Remotes = RS:WaitForChild("Remotes", 10)
local ParryRemote = Remotes and Remotes:WaitForChild("ParryButtonPress", 10)

local CFG = {
    Parry = false, TTA = 0.18, PingOff = 0.02, Dot = 0.55,
    Spam = 3, SpamGap = 0.03, OnlyMe = true,
    Ability = false, AbilityTTA = 0.5,
    BallESP = false, LineESP = false, AutoUnlock = false,
}

local SW, SWs, EM, EMs, AB, ABs = {}, {}, {}, {}, {}, {}
local R = { sword = nil, emote = nil, ability = nil, abilityBtn = nil }

-- ============ أدوات ============
local function log(t) print("[VH]", t) end

local function findRemote(pats, excl)
    for _, o in ipairs(RS:GetDescendants()) do
        if (o:IsA("RemoteEvent") or o:IsA("RemoteFunction")) and o.Name ~= "ParryButtonPress" then
            local n = o.Name:lower()
            local skip = false
            if excl then for _, e in ipairs(excl) do if n:find(e) then skip = true break end end end
            if not skip then
                for _, p in ipairs(pats) do if n:find(p) then return o end end
            end
        end
    end
end

local function resolve()
    R.sword      = findRemote({"equipsword","equip_sword","swordskin"}, {"abilitybutton"})
    R.emote      = findRemote({"equipemote","playemote","emote","dance"}, {"abilitybutton"})
    R.ability    = findRemote({"equipabilit","equip_abilit"}, {"abilitybutton"})
    R.abilityBtn = findRemote({"abilitybutton","useabilit"})
    return (R.sword or R.emote or R.ability) ~= nil
end

local function collect(pats, arr, seen)
    for _, o in ipairs(RS:GetDescendants()) do
        if o:IsA("Folder") then
            local n = o.Name:lower()
            for _, p in ipairs(pats) do
                if n:find(p) then
                    for _, c in ipairs(o:GetChildren()) do
                        if #arr < 600 and not seen[c.Name] and #c.Name > 2 then
                            seen[c.Name] = true
                            arr[#arr + 1] = c.Name
                        end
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

local function root() local c = LP.Character; return c and c:FindFirstChild("HumanoidRootPart") end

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

local Fight  = Window:CreateTab("القتال", 4483362458)
local Unlock = Window:CreateTab("الفتح", 4483362458)
local Vis    = Window:CreateTab("الرؤية", 4483362458)
local Thm    = Window:CreateTab("الثيمات", 4483362458)
local Diag   = Window:CreateTab("تشخيص", 4483362458)

local ParryToggle
ParryToggle = Fight:CreateToggle({ Name = "تشغيل الصدّ التلقائي", CurrentValue = false, Flag = "p",
    Callback = function(v) CFG.Parry = v end })

Fight:CreateKeybind({ Name = "كيبايند تشغيل/إيقاف", CurrentKeybind = "Q", HoldToInteract = false, Flag = "pk",
    Callback = function()
        CFG.Parry = not CFG.Parry
        pcall(function() ParryToggle:Set(CFG.Parry) end)
    end })

Fight:CreateSlider({ Name = "نافذة الصدّ (ثانية)", Range = {0.05, 0.6}, Increment = 0.01, Suffix = "s",
    CurrentValue = 0.18, Flag = "tta", Callback = function(v) CFG.TTA = v end })
Fight:CreateSlider({ Name = "عدد ضغطات السبام", Range = {1, 6}, Increment = 1, Suffix = "x",
    CurrentValue = 3, Flag = "sp", Callback = function(v) CFG.Spam = v end })
Fight:CreateSlider({ Name = "الفاصل بين الضغطات", Range = {0.01, 0.1}, Increment = 0.01, Suffix = "s",
    CurrentValue = 0.03, Flag = "sg", Callback = function(v) CFG.SpamGap = v end })
Fight:CreateSlider({ Name = "تعويض البنق", Range = {0, 0.12}, Increment = 0.01, Suffix = "s",
    CurrentValue = 0.02, Flag = "po", Callback = function(v) CFG.PingOff = v end })
Fight:CreateSlider({ Name = "فلتر الاتجاه (Dot)", Range = {0.2, 0.95}, Increment = 0.05, Suffix = "",
    CurrentValue = 0.55, Flag = "dt", Callback = function(v) CFG.Dot = v end })
Fight:CreateToggle({ Name = "فقط الكرات المتجهة لي", CurrentValue = true, Flag = "om",
    Callback = function(v) CFG.OnlyMe = v end })
Fight:CreateSection("مساعدات")
Fight:CreateToggle({ Name = "Auto Ability", CurrentValue = false, Flag = "ab",
    Callback = function(v) CFG.Ability = v end })

Unlock:CreateParagraph({ Title = "تنبيه",
    Content = "الفتح محلي فقط: تشوفه أنت ولا يدخل مخزونك. اضغط «كشف الريموتات» أول إذا فشلت الأزرار." })
local lbl = Unlock:CreateLabel("السيوف: 0 • الرقصات: 0 • القدرات: 0")

Unlock:CreateButton({ Name = "كشف الكتالوج", Callback = function()
    table.clear(SW); table.clear(SWs); table.clear(EM); table.clear(EMs); table.clear(AB); table.clear(ABs)
    collect({"sword","blade"}, SW, SWs)
    collect({"emote","dance"}, EM, EMs)
    collect({"abilit"}, AB, ABs)
    lbl:Set(("السيوف: %d • الرقصات: %d • القدرات: %d"):format(#SW, #EM, #AB))
    note("كشف", (#SW + #EM + #AB) .. " عنصر.")
end })

Unlock:CreateButton({ Name = "فتح كل السيوف", Callback = function()
    if not R.sword then resolve() end
    if not R.sword then return note("فشل", "ما لقيت ريموت السيوف.") end
    for i, name in ipairs(SW) do
        fire(R.sword, name)
        if i % 20 == 0 then task.wait(0.2) end
    end
    note("تم", ("جرّبت %d سيف."):format(#SW))
end })

Unlock:CreateButton({ Name = "فتح كل الرقصات", Callback = function()
    if not R.emote then resolve() end
    if not R.emote then return note("فشل", "ما لقيت ريموت الرقصات.") end
    for i, name in ipairs(EM) do
        fire(R.emote, name)
        if i % 20 == 0 then task.wait(0.2) end
    end
    note("تم", ("جرّبت %d رقصة."):format(#EM))
end })

Unlock:CreateButton({ Name = "فتح كل القدرات", Callback = function()
    if not R.ability then resolve() end
    if not R.ability then return note("فشل", "ما لقيت ريموت القدرات.") end
    for i, name in ipairs(AB) do
        fire(R.ability, name)
        if i % 10 == 0 then task.wait(0.2) end
    end
    note("تم", ("جرّبت %d قدرة."):format(#AB))
end })

Unlock:CreateToggle({ Name = "فتح تلقائي كل 8 ثوان", CurrentValue = false, Flag = "au",
    Callback = function(v) CFG.AutoUnlock = v end })

Unlock:CreateInput({ Name = "تجهيز سيف بالاسم", CurrentValue = "", PlaceholderText = "اسم السيف",
    RemoveTextAfterFocusLost = false, Callback = function(v)
        if not R.sword then resolve() end
        if R.sword and v ~= "" then fire(R.sword, v); note("تجهيز", v) end
    end })

Unlock:CreateInput({ Name = "تشغيل رقصة بالاسم", CurrentValue = "", PlaceholderText = "اسم الرقصة",
    RemoveTextAfterFocusLost = false, Callback = function(v)
        if not R.emote then resolve() end
        if R.emote and v ~= "" then fire(R.emote, v); note("رقصة", v) end
    end })

Vis:CreateToggle({ Name = "توهج الكرة", CurrentValue = false, Flag = "be",
    Callback = function(v) CFG.BallESP = v end })
Vis:CreateToggle({ Name = "خط على مسار الكرة", CurrentValue = false, Flag = "le",
    Callback = function(v) CFG.LineESP = v end })
Vis:CreateButton({ Name = "مسح الرؤية", Callback = function()
    for _, o in ipairs(workspace:GetDescendants()) do
        if o.Name == "VH" and (o:IsA("Highlight") or o:IsA("BillboardGui")) then o:Destroy() end
    end
end })

Thm:CreateDropdown({ Name = "الثيم", Options = {"Amethyst","DarkBlue","Green","Material","Ocean","Serenity","Vaporwave","Bloom","Light","Default"},
    CurrentOption = "Amethyst", Callback = function(o) pcall(function() Rayfield:ChangeTheme(o) end) end })

Diag:CreateButton({ Name = "كشف الريموتات", Callback = function()
    local out = {}
    for _, o in ipairs(RS:GetDescendants()) do
        if (o:IsA("RemoteEvent") or o:IsA("RemoteFunction")) and (o.Name:lower():find("equip") or o.Name:lower():find("emote") or o.Name:lower():find("sword")) then
            table.insert(out, o:GetFullName())
        end
    end
    print("=== ريموتات ===")
    print(#out > 0 and table.concat(out, "\n") or "ما لقيت")
    note("تم", #out .. " نتيجة في F9.")
end })

Diag:CreateButton({ Name = "إعادة ربط الريموتات", Callback = function()
    note("ربط", resolve() and "تم الربط ✔" or "فشل — افتح اللعبة كاملة")
end })

-- ============ محرك الصدّ ============
local function timeToArrive(ball, r)
    local rel = ball.Position - r.Position
    local v = ball.AssemblyLinearVelocity
    if v.Magnitude < 5 then return math.huge end
    local closing = -rel:Dot(v.Unit)
    if closing <= 0 then return math.huge end
    return rel.Magnitude / closing
end

local lastBurst, lastAbility = 0, 0

RunService.Heartbeat:Connect(function()
    local r = root(); if not r then return end
    local f = workspace:FindFirstChild("Balls"); if not f then return end

    local best, bestT = nil, math.huge
    for _, b in ipairs(f:GetChildren()) do
        if b:IsA("BasePart") then
            if CFG.BallESP and not b:FindFirstChild("VH") then
                local h = Instance.new("Highlight")
                h.Name = "VH"; h.FillColor = Color3.fromRGB(255,60,80); h.Parent = b
            end
            local t = timeToArrive(b, r)
            if t < bestT then best, bestT = b, t end
        end
    end
    if not best then return end

    local v = best.AssemblyLinearVelocity
    local dirOk = v.Magnitude > 0 and (r.Position - best.Position).Unit:Dot(v.Unit) >= CFG.Dot
    local targetOk = (not CFG.OnlyMe) or dirOk

    if CFG.Parry and targetOk and bestT <= (CFG.TTA + CFG.PingOff) and tick() - lastBurst > 0.14 then
        lastBurst = tick()
        local spam, gap = CFG.Spam, CFG.SpamGap
        task.spawn(function()
            for _ = 1, spam do
                if ParryRemote then pcall(function() ParryRemote:FireServer() end) end
                task.wait(gap)
            end
        end)
    end

    if CFG.Ability and bestT <= CFG.AbilityTTA and tick() - lastAbility > 0.6 then
        lastAbility = tick()
        if not R.abilityBtn then resolve() end
        if R.abilityBtn then pcall(function() R.abilityBtn:FireServer() end) end
    end
end)

-- خط المسار
local lines = {}
RunService.RenderStepped:Connect(function()
    if not CFG.LineESP then
        for b, l in pairs(lines) do pcall(function() l:Remove() end) end
        table.clear(lines)
        return
    end
    local f = workspace:FindFirstChild("Balls"); if not f then return end
    local r = root()
    for _, b in ipairs(f:GetChildren()) do
        if b:IsA("BasePart") and not lines[b] and Drawing then
            local ok, l = pcall(function()
                local d = Drawing.new("Line")
                d.Thickness = 2; d.Color = Color3.fromRGB(255,80,100); d.Transparency = 1
                return d
            end)
            if ok then lines[b] = l end
        end
    end
    for b, l in pairs(lines) do
        if b.Parent and r then
            l.From = b.Position; l.To = r.Position; l.Visible = true
        else
            pcall(function() l:Remove() end)
            lines[b] = nil
        end
    end
end)

-- فتح تلقائي
task.spawn(function()
    while true do
        task.wait(8)
        if CFG.AutoUnlock then
            if not R.sword then resolve() end
            table.clear(SW); table.clear(SWs)
            collect({"sword","blade"}, SW, SWs)
            for i, name in ipairs(SW) do
                fire(R.sword, name)
                if i % 25 == 0 then task.wait(0.2) end
            end
        end
    end
end)

resolve()
note("Venice Hub", "كشف الكتالوج أول، بعدها أزرار الفتح. للصدّ: ابدأ 0.18 و3 ضغطات.")
