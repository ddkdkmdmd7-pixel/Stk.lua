-- ================================================
-- STK ADVANCED SCRIPT | Rayfield Style UI v2
-- Delta Executor Compatible | Mobil Fix
-- ================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player.PlayerGui

local function getChar() return player.Character end
local function getRoot()
    local c = getChar()
    return c and c:FindFirstChild("HumanoidRootPart")
end
local function getHum()
    local c = getChar()
    return c and c:FindFirstChild("Humanoid")
end

-- Ayarlar
local S = {
    KillAll      = false,
    AutoRevive   = false,
    WalkSpeed    = 16,
    GodMode      = false,
    CoinFarm     = false,
    AutoKillFarm = false,
    TpKiller     = false,
    TpDowned     = false,
    TpChest      = false,
    KillerESP    = false,
    DownedESP    = false,
    InnocentESP  = false,
    AllESP       = false,
    AntiAFK      = true,
}

-- Yardımcılar
local function isKiller(p)
    local c = p and p.Character
    if not c then return false end
    if p.Team and tostring(p.Team.Name):lower():find("killer") then return true end
    for _, v in pairs(c:GetChildren()) do
        if v:IsA("Tool") then return true end
    end
    return false
end
local function isDowned(p)
    local c = p and p.Character
    if not c then return false end
    local h = c:FindFirstChild("Humanoid")
    return h and h.Health > 0 and h.Health < h.MaxHealth * 0.35
end

-- ESP
task.spawn(function()
    while true do
        task.wait(0.3)
        for _, p in pairs(Players:GetPlayers()) do
            if p == player then continue end
            local c = p.Character
            if not c then continue end
            local root = c:FindFirstChild("HumanoidRootPart")
            local hum  = c:FindFirstChild("Humanoid")
            if not root or not hum or hum.Health <= 0 then continue end

            local showKiller   = S.KillerESP   and isKiller(p)
            local showDowned   = S.DownedESP   and isDowned(p)
            local showInnocent = S.InnocentESP and not isKiller(p) and not isDowned(p)
            local showAll      = S.AllESP

            local show = showKiller or showDowned or showInnocent or showAll
            local color = Color3.fromRGB(80,160,255)
            local tag   = "👤"
            if isKiller(p)  then color = Color3.fromRGB(255,50,50);  tag = "🔪" end
            if isDowned(p)  then color = Color3.fromRGB(255,220,0);  tag = "💀" end

            -- Temizle
            if not show then
                local hl = c:FindFirstChild("STK_HL")
                local bb = root:FindFirstChild("STK_BB")
                if hl then hl:Destroy() end
                if bb then bb:Destroy() end
                continue
            end

            -- Highlight
            if not c:FindFirstChild("STK_HL") then
                local hl = Instance.new("SelectionBox")
                hl.Name = "STK_HL"
                hl.Color3 = color
                hl.SurfaceColor3 = color
                hl.SurfaceTransparency = 0.65
                hl.LineThickness = 0.06
                hl.Adornee = c
                hl.Parent = c
            else
                c.STK_HL.Color3 = color
                c.STK_HL.SurfaceColor3 = color
            end

            -- Billboard
            if not root:FindFirstChild("STK_BB") then
                local bb = Instance.new("BillboardGui")
                bb.Name = "STK_BB"
                bb.Size = UDim2.new(0,130,0,40)
                bb.StudsOffset = Vector3.new(0,3,0)
                bb.AlwaysOnTop = true
                bb.Parent = root
                local nl = Instance.new("TextLabel")
                nl.Name = "NL"
                nl.Size = UDim2.new(1,0,0.6,0)
                nl.BackgroundTransparency = 1
                nl.TextColor3 = color
                nl.TextScaled = true
                nl.Font = Enum.Font.GothamBold
                nl.Text = tag.." "..p.Name
                nl.Parent = bb
                local hl2 = Instance.new("TextLabel")
                hl2.Name = "HL"
                hl2.Size = UDim2.new(1,0,0.4,0)
                hl2.Position = UDim2.new(0,0,0.6,0)
                hl2.BackgroundTransparency = 1
                hl2.TextColor3 = Color3.fromRGB(220,220,220)
                hl2.TextScaled = true
                hl2.Font = Enum.Font.Gotham
                hl2.Text = "❤️ "..math.floor(hum.Health)
                hl2.Parent = bb
            else
                local bb = root.STK_BB
                bb.NL.TextColor3 = color
                bb.NL.Text = tag.." "..p.Name
                bb.HL.Text = "❤️ "..math.floor(hum.Health)
            end
        end
    end
end)

