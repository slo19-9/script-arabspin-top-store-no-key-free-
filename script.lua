if game.PlaceId~=13772394625 then return warn("Blade Ball only") end
local P,RS,R,U=game:GetService("Players"),game:GetService("ReplicatedStorage"),game:GetService("RunService"),game:GetService("UserInputService")
local lp=P.LocalPlayer
local rem=RS:WaitForChild("Remotes",10)
local parry=rem and rem:WaitForChild("ParryButtonPress",10)
local C={p=false,t=0.18,o=0.02,d=0.55,s=3,g=0.03,me=true,ab=false,esp=false,ln=false}
local SW,SWs,EM,EMs,AB,ABs={},{},{},{},{},{}
local R2={}
local acc=Color3.fromRGB(160,90,255)
local function mk(c,pr,pa) local o=Instance.new(c) for k,v in pairs(pr) do o[k]=v end o.Parent=pa return o end
local function cr(o,r) mk("UICorner",{CornerRadius=UDim.new(0,r)},o) end
local function fr(pats,ex) for _,o in ipairs(RS:GetDescendants()) do if o:IsA("RemoteEvent") or o:IsA("RemoteFunction") then local n=o.Name:lower() local sk=false if ex then for _,e in ipairs(ex) do if n:find(e) then sk=true break end end end if not sk then for _,x in ipairs(pats) do if n:find(x) then return o end end end end end
local function res() R2.sw=fr({"equipsword","swordskin"},{"abilitybutton"}) R2.em=fr({"emote","dance"},{"abilitybutton"}) R2.ab=fr({"equipabilit"},{"abilitybutton"}) R2.bt=fr({"abilitybutton"}) end
local function col(pats,arr,seen) for _,o in ipairs(RS:GetDescendants()) do if o:IsA("Folder") then local n=o.Name:lower() for _,x in ipairs(pats) do if n:find(x) then for _,c in ipairs(o:GetChildren()) do if #arr<600 and not seen[c.Name] then seen[c.Name]=true arr[#arr+1]=c.Name end end break end end end end end
local function fire(r,...) if not r then return end local ok=pcall(function() r:FireServer(...) end) if not ok then pcall(function() r:InvokeServer(...) end) end end
local function rt() local c=lp.Character return c and c:FindFirstChild("HumanoidRootPart") end
local h=(gethui and gethui())or lp:WaitForChild("PlayerGui")
local sg=mk("ScreenGui",{Name="VH",ResetOnSpawn=false,IgnoreGuiInset=true},h)
local m=mk("Frame",{Size=UDim2.new(0,300,0,400),Position=UDim2.new(0,60,0,100),BackgroundColor3=Color3.fromRGB(18,16,26)},sg) cr(m,10)
local bar=mk("Frame",{Size=UDim2.new(1,0,0,30),BackgroundColor3=Color3.fromRGB(28,25,40)},m) cr(bar,10)
mk("TextLabel",{Text="VENICE HUB",Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,Font=Enum.Font.GothamBlack,TextSize=13,TextColor3=Color3.new(1,1,1)},bar)
local body=mk("Frame",{Size=UDim2.new(1,-16,1,-42),Position=UDim2.new(0,8,0,36),BackgroundTransparency=1},m)
local list=mk("ScrollingFrame",{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,ScrollBarThickness=3,CanvasSize=UDim2.new()},body)
list.AutomaticCanvasSize=Enum.AutomaticSize.Y
local y=0
local function row(hh) local f2=mk("Frame",{Size=UDim2.new(1,-6,0,hh),Position=UDim2.new(0,0,0,y),BackgroundColor3=Color3.fromRGB(30,27,42)},list) cr(f2,6) y=y+hh+4 return f2 end
local function lbl(t) local l=mk("TextLabel",{Text=t,Size=UDim2.new(1,-6,0,18),Position=UDim2.new(0,0,0,y),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=11,TextColor3=acc,TextXAlignment=Enum.TextXAlignment.Left},list) y=y+22 return l end
local function tog(t,dv,cb) local f2=row(30) mk("TextLabel",{Text=t,Size=UDim2.new(1,-50,1,0),Position=UDim2.new(0,8,0,0),BackgroundTransparency=1,Font=Enum.Font.Gotham,TextSize=12,TextColor3=Color3.new(1,1,1),TextXAlignment=Enum.TextXAlignment.Left},f2) local b=mk("TextButton",{Text="",Size=UDim2.new(0,36,0,18),Position=UDim2.new(1,-44,0,6),BackgroundColor3=dv and acc or Color3.fromRGB(50,46,62)},f2) cr(b,9) local on=dv b.Activated:Connect(function() on=not on b.BackgroundColor3=on and acc or Color3.fromRGB(50,46,62) cb(on) end) end
local function sld(t,mn,mx,ic,dv,cb) local f2=row(38) mk("TextLabel",{Text=t,Size=UDim2.new(1,-60,0,16),Position=UDim2.new(0,8,0,2),BackgroundTransparency=1,Font=Enum.Font.Gotham,TextSize=11,TextColor3=Color3.new(1,1,1)},f2) local tr=mk("Frame",{Size=UDim2.new(1,-16,0,6),Position=UDim2.new(0,8,0,26),BackgroundColor3=Color3.fromRGB(48,44,60)},f2) cr(tr,3) local fl=mk("Frame",{Size=UDim2.new((dv-mn)/(mx-mn),0,1