-- Kill All
task.spawn(function()
    while true do task.wait(0.15)
        if not S.KillAll then continue end
        local root = getRoot() if not root then continue end
        for _, p in pairs(Players:GetPlayers()) do
            if p == player then continue end
            local c = p.Character if not c then continue end
            local pr = c:FindFirstChild("HumanoidRootPart")
            local ph = c:FindFirstChild("Humanoid")
            if pr and ph and ph.Health > 0 then
                root.CFrame = CFrame.new(pr.Position + Vector3.new(0,0,1.5))
                local tool = getChar() and getChar():FindFirstChildWhichIsA("Tool")
                if tool then
                    local rem = tool:FindFirstChildWhichIsA("RemoteEvent")
                    if rem then pcall(function() rem:FireServer(pr) end) end
                end
                task.wait(0.1)
            end
        end
    end
end)

-- Auto Revive
task.spawn(function()
    while true do task.wait(0.4)
        if not S.AutoRevive then continue end
        local root = getRoot() if not root then continue end
        for _, p in pairs(Players:GetPlayers()) do
            if p == player then continue end
            local c = p.Character if not c then continue end
            local pr = c:FindFirstChild("HumanoidRootPart")
            local ph = c:FindFirstChild("Humanoid")
            if pr and ph and ph.Health > 0 and ph.Health < ph.MaxHealth * 0.4 then
                root.CFrame = CFrame.new(pr.Position + Vector3.new(1.5,0,0))
                local prompt = c:FindFirstChildWhichIsA("ProximityPrompt", true)
                if prompt then pcall(function() fireproximityprompt(prompt) end) end
                task.wait(0.3)
            end
        end
    end
end)

-- WalkSpeed & GodMode
RunService.RenderStepped:Connect(function()
    local h = getHum()
    if h then
        h.WalkSpeed = S.WalkSpeed
        if S.GodMode then h.Health = h.MaxHealth end
    end
end)

-- Coin Farm
task.spawn(function()
    while true do task.wait(0.1)
        if not S.CoinFarm then continue end
        local root = getRoot() if not root then continue end
        for _, obj in pairs(Workspace:GetDescendants()) do
            if not S.CoinFarm then break end
            local n = obj.Name:lower()
            if obj:IsA("BasePart") and (n:find("coin") or n:find("cash") or n:find("money") or n:find("gem") or n:find("loot")) then
                root.CFrame = CFrame.new(obj.Position)
                task.wait(0.05)
            end
        end
    end
end)

-- Auto Kill Farm
task.spawn(function()
    while true do task.wait(0.15)
        if not S.AutoKillFarm then continue end
        local root = getRoot() if not root then continue end
        for _, p in pairs(Players:GetPlayers()) do
            if p == player then continue end
            local c = p.Character if not c then continue end
            local pr = c:FindFirstChild("HumanoidRootPart")
            local ph = c:FindFirstChild("Humanoid")
            if pr and ph and ph.Health > 0 then
                root.CFrame = CFrame.new(pr.Position + Vector3.new(0,0,1.5))
                local tool = getChar() and getChar():FindFirstChildWhichIsA("Tool")
                if tool then
                    local rem = tool:FindFirstChildWhichIsA("RemoteEvent")
                    if rem then pcall(function() rem:FireServer(pr) end) end
                end
                task.wait(0.1)
            end
        end
    end
end)

-- Teleport
task.spawn(function()
    while true do task.wait(0.3)
        local root = getRoot() if not root then continue end
        if S.TpKiller then
            for _, p in pairs(Players:GetPlayers()) do
                if isKiller(p) and p.Character then
                    local r = p.Character:FindFirstChild("HumanoidRootPart")
                    if r then root.CFrame = CFrame.new(r.Position + Vector3.new(3,0,0)) end
                end
            end
        end
        if S.TpDowned then
            for _, p in pairs(Players:GetPlayers()) do
                if isDowned(p) and p.Character then
                    local r = p.Character:FindFirstChild("HumanoidRootPart")
                    if r then root.CFrame = CFrame.new(r.Position + Vector3.new(2,0,0)) end
                end
            end
        end
        if S.TpChest then
            for _, obj in pairs(Workspace:GetDescendants()) do
                local n = obj.Name:lower()
                if obj:IsA("BasePart") and (n:find("chest") or n:find("crate") or n:find("box")) then
                    root.CFrame = CFrame.new(obj.Position + Vector3.new(0,3,0))
                    S.TpChest = false
                    break
                end
            end
        end
    end
end)

-- Anti AFK
task.spawn(function()
    while true do task.wait(55)
        if not S.AntiAFK then continue end
        pcall(function()
            local vu = game:GetService("VirtualUser")
            vu:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
            task.wait(0.1)
            vu:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
        end)
    end
end)

-- ================================================
-- GUI
-- ================================================
-- Eski GUI varsa temizle
local old = playerGui:FindFirstChild("STK_Rayfield")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "STK_Rayfield"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 999
gui.IgnoreGuiInset = true
gui.Parent = playerGui

-- Renkler
local BG    = Color3.fromRGB(18,18,28)
local SIDE  = Color3.fromRGB(28,28,45)
local ACC   = Color3.fromRGB(110,90,255)
local TEXT  = Color3.fromRGB(240,240,255)
local SUB   = Color3.fromRGB(155,155,185)
local ON    = Color3.fromRGB(80,220,130)
local OFF   = Color3.fromRGB(70,70,95)
local PANEL = Color3.fromRGB(32,32,50)

-- Ana pencere
local win = Instance.new("Frame")
win.Size = UDim2.new(0,540,0,360)
win.Position = UDim2.new(0.5,-270,0.5,-180)
win.BackgroundColor3 = BG
win.BorderSizePixel = 0
win.Active = true
win.Parent = gui
Instance.new("UICorner",win).CornerRadius = UDim.new(0,14)

-- Başlık
local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.Size = UDim2.new(1,0,0,44)
topBar.BackgroundColor3 = SIDE
topBar.BorderSizePixel = 0
topBar.ZIndex = 5
topBar.Parent = win
Instance.new("UICorner",topBar).CornerRadius = UDim.new(0,14)

-- Alt fix (başlık köşe)
local topFix = Instance.new("Frame")
topFix.Size = UDim2.new(1,0,0,14)
topFix.Position = UDim2.new(0,0,1,-14)
topFix.BackgroundColor3 = SIDE
topFix.BorderSizePixel = 0
topFix.ZIndex = 5
topFix.Parent = topBar

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(0,220,1,0)
titleLbl.Position = UDim2.new(0,14,0,0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "🔪  STK Script"
titleLbl.TextColor3 = TEXT
titleLbl.TextSize = 16
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.ZIndex = 6
titleLbl.Parent = topBar

-- Minimize
local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0,28,0,28)
minBtn.Position = UDim2.new(1,-68,0.5,-14)
minBtn.BackgroundColor3 = Color3.fromRGB(55,55,85)
minBtn.Text = "−"
minBtn.TextColor3 = TEXT
minBtn.TextSize = 18
minBtn.Font = Enum.Font.GothamBold
minBtn.BorderSizePixel = 0
minBtn.ZIndex = 7
minBtn.Parent = topBar
Instance.new("UICorner",minBtn).CornerRadius = UDim.new(0,8)

-- Kapat
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0,28,0,28)
closeBtn.Position = UDim2.new(1,-34,0.5,-14)
closeBtn.BackgroundColor3 = Color3.fromRGB(200,50,60)
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(255,255,255)
closeBtn.TextSize = 14
closeBtn.Font = Enum.Font.GothamBold
closeBtn.BorderSizePixel = 0
closeBtn.ZIndex = 7
closeBtn.Parent = topBar
Instance.new("UICorner",closeBtn).CornerRadius = UDim.new(0,8)

-- Sürükleme
local drag, dragSt, dragPos = false, nil, nil
topBar.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        drag = true; dragSt = i.Position; dragPos = win.Position
    end
end)
UserInputService.InputChanged:Connect(function(i)
    if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - dragSt
        win.Position = UDim2.new(dragPos.X.Scale, dragPos.X.Offset+d.X, dragPos.Y.Scale, dragPos.Y.Offset+d.Y)
    end
end)
UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end
end)

-- Minimize/Kapat
local minimized = false
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    win.Size = minimized and UDim2.new(0,540,0,44) or UDim2.new(0,540,0,360)
    minBtn.Text = minimized and "+" or "−"
end)

-- Mini bar (kapatınca görünür)
local miniBar = Instance.new("Frame")
miniBar.Size = UDim2.new(0,110,0,32)
miniBar.Position = UDim2.new(0.5,-55,0.9,-16)
miniBar.BackgroundColor3 = Color3.fromRGB(25,25,40)
miniBar.BackgroundTransparency = 0.25
miniBar.BorderSizePixel = 0
miniBar.Visible = false
miniBar.Active = true
miniBar.ZIndex = 10
miniBar.Parent = gui
Instance.new("UICorner",miniBar).CornerRadius = UDim.new(0,10)

local miniLbl = Instance.new("TextLabel")
miniLbl.Size = UDim2.new(1,0,1,0)
miniLbl.BackgroundTransparency = 1
miniLbl.Text = "Rayfield"
miniLbl.TextColor3 = Color3.fromRGB(170,170,200)
miniLbl.TextSize = 14
miniLbl.Font = Enum.Font.GothamBold
miniLbl.ZIndex = 11
miniLbl.Parent = miniBar

closeBtn.MouseButton1Click:Connect(function()
    win.Visible = false; miniBar.Visible = true
end)
miniBar.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        win.Visible = true; miniBar.Visible = false
    end
end)

-- Mini bar sürükleme
local md, ms, mp = false, nil, nil
miniBar.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        md=true; ms=i.Position; mp=miniBar.Position
    end
end)
UserInputService.InputChanged:Connect(function(i)
    if md and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - ms
        miniBar.Position = UDim2.new(mp.X.Scale,mp.X.Offset+d.X,mp.Y.Scale,mp.Y.Offset+d.Y)
    end
end)
UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then md=false end
end)

-- ── Sol Sidebar ──
local sidebar = Instance.new("Frame")
sidebar.Name = "Sidebar"
sidebar.Size = UDim2.new(0,120,1,-44)
sidebar.Position = UDim2.new(0,0,0,44)
sidebar.BackgroundColor3 = SIDE
sidebar.BorderSizePixel = 0
sidebar.ZIndex = 2
sidebar.Parent = win

local sbCorner = Instance.new("UICorner")
sbCorner.CornerRadius = UDim.new(0,14)
sbCorner.Parent = sidebar

-- Sidebar sağ fix
local sbFix = Instance.new("Frame")
sbFix.Size = UDim2.new(0,14,1,0)
sbFix.Position = UDim2.new(1,-14,0,0)
sbFix.BackgroundColor3 = SIDE
sbFix.BorderSizePixel = 0
sbFix.ZIndex = 2
sbFix.Parent = sidebar

-- ── İçerik alanı ──
local content = Instance.new("Frame")
content.Name = "Content"
content.Size = UDim2.new(1,-120,1,-44)
content.Position = UDim2.new(0,120,0,44)
content.BackgroundTransparency = 1
content.BorderSizePixel = 0
content.ClipsDescendants = true
content.ZIndex = 2
content.Parent = win

-- ── Tab sistemi ──
local tabDefs = {
    {key="home",  label="🏠 Ana Sayfa"},
    {key="farm",  label="💰 Auto Farm"},
    {key="tp",    label="⚡ Teleport"},
    {key="esp",   label="👁️ ESP"},
    {key="misc",  label="⚙️ Çeşitli"},
}

local tabBtns  = {}
local tabPages2 = {}
local activeKey = nil

-- Sayfa oluştur
for _, td in ipairs(tabDefs) do
    local page = Instance.new("ScrollingFrame")
    page.Name = td.key
    page.Size = UDim2.new(1,0,1,0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = ACC
    page.CanvasSize = UDim2.new(0,0,0,0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.ZIndex = 3
    page.Parent = content

    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0,8)
    layout.Parent = page

    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0,10)
    pad.PaddingLeft = UDim.new(0,10)
    pad.PaddingRight = UDim.new(0,10)
    pad.PaddingBottom = UDim.new(0,10)
    pad.Parent = page

    tabPages2[td.key] = page
end

-- Tab buton layout
local sbLayout = Instance.new("UIListLayout")
sbLayout.SortOrder = Enum.SortOrder.LayoutOrder
sbLayout.Padding = UDim.new(0,4)
sbLayout.Parent = sidebar

local sbPad = Instance.new("UIPadding")
sbPad.PaddingTop = UDim.new(0,10)
sbPad.PaddingLeft = UDim.new(0,7)
sbPad.PaddingRight = UDim.new(0,7)
sbPad.Parent = sidebar

local function switchTab(key)
    for k, pg in pairs(tabPages2) do pg.Visible = k == key end
    for k, data in pairs(tabBtns) do
        data.frame.BackgroundTransparency = k == key and 0 or 1
        data.frame.BackgroundColor3 = k == key and ACC or SIDE
        data.lbl.TextColor3 = k == key and TEXT or SUB
    end
    activeKey = key
end

for i, td in ipairs(tabDefs) do
    local btnFrame = Instance.new("Frame")
    btnFrame.Size = UDim2.new(1,0,0,40)
    btnFrame.BackgroundColor3 = SIDE
    btnFrame.BackgroundTransparency = 1
    btnFrame.BorderSizePixel = 0
    btnFrame.LayoutOrder = i
    btnFrame.ZIndex = 3
    btnFrame.Parent = sidebar
    Instance.new("UICorner",btnFrame).CornerRadius = UDim.new(0,10)

    local lbl2 = Instance.new("TextLabel")
    lbl2.Size = UDim2.new(1,-8,1,0)
    lbl2.Position = UDim2.new(0,6,0,0)
    lbl2.BackgroundTransparency = 1
    lbl2.Text = td.label
    lbl2.TextColor3 = SUB
    lbl2.TextSize = 12
    lbl2.Font = Enum.Font.GothamBold
    lbl2.TextXAlignment = Enum.TextXAlignment.Left
    lbl2.TextWrapped = true
    lbl2.ZIndex = 4
    lbl2.Parent = btnFrame

    local clickBtn = Instance.new("TextButton")
    clickBtn.Size = UDim2.new(1,0,1,0)
    clickBtn.BackgroundTransparency = 1
    clickBtn.Text = ""
    clickBtn.ZIndex = 5
    clickBtn.Parent = btnFrame

    tabBtns[td.key] = {frame=btnFrame, lbl=lbl2}

    local capturedKey = td.key
    clickBtn.MouseButton1Click:Connect(function()
        switchTab(capturedKey)
    end)
end

-- ── Element oluşturucular ──
local function mkToggle(parent, label, setting, order)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1,0,0,50)
    f.BackgroundColor3 = PANEL
    f.BorderSizePixel = 0
    f.LayoutOrder = order or 99
    f.ZIndex = 4
    f.Parent = parent
    Instance.new("UICorner",f).CornerRadius = UDim.new(0,10)

    local lbl3 = Instance.new("TextLabel")
    lbl3.Size = UDim2.new(0.65,0,1,0)
    lbl3
