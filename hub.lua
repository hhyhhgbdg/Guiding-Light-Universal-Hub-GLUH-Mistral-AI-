--=============================================================
--   UNIVERSAL HUB UI (5.71 BETA) • MOON & SPACE THEME
--   Arceus X Neo Safe • Lua 5.1 Compatible • No +=
--   Fixes: notify scope, touch sizes, UseJumpPower,
--          resizeState reset, help overlay close, versionStr
--=============================================================

if _G.HubUILoaded then
    pcall(function() _G.HubUIGui:Destroy() end)
end
_G.HubUILoaded = true

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer
local playerGui = LP:WaitForChild("PlayerGui")

local tWait  = (task and task.wait) or wait
local tSpawn = (task and task.spawn) or spawn
local tDelay = (task and task.delay) or delay

local CONFIG = { Animations = true }

local uiBoost = 1
if UIS.TouchEnabled and not UIS.MouseEnabled then
    uiBoost = 1.25
end

--=== ДАННЫЕ ХАБА ===========================================
local HUB = {
    Name    = "UNIVERSAL HUB",
    Version = "5.71 BETA",
    Author  = "@Doors_Guiding_Light",
    Credits = "Vibe Code (Mistral AI) • Qwen AI • Deepseek AI",
    Desc    = "Неоновый универсальный хаб."
}

--=== ЦВЕТА / ИКОНКА ========================================
local ICON_ID   = "rbxassetid://0"
local ICON_FILE = "hub_moon.png"

local COLORS = {
    BgDark   = Color3.fromRGB(3, 7, 20),
    BgLight  = Color3.fromRGB(7, 15, 38),
    Sidebar  = Color3.fromRGB(6, 12, 30),
    Panel    = Color3.fromRGB(10, 18, 38),
    Glass    = Color3.fromRGB(20, 32, 58),
    Accent   = Color3.fromRGB(120, 210, 245),
    Text     = Color3.fromRGB(235, 245, 255),
    TextDim  = Color3.fromRGB(120, 140, 165),
    Close    = Color3.fromRGB(255, 70, 90),
    Good     = Color3.fromRGB(80, 230, 160),
    Warn     = Color3.fromRGB(255, 200, 90),
    TG       = Color3.fromRGB(0, 170, 230)
}

local MOON = {
    Space = Color3.fromRGB(5, 9, 22),
    Core  = Color3.fromRGB(238, 250, 255),
    Glow  = Color3.fromRGB(120, 210, 245),
    Earth = Color3.fromRGB(28, 110, 135)
}

local function resolveIcon()
    local ok, res = pcall(function()
        local getter = getcustomasset or getsynasset
        if type(getter) == "function" and type(isfile) == "function" and isfile(ICON_FILE) then
            return getter(ICON_FILE)
        end
        return nil
    end)
    if ok and type(res) == "string" and res ~= "" then return res end
    if type(ICON_ID) == "string" and ICON_ID ~= "" and not ICON_ID:match("://0$") then
        return ICON_ID
    end
    return nil
end
local ICON = resolveIcon()

local function makeMoon(parent, px, pos, z)
    z = z or 3
    if ICON then
        local img = Instance.new("ImageLabel")
        img.Size = UDim2.fromOffset(px, px)
        img.Position = pos
        img.BackgroundTransparency = 1
        img.Image = ICON
        img.ScaleType = Enum.ScaleType.Fit
        img.Active = false
        img.ZIndex = z
        img.Parent = parent
        return img
    end
    local tile = Instance.new("Frame")
    tile.Size = UDim2.fromOffset(px, px)
    tile.Position = pos
    tile.BackgroundColor3 = MOON.Space
    tile.BorderSizePixel = 0
    tile.Active = false
    tile.ZIndex = z
    tile.Parent = parent
    local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(0, math.floor(px * 0.28)); tc.Parent = tile
    local ts = Instance.new("UIStroke"); ts.Color = MOON.Glow; ts.Thickness = 1; ts.Transparency = 0.6; ts.Parent = tile
    local function circle(s, x, y, color, trans, layer)
        local f = Instance.new("Frame")
        f.Size = UDim2.fromScale(s, s)
        f.Position = UDim2.fromScale(x, y)
        f.BackgroundColor3 = color
        f.BackgroundTransparency = trans
        f.BorderSizePixel = 0
        f.Active = false
        f.ZIndex = z + layer
        f.Parent = tile
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = f
        return f
    end
    circle(0.70, 0.13, 0.15, MOON.Core, 0, 1)
    circle(0.66, 0.30, 0.09, MOON.Space, 0, 2)
    circle(0.70, 0.13, 0.15, MOON.Earth, 0.86, 3)
    circle(0.88, 0.04, 0.06, MOON.Glow, 0.90, 4)
    circle(1.00, -0.02, 0.00, MOON.Glow, 0.95, 5)
    circle(0.05, 0.84, 0.20, MOON.Core, 0.35, 6)
    circle(0.04, 0.78, 0.86, MOON.Core, 0.55, 6)
    return tile
end

--=== УТИЛИТЫ ЭКЗЕКУТОРА ====================================
local function tryCopy(str)
    pcall(function() setclipboard(str) end)
end

local injectorName = "Unknown"
pcall(function() injectorName = identifyexecutor() or "Unknown" end)

local versionStr = "?"
pcall(function() versionStr = getexecutorversion and tostring(getexecutorversion()) or "N/A" end)

local checks = {
    { name = "writefile / readfile", func = function() return writefile and readfile end },
    { name = "setclipboard",         func = function() return setclipboard end },
    { name = "getcustomasset",       func = function() return getcustomasset or getsynasset end },
    { name = "request / http",       func = function() return request or http_request end },
    { name = "queue_on_teleport",    func = function() return queue_on_teleport end },
    { name = "touch events",         func = function() return UIS.TouchEnabled end },
}

--=== ГЛАВНОЕ ОКНО ==========================================
local gui = Instance.new("ScreenGui")
gui.Name = "UniversalHubUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 999
gui.Parent = playerGui
_G.HubUIGui = gui

pcall(function()
    gui.Destroying:Connect(function()
        _G.HubUILoaded = false
        _G.HubUIGui = nil
    end)
end)

local mainFrame = Instance.new("Frame")
mainFrame.Name = "Main"
mainFrame.Size = UDim2.new(0, 480, 0, 300)
mainFrame.Position = UDim2.new(0.5, -240, 0.5, -150)
mainFrame.BackgroundColor3 = COLORS.BgDark
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Active = true
mainFrame.Visible = false
mainFrame.Parent = gui

local uiScale = Instance.new("UIScale")
uiScale.Scale = uiBoost
uiScale.Parent = mainFrame

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = COLORS.Accent
mainStroke.Thickness = 2
mainStroke.Transparency = 0.3
mainStroke.Parent = mainFrame

local bgGradient = Instance.new("UIGradient")
bgGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, COLORS.BgDark),
    ColorSequenceKeypoint.new(1, COLORS.BgLight)
})
bgGradient.Rotation = 45
bgGradient.Parent = mainFrame

--=== ФОН КОСМОС: ЗВЁЗДЫ + ЛУНА + ПУЗЫРИ ====================
local function makeSpaceDecor(parent)
    local rng = Random.new()

    local function circle(size, x, y, color, trans, z, strokeCol, strokeTrans)
        local f = Instance.new("Frame")
        f.Size = UDim2.fromOffset(size, size)
        f.Position = UDim2.new(x, 0, y, 0)
        f.BackgroundColor3 = color
        f.BackgroundTransparency = trans
        f.BorderSizePixel = 0
        f.Active = false
        f.ZIndex = z
        f.Parent = parent
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = f
        if strokeCol then
            local s = Instance.new("UIStroke")
            s.Color = strokeCol
            s.Thickness = 1
            s.Transparency = strokeTrans or 0.8
            s.Parent = f
        end
        return f
    end

    local starColors = {
        Color3.fromRGB(235, 245, 255),
        MOON.Core,
        MOON.Glow
    }

    for i = 1, 44 do
        local sz = rng:NextInteger(2, 4)
        local star = circle(sz, rng:NextNumber(0.03, 0.97), rng:NextNumber(0.06, 0.96),
            starColors[rng:NextInteger(1, #starColors)], rng:NextNumber(0.25, 0.7), 1)
        if CONFIG.Animations and i % 3 == 0 then
            local tw = TweenService:Create(star,
                TweenInfo.new(rng:NextNumber(0.8, 1.8), Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, true),
                {BackgroundTransparency = 0.9})
            tw:Play()
        end
    end

    for i = 1, 7 do
        circle(rng:NextInteger(18, 46), rng:NextNumber(0.05, 0.9), rng:NextNumber(0.15, 0.85),
            MOON.Glow, 0.97, 1, MOON.Glow, 0.88)
    end

    makeMoon(parent, 96, UDim2.new(1, -130, 0, 70), 1)
end

pcall(function() makeSpaceDecor(mainFrame) end)

--=== ВЕРХНЯЯ ПАНЕЛЬ (MANUAL POSITIONS) ======================
local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.Size = UDim2.new(1, 0, 0, 40)
topBar.BackgroundColor3 = Color3.fromRGB(5, 10, 26)
topBar.BackgroundTransparency = 0.7
topBar.BorderSizePixel = 0
topBar.Active = true
topBar.ZIndex = 2
topBar.Parent = mainFrame

local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 12)
topCorner.Parent = topBar

local logoWrap = Instance.new("Frame")
logoWrap.Size = UDim2.fromOffset(30, 30)
logoWrap.Position = UDim2.new(0, 10, 0, 5)
logoWrap.BackgroundTransparency = 1
logoWrap.ZIndex = 3
logoWrap.Parent = topBar
makeMoon(logoWrap, 30, UDim2.fromOffset(0, 0), 3)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -150, 1, 0)
title.Position = UDim2.new(0, 50, 0, 0)
title.BackgroundTransparency = 1
title.Text = HUB.Name
title.TextColor3 = COLORS.Text
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.TextXAlignment = Enum.TextXAlignment.Left
title.Active = false
title.ZIndex = 3
title.Parent = topBar

local dragHandle = Instance.new("TextButton")
dragHandle.Size = UDim2.new(1, 0, 1, 0)
dragHandle.BackgroundTransparency = 1
dragHandle.BorderSizePixel = 0
dragHandle.Text = ""
dragHandle.AutoButtonColor = false
dragHandle.Active = true
dragHandle.ZIndex = 4
dragHandle.Parent = topBar

-- Кнопки управления окном: отдельный контейнер, закреплён якорем
-- за правый верхний угол окна. При любом размере окна (480/700/full)
-- кнопки не смещаются, отступы между ними постоянные.
local ctrlSize = uiBoost > 1 and 34 or 30

local ctrlWrap = Instance.new("Frame")
ctrlWrap.Name = "WindowControls"
ctrlWrap.AnchorPoint = Vector2.new(1, 0)
ctrlWrap.Position = UDim2.new(1, -8, 0, 3)
ctrlWrap.Size = UDim2.new(0, ctrlSize * 3 + 12, 0, 34)
ctrlWrap.BackgroundTransparency = 1
ctrlWrap.ZIndex = 5
ctrlWrap.Parent = topBar

local cwLayout = Instance.new("UIListLayout")
cwLayout.FillDirection = Enum.FillDirection.Horizontal
cwLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
cwLayout.VerticalAlignment = Enum.VerticalAlignment.Center
cwLayout.Padding = UDim.new(0, 6)
cwLayout.SortOrder = Enum.SortOrder.LayoutOrder
cwLayout.Parent = ctrlWrap

local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.fromOffset(ctrlSize, ctrlSize)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(22, 34, 62)
minimizeBtn.Text = "—"
minimizeBtn.TextColor3 = COLORS.Text
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.TextSize = 16
minimizeBtn.LayoutOrder = 1
minimizeBtn.ZIndex = 5
minimizeBtn.Parent = ctrlWrap
local mnc = Instance.new("UICorner"); mnc.CornerRadius = UDim.new(0, 6); mnc.Parent = minimizeBtn

local resizeBtn = Instance.new("TextButton")
resizeBtn.Size = UDim2.fromOffset(ctrlSize, ctrlSize)
resizeBtn.BackgroundColor3 = Color3.fromRGB(22, 34, 62)
resizeBtn.Text = "[ ]"
resizeBtn.TextColor3 = COLORS.Text
resizeBtn.Font = Enum.Font.GothamBold
resizeBtn.TextSize = 14
resizeBtn.LayoutOrder = 2
resizeBtn.ZIndex = 5
resizeBtn.Parent = ctrlWrap
local rc = Instance.new("UICorner"); rc.CornerRadius = UDim.new(0, 6); rc.Parent = resizeBtn

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(ctrlSize, ctrlSize)
closeBtn.BackgroundColor3 = COLORS.Close
closeBtn.Text = "X"
closeBtn.TextColor3 = COLORS.Text
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.LayoutOrder = 3
closeBtn.ZIndex = 5
closeBtn.Parent = ctrlWrap
local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 6); cc.Parent = closeBtn

--=== САЙДБАР ===============================================
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 130, 1, -40)
sidebar.Position = UDim2.new(0, 0, 0, 40)
sidebar.BackgroundColor3 = COLORS.Sidebar
sidebar.BackgroundTransparency = 0.6
sidebar.BorderSizePixel = 0
sidebar.Parent = mainFrame

local sbLayout = Instance.new("UIListLayout")
sbLayout.Padding = UDim.new(0, 8)
sbLayout.SortOrder = Enum.SortOrder.LayoutOrder
sbLayout.Parent = sidebar

local sbPad = Instance.new("UIPadding")
sbPad.PaddingTop = UDim.new(0, 15)
sbPad.PaddingLeft = UDim.new(0, 10)
sbPad.PaddingRight = UDim.new(0, 10)
sbPad.Parent = sidebar

--=== КОНТЕНТ ===============================================
local contentArea = Instance.new("Frame")
contentArea.Size = UDim2.new(1, -130, 1, -40)
contentArea.Position = UDim2.new(0, 130, 0, 40)
contentArea.BackgroundTransparency = 1
contentArea.Parent = mainFrame

local function createTabContainer()
    local f = Instance.new("ScrollingFrame")
    f.Size = UDim2.new(1, -20, 1, -20)
    f.Position = UDim2.new(0, 10, 0, 10)
    f.BackgroundTransparency = 1
    f.BorderSizePixel = 0
    f.Active = true
    f.ScrollingEnabled = true
    f.ScrollBarThickness = uiBoost > 1 and 6 or 3
    f.ScrollBarImageColor3 = COLORS.Accent
    f.ScrollBarImageTransparency = 0
    f.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
    f.CanvasSize = UDim2.new(0, 0, 0, 0)
    f.AutomaticCanvasSize = Enum.AutomaticSize.Y
    f.ScrollingDirection = Enum.ScrollingDirection.Y
    f.Visible = false
    f.Parent = contentArea
    local l = Instance.new("UIListLayout")
    l.Padding = UDim.new(0, 10)
    l.SortOrder = Enum.SortOrder.LayoutOrder
    l.Parent = f
    local p = Instance.new("UIPadding")
    p.PaddingRight = UDim.new(0, 6)
    p.PaddingBottom = UDim.new(0, 6)
    p.Parent = f
    return f
end

local tabInfo  = createTabContainer()
local tabMain  = createTabContainer()
local tabGames = createTabContainer()

--=== ВКЛАДКИ ===============================================
local tabs = {}
local tabOrder = {}

local function switchTab(name)
    for n, d in pairs(tabs) do
        if n == name then
            d.Frame.Visible = true
            TweenService:Create(d.Button, TweenInfo.new(0.2), {BackgroundColor3 = COLORS.Accent}):Play()
            d.Button.TextColor3 = COLORS.Text
        else
            d.Frame.Visible = false
            TweenService:Create(d.Button, TweenInfo.new(0.2), {BackgroundColor3 = COLORS.Panel}):Play()
            d.Button.TextColor3 = COLORS.TextDim
        end
    end
end

local function createSidebarButton(name, text, icon, frame, order)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 40)
    btn.BackgroundColor3 = COLORS.Panel
    btn.BorderSizePixel = 0
    btn.Text = "  " .. icon .. "  " .. text
    btn.TextColor3 = COLORS.TextDim
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 14
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.AutoButtonColor = false
    btn.LayoutOrder = order
    btn.Parent = sidebar
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = btn
    local s = Instance.new("UIScale"); s.Scale = 1; s.Parent = btn
    tabs[name] = { Button = btn, Frame = frame, Scale = s }
    tabOrder[#tabOrder + 1] = name
    btn.Activated:Connect(function() switchTab(name) end)
end

createSidebarButton("Info",  "Инфо",     "ℹ", tabInfo,  1)
createSidebarButton("Main",  "Основные", "⚙", tabMain,  2)
createSidebarButton("Games", "Игры",     "🎮", tabGames, 3)

--=== ТОСТЫ (вынесено выше: notify должен существовать до вкладок) ===
local toastHolder = Instance.new("Frame")
toastHolder.Size = UDim2.new(0, 280, 0, 0)
toastHolder.AutomaticSize = Enum.AutomaticSize.Y
toastHolder.Position = UDim2.new(0.5, 0, 0, 10)
toastHolder.AnchorPoint = Vector2.new(0.5, 0)
toastHolder.BackgroundTransparency = 1
toastHolder.ZIndex = 60
toastHolder.Parent = gui
local thLayout = Instance.new("UIListLayout")
thLayout.Padding = UDim.new(0, 6)
thLayout.SortOrder = Enum.SortOrder.LayoutOrder
thLayout.Parent = toastHolder

local notify = function(text, kind)
    kind = kind or "info"
    local tone = COLORS[kind] or COLORS.Accent

    -- 4.42: оболочка уведомления растягивается по высоте под ПОЛНЫЙ текст
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 0)
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.BackgroundColor3 = COLORS.Panel
    card.BorderSizePixel = 0
    card.ZIndex = 61
    card.Parent = toastHolder
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = card
    local st = Instance.new("UIStroke"); st.Color = tone; st.Thickness = 1; st.Transparency = 0.4; st.Parent = card
    local s = Instance.new("UIScale"); s.Scale = 0.85; s.Parent = card
    local cp = Instance.new("UIPadding")
    cp.PaddingTop = UDim.new(0, 9)
    cp.PaddingBottom = UDim.new(0, 9)
    cp.PaddingLeft = UDim.new(0, 10)
    cp.PaddingRight = UDim.new(0, 10)
    cp.Parent = card
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 20)
    lbl.AutomaticSize = Enum.AutomaticSize.Y
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = COLORS.Text
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextYAlignment = Enum.TextYAlignment.Top
    lbl.TextWrapped = true
    lbl.ZIndex = 62
    lbl.Parent = card

    if CONFIG.Animations then
        TweenService:Create(s, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
    else
        s.Scale = 1
    end

    tDelay(2.4, function()
        if not card.Parent then return end
        if CONFIG.Animations then
            local t = TweenService:Create(s, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Scale = 0.85})
            t.Completed:Connect(function() card:Destroy() end)
            t:Play()
        else
            card:Destroy()
        end
    end)
end
--=== НАПОЛНЕНИЕ ИНФО (INJECTOR & FPS) ======================
local fpsLbl

local function createAutoCard(parent, order, titleText)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 0)
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.BackgroundColor3 = COLORS.Panel
    card.BackgroundTransparency = 0.55
    card.BorderSizePixel = 0
    card.LayoutOrder = order
    card.Parent = parent

    local uc = Instance.new("UICorner"); uc.CornerRadius = UDim.new(0, 8); uc.Parent = card

    local up = Instance.new("UIPadding")
    up.PaddingTop = UDim.new(0, 10)
    up.PaddingBottom = UDim.new(0, 10)
    up.PaddingLeft = UDim.new(0, 10)
    up.PaddingRight = UDim.new(0, 10)
    up.Parent = card

    local list = Instance.new("UIListLayout")
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Padding = UDim.new(0, 6)
    list.Parent = card

    if titleText then
        local head = Instance.new("TextLabel")
        head.Size = UDim2.new(1, 0, 0, 20)
        head.BackgroundTransparency = 1
        head.Text = titleText
        head.TextColor3 = COLORS.Accent
        head.Font = Enum.Font.GothamBold
        head.TextSize = 12
        head.TextXAlignment = Enum.TextXAlignment.Left
        head.LayoutOrder = 0
        head.Parent = card
    end

    return card, list
end

local function buildInfoTab()
    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 60)
    header.BackgroundTransparency = 1
    header.LayoutOrder = 1
    header.Parent = tabInfo

    makeMoon(header, 44, UDim2.new(0, 0, 0, 8), 1)

    local hTitle = Instance.new("TextLabel")
    hTitle.Size = UDim2.new(1, -60, 0, 24)
    hTitle.Position = UDim2.new(0, 54, 0, 4)
    hTitle.BackgroundTransparency = 1
    hTitle.Text = HUB.Name .. " " .. HUB.Version
    hTitle.TextColor3 = COLORS.Accent
    hTitle.Font = Enum.Font.GothamBlack
    hTitle.TextSize = 20
    hTitle.TextXAlignment = Enum.TextXAlignment.Left
    hTitle.Parent = header

    local hDesc = Instance.new("TextLabel")
    hDesc.Size = UDim2.new(1, -60, 0, 20)
    hDesc.Position = UDim2.new(0, 54, 0, 28)
    hDesc.BackgroundTransparency = 1
    hDesc.Text = HUB.Desc
    hDesc.TextColor3 = COLORS.TextDim
    hDesc.Font = Enum.Font.Gotham
    hDesc.TextSize = 12
    hDesc.TextWrapped = true
    hDesc.TextXAlignment = Enum.TextXAlignment.Left
    hDesc.TextYAlignment = Enum.TextYAlignment.Top
    hDesc.Parent = header

    local injCard = createAutoCard(tabInfo, 2, "ИНЖЕКТОР & АВТОР")

    local nameRow = Instance.new("Frame")
    nameRow.Size = UDim2.new(1, 0, 0, 24)
    nameRow.BackgroundTransparency = 1
    nameRow.LayoutOrder = 1
    nameRow.Parent = injCard

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(0.5, 0, 1, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = "Инжектор:"
    nameLabel.TextColor3 = COLORS.TextDim
    nameLabel.Font = Enum.Font.Gotham
    nameLabel.TextSize = 13
    nameLabel.TextXAlignment = Enum.TextXAlignment.Left
    nameLabel.Parent = nameRow

    local nameVal = Instance.new("TextLabel")
    nameVal.Size = UDim2.new(0.5, 0, 1, 0)
    nameVal.Position = UDim2.new(0.5, 0, 0, 0)
    nameVal.BackgroundTransparency = 1
    nameVal.Text = injectorName
    nameVal.TextColor3 = COLORS.Text
    nameVal.Font = Enum.Font.GothamSemibold
    nameVal.TextSize = 13
    nameVal.TextXAlignment = Enum.TextXAlignment.Right
    nameVal.Parent = nameRow

    local verRow = Instance.new("Frame")
    verRow.Size = UDim2.new(1, 0, 0, 24)
    verRow.BackgroundTransparency = 1
    verRow.LayoutOrder = 2
    verRow.Parent = injCard

    local verLabel = Instance.new("TextLabel")
    verLabel.Size = UDim2.new(0.5, 0, 1, 0)
    verLabel.BackgroundTransparency = 1
    verLabel.Text = "Версия:"
    verLabel.TextColor3 = COLORS.TextDim
    verLabel.Font = Enum.Font.Gotham
    verLabel.TextSize = 13
    verLabel.TextXAlignment = Enum.TextXAlignment.Left
    verLabel.Parent = verRow

    local verVal = Instance.new("TextLabel")
    verVal.Size = UDim2.new(0.5, 0, 1, 0)
    verVal.Position = UDim2.new(0.5, 0, 0, 0)
    verVal.BackgroundTransparency = 1
    verVal.Text = versionStr
    verVal.TextColor3 = COLORS.Text
    verVal.Font = Enum.Font.GothamSemibold
    verVal.TextSize = 13
    verVal.TextXAlignment = Enum.TextXAlignment.Right
    verVal.Parent = verRow

    local authRow = Instance.new("Frame")
    authRow.Size = UDim2.new(1, 0, 0, 24)
    authRow.BackgroundTransparency = 1
    authRow.LayoutOrder = 3
    authRow.Parent = injCard

    local authLabel = Instance.new("TextLabel")
    authLabel.Size = UDim2.new(0.5, 0, 1, 0)
    authLabel.BackgroundTransparency = 1
    authLabel.Text = "Автор:"
    authLabel.TextColor3 = COLORS.TextDim
    authLabel.Font = Enum.Font.Gotham
    authLabel.TextSize = 13
    authLabel.TextXAlignment = Enum.TextXAlignment.Left
    authLabel.Parent = authRow

    local authVal = Instance.new("TextLabel")
    authVal.Size = UDim2.new(0.5, 0, 1, 0)
    authVal.Position = UDim2.new(0.5, 0, 0, 0)
    authVal.BackgroundTransparency = 1
    authVal.Text = HUB.Author
    authVal.TextColor3 = COLORS.TG
    authVal.Font = Enum.Font.GothamSemibold
    authVal.TextSize = 13
    authVal.TextXAlignment = Enum.TextXAlignment.Right
    authVal.Parent = authRow

    local credRow = Instance.new("Frame")
    credRow.Size = UDim2.new(1, 0, 0, 20)
    credRow.BackgroundTransparency = 1
    credRow.LayoutOrder = 4
    credRow.Parent = injCard

    local credLabel = Instance.new("TextLabel")
    credLabel.Size = UDim2.new(1, 0, 1, 0)
    credLabel.BackgroundTransparency = 1
    credLabel.Text = "Code by: " .. HUB.Credits
    credLabel.TextColor3 = COLORS.TextDim
    credLabel.Font = Enum.Font.Gotham
    credLabel.TextSize = 11
    credLabel.TextXAlignment = Enum.TextXAlignment.Right
    credLabel.Parent = credRow

    local sep = Instance.new("Frame")
    sep.Size = UDim2.new(1, 0, 0, 1)
    sep.BackgroundColor3 = Color3.fromRGB(28, 44, 76)
    sep.BorderSizePixel = 0
    sep.LayoutOrder = 5
    sep.Parent = injCard

    local checkHead = Instance.new("TextLabel")
    checkHead.Size = UDim2.new(1, 0, 0, 18)
    checkHead.BackgroundTransparency = 1
    checkHead.Text = "Поддержка функций:"
    checkHead.TextColor3 = COLORS.TextDim
    checkHead.Font = Enum.Font.Gotham
    checkHead.TextSize = 12
    checkHead.TextXAlignment = Enum.TextXAlignment.Left
    checkHead.LayoutOrder = 6
    checkHead.Parent = injCard

    for i, chk in ipairs(checks) do
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 20)
        row.BackgroundTransparency = 1
        row.LayoutOrder = 7 + i
        row.Parent = injCard

        local icon = Instance.new("TextLabel")
        icon.Size = UDim2.new(0, 20, 1, 0)
        icon.BackgroundTransparency = 1
        icon.Text = "●"
        icon.TextColor3 = COLORS.TextDim
        icon.Font = Enum.Font.GothamBold
        icon.TextSize = 16
        icon.TextXAlignment = Enum.TextXAlignment.Left
        icon.Parent = row

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -25, 1, 0)
        label.Position = UDim2.new(0, 25, 0, 0)
        label.BackgroundTransparency = 1
        label.Text = chk.name
        label.TextColor3 = COLORS.Text
        label.Font = Enum.Font.Gotham
        label.TextSize = 13
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = row

        tSpawn(function()
            tWait(i * 0.05)
            local supported = false
            local ok, res = pcall(chk.func)
            if ok and res then supported = true end

            if icon.Parent then
                icon.Text = supported and "✔" or "✖"
                icon.TextColor3 = supported and COLORS.Good or COLORS.Close
            end
        end)
    end

    local fpsCard = createAutoCard(tabInfo, 3, "СИСТЕМНАЯ СТАТИСТИКА")

    fpsLbl = Instance.new("TextLabel")
    fpsLbl.Size = UDim2.new(1, 0, 0, 24)
    fpsLbl.BackgroundTransparency = 1
    fpsLbl.Text = "FPS: --"
    fpsLbl.TextColor3 = COLORS.Text
    fpsLbl.Font = Enum.Font.GothamSemibold
    fpsLbl.TextSize = 14
    fpsLbl.TextXAlignment = Enum.TextXAlignment.Left
    fpsLbl.LayoutOrder = 1
    fpsLbl.Parent = fpsCard

    local linkCard = createAutoCard(tabInfo, 4, "ССЫЛКИ")

    local lr = Instance.new("UIListLayout")
    lr.FillDirection = Enum.FillDirection.Horizontal
    lr.HorizontalAlignment = Enum.HorizontalAlignment.Center
    lr.SortOrder = Enum.SortOrder.LayoutOrder
    lr.Padding = UDim.new(0, 10)
    lr.Parent = linkCard

    local function makeLinkBtn(txt, url, col)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 100, 0, 32)
        b.BackgroundColor3 = col
        b.Text = txt
        b.TextColor3 = COLORS.Text
        b.Font = Enum.Font.GothamBold
        b.TextSize = 12
        b.LayoutOrder = 1
        b.Parent = linkCard
        local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 6); bc.Parent = b
        b.Activated:Connect(function()
            tryCopy(url)
            notify("Скопировано: " .. url)
        end)
    end

    makeLinkBtn("Telegram", HUB.Author, COLORS.TG)

    local logCard = createAutoCard(tabInfo, 5, "CHANGELOG")

    local llbl = Instance.new("TextLabel")
    llbl.Size = UDim2.new(1, 0, 0, 0)
    llbl.AutomaticSize = Enum.AutomaticSize.Y
    llbl.BackgroundTransparency = 1
    llbl.Text = "• 5.71: НОКЛИП 9.0 «ФИНАЛ» — ПОСЛЕДНЯЯ ПОПЫТКА: собрал всё, что реально работало, в один режим: группы коллизий «None» (давало ~20% проходов) + мгновенный рывок 85 (иногда проходил) + МЕЛКИЙ подтягивающий дрейф ТОЛЬКО в момент упора в стену (не постоянный — провалиться нельзя). Просто иди в стену; если не пропустило с первого раза — отойди и зайди снова. Если и это не выйдет — ноклип уходит из хаба по твоему правилу.\n" ..
    "• 5.70: НОКЛИП 8.1 — фикс проваливания: 1) коллизии частей больше НЕ отключаем — пол твёрдый, сквозь стены проводит группа коллизий «None»; 2) дрейф по ПОЛНОМУ вектору камеры — куда смотришь, туда и несёт, вверх/вниз регулируй наклоном камеры; 3) гравитация гасится каждый кадр — не падаешь. Осторожно: Rush и пустота!\n" ..
    "• 5.69: НОКЛИП 8.0 «МАНИПУЛЯЦИЯ» — ты подсказал главное: в Twinkhook это функция АНТИЧИТ-МАНИПУЛЯЦИЯ — скрипт САМ МЕДЛЕННО двигает игрока в направлении КАМЕРЫ сквозь стену (никаких рывков и разгонов!). Теперь так же: 👻 Ноклип ВКЛ → КУДА СМОТРИШЬ, ТУДА И НЕСЁТ (медленно, ~9 стади/с, сквозь стены) + группы коллизий «None» держатся всё время. Остановить — ВЫКЛ тумблер. Осторожно: Rush, ямы и пустота!\n" ..
    "• 5.68: НОКЛИП 7.0 «ПРИЗРАК» — ПОСЛЕДНЯЯ ПОПЫТКА. Твой тест: постоянные 160 = ТП, как у спидхака. В данных Шпиона оставался один неиспользованный след Twinkhook: он меняет ГРУППЫ КОЛЛИЗИЙ частей персонажа (Handle: Default → None, CanCollide деталей → false). Теперь делаем ровно это + рывок 85 (вариант, который иногда проходил). Если и это ТП-шит — ноклип удаляю из хаба совсем, по твоему правилу.\n" ..
    "• 5.67: НОКЛИП 6.0 «ТУРБО» — твой тест показал: плавный разгон стал ХУЖЕ (вообще не пролегает). Смотрю ещё раз данные Шпиона: у Twinkhook скорость 160+ держится ВСЁ ВРЕМЯ, пока идёшь, а не только у стены! Теперь так же: 👻 Ноклип ВКЛ → ИДЁШЬ = ЛЕТИШЬ 160 стади/с (стик рулит в любую сторону, отпустил — остановился). Стены пролетаются между проверками сервера. ОСТОРОЖНО: скорость большая — не врубай у обрывов и ям, за стенами Rush и пустота!\n" ..
    "• 5.66: НОКЛИП 5.0 «РАЗГОН+» — твой тест показал: 85 стади/с хватало НЕ ВСЕГДА (иногда ТП). Теперь разгон ПЛАВНЫЙ, 1-в-1 как у Twinkhook: пока идёшь в стену, скорость растёт каждый кадр до 175 стади/с (у Twinkhook Шпион видел 160-177), а после пролёта инерция держится ещё 0.35 с — тонкая стена гарантированно остаётся между проверками сервера. Пользоваться так же: 👻 Ноклип ВКЛ и просто ИДИ В СТЕНУ.\n" ..
    "• 5.65: НОКЛИП 4.0 «РАЗГОН» — ТРЮК РАСКРЫТ (спасибо Шпиону): Twinkhook не телепортируется и не трогает WalkSpeed — он РАЗГОНЯЕТ персонажа физикой до 160+ стади/с, и сервер (проверка ~20 раз/с) просто не видит тонкую стену между своими проверками. Теперь так же умеет наш хаб: 👻 Ноклип в панели DOORS — ВКЛ, иди в стену, сам пронесёт (разгон ~85 стади/с только в момент упора, после прохода всё возвращается). Шпион (🕵️) остался — можешь перепроверить его строчками.\n" ..
    "• 5.64: НОВОЕ — 🕵️ ШПИОН (план «подсмотреть трюк»): Twinkhook проходит сквозь стены, но его код зашифрован. Поэтому в панели DOORS теперь есть «🕵️ Шпион»: ВКЛ — и хаб печатает в консоль F9 (тег [GLUH-ШПИОН]) КАЖДОЕ изменение персонажа. Порядок: 1) включи Шпиона, 2) запусти Twinkhook и включи ЕГО ноклип, 3) пройди сквозь стену, 4) пришли скрин консоли со строками [GLUH-ШПИОН]. По ним я увижу, что он меняет (коллизии/группы/физику/скорость) и повторю трюк в нашем хабе.\n" ..
    "• 5.63: НОКЛИП УДАЛЁН ИЗ ХАБА (по твоему правилу «не получается — убирай»): перепробовали ВСЕ три реальных подхода — проход сквозь стену (5.60), усыпление клиентских античит-скриптов + диагностика (5.61, нашлось 0), микрорывки ~5 стади (5.62). Все три ловятся: проверка сидит НА СЕРВЕРЕ DOORS и ловит сам факт пересечения стены — с клиента её не отключить (это как выключить сигнализацию, стоя на улице). Код сохранён в истории git. Направление закрыто.\n" ..
    "• 5.62: НОКЛИП 3.0 — РЫВОК (по твоей диагностике): в консоли не нашлось ни одного клиентского античита, значит проверка скорее на сервере. Меняем принцип: стены остаются ТВЁРДЫМИ (мы никогда не входим в них), но когда идёшь в стену — хаб делает маленький рывок ~5 стади прямо сквозь неё. Маленькие рывки античит не считает телепортом (он рвёт только больше 15). Иди в стену — сам перепрыгнет. Если и рывки вернёт назад — проверка ловит пересечение стены, и тогда по правилу удаляем.\n" ..
    "• 5.61: НОКЛИП 2.0 (пробуем ещё, как ты и просил): когда включаешь Ноклип, хаб теперь ищет КЛИЕНТСКИЕ античит-скрипты (они могут как раз просить сервер вернуть тебя назад) и усыпляет их, а весь список пишет в дев-консоль (F9) с тегом [GLUH-НОКЛИП]. При выключении всё возвращается. ТЕСТ: включи Ноклип, пройди сквозь стену. Если снова вернёт назад — пришли скрин консоли F9 со строками [GLUH-НОКЛИП]: по ним я увижу, что там за скрипты, и выберу следующую цель.\n" ..
    "• 5.60: НОВОЕ — 👻 НОКЛИП (твоя идея): в панели DOORS появилась строка-тумблер «👻 Ноклип». ВКЛ — стены, двери и мебель становятся проходимыми: персонаж идёт сквозь них ОБЫЧНОЙ ходьбой (никакой скорости, никаких телепортов — античиту нечего заметить). ВЫКЛ — всё возвращается. Осторожно: за стенами ловушки (Rush, ямы, пустота). АВТОХОДЬБА удалена совсем (5.59) и не возвращается.\n" ..
    "• 5.59: АВТОХОДЬБА УДАЛЕНА ИЗ ХАБА (по твоему решению — совсем не рассматриваем): эксперименты со скоростью/дверями в DOORS закрыты по правилу «не работает — убирай». В панели подскрипта остался «🔥 FPS Бустер». Если захочешь вернуть автоходьбу (или сделать иначе) — скажи, код сохранён.\n" ..
    "• 5.58: КЛЮЧИ УБРАНЫ (по твоему решению): автоходьба теперь ВСЕГДА идёт прямо к двери — просто и надёжно, как в 5.51. В запертой комнате сам дойдёт до двери и будет ждать, пока возьмёшь ключ и откроешь. Никакой логики замков — меньше кода, меньше сюрпризов.\n" ..
    "• 5.57: ФИКС «идёт только к ключу»: у ключа теперь стоит не вечно — 6 секунд (пробует схватить), а дальше идёт К ДВЕРИ, даже если игра ещё считает ключ. В следующей запертой комнате — снова сперва к ключу. Если ключ не взялся сам — возьми его руками, пока он стоит у двери и ждёт.\n" ..
    "• 5.56: ВОЗВРАТ К РАБОЧЕЙ АВТОХОДЬБЕ (по твоей просьбе!): вернули движение из 5.51 — персонаж идёт прямо к цели плавными шагами со скоростью ходьбы (16), без поиска пути и запасных режимов (они тормозили и путали). Оставили полезное: запертая дверь — сперва к ключу, у ключа сам пробует схватить. Упёрся в стену/угол — выключи, обойди, включи снова.\n" ..
    "• 5.55: СКОРОСТЬ АВТОХОДЬБЫ (твой фидбек «по миллиметрочку»!): причина — перед каждым шажком скрипт заново запускал тяжёлый поиск пути. Теперь путь ищется редко (кэш, после неудачи раз в 5 с), шаги длиннее (6 стади вместо 3), застревание ловится за 0.35 с, паузы почти убраны — идёт нормальной походкой.\n" ..
    "• 5.54: УМНЫЙ ОБХОД (по твоим логам F9!): видно было — поиск пути пишет «NoPath» (маршрут сквозь геометрию DOORS не строится), и персонаж упирался в стену. Теперь, если маршрут не построился, включается запасной режим: короткие шаги к цели, а упёршись — шаг вбок, прыжок, снова вперёд, пока не обойдёт. Бонус: если рядом ключ — хаб сам пробует его схватить. Логи те же: [GLUH-АВТО].\n" ..
    "• 5.53: ФИКС АВТОХОДЬБЫ (стояла на месте!): причина найдена — штатное управление Roblox каждый кадр перекрывало команду идти (конфликт двух систем). Теперь на время автоходьбы хаб бережно усыпляет штатный контроллер и ведёт персонажа сам: маршрут вокруг стен, запертая дверь — сперва к ключу (всё из 5.52). Выключишь — управление вернётся. Диагностика в дев-консоли (F9): тег [GLUH-АВТО].\n" ..
    "• 5.52: АВТОХОДЬБА 2.0 (твоя идея доработана!): персонаж больше не лезет в стены — скрипт сканирует комнату и строит настоящий МАРШРУТ вокруг препятствий (поиск пути Roblox), идёт честной походкой со скоростью обычной ходьбы. ЗАПЕРТАЯ ДВЕРЬ: если дверь на замке — сперва сам идёт к ключу, потом к двери. «Прыжок к двери» убран по твоему правилу (90% ТП-шит). В панели: FPS Бустер + Автоходьба.\n" ..
    "• 5.51: НОВАЯ ФУНКЦИЯ — АВТОХОДЬБА К ДВЕРИ (твоя идея!): раз телепорты античит рвёт, персонаж идёт к двери САМ — со скоростью обычной ходьбы (16), прямым курсом, комната за комнатой, пока не выключишь. Для античита это выглядит как обычная ходьба: скорость та же, никаких скачков — ТП нет. Новая строка «🚶 Автоходьба» — ВКЛ/ВЫКЛ прямо на строке. Дошёл до двери — открой её, и он сам пойдёт к следующей. «Прыжок» остался рядом — короткие рывки 12–14 стади.\n" ..
    "• 5.50: ПРЫЖОК СТАЛ КОРОТКИМ РЫВКОМ: по твоему тесту длинные телепорты античит DOORS откатывает в 90% случаев (иногда проходит — значит, порог рядом). Теперь прыжок летит НЕ через всю комнату, а на 12–14 стади в сторону двери — меньше порога детекта, проходит чаще. Дверь ближе 15 стади — приземляемся прямо у неё. Плюс кулдаун 1.2 с между прыжками (подряд жать нельзя) и лёгкий случайный сдвиг точки посадки — каждый прыжок чуть другой. Комната теперь за 2–3 нажатия вместо одного. Если и короткие рывки откатывает чаще, чем проходят — скажи, уберу по правилу.\n" ..
    "• 5.49: ЧИСТКА ХАБА: убраны функции скорости, которые античит DOORS рвёт на любом значении (по твоему тесту): «Speed Bypass» (CFrame-шаги), «Сила разгона» и «Легит-скорость» — хаб не должен держать мёртвые кнопки. Остались: «🔥 FPS Бустер» и «🚪 Прыжок к двери» (5.48 — протестируй его: кнопка «Прыжок» телепортирует к выходной двери комнаты, комната за нажатие). Если и Прыжок ТП-шит — скажи, уберу и его.\n" ..
    "• 5.48: ПРЫЖОК К ДВЕРИ — скорость БЕЗ античита: раз античит DOORS рвёт даже честную WalkSpeed, уходим от непрерывной скорости совсем. Новая строка «🚪 Прыжок к двери» — кнопка «Прыжок» мгновенно телепортирует к выходной двери текущей комнаты (комната берётся из счётчика GameData.LatestRoom; если дверь открыта — берём следующую). Одна комната за одно нажатие — летишь по этажу быстрее любого спидхака, а античит скорости не видит непрерывного движения. Если ТП-шит и это — скажи, добавим микрозадержку/сдвиг точки посадки.\n" ..
    "• 5.47: НОВЫЙ ПОДХОД К СКОРОСТИ — «Легит-скорость»: CFrame-шаги античит DOORS всё равно рвёт, поэтому пробуем честный путь — просто WalkSpeed 18 → 20 → 21 → 22 БЕЗ всяких CFrame-манипуляций: рядом с обычными 16 это часто проходит проверку, потому что не выглядит читом. Новая строка «👟 Легит-скорость» — кнопка «Сменить» перебирает ступеньки. Если игра сбросила скорость — сама вернёт через пару секунд. Совет: Speed Bypass (шаги) выключи и пробуй Легит-скорость по одной ступеньке: 18 → 20 → 21.\n" ..
    "• 5.46: АВТО-ТРОТТЛИНГ SPEED BYPASS: по твоему тесту античит всё же откатывал (×1.25 — редко, ×2 — всегда). Теперь функция сама чувствует откат (резкий скачок назад) и мгновенно сбрасывает разгон до безопасного, затем ПЛАВНО восстанавливает его до максимума, который держит античит — скорость подбирается автоматически. Плюс стал тише для античита: кап шага 0.45 → 0.3, джиттер мягче, микро-паузы случайной длины (0.15–0.35 с). Ставь хоть ×3 — авто-троттлинг сам найдёт максимум.\n" ..
    "• 5.45: НОВАЯ ФУНКЦИЯ — SPEED BYPASS: скорость в ДОРС без отката античитом. Обычный спидхак (WalkSpeed) античит сразу телепортирует назад; здесь WalkSpeed НЕ трогаем — персонаж двигается мелкими шагами каждый кадр, со случайным джиттером и микро-паузами, средняя скорость за окно проверки остаётся низкой. В панели ДОРС две новые строки: «⚡ Speed Bypass» (ВКЛ/ВЫКЛ прямо на строке) и «⚡ Сила разгона» (кнопка «Сменить»: ×1.25 → ×1.5 → ×2 → ×2.5 → ×3). Начни с ×1.25–×1.5; если откатывает — снизь силу.\n" ..
    "• 5.44: ID ЗВУКА В ЛОГЕ (спасибо за гипотезу про ключ!): почти все звуки называются одинаково «PlaySound» — имя не различает их. Теперь в каждой строке [GLUH-ЗВУК] пишется id (уникальный номер аудиофайла) и цепочка родителей (у хука) — вида «имя» ← «родитель» · id: rbxassetid://… · цепочка: Ключ > Комната. Так мы увидим, звук ли это ключа/предмета, и найдём звон. Встань у ключа, услышь звон, открой консоль (F9 → Log/Client) и пришли строки [GLUH-ЗВУК] вокруг этого момента.\n" ..
    "• 5.43: ГЛАВНЫЙ ТЕСТ: в консоли за всё время НИ РАЗУ не было звона — значит нужно услышать его вживую и увидеть имя одновременно. Теперь «Диагностика звуков» НЕ глушит НИЧЕГО: все звуки играют, а консоль в этот же момент пишет [GLUH-ЗВУК] «имя» ← «родитель». Включи диагностику, стой у ключа пока не услышишь звон, открой консоль и пришли строки вокруг этого момента. Плюс новые звуки у дверей тоже логируются (в 17:23 поймали «Door» ← «Attachment» — возможно, это и есть звон!).\n" ..
    "• 5.42: ПОЛНЫЙ ЛОГ В КОНСОЛЬ: теперь КАЖДОЕ диагностическое уведомление (звуки 🔇/🎼 И частицы) дублируется в дев-консоль строками [GLUH-ЗВУК] / [GLUH-ЧАСТИЦА] — даже когда поток уведомлений на экране переполняется, в консоли всё сохраняется. ПЛЮС убран ПОТОК: амбиентные частицы (дым, листья, дождь, искры, огонь, снег) больше не устраивают лавину уведомлений — остаются только необычные. Встань у ключа, открой консоль, прокрути вниз и пришли строки [GLUH-ЗВУК].\n" ..
    "• 5.41: РАСШИРЕНА ЛОВУШКА ЗВУКА: раньше мы следили только за workspace — а звон может играть из SoundService или PlayerGui (в DOORS многие звуки — интерфейсные). Теперь следим за ВСЕМИ четырьмя корнями: workspace, Lighting, SoundService, PlayerGui. ПЛЮС контрольная строка: при включении FPS Boost в консоль пишется [GLUH-ЗВУК] ловушка активна… — если её нет в самом низу консоли, значит хаб не 5.41 или открыта вкладка Server (нужна Client/Log). Встань у ключа, прокрути консоль вниз и пришли скрин строк [GLUH-ЗВУК].\n" ..
    "• 5.40: ЛОВУШКА НА ЗВОН (спасибо за идею с консолью!): игра переиспользует старые звуковые объекты — звон успевает прозвенеть между проверками. Теперь мы цепляемся к событию Played КАЖДОГО звука и срабатываем в сам момент запуска. Плюс всё пишется в ДЕВ-КОНСОЛЬ Roblox (меню → F9) строками [GLUH-ЗВУК] «имя» ← «родитель» — без ограничений. Встань у ключа с включёнными «Глушить звуки мира» и «Диагностикой», потом открой консоль и пришли скрин строк [GLUH-ЗВУК].\n" ..
    "• 5.39: ОХОТА НА ЗВОН: раз звон Путеводного Света всё равно пропадает — значит его имя не попадает в белый список. Теперь «Диагностика звуков» ГЛУШИТ и ПОКАЗЫВАЕТ одновременно: каждое остановленное уведомлением 🔇/🎼 с настоящим именем. Включи диагностику + «Глушить звуки мира», встань у ключа и пришли мне ПОСЛЕДНИЕ уведомления — имя звона будет прямо в них, и я внесу его в защиту Света.\n" ..
    "• 5.38: ТИХИЙ РЕЖИМ: «Глушить звуки мира» теперь глушит ВСЕ звуки DOORS — эмбиент отеля, гром, двери, подсказки, — КРОМЕ звуков Путеводного Света (они определяются по защищённым именам help/helpfullight/lightattach/guiding, спасибо диагностике 🔇). Звуки-предупреждения опасности Rush/Ambush/Screech ТОЖЕ остаются слышны — без них не выжить; если хочешь глушить и их — скажи, сделаю отдельный тумблер.\n" ..
    "• 5.37: НАЙДЕНА ПРИЧИНА: у Путеводного Света в DOORS частицы называются «HelpParticle», а контейнеры — «HelpfulLight» и «LightAttach» (нашёл через диагностику 🔇). Ни в одном имени нет слова «guiding», поэтому бустер гасил звёздочки Света и глушал звук рядом с ними. Теперь защита Света узнаёт имена help/helpfullight/lightattach — звон у ключей и голубые звёздочки работают с включённым бустером БЕЗ диагностического тумблера. Также защищено СВЕЧЕНИЕ: источники голубого света под HelpfulLight/LightAttach больше не гасятся (даже с «Гасить лампы») и не теряют тени.\n" ..
    "• 5.36: ДИАГНОСТИКА v2: 1) Тумблер «Диагностика звуков» теперь ловит КАЖДЫЙ НОВЫЙ звук (🎼), даже если он ещё не запелся — звон Путеводного Света у ключей короткий, раньше мы его просто не успевали увидеть. 2) Частицы в режиме диагностики БОЛЬШЕ НЕ глушатся, а всё, что бустер заглушил бы, приходит уведомлением 🔇 с настоящим именем — голубые звёздочки Света вернутся, а их имена я внесу в защиту. Подойди к ключу с тумблером диагностики и пришли мне текст 🎼/🔇 уведомлений.\n" ..
    "• 5.35: ЗВУКИ: глушим только зацикленный фон ДАЛЬШЕ 50 стоп от тебя — всё, что играет рядом (звон Путеводного Света у ключей, подсказки), звучит всегда, даже с включённым «Глушить звуки мира». Добавлена ДИАГНОСТИКА: тумблер «Диагностика звуков» в настройках бустера НЕ глушит звуки, а показывает уведомления с именами всех играющих звуков рядом — пришли мне эти имена, и я добавлю точную защиту звуков DOORS.\n" ..
    "• 5.34: ФИКС НИКОВ В ЛОББИ: в DOORS таблички с никами висят в отдельной папке, а не на персонажах, поэтому прошлая проверка их не видела. Теперь ник прячется ПО ТЕКСТУ: если внутри таблички написан ник любого игрока на сервере — она скрывается, где бы она ни висила (теги нашего ESP по-прежнему не трогаются). ЗВУКИ: «Глушить звуки мира» теперь глушит ТОЛЬКО зацикленный фоновый звук — разовые подсказки (звон Путеводного Света у ключей, звуки сущностей, двери) звучат всегда.\n" ..
    "• 5.33: ПО ФИДБЕКУ: 1) «Скрыть ники игроков» теперь работает и в лобби — в DOORS ники сделаны кастомными BillboardGui над головами, теперь прячем и их (свой персонаж и теги нашего ESP не трогаются). 2) Путеводный Свет больше НЕ глушится: его звон-подсказка у ключей и все его звуки сохраняются (проверка guiding по имени и всей цепочке родителей). 3) Частицы Путеводного Света (голубые звёздочки-стёжка при побеге от Сика и у ключей) больше не отключаются бустером — в том числе в мгновенной чистке новых комнат.\n" ..
    "• 5.32: ПО ФИДБЕКУ: 1) ЗВУКИ СУЩНОСТЕЙ: Rush/Ambush/Screech больше НЕ глушатся — теперь проверяется не только имя звука, но и имена ВСЕХ родителей (модель сущности) до 6 уровней вверх, поэтому предупреждающие звуки звучат всегда. 2) Окно настроек бустера теперь ЖИВЁТ ВНУТРИ панели подскрипта: не выходит за её рамки, масштабируется вместе с панелью при изменении размера и закрывается при свёртывании. 3) Счётчик FPS показывает десятые доли и снимает лимит кадров (setfpscap 0) сразу при открытии окна бустера.\n" ..
    "• 5.31: в ПОЛНОЭКРАННОМ режиме окно подскрипта больше НЕ перетаскивается (drag отключён); в обычном и увеличенном размере — тянется за шапку и подзаголовок, как раньше.\n" ..
    "• 5.30: ФИКСЫ ФИДБЕКА: кнопка «i» снова видна (пряталась за шестерёнкой ⚙); звуки Rush, Ambush и Screech больше НЕ глушатся бустером — это звуки-предупреждения об опасности (Seek и остальные звуки мира глушатся как раньше); перетаскивание окна работает и в полноэкранном режиме (теперь можно тянуть за шапку и подзаголовок); прокрутка полей функций и инфо гарантирована.\n" ..
    "• 5.29: ПО ФИДБЕКУ: вкладки Инфо/Функции поменяны местами, у вкладок убран фон (виден основной фон подскрипта), строка FPS Boost с тумблером и строка «Настройки бустера» убраны — теперь одна строка «🔥 FPS Бустер»: кнопка «Открыть» (окошко FPS), шестерёнка ⚙ (настройки) и «i». Радиус чистки — автоматический (кнопки 150/300/500 убраны). ГЛАВНЫЙ ФИКС: параметры бустера стояли ниже по коду, чем сканы — сканы видели nil и падали, поэтому свет не гасился; теперь конфиг объявлен до сканов и лампы/тени гасятся снова.\n" ..
    "• 5.28: DOORS-подскрипт СТАЛ КАК ХАБ: две колонки (слева вкладки «Функции»/«Инфо», справа функции), строки функций ПРОЗРАЧНЫЕ, тумблер у правого края, «i» открывает ОТДЕЛЬНОЕ окно описания. Добавлены НАСТРОЙКИ БУСТЕРА: радиус чистки 150/300/500 переехал туда из окна бустера, плюс параметры (лампы целиком, текстуры, материалы, мгновенная чистка новых комнат, атмосфера, чат/лист игроков, ники, аксессуары чужих персонажей, звуки). Окно FPS компактнее; буст ещё злее (аксессуары чужих, звуки, ShadowSoftness, порция чистки 120, пересборка кэша раз в 3 сек).\n" ..
        "• 5.27: БУСТ СТАЛ СЕРЬЁЗНЫМ: лампы гасятся ЦЕЛИКОМ, новые комнаты чистятся МГНОВЕННО в момент загрузки (просадки при открытии дверей уходят; сами комнаты создаёт сервер — заранее их получить нельзя), погашены атмосфера и облака; в окне бустера кнопки радиуса чистки 150/300/500.\n" ..
        "• 5.26: Кнопка функции в карточке DOORS теперь называется «Включить» и стоит под «i» (справа). Нажатие открывает второе окно с бустером.\n" ..
        "• 5.25: ДОРС-окно стало МЕНЮ ФУНКЦИЙ: карточки «название + i + кнопка» как в основном хабе. Кнопка FPS Boost открывает ОТДЕЛЬНОЕ окно-бустер (перетаскивается) с живым счётчиком FPS и тумблером буста; счётчик переехал из панели.\n" ..
        "• 5.24: ИСПРАВЛЕНО: плитка DOORS теперь работает во ВСЕХ местах игры — лобби, Отель, Шахты и будущие этажи (проверка переведена на GameId вселенной DOORS — 2440500124, а не только PlaceId лобби).\n" ..
        "• 5.23: ГЛАВНЫЙ ФИКС: найдена причина «хаб не запускается» — это лимит Luau: 200 регистров на весь скрипт (у нас было 243 переменных). Секции «Игры/DOORS» и resize вынесены в do..end, состояния функций собраны в таблицы — теперь ~175 из 200, запас на будущие функции.\n" ..
        "• 5.22: ДИАГНОСТИКА ЗАПУСКА: если хаб не открывается — точный текст ошибки показывается уведомлением, печатается в консоль и КОПИРУЕТСЯ в буфер обмена (пришли его разработчику). Шаги загрузчика защищены от падений.\n" ..
        "• 5.21: Кулинг дальних комнат стал в разы ЛЕГЧЕ (позиции кэшируются, пересборка раз в 5 сек, проверка раз в 1 сек) — убраны возможные подвисания хаба при включённом бусте. Ошибка в логе DOORS (PlayerHandlerLobby) — сбой самого DOORS, не хаба.\n" ..
        "• 5.20: БЕСКОНЕЧНАЯ СИЛА буста: далёкие комнаты (дальше 300 ступней) больше НЕ РИСУЮТСЯ вообще (автоматически возвращаются при подходе), тени всех деталей отключены, надписи игроков скрыты, чат/список игроков/эмоции выключены, сетевая интерполяция отключена. Всё возвращается при выключении.\n" ..
        "• 5.19: FPS Boost в DOORS СТАЛ МАКСИМАЛЬНЫМ: дополнительно гасятся ВСЕ текстуры и наклейки, текстуры мешей срезаются, материалы всех деталей переводятся на дешёвый гладкий пластик, отражения и тени деталей отключаются, качество в настройках игры зажимается на минимум. Всё возвращается при выключении.\n" ..
        "• 5.18: FPS BOOST В DOORS: в окне появилась плитка НАСТОЯЩЕГО FPS (живой счётчик) и тумблер буста — гасятся тени, туман, пост-эффекты, частицы и декорации, снимается лимит кадров, новые эффекты глушатся автоматически; выключение возвращает всё обратно.\n" ..
        "• 5.17: Порядок масштабирования окна DOORS: нормальный → больше → во весь экран → снова нормальный (лишняя ступень 440×360 убрана).\n" ..
        "• 5.16: Окно DOORS: фото Отеля грузятся СРАЗУ — предзагрузка идёт сразу при запуске хаба, а не при открытии окна; кнопка размера «[ ]» получила 4-й режим — ВО ВЕСЬ ЭКРАН (как у хаба).\n" ..
        "• 5.15: ИСПРАВЛЕН ЗАПУСК хаба: в 5.14 в тексте списка изменений была синтаксическая ошибка (не закрытая строка) — из-неё скрипт вообще не запускался. Все правки 5.14 на месте.\n" ..
        "• 5.14: Окно DOORS: убрана карточка «Функции — скоро» — видно только фото Отеля; в свёрнутом виде кнопка «—» встаёт ровно рядом с крестом (без сдвига), заголовок мельче; фото-цикл 12 сек работает.\n" ..
        "• 5.13: Окно DOORS: ПОЧИНЕН фото-цикл — фото Отеля снова сменяются каждые 12 сек (каждое фото теперь свой файл — старый способ кэшировал одну картинку); добавлена кнопка СВЁРТЫВАНИЯ «—» как в хабе (окно складывается в узкую полоску, повторный тап разворачивает).\n" ..
        "• 5.12: Окно расширено; кнопка размера «[ ]»; затемнение фона убрано; поля функций непрозрачные; фото статичное.\n" ..
        "• 5.11: ПОДСКРИПТ DOORS: тап по плитке (внутри DOORS) открывает окно в стиле Отеля — фон = настоящие ФОТО Отеля из GitHub, золотая тема.\n" ..
        "• 5.10: Плитки фиксированного размера; кнопка игры = сама иконка; оранжевый только на заглушках.\n" ..
        "• 5.9: Названия — как в полях ввода; обложка без искажений; обложки обновляются сами.\n" ..
        "• 5.8: Название под плитку; автоперевод отключён на названиях.\n" ..
        "• 5.7: Плитка DOORS — первая (левая), с настоящей обложкой.\n" ..
        "• 5.6: Плитка DOORS привязана к плейсу LSPLASH (PlaceId 6516141723).\n" ..
        "• 5.5: Третья плитка (слот под будущую игру).\n" ..
        "• 5.4: Плитки: 3 в ряд, слева, непрозрачные, зелёная обводка у запущенного.\n" ..
        "• 5.3–5.1: Плитки вместо карточек, запуск тапом, система игровых скриптов.\n" ..
        "• 5.0 BETA — ПУБЛИЧНЫЙ БЕТА-РЕЛИЗ: первая версия для реальных игроков.\n"
    llbl.TextColor3 = COLORS.TextDim
    llbl.Font = Enum.Font.Gotham
    llbl.TextSize = 12
    llbl.TextWrapped = true
    llbl.TextYAlignment = Enum.TextYAlignment.Top
    llbl.TextXAlignment = Enum.TextXAlignment.Left
    llbl.LayoutOrder = 1
    llbl.Parent = logCard
end

buildInfoTab()

--=== СИСТЕМА ПОДСКАЗОК (HELP TOOLTIP) ======================
local helpOverlay = nil

local function showHelp(titleTxt, descTxt)
    if helpOverlay and helpOverlay.Parent then
        helpOverlay:Destroy()
    end

    local overlay = Instance.new("Frame")
    overlay.Name = "HelpOverlay"
    overlay.Size = UDim2.new(1, 0, 1, 0)
    overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    overlay.BackgroundTransparency = 0.6
    overlay.BorderSizePixel = 0
    overlay.ZIndex = 998
    overlay.Active = true
    overlay.Parent = gui

    -- Окно само растёт по высоте под длину текста (UIListLayout),
    -- поэтому описание физически не может налезти на кнопку «Закрыть»
    local popup = Instance.new("Frame")
    popup.Size = UDim2.new(0, 340, 0, 0)
    popup.AutomaticSize = Enum.AutomaticSize.Y
    popup.AnchorPoint = Vector2.new(0.5, 0.5)
    popup.Position = UDim2.new(0.5, 0, 0.5, 0)
    popup.BackgroundColor3 = COLORS.Panel
    popup.BorderSizePixel = 0
    popup.Active = true
    popup.ZIndex = 999
    popup.Parent = overlay
    local pc = Instance.new("UICorner"); pc.CornerRadius = UDim.new(0, 10); pc.Parent = popup
    local ps = Instance.new("UIStroke"); ps.Color = COLORS.Accent; ps.Thickness = 2; ps.Parent = popup

    local pPad = Instance.new("UIPadding")
    pPad.PaddingTop = UDim.new(0, 12)
    pPad.PaddingBottom = UDim.new(0, 12)
    pPad.PaddingLeft = UDim.new(0, 14)
    pPad.PaddingRight = UDim.new(0, 14)
    pPad.Parent = popup

    local pList = Instance.new("UIListLayout")
    pList.Padding = UDim.new(0, 10)
    pList.SortOrder = Enum.SortOrder.LayoutOrder
    pList.HorizontalAlignment = Enum.HorizontalAlignment.Center
    pList.Parent = popup

    local head = Instance.new("TextLabel")
    head.Size = UDim2.new(1, 0, 0, 22)
    head.BackgroundTransparency = 1
    head.Text = titleTxt
    head.TextColor3 = COLORS.Accent
    head.Font = Enum.Font.GothamBlack
    head.TextSize = 16
    head.TextXAlignment = Enum.TextXAlignment.Left
    head.TextTruncate = Enum.TextTruncate.AtEnd
    head.LayoutOrder = 1
    head.ZIndex = 1000
    head.Parent = popup

    local body = Instance.new("TextLabel")
    body.Size = UDim2.new(1, 0, 0, 0)
    body.AutomaticSize = Enum.AutomaticSize.Y
    body.BackgroundTransparency = 1
    body.Text = descTxt
    body.TextColor3 = COLORS.Text
    body.Font = Enum.Font.Gotham
    body.TextSize = 13
    body.TextWrapped = true
    body.TextYAlignment = Enum.TextYAlignment.Top
    body.TextXAlignment = Enum.TextXAlignment.Left
    body.LayoutOrder = 2
    body.ZIndex = 1000
    body.Parent = popup

    local closeB = Instance.new("TextButton")
    closeB.Size = UDim2.new(0, 120, 0, 36)
    closeB.BackgroundColor3 = COLORS.Close
    closeB.Text = "Закрыть"
    closeB.TextColor3 = COLORS.Text
    closeB.Font = Enum.Font.GothamBold
    closeB.TextSize = 13
    closeB.LayoutOrder = 3
    closeB.ZIndex = 1000
    closeB.Parent = popup
    local cbC = Instance.new("UICorner"); cbC.CornerRadius = UDim.new(0, 6); cbC.Parent = closeB

    closeB.Activated:Connect(function()
        overlay:Destroy()
        helpOverlay = nil
    end)

    overlay.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            overlay:Destroy()
            helpOverlay = nil
        end
    end)

    helpOverlay = overlay
end
--=== НАПОЛНЕНИЕ ОСНОВНЫЕ (SPEED + JUMP + GRAVITY) ==========
local speedValue = 16
local jumpValue = 50
local gravityValue = math.floor(workspace.Gravity + 0.5)
local speedDisplay, speedInputBox
local jumpDisplay, jumpInputBox
local gravDisplay, gravInputBox

local function updateSpeedUI(val)
    val = math.floor(val)
    speedValue = val
    if speedDisplay and speedDisplay.Parent then speedDisplay.Text = tostring(val) end
    if speedInputBox and speedInputBox.Parent then speedInputBox.Text = tostring(val) end
end

local function applySpeed(val)
    val = tonumber(val) or 16
    if val < 1 then val = 1 end
    if val > 500 then val = 500 end
    local char = LP.Character
    if char and char:FindFirstChildOfClass("Humanoid") then
        char.Humanoid.WalkSpeed = val
    end
    updateSpeedUI(val)
end

local function updateJumpUI(val)
    val = math.floor(val)
    jumpValue = val
    if jumpDisplay and jumpDisplay.Parent then jumpDisplay.Text = tostring(val) end
    if jumpInputBox and jumpInputBox.Parent then jumpInputBox.Text = tostring(val) end
end

local function applyJump(val)
    val = tonumber(val) or 50
    if val < 1 then val = 1 end
    if val > 1000 then val = 1000 end
    local char = LP.Character
    if char and char:FindFirstChildOfClass("Humanoid") then
        if char.Humanoid.UseJumpPower == false then
            char.Humanoid.UseJumpPower = true
        end
        char.Humanoid.JumpPower = val
    end
    updateJumpUI(val)
end

local function updateGravUI(val)
    val = math.floor(val)
    gravityValue = val
    if gravDisplay and gravDisplay.Parent then gravDisplay.Text = tostring(val) end
    if gravInputBox and gravInputBox.Parent then gravInputBox.Text = tostring(val) end
end

local function applyGravity(val)
    val = tonumber(val) or 196.2
    if val < 1 then val = 1 end
    if val > 1000 then val = 1000 end
    workspace.Gravity = val
    updateGravUI(val)
end

--=== NOCLIP (TOGGLE) =======================================
local noclipOn = false
local noclipConn = nil
local noclipToggle, noclipKnob, noclipStatus

local function updateNoclipUI()
    if noclipStatus and noclipStatus.Parent then
        noclipStatus.Text = noclipOn and "ВКЛ" or "ВЫКЛ"
        noclipStatus.TextColor3 = noclipOn and COLORS.Good or COLORS.TextDim
    end
    if noclipToggle and noclipToggle.Parent then
        noclipToggle.BackgroundColor3 = noclipOn and COLORS.Good or COLORS.Glass
        local st = noclipToggle:FindFirstChildOfClass("UIStroke")
        if st then
            st.Color = noclipOn and COLORS.Good or COLORS.TextDim
        end
    end
    if noclipKnob and noclipKnob.Parent then
        local target = noclipOn and UDim2.new(1, -25, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
        if CONFIG.Animations then
            TweenService:Create(noclipKnob, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = target}):Play()
        else
            noclipKnob.Position = target
        end
        noclipKnob.BackgroundColor3 = noclipOn and COLORS.Text or COLORS.TextDim
    end
end

local function setNoclip(on)
    noclipOn = on and true or false
    if on then
        if not noclipConn then
            noclipConn = RunService.Stepped:Connect(function()
                local char = LP.Character
                if not char then return end
                for _, p in ipairs(char:GetDescendants()) do
                    if p:IsA("BasePart") and p.CanCollide then
                        p.CanCollide = false
                    end
                end
            end)
        end
    else
        if noclipConn then
            noclipConn:Disconnect()
            noclipConn = nil
        end
        local char = LP.Character
        if char then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" and not p.CanCollide then
                    p.CanCollide = true
                end
            end
        end
    end
    updateNoclipUI()
end

--=== ESP (TOGGLE) ==========================================
local espOn = false
local espConns = {}
local espToggle, espKnob, espStatus

local ESP_FILL = Color3.fromRGB(170, 85, 255)
local ESP_LINE = Color3.fromRGB(240, 240, 255)

local espFillColor = ESP_FILL
local espOutlineOnly = false
local espMaxDist = 0
local espTeamCheck = false
local espNameTags = false
local espShowDist = false
local espRainbow = false
local espFillTransparency = 0.6
local espLoopId = 0

local function espClearChar(char)
    if not char then return end
    local h = char:FindFirstChild("HubESP")
    if h then h:Destroy() end
    local tag = char:FindFirstChild("HubESPTag")
    if tag then tag:Destroy() end
end

local function espApplyChar(char)
    if not char or char == LP.Character then return end
    local pl = Players:GetPlayerFromCharacter(char)
    if not pl then return end

    if espTeamCheck and pl.Team ~= nil and pl.Team == LP.Team then
        espClearChar(char)
        return
    end
    local myChar = LP.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local targetRoot = char:FindFirstChild("HumanoidRootPart")
    if espMaxDist > 0 then
        if not myRoot or not targetRoot then
            espClearChar(char)
            return
        end
        if (myRoot.Position - targetRoot.Position).Magnitude > espMaxDist then
            espClearChar(char)
            return
        end
    end

    espClearChar(char)
    local h = Instance.new("Highlight")
    h.Name = "HubESP"
    h.FillColor = espFillColor
    h.FillTransparency = espOutlineOnly and 1 or espFillTransparency
    h.OutlineColor = ESP_LINE
    h.OutlineTransparency = 0
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.Adornee = char
    h.Parent = char

    if espNameTags or espShowDist then
        local head = char:FindFirstChild("Head") or targetRoot
        if head then
            local tag = Instance.new("BillboardGui")
            tag.Name = "HubESPTag"
            tag.Adornee = head
            tag.Size = UDim2.new(0, 140, 0, 56)
            tag.StudsOffset = Vector3.new(0, 2.5, 0)
            tag.AlwaysOnTop = true
            tag.MaxDistance = 500
            tag.Parent = char

            local name = Instance.new("TextLabel")
            name.Name = "EspName"
            name.Size = UDim2.new(1, 0, 0, 20)
            name.BackgroundTransparency = 1
            name.Text = espNameTags and pl.DisplayName or ""
            name.TextColor3 = espFillColor
            name.Font = Enum.Font.GothamBold
            name.TextSize = 14
            name.TextStrokeTransparency = 0.4
            name.ZIndex = 5
            name.Parent = tag

            local hpBack = Instance.new("Frame")
            hpBack.Name = "EspHpBack"
            hpBack.Position = UDim2.new(0, 20, 0, 22)
            hpBack.Size = UDim2.new(1, -40, 0, 6)
            hpBack.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
            hpBack.BorderSizePixel = 0
            hpBack.Visible = espNameTags
            hpBack.ZIndex = 5
            hpBack.Parent = tag
            local hbc = Instance.new("UICorner"); hbc.CornerRadius = UDim.new(1, 0); hbc.Parent = hpBack

            local hpFill = Instance.new("Frame")
            hpFill.Name = "EspHpFill"
            hpFill.Size = UDim2.new(1, 0, 1, 0)
            hpFill.BackgroundColor3 = COLORS.Good
            hpFill.BorderSizePixel = 0
            hpFill.ZIndex = 6
            hpFill.Parent = hpBack
            local hfc = Instance.new("UICorner"); hfc.CornerRadius = UDim.new(1, 0); hfc.Parent = hpFill

            local distLbl = Instance.new("TextLabel")
            distLbl.Name = "EspDist"
            distLbl.Size = UDim2.new(1, 0, 0, 16)
            distLbl.Position = UDim2.new(0, 0, 0, 32)
            distLbl.BackgroundTransparency = 1
            distLbl.Text = ""
            distLbl.Visible = espShowDist
            distLbl.TextColor3 = COLORS.Text
            distLbl.Font = Enum.Font.GothamBold
            distLbl.TextSize = 12
            distLbl.TextStrokeTransparency = 0.4
            distLbl.ZIndex = 5
            distLbl.Parent = tag
        end
    end
end

local function espReapplyAll()
    if not espOn then return end
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LP and pl.Character then
            espApplyChar(pl.Character)
        end
    end
end

local function updateEspUI()
    if espStatus and espStatus.Parent then
        espStatus.Text = espOn and "ВКЛ" or "ВЫКЛ"
        espStatus.TextColor3 = espOn and COLORS.Good or COLORS.TextDim
    end
    if espToggle and espToggle.Parent then
        espToggle.BackgroundColor3 = espOn and COLORS.Good or COLORS.Glass
        local st = espToggle:FindFirstChildOfClass("UIStroke")
        if st then
            st.Color = espOn and COLORS.Good or COLORS.TextDim
        end
    end
    if espKnob and espKnob.Parent then
        local target = espOn and UDim2.new(1, -25, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
        if CONFIG.Animations then
            TweenService:Create(espKnob, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = target}):Play()
        else
            espKnob.Position = target
        end
        espKnob.BackgroundColor3 = espOn and COLORS.Text or COLORS.TextDim
    end
end

local function setEsp(on)
    espOn = on and true or false
    for _, c in ipairs(espConns) do c:Disconnect() end
    espConns = {}
    if on then
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl ~= LP then
                if pl.Character then espApplyChar(pl.Character) end
                table.insert(espConns, pl.CharacterAdded:Connect(function(ch)
                    if espOn then espApplyChar(ch) end
                end))
            end
        end
        table.insert(espConns, Players.PlayerAdded:Connect(function(pl)
            if pl ~= LP then
                if pl.Character then espApplyChar(pl.Character) end
                table.insert(espConns, pl.CharacterAdded:Connect(function(ch)
                    if espOn then espApplyChar(ch) end
                end))
            end
        end))
        table.insert(espConns, Players.PlayerRemoving:Connect(function(pl)
            if pl.Character then espClearChar(pl.Character) end
        end))

        -- Реалтайм-цикл: дистанция, радуга, HP-полоски
        espLoopId = espLoopId + 1
        local myId = espLoopId
        tSpawn(function()
            while espOn and myId == espLoopId do
                pcall(function()
                    if espRainbow then
                        espFillColor = Color3.fromHSV((tick() % 6) / 6, 1, 1)
                    end
                    local myChar = LP.Character
                    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
                    for _, pl in ipairs(Players:GetPlayers()) do
                        if pl ~= LP then
                            local ch = pl.Character
                            if ch then
                                local has = ch:FindFirstChild("HubESP")
                                local ok = true
                                if ok and espTeamCheck and pl.Team ~= nil and pl.Team == LP.Team then ok = false end
                                if ok and espMaxDist > 0 then
                                    local tr = ch:FindFirstChild("HumanoidRootPart")
                                    ok = (myRoot ~= nil and tr ~= nil
                                        and (myRoot.Position - tr.Position).Magnitude <= espMaxDist)
                                end
                                if ok and not has then
                                    espApplyChar(ch)
                                elseif not ok and has then
                                    espClearChar(ch)
                                elseif ok and has then
                                    if espRainbow then
                                        local hh = ch:FindFirstChild("HubESP")
                                        if hh then
                                            hh.FillColor = espFillColor
                                        end
                                    end
                                    local tag = ch:FindFirstChild("HubESPTag")
                                    if tag then
                                        local distLbl = tag:FindFirstChild("EspDist")
                                        if distLbl and espShowDist then
                                            local tr2 = ch:FindFirstChild("HumanoidRootPart")
                                            local distTxt = ""
                                            if myRoot and tr2 then
                                                distTxt = tostring(math.floor((myRoot.Position - tr2.Position).Magnitude + 0.5)) .. " м"
                                            end
                                            if distLbl.Text ~= distTxt then
                                                distLbl.Text = distTxt
                                            end
                                        end
                                        if espNameTags then
                                            local hum = ch:FindFirstChildOfClass("Humanoid")
                                            local nameL = tag:FindFirstChild("EspName")
                                            if nameL then
                                                nameL.TextColor3 = espFillColor
                                            end
                                            if hum then
                                                local back = tag:FindFirstChild("EspHpBack")
                                                if back then
                                                    local fill = back:FindFirstChild("EspHpFill")
                                                    if fill then
                                                        local mx = hum.MaxHealth
                                                        if mx <= 0 then mx = 1 end
                                                        local frac = math.clamp(hum.Health / mx, 0, 1)
                                                        fill.Size = UDim2.new(frac, 0, 1, 0)
                                                        fill.BackgroundColor3 = Color3.fromRGB(255, 70, 80):Lerp(Color3.fromRGB(80, 220, 140), frac)
                                                    end
                                                end
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end)
                tWait(0.25)
            end
        end)
    else
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl.Character then espClearChar(pl.Character) end
        end
    end
    updateEspUI()
end

--=== FLY / ПОЛЁТ (TOGGLE + SPEED) ==========================
local flyOn = false
local flyConn = nil
local flyToggle, flyKnob, flyStatus
local flySpeedBox = nil
local flySpeed = 50
local flyNoclipOn = false
local flySmoothOn = false
local flyTiltOn = true
local flyAtt = nil
local flyVel = nil
local flyAlign = nil

local function applyFlyAlignSettings()
    if flyAlign and flyAlign.Parent then
        flyAlign.RigidityEnabled = not flySmoothOn
        flyAlign.Responsiveness = flySmoothOn and 25 or 200
    end
end

local function ensureFlyParts(root)
    if not flyAtt or not flyAtt.Parent then
        flyAtt = Instance.new("Attachment")
        flyAtt.Name = "HubFlyAtt"
        flyAtt.Parent = root
    end
    if not flyVel or not flyVel.Parent then
        flyVel = Instance.new("LinearVelocity")
        flyVel.Name = "HubFlyVel"
        flyVel.Attachment0 = flyAtt
        flyVel.RelativeTo = Enum.ActuatorRelativeTo.World
        flyVel.MaxForce = 1000000
        flyVel.VectorVelocity = Vector3.new(0, 0, 0)
        flyVel.Parent = root
    end
    if not flyAlign or not flyAlign.Parent then
        flyAlign = Instance.new("AlignOrientation")
        flyAlign.Name = "HubFlyAlign"
        flyAlign.Mode = Enum.OrientationAlignmentMode.OneAttachment
        flyAlign.Attachment0 = flyAtt
        flyAlign.RigidityEnabled = true
        flyAlign.MaxTorque = 1000000
        flyAlign.Responsiveness = 200
        flyAlign.CFrame = CFrame.new()
        flyAlign.Parent = root
    end
    applyFlyAlignSettings()
end

local function updateFlyUI()
    if flyStatus and flyStatus.Parent then
        flyStatus.Text = flyOn and "ВКЛ" or "ВЫКЛ"
        flyStatus.TextColor3 = flyOn and COLORS.Good or COLORS.TextDim
    end
    if flyToggle and flyToggle.Parent then
        flyToggle.BackgroundColor3 = flyOn and COLORS.Good or COLORS.Glass
        local st = flyToggle:FindFirstChildOfClass("UIStroke")
        if st then
            st.Color = flyOn and COLORS.Good or COLORS.TextDim
        end
    end
    if flyKnob and flyKnob.Parent then
        local target = flyOn and UDim2.new(1, -25, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
        if CONFIG.Animations then
            TweenService:Create(flyKnob, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = target}):Play()
        else
            flyKnob.Position = target
        end
        flyKnob.BackgroundColor3 = flyOn and COLORS.Text or COLORS.TextDim
    end
end

local function applyFlySpeed(val)
    val = tonumber(val) or flySpeed
    if val < 1 then val = 1 end
    if val > 500 then val = 500 end
    flySpeed = math.floor(val)
    if flySpeedBox and flySpeedBox.Parent then
        flySpeedBox.Text = tostring(flySpeed)
    end
end

local function setFly(on)
    flyOn = on and true or false
    if on then
        local char = LP.Character
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local root = char:FindFirstChild("HumanoidRootPart")
        if not hum or not root then return end

        pcall(function() hum.AutoRotate = false end)
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.Physics) end)
        ensureFlyParts(root)

        if not flyConn then
            flyConn = RunService.Stepped:Connect(function(_, dt)
                local ch = LP.Character
                if not ch then return end
                local h = ch:FindFirstChildOfClass("Humanoid")
                local rt = ch:FindFirstChild("HumanoidRootPart")
                if not h or not rt then return end
                local cam = workspace.CurrentCamera
                if not cam then return end

                pcall(function()
                    if h:GetState() ~= Enum.HumanoidStateType.Physics then
                        h:ChangeState(Enum.HumanoidStateType.Physics)
                    end
                end)

                ensureFlyParts(rt)
                if not flyVel or not flyVel.Parent then return end

                if flyNoclipOn then
                    for _, pp in ipairs(ch:GetDescendants()) do
                        if pp:IsA("BasePart") and pp.CanCollide then
                            pp.CanCollide = false
                        end
                    end
                end

                local look = cam.CFrame.LookVector
                local right = cam.CFrame.RightVector
                local flatLook = Vector3.new(look.X, 0, look.Z)
                if flatLook.Magnitude < 0.001 then
                    flatLook = Vector3.new(0, 0, -1)
                else
                    flatLook = flatLook.Unit
                end
                local flatRight = Vector3.new(right.X, 0, right.Z)
                if flatRight.Magnitude < 0.001 then
                    flatRight = Vector3.new(1, 0, 0)
                else
                    flatRight = flatRight.Unit
                end

                local mv = h.MoveDirection
                local f = 0
                local r = 0
                if mv.Magnitude > 0.001 then
                    f = mv:Dot(flatLook)
                    r = mv:Dot(flatRight)
                end

                local vel = look * f + right * r
                if vel.Magnitude > 0.001 then
                    vel = vel.Unit * flySpeed
                else
                    vel = Vector3.new(0, 0, 0)
                end

                local goingDown = false
                pcall(function()
                    goingDown = UIS:IsKeyDown(Enum.KeyCode.LeftControl)
                        or UIS:IsKeyDown(Enum.KeyCode.LeftShift)
                end)
                if goingDown then
                    vel = vel - Vector3.new(0, flySpeed, 0)
                end

                flyVel.VectorVelocity = vel

                -- Тело доворачивается в сторону камеры (AlignOrientation — без шатания).
                -- flyTiltOn: наклон за камерой; выключено — тело стоит ровно, только поворот.
                if flyAlign and flyAlign.Parent then
                    local targetDir = flyTiltOn and look or flatLook
                    local up = Vector3.new(0, 1, 0)
                    if math.abs(targetDir.Y) > 0.99 then
                        up = Vector3.new(0, 0, 1)
                    end
                    local okTilt, targetCF = pcall(function()
                        return CFrame.lookAt(Vector3.new(0, 0, 0), targetDir, up)
                    end)
                    if okTilt and targetCF then
                        flyAlign.CFrame = targetCF
                    end
                end
            end)
        end
    else
        if flyConn then
            flyConn:Disconnect()
            flyConn = nil
        end
        if flyNoclipOn and not noclipOn then
            local chOld = LP.Character
            if chOld then
                for _, pp in ipairs(chOld:GetDescendants()) do
                    if pp:IsA("BasePart") and pp.Name ~= "HumanoidRootPart" and not pp.CanCollide then
                        pp.CanCollide = true
                    end
                end
            end
        end
        if flyVel then
            flyVel:Destroy()
            flyVel = nil
        end
        if flyAlign then
            flyAlign:Destroy()
            flyAlign = nil
        end
        if flyAtt then
            flyAtt:Destroy()
            flyAtt = nil
        end
        local char = LP.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            local root = char:FindFirstChild("HumanoidRootPart")
            if hum then
                pcall(function() hum.AutoRotate = true end)
                pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
            end
            if root then
                pcall(function()
                    root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                end)
            end
        end
    end
    updateFlyUI()
end

--=== ОКНО НАСТРОЕК ESP (⚙) =================================
local function showEspSettings()
    if helpOverlay and helpOverlay.Parent then
        helpOverlay:Destroy()
        helpOverlay = nil
    end

    local overlay = Instance.new("Frame")
    overlay.Name = "EspSettingsOverlay"
    overlay.Size = UDim2.new(1, 0, 1, 0)
    overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    overlay.BackgroundTransparency = 0.6
    overlay.BorderSizePixel = 0
    overlay.ZIndex = 998
    overlay.Active = true
    overlay.Parent = mainFrame

    local popup = Instance.new("Frame")
    popup.Name = "EspSettingsPopup"
    popup.AnchorPoint = Vector2.new(0.5, 0.5)
    popup.Size = UDim2.new(0, 320, 1, -60)
    popup.Position = UDim2.new(0.5, 0, 0.5, 0)
    popup.BackgroundColor3 = COLORS.Panel
    popup.BorderSizePixel = 0
    popup.Active = true
    popup.ClipsDescendants = true
    popup.ZIndex = 999
    popup.Parent = overlay
    local pc = Instance.new("UICorner"); pc.CornerRadius = UDim.new(0, 10); pc.Parent = popup
    local ps = Instance.new("UIStroke"); ps.Color = COLORS.Accent; ps.Thickness = 2; ps.Parent = popup

    local pScroll = Instance.new("ScrollingFrame")
    pScroll.Name = "EspSettingsScroll"
    pScroll.Size = UDim2.new(1, -8, 1, -8)
    pScroll.Position = UDim2.new(0, 4, 0, 4)
    pScroll.BackgroundTransparency = 1
    pScroll.BorderSizePixel = 0
    pScroll.Active = true
    pScroll.ScrollingEnabled = true
    pScroll.ScrollBarThickness = uiBoost > 1 and 6 or 4
    pScroll.ScrollBarImageColor3 = COLORS.Accent
    pScroll.ScrollBarImageTransparency = 0
    pScroll.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
    pScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    pScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    pScroll.ScrollingDirection = Enum.ScrollingDirection.Y
    pScroll.ZIndex = 1000
    pScroll.Parent = popup

    local pPad = Instance.new("UIPadding")
    pPad.PaddingTop = UDim.new(0, 8)
    pPad.PaddingBottom = UDim.new(0, 8)
    pPad.PaddingLeft = UDim.new(0, 8)
    pPad.PaddingRight = UDim.new(0, 8)
    pPad.Parent = pScroll

    local pList = Instance.new("UIListLayout")
    pList.SortOrder = Enum.SortOrder.LayoutOrder
    pList.Padding = UDim.new(0, 10)
    pList.Parent = pScroll

    local function rowLabel(txt, order, big)
        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1, 0, 0, 20)
        l.BackgroundTransparency = 1
        l.Text = txt
        l.TextColor3 = COLORS.Accent
        l.Font = Enum.Font.GothamBold
        l.TextSize = big and 15 or 12
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.LayoutOrder = order
        l.ZIndex = 1000
        l.Parent = pScroll
        return l
    end

    rowLabel("НАСТРОЙКИ ESP", 0, true)

    -- 1. ЦВЕТ ПОДСВЕТКИ
    rowLabel("Цвет подсветки:", 1)

    local colorRow = Instance.new("Frame")
    colorRow.Size = UDim2.new(1, 0, 0, 0)
    colorRow.AutomaticSize = Enum.AutomaticSize.Y
    colorRow.BackgroundTransparency = 1
    colorRow.LayoutOrder = 2
    colorRow.Parent = pScroll

    local crLayout = Instance.new("UIGridLayout")
    crLayout.CellSize = UDim2.new(0, 44, 0, 34)
    crLayout.CellPadding = UDim2.new(0, 8, 0, 6)
    crLayout.SortOrder = Enum.SortOrder.LayoutOrder
    crLayout.Parent = colorRow

    local espColors = {
        {name = "Фиолет",    c = Color3.fromRGB(170, 85, 255)},
        {name = "Зелёный",   c = Color3.fromRGB(80, 220, 140)},
        {name = "Красный",   c = Color3.fromRGB(255, 70, 80)},
        {name = "Голубой",   c = Color3.fromRGB(0, 170, 230)},
        {name = "Белый",     c = Color3.fromRGB(240, 240, 255)},
        {name = "Жёлтый",    c = Color3.fromRGB(255, 220, 70)},
        {name = "Оранжевый", c = Color3.fromRGB(255, 140, 50)},
        {name = "Розовый",   c = Color3.fromRGB(255, 105, 180)},
        {name = "Бирюзовый", c = Color3.fromRGB(0, 230, 200)},
        {name = "Лаймовый",  c = Color3.fromRGB(140, 255, 90)},
        {name = "Синий",     c = Color3.fromRGB(60, 90, 255)},
        {name = "Тёмно-зелёный", c = Color3.fromRGB(30, 160, 90)},
        {name = "Малиновый", c = Color3.fromRGB(220, 40, 130)},
        {name = "Золотой",   c = Color3.fromRGB(212, 175, 55)},
        {name = "Серый",     c = Color3.fromRGB(160, 165, 175)}
    }

    local colorBtns = {}

    local function refreshColorBtns()
        for i, b in ipairs(colorBtns) do
            local st = b:FindFirstChildOfClass("UIStroke")
            if st then
                local active = (espFillColor == espColors[i].c)
                st.Color = active and COLORS.Text or COLORS.TextDim
                st.Thickness = active and 2 or 1
            end
        end
    end

    for i, ec in ipairs(espColors) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 44, 0, 34)
        b.BackgroundColor3 = ec.c
        b.Text = ""
        b.AutoButtonColor = false
        b.LayoutOrder = i
        b.ZIndex = 1001
        b.Parent = colorRow
        local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 8); bc.Parent = b
        local bs = Instance.new("UIStroke"); bs.Color = COLORS.TextDim; bs.Thickness = 1; bs.Parent = b
        colorBtns[i] = b

        b.Activated:Connect(function()
            espFillColor = ec.c
            refreshColorBtns()
            espReapplyAll()
            notify("ESP цвет: " .. ec.name)
        end)
    end

    refreshColorBtns()

    -- Тумблер настроек (тумблер у правого края строки)
    local function makeSettingToggle(txt, order, initial, onToggle)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 26)
        row.BackgroundTransparency = 1
        row.LayoutOrder = order
        row.Parent = pScroll

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -60, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = txt
        lbl.TextColor3 = COLORS.Text
        lbl.Font = Enum.Font.Gotham
        lbl.TextSize = 13
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.ZIndex = 1000
        lbl.Parent = row

        local tg = Instance.new("TextButton")
        tg.Size = UDim2.fromOffset(44, 22)
        tg.AnchorPoint = Vector2.new(1, 0.5)
        tg.Position = UDim2.new(1, 0, 0.5, 0)
        tg.BackgroundColor3 = initial and COLORS.Good or COLORS.Glass
        tg.Text = ""
        tg.AutoButtonColor = false
        tg.ZIndex = 1000
        tg.Parent = row
        local tgc = Instance.new("UICorner"); tgc.CornerRadius = UDim.new(1, 0); tgc.Parent = tg
        local tgs = Instance.new("UIStroke"); tgs.Color = initial and COLORS.Good or COLORS.TextDim; tgs.Thickness = 1; tgs.Transparency = 0.5; tgs.Parent = tg

        local kn = Instance.new("Frame")
        kn.Size = UDim2.fromOffset(16, 16)
        kn.AnchorPoint = Vector2.new(0, 0.5)
        kn.Position = initial and UDim2.new(1, -25, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
        kn.BackgroundColor3 = initial and COLORS.Text or COLORS.TextDim
        kn.BorderSizePixel = 0
        kn.ZIndex = 1001
        kn.Parent = tg
        local knc = Instance.new("UICorner"); knc.CornerRadius = UDim.new(1, 0); knc.Parent = kn

        tg.Activated:Connect(function()
            local v = onToggle()
            tg.BackgroundColor3 = v and COLORS.Good or COLORS.Glass
            tgs.Color = v and COLORS.Good or COLORS.TextDim
            kn.BackgroundColor3 = v and COLORS.Text or COLORS.TextDim
            local target = v and UDim2.new(1, -25, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
            if CONFIG.Animations then
                TweenService:Create(kn, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = target}):Play()
            else
                kn.Position = target
            end
            espReapplyAll()
        end)
    end

    -- 2. РАДУЖНЫЙ РЕЖИМ
    makeSettingToggle("Радужный режим:", 4, espRainbow, function()
        espRainbow = not espRainbow
        if espRainbow then
            notify("ESP: радужный вкл")
        else
            notify("ESP: радужный выкл")
        end
        return espRainbow
    end)

    -- 3. НИК + HP НАД ИГРОКАМИ
    makeSettingToggle("Ник + HP над игроками:", 5, espNameTags, function()
        espNameTags = not espNameTags
        if espNameTags then
            notify("ESP: ник + HP вкл")
        else
            notify("ESP: ник + HP выкл")
        end
        return espNameTags
    end)

    -- 4. ПОКАЗАТЬ РАССТОЯНИЕ
    makeSettingToggle("Показать расстояние:", 6, espShowDist, function()
        espShowDist = not espShowDist
        if espShowDist then
            notify("ESP: расстояние вкл")
        else
            notify("ESP: расстояние выкл")
        end
        return espShowDist
    end)

    -- 5. ПРОЗРАЧНОСТЬ ПОДСВЕТКИ (ТЕКСТОВОЕ ПОЛЕ)
    rowLabel("Прозрачность подсветки (0–100%):", 7)

    local transRow = Instance.new("Frame")
    transRow.Size = UDim2.new(1, 0, 0, 32)
    transRow.BackgroundTransparency = 1
    transRow.LayoutOrder = 8
    transRow.Parent = pScroll

    local transBox = Instance.new("TextBox")
    transBox.Size = UDim2.new(0, 64, 1, 0)
    transBox.BackgroundColor3 = COLORS.Glass
    transBox.Text = tostring(math.floor(espFillTransparency * 100 + 0.5))
    transBox.TextColor3 = COLORS.Text
    transBox.PlaceholderText = "60"
    transBox.Font = Enum.Font.GothamSemibold
    transBox.TextSize = 14
    transBox.ClearTextOnFocus = true
    transBox.ZIndex = 1000
    transBox.Parent = transRow
    local tbc = Instance.new("UICorner"); tbc.CornerRadius = UDim.new(0, 6); tbc.Parent = transBox
    local tbs = Instance.new("UIStroke"); tbs.Color = COLORS.Accent; tbs.Thickness = 1; tbs.Transparency = 0.5; tbs.Parent = transBox

    local transHint = Instance.new("TextLabel")
    transHint.Size = UDim2.new(1, -76, 1, 0)
    transHint.Position = UDim2.new(0, 72, 0, 0)
    transHint.BackgroundTransparency = 1
    transHint.Text = "% заливки (0 = ярко)"
    transHint.TextColor3 = COLORS.TextDim
    transHint.Font = Enum.Font.Gotham
    transHint.TextSize = 12
    transHint.TextXAlignment = Enum.TextXAlignment.Left
    transHint.ZIndex = 1000
    transHint.Parent = transRow

    transBox.FocusLost:Connect(function(enterPressed)
        local v = tonumber(transBox.Text)
        if not v then
            transBox.Text = tostring(math.floor(espFillTransparency * 100 + 0.5))
            if enterPressed then
                notify("Ошибка: введите число!", "Close")
            end
            return
        end
        if v < 0 then v = 0 end
        if v > 100 then v = 100 end
        espFillTransparency = v / 100
        transBox.Text = tostring(math.floor(v + 0.5))
        espReapplyAll()
        if enterPressed then
            notify("ESP: прозрачность " .. math.floor(v + 0.5) .. "%")
        end
    end)

    -- 6. МАКС. ДИСТАНЦИЯ
    rowLabel("Макс. дистанция (студы):", 9)

    local distRow = Instance.new("Frame")
    distRow.Size = UDim2.new(1, 0, 0, 32)
    distRow.BackgroundTransparency = 1
    distRow.LayoutOrder = 10
    distRow.Parent = pScroll

    local drLayout = Instance.new("UIListLayout")
    drLayout.FillDirection = Enum.FillDirection.Horizontal
    drLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
    drLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    drLayout.Padding = UDim.new(0, 8)
    drLayout.SortOrder = Enum.SortOrder.LayoutOrder
    drLayout.Parent = distRow

    local dists = {
        {txt = "50",  val = 50},
        {txt = "100", val = 100},
        {txt = "200", val = 200},
        {txt = "∞",   val = 0}
    }

    local distBtns = {}

    local function refreshDistBtns()
        for i, b in ipairs(distBtns) do
            local st = b:FindFirstChildOfClass("UIStroke")
            if st then
                local active = (espMaxDist == dists[i].val)
                st.Color = active and COLORS.Good or COLORS.TextDim
                st.Thickness = active and 2 or 1
                b.TextColor3 = active and COLORS.Good or COLORS.TextDim
            end
        end
    end

    for i, d in ipairs(dists) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 62, 0, 32)
        b.BackgroundColor3 = COLORS.Glass
        b.Text = d.txt
        b.TextColor3 = COLORS.TextDim
        b.Font = Enum.Font.GothamBold
        b.TextSize = 13
        b.LayoutOrder = i
        b.ZIndex = 1001
        b.Parent = distRow
        local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 8); bc.Parent = b
        local bs = Instance.new("UIStroke"); bs.Color = COLORS.TextDim; bs.Thickness = 1; bs.Transparency = 0.3; bs.Parent = b
        distBtns[i] = b

        b.Activated:Connect(function()
            espMaxDist = d.val
            refreshDistBtns()
            espReapplyAll()
            if d.val > 0 then
                notify("ESP: дистанция " .. d.txt)
            else
                notify("ESP: без ограничений")
            end
        end)
    end

    refreshDistBtns()

    -- КНОПКА ЗАКРЫТЬ
    local closeB = Instance.new("TextButton")
    closeB.Size = UDim2.new(0, 120, 0, 34)
    closeB.BackgroundColor3 = COLORS.Close
    closeB.Text = "Закрыть"
    closeB.TextColor3 = COLORS.Text
    closeB.Font = Enum.Font.GothamBold
    closeB.TextSize = 13
    closeB.LayoutOrder = 11
    closeB.ZIndex = 1000
    closeB.Parent = pScroll
    local cbC = Instance.new("UICorner"); cbC.CornerRadius = UDim.new(0, 6); cbC.Parent = closeB

    local function closeWin()
        overlay:Destroy()
        helpOverlay = nil
    end

    closeB.Activated:Connect(closeWin)

    overlay.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            closeWin()
        end
    end)

    helpOverlay = overlay
end

--=== ОКНО НАСТРОЕК ПОЛЁТА (⚙) ==============================
local function showFlySettings()
    if helpOverlay and helpOverlay.Parent then
        helpOverlay:Destroy()
        helpOverlay = nil
    end

    local overlay = Instance.new("Frame")
    overlay.Name = "FlySettingsOverlay"
    overlay.Size = UDim2.new(1, 0, 1, 0)
    overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    overlay.BackgroundTransparency = 0.6
    overlay.BorderSizePixel = 0
    overlay.ZIndex = 998
    overlay.Active = true
    overlay.Parent = mainFrame

    local popup = Instance.new("Frame")
    popup.Name = "FlySettingsPopup"
    popup.AnchorPoint = Vector2.new(0.5, 0.5)
    popup.Size = UDim2.new(0, 320, 1, -60)
    popup.Position = UDim2.new(0.5, 0, 0.5, 0)
    popup.BackgroundColor3 = COLORS.Panel
    popup.BorderSizePixel = 0
    popup.Active = true
    popup.ClipsDescendants = true
    popup.ZIndex = 999
    popup.Parent = overlay
    local pc = Instance.new("UICorner"); pc.CornerRadius = UDim.new(0, 10); pc.Parent = popup
    local ps = Instance.new("UIStroke"); ps.Color = COLORS.Accent; ps.Thickness = 2; ps.Parent = popup

    local pScroll = Instance.new("ScrollingFrame")
    pScroll.Name = "FlySettingsScroll"
    pScroll.Size = UDim2.new(1, -8, 1, -8)
    pScroll.Position = UDim2.new(0, 4, 0, 4)
    pScroll.BackgroundTransparency = 1
    pScroll.BorderSizePixel = 0
    pScroll.Active = true
    pScroll.ScrollingEnabled = true
    pScroll.ScrollBarThickness = uiBoost > 1 and 6 or 4
    pScroll.ScrollBarImageColor3 = COLORS.Accent
    pScroll.ScrollBarImageTransparency = 0
    pScroll.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
    pScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    pScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    pScroll.ScrollingDirection = Enum.ScrollingDirection.Y
    pScroll.ZIndex = 1000
    pScroll.Parent = popup

    local pPad = Instance.new("UIPadding")
    pPad.PaddingTop = UDim.new(0, 8)
    pPad.PaddingBottom = UDim.new(0, 8)
    pPad.PaddingLeft = UDim.new(0, 8)
    pPad.PaddingRight = UDim.new(0, 8)
    pPad.Parent = pScroll

    local pList = Instance.new("UIListLayout")
    pList.SortOrder = Enum.SortOrder.LayoutOrder
    pList.Padding = UDim.new(0, 10)
    pList.Parent = pScroll

    -- Подсказка внутри окна настроек (не трогает helpOverlay —
    -- окно настроек остаётся открытым под ней)
    local function showLocalHelp(titleTxt, descTxt)
        local old = overlay:FindFirstChild("FlyLocalHelp")
        if old then old:Destroy() end

        local dim = Instance.new("Frame")
        dim.Name = "FlyLocalHelp"
        dim.Size = UDim2.new(1, 0, 1, 0)
        dim.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        dim.BackgroundTransparency = 0.45
        dim.BorderSizePixel = 0
        dim.Active = true
        dim.ZIndex = 1200
        dim.Parent = overlay

        local box = Instance.new("Frame")
        box.AnchorPoint = Vector2.new(0.5, 0.5)
        box.Size = UDim2.new(0, 300, 0, 0)
        box.AutomaticSize = Enum.AutomaticSize.Y
        box.Position = UDim2.new(0.5, 0, 0.5, 0)
        box.BackgroundColor3 = COLORS.Panel
        box.BorderSizePixel = 0
        box.Active = true
        box.ZIndex = 1201
        box.Parent = dim
        local bxc = Instance.new("UICorner"); bxc.CornerRadius = UDim.new(0, 10); bxc.Parent = box
        local bxs = Instance.new("UIStroke"); bxs.Color = COLORS.Accent; bxs.Thickness = 2; bxs.Parent = box

        local bPad = Instance.new("UIPadding")
        bPad.PaddingTop = UDim.new(0, 12)
        bPad.PaddingBottom = UDim.new(0, 12)
        bPad.PaddingLeft = UDim.new(0, 14)
        bPad.PaddingRight = UDim.new(0, 14)
        bPad.Parent = box

        local bList = Instance.new("UIListLayout")
        bList.Padding = UDim.new(0, 10)
        bList.SortOrder = Enum.SortOrder.LayoutOrder
        bList.HorizontalAlignment = Enum.HorizontalAlignment.Center
        bList.Parent = box

        local lt = Instance.new("TextLabel")
        lt.Size = UDim2.new(1, 0, 0, 22)
        lt.BackgroundTransparency = 1
        lt.Text = titleTxt
        lt.TextColor3 = COLORS.Accent
        lt.Font = Enum.Font.GothamBlack
        lt.TextSize = 15
        lt.TextWrapped = true
        lt.TextXAlignment = Enum.TextXAlignment.Left
        lt.LayoutOrder = 1
        lt.ZIndex = 1202
        lt.Parent = box

        local bt = Instance.new("TextLabel")
        bt.Size = UDim2.new(1, 0, 0, 0)
        bt.AutomaticSize = Enum.AutomaticSize.Y
        bt.BackgroundTransparency = 1
        bt.Text = descTxt
        bt.TextColor3 = COLORS.Text
        bt.Font = Enum.Font.Gotham
        bt.TextSize = 13
        bt.TextWrapped = true
        bt.TextYAlignment = Enum.TextYAlignment.Top
        bt.TextXAlignment = Enum.TextXAlignment.Left
        bt.LayoutOrder = 2
        bt.ZIndex = 1202
        bt.Parent = box

        local cb = Instance.new("TextButton")
        cb.Size = UDim2.new(0, 120, 0, 34)
        cb.BackgroundColor3 = COLORS.Close
        cb.Text = "Закрыть"
        cb.TextColor3 = COLORS.Text
        cb.Font = Enum.Font.GothamBold
        cb.TextSize = 12
        cb.LayoutOrder = 3
        cb.ZIndex = 1202
        cb.Parent = box
        local cbc = Instance.new("UICorner"); cbc.CornerRadius = UDim.new(0, 6); cbc.Parent = cb

        local function closeHelp()
            dim:Destroy()
        end

        cb.Activated:Connect(closeHelp)
        dim.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                closeHelp()
            end
        end)
    end

    local function rowLabel(txt, order, big)
        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1, 0, 0, 20)
        l.BackgroundTransparency = 1
        l.Text = txt
        l.TextColor3 = COLORS.Accent
        l.Font = Enum.Font.GothamBold
        l.TextSize = big and 15 or 12
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.LayoutOrder = order
        l.ZIndex = 1000
        l.Parent = pScroll
        return l
    end

    rowLabel("НАСТРОЙКИ ПОЛЁТА", 0, true)

    local function makeFlyToggle(txt, order, initial, onToggle, helpTitle, helpDesc)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 26)
        row.BackgroundTransparency = 1
        row.LayoutOrder = order
        row.Parent = pScroll

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -104, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = txt
        lbl.TextColor3 = COLORS.Text
        lbl.Font = Enum.Font.Gotham
        lbl.TextSize = 13
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.ZIndex = 1000
        lbl.Parent = row

        local tg = Instance.new("TextButton")
        tg.Size = UDim2.fromOffset(44, 22)
        tg.AnchorPoint = Vector2.new(1, 0.5)
        tg.Position = UDim2.new(1, 0, 0.5, 0)
        tg.BackgroundColor3 = initial and COLORS.Good or COLORS.Glass
        tg.Text = ""
        tg.AutoButtonColor = false
        tg.ZIndex = 1000
        tg.Parent = row
        local tgc = Instance.new("UICorner"); tgc.CornerRadius = UDim.new(1, 0); tgc.Parent = tg
        local tgs = Instance.new("UIStroke"); tgs.Color = initial and COLORS.Good or COLORS.TextDim; tgs.Thickness = 1; tgs.Transparency = 0.5; tgs.Parent = tg

        local kn = Instance.new("Frame")
        kn.Size = UDim2.fromOffset(16, 16)
        kn.AnchorPoint = Vector2.new(0, 0.5)
        kn.Position = initial and UDim2.new(1, -25, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
        kn.BackgroundColor3 = initial and COLORS.Text or COLORS.TextDim
        kn.BorderSizePixel = 0
        kn.ZIndex = 1001
        kn.Parent = tg
        local knc = Instance.new("UICorner"); knc.CornerRadius = UDim.new(1, 0); knc.Parent = kn

        if helpTitle then
            local hb = Instance.new("TextButton")
            hb.Size = UDim2.fromOffset(20, 20)
            hb.AnchorPoint = Vector2.new(1, 0.5)
            hb.Position = UDim2.new(1, -(44 + 8), 0.5, 0)
            hb.BackgroundColor3 = COLORS.Glass
            hb.Text = "i"
            hb.TextColor3 = COLORS.Accent
            hb.Font = Enum.Font.GothamBlack
            hb.TextSize = 12
            hb.AutoButtonColor = false
            hb.ZIndex = 1001
            hb.Parent = row
            local hbc = Instance.new("UICorner"); hbc.CornerRadius = UDim.new(1, 0); hbc.Parent = hb
            local hbs = Instance.new("UIStroke"); hbs.Color = COLORS.Accent; hbs.Thickness = 1; hbs.Transparency = 0.3; hbs.Parent = hb
            hb.Activated:Connect(function()
                showLocalHelp(helpTitle, helpDesc)
            end)
        end

        tg.Activated:Connect(function()
            local v = onToggle()
            tg.BackgroundColor3 = v and COLORS.Good or COLORS.Glass
            tgs.Color = v and COLORS.Good or COLORS.TextDim
            kn.BackgroundColor3 = v and COLORS.Text or COLORS.TextDim
            local target = v and UDim2.new(1, -25, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
            if CONFIG.Animations then
                TweenService:Create(kn, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = target}):Play()
            else
                kn.Position = target
            end
        end)
    end

    -- 1. ПОЛЁТ + НОКЛИП (+ «i» с описанием режима)
    makeFlyToggle("Полёт + ноклип:", 1, flyNoclipOn, function()
        flyNoclipOn = not flyNoclipOn
        if flyNoclipOn then
            if flyOn then
                notify("Полёт + ноклип вкл", "Good")
            else
                notify("Полёт + ноклип вкл (при следующем полёте)")
            end
        else
            if flyOn and not noclipOn then
                local chNow = LP.Character
                if chNow then
                    for _, pp in ipairs(chNow:GetDescendants()) do
                        if pp:IsA("BasePart") and pp.Name ~= "HumanoidRootPart" and not pp.CanCollide then
                            pp.CanCollide = true
                        end
                    end
                end
            end
            notify("Полёт + ноклип выкл")
        end
        return flyNoclipOn
    end,
    "Что такое «Полёт + ноклип»?",
    "Режим для полёта: пока он включён, при полёте твоё тело проходит сквозь стены, двери и любые препятствия — как призрак.\n\n" ..
    "• Работает только вместе с полётом (тумблер Fly).\n" ..
    "• При выключении полёта коллизии возвращаются сами.\n" ..
    "• Отдельный тумблер NoClip не зависит от этой настройки.")

    -- 2. ПЛАВНОСТЬ ПОВОРОТА
    makeFlyToggle("Плавность поворота:", 2, flySmoothOn, function()
        flySmoothOn = not flySmoothOn
        applyFlyAlignSettings()
        if flySmoothOn then
            notify("Полёт: плавный поворот")
        else
            notify("Полёт: жёсткий поворот")
        end
        return flySmoothOn
    end)

    -- 3. НАКЛОН ТЕЛА ЗА КАМЕРОЙ
    makeFlyToggle("Наклон тела за камерой:", 3, flyTiltOn, function()
        flyTiltOn = not flyTiltOn
        if flyTiltOn then
            notify("Полёт: наклон тела вкл")
        else
            notify("Полёт: тело стоит ровно")
        end
        return flyTiltOn
    end)

    -- КНОПКА ЗАКРЫТЬ
    local closeB = Instance.new("TextButton")
    closeB.Size = UDim2.new(0, 120, 0, 34)
    closeB.BackgroundColor3 = COLORS.Close
    closeB.Text = "Закрыть"
    closeB.TextColor3 = COLORS.Text
    closeB.Font = Enum.Font.GothamBold
    closeB.TextSize = 13
    closeB.LayoutOrder = 8
    closeB.ZIndex = 1000
    closeB.Parent = pScroll
    local cbC = Instance.new("UICorner"); cbC.CornerRadius = UDim.new(0, 6); cbC.Parent = closeB

    local function closeWin()
        overlay:Destroy()
        helpOverlay = nil
    end

    closeB.Activated:Connect(closeWin)

    overlay.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            closeWin()
        end
    end)

    helpOverlay = overlay
end

local TOUCH_MODE = uiBoost > 1
local BTN_CONTROL = TOUCH_MODE and 44 or 32
local BTN_HELP = TOUCH_MODE and 28 or 18
local BTN_PRESET = TOUCH_MODE and 52 or 45
local PRESET_TEXT = TOUCH_MODE and 11 or 10

local function makeHelpBtn(parentRow, helpTitle, helpDesc)
    local hb = Instance.new("TextButton")
    hb.Size = UDim2.fromOffset(BTN_HELP, BTN_HELP)
    hb.AnchorPoint = Vector2.new(1, 0.5)
    hb.Position = UDim2.new(1, -2, 0.5, 0)
    hb.BackgroundColor3 = COLORS.Glass
    hb.Text = "i"
    hb.TextColor3 = COLORS.Accent
    hb.Font = Enum.Font.GothamBlack
    hb.TextSize = TOUCH_MODE and 14 or 12
    hb.ZIndex = 5
    hb.Parent = parentRow
    local hc = Instance.new("UICorner"); hc.CornerRadius = UDim.new(1, 0); hc.Parent = hb
    local hs = Instance.new("UIStroke"); hs.Color = COLORS.Accent; hs.Thickness = 1; hs.Transparency = 0.3; hs.Parent = hb

    hb.Activated:Connect(function()
        showHelp(helpTitle, helpDesc)
    end)
end

local function makeGearBtn(parentRow, onActivate)
    local gb = Instance.new("TextButton")
    gb.Size = UDim2.fromOffset(BTN_HELP, BTN_HELP)
    gb.AnchorPoint = Vector2.new(1, 0.5)
    gb.Position = UDim2.new(1, -(BTN_HELP + 4), 0.5, 0)
    gb.BackgroundColor3 = COLORS.Glass
    gb.Text = "⚙"
    gb.TextColor3 = COLORS.TextDim
    gb.Font = Enum.Font.GothamBold
    gb.TextSize = TOUCH_MODE and 14 or 12
    gb.ZIndex = 5
    gb.Parent = parentRow
    local gc = Instance.new("UICorner"); gc.CornerRadius = UDim.new(1, 0); gc.Parent = gb
    local gst = Instance.new("UIStroke"); gst.Color = COLORS.TextDim; gst.Thickness = 1; gst.Transparency = 0.3; gst.Parent = gb

    if onActivate then
        gb.Activated:Connect(onActivate)
    end
end

--=== 4.40: НОВЫЕ ФУНКЦИИ — Infinity Jump, Anti-AFK, Fullbright, No Fog,
--=== эффекты, зум, время суток, метки, Rejoin ===
-- 5.23: состояния функций собраны в таблицу NF (лимит Luau: 200 регистров)
local NF = {}
NF.infJumpOn = false
NF.infJumpConn = nil
NF.antiAfkOn = false
NF.afkConn = nil
NF.fullbrightOn = false
NF.fbSaved = nil
NF.noFogOn = false
NF.nfSaved = nil
NF.nfAtmSaved = {}
NF.noEffectsOn = false
NF.fxSaved = {}
NF.fxConn = nil
NF.zoomUnlockedOn = false
NF.zoomSaved = nil
NF.timeCustomOn = false
NF.timeSaved = nil
NF.timePreset = 0
local wpFolder = nil
local wpTool = nil
local wpList = {}
local wpIndex = 0
-- 4.44: зум первого лица — состояние + мини-панель на экране
-- 5.23: зум первого лица — состояние в таблице FZ (лимит Luau: 200 регистров)
local FZ = {}
FZ.on = false
FZ.panel = nil
FZ.disp = nil
FZ.steps = { 1, 1.5, 2, 3, 4, 6, 8, 10 }
FZ.step = 1
FZ.fovSaved = nil
local VirtualUser = game:GetService("VirtualUser")
local Lighting = game:GetService("Lighting")
local MarketplaceService = game:GetService("MarketplaceService")

local FX_CLASSES = {
    ColorCorrectionEffect = true,
    BlurEffect = true,
    SunRaysEffect = true,
    BloomEffect = true,
    DepthOfFieldEffect = true
}

local function setInfJump(on)
    NF.infJumpOn = on
    if on then
        if not NF.infJumpConn then
            NF.infJumpConn = UIS.JumpRequest:Connect(function()
                if not NF.infJumpOn then return end
                local ch = LP.Character
                local h = ch and ch:FindFirstChildOfClass("Humanoid")
                if h and h.Health > 0 then
                    pcall(function()
                        h:ChangeState(Enum.HumanoidStateType.Jumping)
                    end)
                end
            end)
        end
    else
        if NF.infJumpConn then
            NF.infJumpConn:Disconnect()
            NF.infJumpConn = nil
        end
    end
end

local function setAntiAfk(on)
    NF.antiAfkOn = on
    if on then
        if not NF.afkConn then
            NF.afkConn = LP.Idled:Connect(function()
                if not NF.antiAfkOn then return end
                pcall(function()
                    VirtualUser:CaptureController()
                    VirtualUser:ClickButton2(Vector2.new())
                end)
            end)
        end
    else
        if NF.afkConn then
            NF.afkConn:Disconnect()
            NF.afkConn = nil
        end
    end
end

local function setFullbright(on)
    NF.fullbrightOn = on
    if on then
        if not NF.fbSaved then
            NF.fbSaved = {
                amb = Lighting.Ambient,
                out = Lighting.OutdoorAmbient,
                br = Lighting.Brightness,
                shadows = Lighting.GlobalShadows
            }
        end
        pcall(function()
            Lighting.Ambient = Color3.new(1, 1, 1)
            Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
            Lighting.Brightness = 3
            Lighting.GlobalShadows = false
        end)
    else
        if NF.fbSaved then
            pcall(function()
                Lighting.Ambient = NF.fbSaved.amb
                Lighting.OutdoorAmbient = NF.fbSaved.out
                Lighting.Brightness = NF.fbSaved.br
                Lighting.GlobalShadows = NF.fbSaved.shadows
            end)
        end
    end
end

local function setNoFog(on)
    NF.noFogOn = on
    if on then
        if not NF.nfSaved then
            NF.nfSaved = { fs = Lighting.FogStart, fe = Lighting.FogEnd, fc = Lighting.FogColor }
            NF.nfAtmSaved = {}
            pcall(function()
                for _, a in ipairs(Lighting:GetChildren()) do
                    if a:IsA("Atmosphere") then
                        table.insert(NF.nfAtmSaved, { a = a, d = a.Density, h = a.Haze, g = a.Glare })
                    end
                end
            end)
        end
        pcall(function()
            Lighting.FogEnd = 100000
            Lighting.FogStart = 0
            for _, e in ipairs(NF.nfAtmSaved) do
                pcall(function()
                    e.a.Density = 0
                    e.a.Haze = 0
                    e.a.Glare = 0
                end)
            end
        end)
    else
        if NF.nfSaved then
            pcall(function()
                Lighting.FogStart = NF.nfSaved.fs
                Lighting.FogEnd = NF.nfSaved.fe
                Lighting.FogColor = NF.nfSaved.fc
                for _, e in ipairs(NF.nfAtmSaved) do
                    pcall(function()
                        e.a.Density = e.d
                        e.a.Haze = e.h
                        e.a.Glare = e.g
                    end)
                end
            end)
            NF.nfAtmSaved = {}
        end
    end
end

local function setNoEffects(on)
    NF.noEffectsOn = on
    if on then
        NF.fxSaved = {}
        pcall(function()
            for _, cont in ipairs({ Lighting, workspace.CurrentCamera }) do
                if cont then
                    for _, e in ipairs(cont:GetDescendants()) do
                        if FX_CLASSES[e.ClassName] then
                            local en = true
                            pcall(function() en = e.Enabled end)
                            NF.fxSaved[#NF.fxSaved + 1] = e
                            pcall(function() e.Enabled = false end)
                        end
                    end
                end
            end
        end)
        if not NF.fxConn then
            NF.fxConn = Lighting.ChildAdded:Connect(function(c)
                if NF.noEffectsOn and FX_CLASSES[c.ClassName] then
                    tWait(0.1)
                    pcall(function() c.Enabled = false end)
                end
            end)
        end
    else
        if NF.fxConn then
            NF.fxConn:Disconnect()
            NF.fxConn = nil
        end
        for _, e in ipairs(NF.fxSaved) do
            pcall(function()
                if e and e.Parent then
                    e.Enabled = true
                end
            end)
        end
        NF.fxSaved = {}
    end
end

-- 4.44: ЗУМ РАЗДЕЛЁН — тумблер выше только ОТДАЛЯЕТ камеру (третье лицо),
-- а приближение (бинокль) — отдельная карточка с кнопками + и −.
local function setZoomUnlock(on)
    NF.zoomUnlockedOn = on
    if on then
        if not NF.zoomSaved then
            NF.zoomSaved = {
                mx = LP.CameraMaxZoomDistance,
                mn = LP.CameraMinZoomDistance
            }
        end
        pcall(function()
            LP.CameraMaxZoomDistance = 5000
            LP.CameraMinZoomDistance = 0.5
        end)
    else
        if NF.zoomSaved then
            pcall(function()
                LP.CameraMaxZoomDistance = NF.zoomSaved.mx
                LP.CameraMinZoomDistance = NF.zoomSaved.mn
            end)
        end
    end
end

-- 4.44: ЗУМ ПЕРВОГО ЛИЦА — кнопки + (приблизить) и − (отдалить до нормы)
local function ensureFovBase()
    if FZ.fovSaved == nil then
        pcall(function()
            FZ.fovSaved = workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView or 70
        end)
    end
    return FZ.fovSaved or 70
end

local function applyFpZoom()
    local base = ensureFovBase()
    pcall(function()
        if workspace.CurrentCamera then
            if FZ.step <= 1 then
                workspace.CurrentCamera.FieldOfView = base
            else
                workspace.CurrentCamera.FieldOfView = math.clamp(base / FZ.steps[FZ.step], 5, 120)
            end
        end
    end)
end

local function fpZoomUp()
    if FZ.step < #FZ.steps then
        FZ.step = FZ.step + 1
        applyFpZoom()
    end
    return FZ.steps[FZ.step]
end

local function fpZoomDown()
    if FZ.step > 1 then
        FZ.step = FZ.step - 1
        applyFpZoom()
    end
    return FZ.steps[FZ.step]
end

local function resetFpZoom()
    FZ.step = 1
    applyFpZoom()
end

-- 4.44: МИНИ-ПАНЕЛЬ зума первого лица — маленькая панелька прямо на экране (не внутри хаба),
-- видна только когда зум первого лица включён; «+» приближает, «−» возвращает нормальный обзор.
local function ensureFpZoomPanel()
    if FZ.panel and FZ.panel.Parent then
        return FZ.panel
    end
    FZ.panel = Instance.new("Frame")
    FZ.panel.Name = "GLUH_FpZoomPanel"
    FZ.panel.Size = UDim2.new(0, 48, 0, 168)
    FZ.panel.Position = UDim2.new(1, -62, 0.5, -84)
    FZ.panel.BackgroundColor3 = COLORS.Panel
    FZ.panel.BackgroundTransparency = 0.35
    FZ.panel.BorderSizePixel = 0
    FZ.panel.Visible = false
    FZ.panel.ZIndex = 50
    FZ.panel.Parent = gui
    local fpc = Instance.new("UICorner")
    fpc.CornerRadius = UDim.new(0, 10)
    fpc.Parent = FZ.panel
    local fps = Instance.new("UIStroke")
    fps.Color = COLORS.Accent
    fps.Thickness = 1
    fps.Transparency = 0.4
    fps.Parent = FZ.panel

    local fpl = Instance.new("UIListLayout")
    fpl.FillDirection = Enum.FillDirection.Vertical
    fpl.HorizontalAlignment = Enum.HorizontalAlignment.Center
    fpl.VerticalAlignment = Enum.VerticalAlignment.Center
    fpl.SortOrder = Enum.SortOrder.LayoutOrder
    fpl.Padding = UDim.new(0, 6)
    fpl.Parent = FZ.panel

    local fpzCap = Instance.new("TextLabel")
    fpzCap.Size = UDim2.new(0, 40, 0, 14)
    fpzCap.BackgroundTransparency = 1
    fpzCap.Text = "ЗУМ"
    fpzCap.TextColor3 = COLORS.TextDim
    fpzCap.Font = Enum.Font.GothamBold
    fpzCap.TextSize = 10
    fpzCap.LayoutOrder = 1
    fpzCap.Parent = FZ.panel

    local fpzPlus = Instance.new("TextButton")
    fpzPlus.Size = UDim2.new(0, 36, 0, 36)
    fpzPlus.BackgroundColor3 = COLORS.Glass
    fpzPlus.Text = "+"
    fpzPlus.TextColor3 = COLORS.Good
    fpzPlus.Font = Enum.Font.GothamBlack
    fpzPlus.TextSize = 20
    fpzPlus.LayoutOrder = 2
    fpzPlus.Parent = FZ.panel
    local fppc = Instance.new("UICorner")
    fppc.CornerRadius = UDim.new(0, 8)
    fppc.Parent = fpzPlus
    local fpps = Instance.new("UIStroke")
    fpps.Color = COLORS.Good
    fpps.Thickness = 1
    fpps.Transparency = 0.5
    fpps.Parent = fpzPlus

    FZ.disp = Instance.new("TextLabel")
    FZ.disp.Size = UDim2.new(0, 36, 0, 18)
    FZ.disp.BackgroundTransparency = 1
    FZ.disp.Text = "x1.0"
    FZ.disp.TextColor3 = COLORS.Accent
    FZ.disp.Font = Enum.Font.GothamBold
    FZ.disp.TextSize = 11
    FZ.disp.LayoutOrder = 3
    FZ.disp.Parent = FZ.panel

    local fpzMinus = Instance.new("TextButton")
    fpzMinus.Size = UDim2.new(0, 36, 0, 36)
    fpzMinus.BackgroundColor3 = COLORS.Glass
    fpzMinus.Text = "−"
    fpzMinus.TextColor3 = COLORS.Close
    fpzMinus.Font = Enum.Font.GothamBlack
    fpzMinus.TextSize = 20
    fpzMinus.LayoutOrder = 4
    fpzMinus.Parent = FZ.panel
    local fpmc = Instance.new("UICorner")
    fpmc.CornerRadius = UDim.new(0, 8)
    fpmc.Parent = fpzMinus
    local fpms = Instance.new("UIStroke")
    fpms.Color = COLORS.Close
    fpms.Thickness = 1
    fpms.Transparency = 0.5
    fpms.Parent = fpzMinus

    -- 4.46: панельку можно перетаскивать пальцем с ЛЮБОГО места — включая кнопки:
    -- короткий тап по кнопке = нажатие, движение пальцем дальше 8 пикселей = перетаскивание (клик подавляется)
    local fpzDragging = false
    local fpzMoved = false
    local fpzDragStart, fpzStartPos
    local function fpzAttachDrag(obj)
        obj.Active = true
        obj.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                fpzDragging = true
                fpzMoved = false
                fpzDragStart = input.Position
                fpzStartPos = FZ.panel.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        fpzDragging = false
                    end
                end)
            end
        end)
    end
    fpzAttachDrag(FZ.panel)
    fpzAttachDrag(fpzCap)
    fpzAttachDrag(FZ.disp)
    fpzAttachDrag(fpzPlus)
    fpzAttachDrag(fpzMinus)
    UIS.InputChanged:Connect(function(input)
        if fpzDragging
            and (input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - fpzDragStart
            if math.abs(delta.X) > 8 or math.abs(delta.Y) > 8 then
                fpzMoved = true
                FZ.panel.Position = UDim2.new(
                    fpzStartPos.X.Scale, fpzStartPos.X.Offset + delta.X,
                    fpzStartPos.Y.Scale, fpzStartPos.Y.Offset + delta.Y)
            end
        end
    end)

    local function fpzRefresh()
        if FZ.disp then
            FZ.disp.Text = string.format("x%.1f", FZ.steps[FZ.step])
        end
    end

    fpzPlus.Activated:Connect(function()
        if fpzMoved then
            fpzMoved = false
            return
        end
        local before = FZ.step
        fpZoomUp()
        fpzRefresh()
        if FZ.step == before then
            notify("Максимум зума: x" .. string.format("%.1f", FZ.steps[FZ.step]), "Warn")
        else
            notify("Зум: x" .. string.format("%.1f", FZ.steps[FZ.step]), "Good")
        end
    end)

    fpzMinus.Activated:Connect(function()
        if fpzMoved then
            fpzMoved = false
            return
        end
        local before = FZ.step
        fpZoomDown()
        fpzRefresh()
        if FZ.step == 1 and before == 1 then
            notify("Зум сброшен — нормальный обзор")
        else
            notify("Зум: x" .. string.format("%.1f", FZ.steps[FZ.step]), "Good")
        end
    end)

    return FZ.panel
end

local function setFpZoom(on)
    FZ.on = on
    if on then
        FZ.step = 1
        applyFpZoom()
        ensureFpZoomPanel()
        if FZ.panel then
            FZ.panel.Visible = true
        end
        if FZ.disp then
            FZ.disp.Text = "x1.0"
        end
    else
        resetFpZoom()
        if FZ.panel then
            FZ.panel.Visible = false
        end
    end
end

local function applyTimePreset(hour)
    NF.timePreset = hour
    if NF.timeCustomOn then
        pcall(function() Lighting.ClockTime = hour end)
    end
end

local function setTimeCustom(on)
    NF.timeCustomOn = on
    if on then
        if not NF.timeSaved then
            NF.timeSaved = Lighting.ClockTime
        end
        pcall(function() Lighting.ClockTime = NF.timePreset end)
    else
        if NF.timeSaved then
            pcall(function() Lighting.ClockTime = NF.timeSaved end)
        end
    end
end

local function wpFolderGet()
    if wpFolder and wpFolder.Parent then return wpFolder end
    wpFolder = Instance.new("Folder")
    wpFolder.Name = "GLUH_Waypoints"
    pcall(function() wpFolder.Parent = workspace end)
    return wpFolder
end

local function raycastPlacePos()
    local cam = workspace.CurrentCamera
    local ch = LP.Character
    if not cam or not ch then return nil end
    local origin = cam.CFrame.Position
    local dir = cam.CFrame.LookVector * 500
    local ok, res = pcall(function()
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { ch }
        return workspace:Raycast(origin, dir, params)
    end)
    if ok and res then
        return res.Position + Vector3.new(0, 1.5, 0)
    end
    return origin + dir
end

local function placeWaypointAt(pos)
    local f = wpFolderGet()
    local p = Instance.new("Part")
    p.Size = Vector3.new(1.2, 1.2, 1.2)
    p.Position = pos
    p.Anchored = true
    p.CanCollide = false
    p.Material = Enum.Material.Neon
    p.Color = COLORS.Accent
    p.Transparency = 0.3
    p.Name = "WP" .. tostring(#f:GetChildren() + 1)
    p.Parent = f
    table.insert(wpList, p)
    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.new(0, 120, 0, 24)
    bb.StudsOffset = Vector3.new(0, 2, 0)
    bb.AlwaysOnTop = true
    bb.Parent = p
    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, 0, 1, 0)
    t.BackgroundTransparency = 1
    t.Text = "GLUH метка " .. tostring(#f:GetChildren())
    t.TextColor3 = COLORS.Accent
    t.Font = Enum.Font.GothamBold
    t.TextSize = 12
    t.Parent = bb
    notify("Метка поставлена (#" .. tostring(#f:GetChildren()) .. ")", "Good")
end

local function teleportToWaypoint()
    if #wpList == 0 then
        notify("Меток нет — сначала поставь метку", "Warn")
        return
    end
    local alive = {}
    for _, wp in ipairs(wpList) do
        if wp and wp.Parent then
            table.insert(alive, wp)
        end
    end
    wpList = alive
    if #wpList == 0 then
        notify("Меток нет — сначала поставь метку", "Warn")
        return
    end
    -- 4.41: цикл по меткам — 1-я → 2-я → 3-я → снова 1-я
    wpIndex = wpIndex + 1
    if wpIndex > #wpList then
        wpIndex = 1
    end
    local target = wpList[wpIndex]
    local ch = LP.Character
    local root = ch and ch:FindFirstChild("HumanoidRootPart")
    if root then
        pcall(function()
            root.CFrame = CFrame.new(target.Position + Vector3.new(0, 3, 0))
        end)
        notify("Телепорт: метка " .. tostring(wpIndex) .. " из " .. tostring(#wpList), "Good")
    end
end

local function clearWaypoints()
    local n = #wpList
    for _, c in ipairs(wpList) do
        pcall(function() c:Destroy() end)
    end
    if wpFolder then
        pcall(function()
            for _, c in ipairs(wpFolder:GetChildren()) do
                c:Destroy()
            end
        end)
    end
    wpList = {}
    wpIndex = 0
    notify("Убрано меток: " .. tostring(n))
end

local function giveWaypointTool()
    if wpTool and wpTool.Parent then
        notify("Предмет «GLUH Метка» уже в инвентаре")
        return
    end
    local tool = Instance.new("Tool")
    tool.Name = "GLUH Метка"
    tool.ToolTip = "Тапни по экрану — поставит метку"
    tool.RequiresHandle = true
    tool.CanBeDropped = false
    local hnd = Instance.new("Part")
    hnd.Name = "Handle"
    hnd.Size = Vector3.new(0.4, 0.4, 1.2)
    hnd.Material = Enum.Material.Neon
    hnd.Color = COLORS.Accent
    hnd.CanCollide = false
    hnd.Massless = true
    hnd.Parent = tool
    tool.Activated:Connect(function()
        local pos = raycastPlacePos()
        if pos then
            placeWaypointAt(pos)
        end
    end)
    pcall(function()
        tool.Parent = LP:FindFirstChild("Backpack") or LP
    end)
    wpTool = tool
    notify("Предмет «GLUH Метка» выдан — возьми в руку и тапни по карте", "Good")
end

local function rejoinServer()
    notify("Перезахожу на сервер...", "Good")
    pcall(function()
        game:GetService("TeleportService"):Teleport(game.PlaceId, LP)
    end)
end

local function resetAllNewFeatures()
    setInfJump(false)
    setAntiAfk(false)
    setFullbright(false)
    setNoFog(false)
    setNoEffects(false)
    setZoomUnlock(false)
    setTimeCustom(false)
    resetFpZoom()
    -- 4.44: мини-панель зума первого лица удаляется вместе с хабом
    FZ.on = false
    if FZ.panel then
        pcall(function() FZ.panel:Destroy() end)
        FZ.panel = nil
        FZ.disp = nil
    end
    -- 4.41: при закрытии хаба удаляем предмет «GLUH Метка» и все метки с карты
    if wpTool then
        pcall(function() wpTool:Destroy() end)
        wpTool = nil
    end
    for _, wp in ipairs(wpList) do
        pcall(function() wp:Destroy() end)
    end
    if wpFolder then
        pcall(function() wpFolder:Destroy() end)
        wpFolder = nil
    end
    wpList = {}
    wpIndex = 0
end

local function buildMainTab()
    local spdCard = createAutoCard(tabMain, 1, "СКОРОСТЬ БЕГА")

    local topRow = Instance.new("Frame")
    topRow.Size = UDim2.new(1, 0, 0, 26)
    topRow.BackgroundTransparency = 1
    topRow.LayoutOrder = 1
    topRow.Parent = spdCard

    local lblName = Instance.new("TextLabel")
    lblName.Size = UDim2.new(0.5, 0, 1, 0)
    lblName.BackgroundTransparency = 1
    lblName.Text = "WalkSpeed:"
    lblName.TextColor3 = COLORS.TextDim
    lblName.Font = Enum.Font.Gotham
    lblName.TextSize = 12
    lblName.TextXAlignment = Enum.TextXAlignment.Left
    lblName.Parent = topRow

    speedDisplay = Instance.new("TextLabel")
    speedDisplay.Size = UDim2.new(0.5, -(BTN_HELP + 10), 1, 0)
    speedDisplay.Position = UDim2.new(0.5, 0, 0, 0)
    speedDisplay.BackgroundTransparency = 1
    speedDisplay.Text = tostring(speedValue)
    speedDisplay.TextColor3 = COLORS.Accent
    speedDisplay.Font = Enum.Font.GothamBlack
    speedDisplay.TextSize = 16
    speedDisplay.TextXAlignment = Enum.TextXAlignment.Right
    speedDisplay.Parent = topRow

    makeHelpBtn(topRow, "Что такое WalkSpeed?",
        "Это скорость передвижения вашего персонажа.\n\n" ..
        "• Стандарт: 16\n" ..
        "• Больше (>30): Вы бегете очень быстро.\n" ..
        "• Меньше (<10): Вы идете медленно.")

    local midRow = Instance.new("Frame")
    midRow.Size = UDim2.new(1, 0, 0, 32)
    midRow.BackgroundTransparency = 1
    midRow.LayoutOrder = 2
    midRow.Parent = spdCard

    local ml = Instance.new("UIListLayout")
    ml.FillDirection = Enum.FillDirection.Horizontal
    ml.HorizontalAlignment = Enum.HorizontalAlignment.Center
    ml.VerticalAlignment = Enum.VerticalAlignment.Center
    ml.SortOrder = Enum.SortOrder.LayoutOrder
    ml.Padding = UDim.new(0, 6)
    ml.Parent = midRow

    local btnMinus = Instance.new("TextButton")
    btnMinus.Size = UDim2.new(0, BTN_CONTROL, 1, 0)
    btnMinus.BackgroundColor3 = COLORS.Glass
    btnMinus.Text = "−"
    btnMinus.TextColor3 = COLORS.Close
    btnMinus.Font = Enum.Font.GothamBold
    btnMinus.TextSize = 18
    btnMinus.LayoutOrder = 1
    btnMinus.Parent = midRow
    local mc = Instance.new("UICorner"); mc.CornerRadius = UDim.new(0, 6); mc.Parent = btnMinus
    local ms = Instance.new("UIStroke"); ms.Color = COLORS.Close; ms.Thickness = 1; ms.Transparency = 0.5; ms.Parent = btnMinus

    btnMinus.Activated:Connect(function()
        applySpeed(speedValue - 5)
        notify("Speed: " .. speedValue)
    end)

    speedInputBox = Instance.new("TextBox")
    speedInputBox.Size = UDim2.new(0, 64, 1, 0)
    speedInputBox.BackgroundColor3 = COLORS.Glass
    speedInputBox.Text = tostring(speedValue)
    speedInputBox.TextColor3 = COLORS.Text
    speedInputBox.PlaceholderText = "..."
    speedInputBox.Font = Enum.Font.GothamSemibold
    speedInputBox.TextSize = 14
    speedInputBox.ClearTextOnFocus = true
    speedInputBox.LayoutOrder = 2
    speedInputBox.Parent = midRow
    local ibc = Instance.new("UICorner"); ibc.CornerRadius = UDim.new(0, 6); ibc.Parent = speedInputBox
    local ibs = Instance.new("UIStroke"); ibs.Color = COLORS.Accent; ibs.Thickness = 1; ibs.Transparency = 0.5; ibs.Parent = speedInputBox

    speedInputBox.FocusLost:Connect(function(enterPressed)
        if enterPressed then
            local newVal = tonumber(speedInputBox.Text)
            if newVal then
                applySpeed(newVal)
                notify("Speed установлен: " .. speedValue)
            else
                applySpeed(speedValue)
                notify("Ошибка: введите число!", "Close")
            end
        else
            applySpeed(speedValue)
        end
    end)

    local btnPlus = Instance.new("TextButton")
    btnPlus.Size = UDim2.new(0, BTN_CONTROL, 1, 0)
    btnPlus.BackgroundColor3 = COLORS.Glass
    btnPlus.Text = "+"
    btnPlus.TextColor3 = COLORS.Good
    btnPlus.Font = Enum.Font.GothamBold
    btnPlus.TextSize = 18
    btnPlus.LayoutOrder = 3
    btnPlus.Parent = midRow
    local pc = Instance.new("UICorner"); pc.CornerRadius = UDim.new(0, 6); pc.Parent = btnPlus
    local ps = Instance.new("UIStroke"); ps.Color = COLORS.Good; ps.Thickness = 1; ps.Transparency = 0.5; ps.Parent = btnPlus

    btnPlus.Activated:Connect(function()
        applySpeed(speedValue + 5)
        notify("Speed: " .. speedValue)
    end)

    local botRow = Instance.new("Frame")
    botRow.Size = UDim2.new(1, 0, 0, 24)
    botRow.BackgroundTransparency = 1
    botRow.LayoutOrder = 3
    botRow.Parent = spdCard

    local bl = Instance.new("UIListLayout")
    bl.FillDirection = Enum.FillDirection.Horizontal
    bl.HorizontalAlignment = Enum.HorizontalAlignment.Center
    bl.SortOrder = Enum.SortOrder.LayoutOrder
    bl.Padding = UDim.new(0, 4)
    bl.Parent = botRow

    local presets = {
        {txt="Reset", val=16},
        {txt="Fast", val=30},
        {txt="Turbo", val=50},
        {txt="God", val=100}
    }

    for _, pr in ipairs(presets) do
        local pb = Instance.new("TextButton")
        pb.Size = UDim2.new(0, BTN_PRESET, 1, 0)
        pb.BackgroundColor3 = COLORS.Glass
        pb.Text = pr.txt
        pb.TextColor3 = COLORS.TextDim
        pb.Font = Enum.Font.GothamSemibold
        pb.TextSize = PRESET_TEXT
        pb.LayoutOrder = 1
        pb.Parent = botRow
        local pbc = Instance.new("UICorner"); pbc.CornerRadius = UDim.new(0, 12); pbc.Parent = pb

        pb.Activated:Connect(function()
            applySpeed(pr.val)
            notify("Пресет: " .. pr.txt)
        end)
    end

    -- 2. CARD JUMPPOWER
    local jmpCard = createAutoCard(tabMain, 2, "ВЫСОТА ПРЫЖКА")

    local jTopRow = Instance.new("Frame")
    jTopRow.Size = UDim2.new(1, 0, 0, 26)
    jTopRow.BackgroundTransparency = 1
    jTopRow.LayoutOrder = 1
    jTopRow.Parent = jmpCard

    local jlblName = Instance.new("TextLabel")
    jlblName.Size = UDim2.new(0.5, 0, 1, 0)
    jlblName.BackgroundTransparency = 1
    jlblName.Text = "JumpPower:"
    jlblName.TextColor3 = COLORS.TextDim
    jlblName.Font = Enum.Font.Gotham
    jlblName.TextSize = 12
    jlblName.TextXAlignment = Enum.TextXAlignment.Left
    jlblName.Parent = jTopRow

    jumpDisplay = Instance.new("TextLabel")
    jumpDisplay.Size = UDim2.new(0.5, -(BTN_HELP + 10), 1, 0)
    jumpDisplay.Position = UDim2.new(0.5, 0, 0, 0)
    jumpDisplay.BackgroundTransparency = 1
    jumpDisplay.Text = tostring(jumpValue)
    jumpDisplay.TextColor3 = COLORS.Accent
    jumpDisplay.Font = Enum.Font.GothamBlack
    jumpDisplay.TextSize = 16
    jumpDisplay.TextXAlignment = Enum.TextXAlignment.Right
    jumpDisplay.Parent = jTopRow

    makeHelpBtn(jTopRow, "Что такое JumpPower?",
        "Это сила прыжка вашего персонажа.\n\n" ..
        "• Стандарт: 50\n" ..
        "• Больше (>100): Вы прыгаете высоко.\n" ..
        "• Меньше (<20): Вы едва отрываетесь от земли.")

    local jMidRow = Instance.new("Frame")
    jMidRow.Size = UDim2.new(1, 0, 0, 32)
    jMidRow.BackgroundTransparency = 1
    jMidRow.LayoutOrder = 2
    jMidRow.Parent = jmpCard

    local jml = Instance.new("UIListLayout")
    jml.FillDirection = Enum.FillDirection.Horizontal
    jml.HorizontalAlignment = Enum.HorizontalAlignment.Center
    jml.VerticalAlignment = Enum.VerticalAlignment.Center
    jml.SortOrder = Enum.SortOrder.LayoutOrder
    jml.Padding = UDim.new(0, 6)
    jml.Parent = jMidRow

    local jBtnMinus = Instance.new("TextButton")
    jBtnMinus.Size = UDim2.new(0, BTN_CONTROL, 1, 0)
    jBtnMinus.BackgroundColor3 = COLORS.Glass
    jBtnMinus.Text = "−"
    jBtnMinus.TextColor3 = COLORS.Close
    jBtnMinus.Font = Enum.Font.GothamBold
    jBtnMinus.TextSize = 18
    jBtnMinus.LayoutOrder = 1
    jBtnMinus.Parent = jMidRow
    local jmc = Instance.new("UICorner"); jmc.CornerRadius = UDim.new(0, 6); jmc.Parent = jBtnMinus
    local jms = Instance.new("UIStroke"); jms.Color = COLORS.Close; jms.Thickness = 1; jms.Transparency = 0.5; jms.Parent = jBtnMinus

    jBtnMinus.Activated:Connect(function()
        applyJump(jumpValue - 10)
        notify("Jump: " .. jumpValue)
    end)

    jumpInputBox = Instance.new("TextBox")
    jumpInputBox.Size = UDim2.new(0, 64, 1, 0)
    jumpInputBox.BackgroundColor3 = COLORS.Glass
    jumpInputBox.Text = tostring(jumpValue)
    jumpInputBox.TextColor3 = COLORS.Text
    jumpInputBox.PlaceholderText = "..."
    jumpInputBox.Font = Enum.Font.GothamSemibold
    jumpInputBox.TextSize = 14
    jumpInputBox.ClearTextOnFocus = true
    jumpInputBox.LayoutOrder = 2
    jumpInputBox.Parent = jMidRow
    local jibc = Instance.new("UICorner"); jibc.CornerRadius = UDim.new(0, 6); jibc.Parent = jumpInputBox
    local jibs = Instance.new("UIStroke"); jibs.Color = COLORS.Accent; jibs.Thickness = 1; jibs.Transparency = 0.5; jibs.Parent = jumpInputBox

    jumpInputBox.FocusLost:Connect(function(enterPressed)
        if enterPressed then
            local newVal = tonumber(jumpInputBox.Text)
            if newVal then
                applyJump(newVal)
                notify("Jump установлен: " .. jumpValue)
            else
                applyJump(jumpValue)
                notify("Ошибка: введите число!", "Close")
            end
        else
            applyJump(jumpValue)
        end
    end)

    local jBtnPlus = Instance.new("TextButton")
    jBtnPlus.Size = UDim2.new(0, BTN_CONTROL, 1, 0)
    jBtnPlus.BackgroundColor3 = COLORS.Glass
    jBtnPlus.Text = "+"
    jBtnPlus.TextColor3 = COLORS.Good
    jBtnPlus.Font = Enum.Font.GothamBold
    jBtnPlus.TextSize = 18
    jBtnPlus.LayoutOrder = 3
    jBtnPlus.Parent = jMidRow
    local jpc = Instance.new("UICorner"); jpc.CornerRadius = UDim.new(0, 6); jpc.Parent = jBtnPlus
    local jps = Instance.new("UIStroke"); jps.Color = COLORS.Good; jps.Thickness = 1; jps.Transparency = 0.5; jps.Parent = jBtnPlus

    jBtnPlus.Activated:Connect(function()
        applyJump(jumpValue + 10)
        notify("Jump: " .. jumpValue)
    end)

    local jBotRow = Instance.new("Frame")
    jBotRow.Size = UDim2.new(1, 0, 0, 24)
    jBotRow.BackgroundTransparency = 1
    jBotRow.LayoutOrder = 3
    jBotRow.Parent = jmpCard

    local jbl = Instance.new("UIListLayout")
    jbl.FillDirection = Enum.FillDirection.Horizontal
    jbl.HorizontalAlignment = Enum.HorizontalAlignment.Center
    jbl.SortOrder = Enum.SortOrder.LayoutOrder
    jbl.Padding = UDim.new(0, 4)
    jbl.Parent = jBotRow

    local jPresets = {
        {txt="Reset", val=50},
        {txt="High", val=100},
        {txt="Super", val=200},
        {txt="Moon", val=500}
    }

    for _, pr in ipairs(jPresets) do
        local pb = Instance.new("TextButton")
        pb.Size = UDim2.new(0, BTN_PRESET, 1, 0)
        pb.BackgroundColor3 = COLORS.Glass
        pb.Text = pr.txt
        pb.TextColor3 = COLORS.TextDim
        pb.Font = Enum.Font.GothamSemibold
        pb.TextSize = PRESET_TEXT
        pb.LayoutOrder = 1
        pb.Parent = jBotRow
        local pbc = Instance.new("UICorner"); pbc.CornerRadius = UDim.new(0, 12); pbc.Parent = pb

        pb.Activated:Connect(function()
            applyJump(pr.val)
            notify("Пресет: " .. pr.txt)
        end)
    end

    -- 3. CARD GRAVITY (WITH HELP ICON)
    local gvcCard = createAutoCard(tabMain, 4, "ГРАВИТАЦИЯ МИРА")

    local gvHeaderRow = Instance.new("Frame")
    gvHeaderRow.Size = UDim2.new(1, 0, 0, 26)
    gvHeaderRow.BackgroundTransparency = 1
    gvHeaderRow.LayoutOrder = 1
    gvHeaderRow.Parent = gvcCard

    local gvLblName = Instance.new("TextLabel")
    gvLblName.Size = UDim2.new(0.5, 0, 1, 0)
    gvLblName.BackgroundTransparency = 1
    gvLblName.Text = "Gravity:"
    gvLblName.TextColor3 = COLORS.TextDim
    gvLblName.Font = Enum.Font.Gotham
    gvLblName.TextSize = 12
    gvLblName.TextXAlignment = Enum.TextXAlignment.Left
    gvLblName.Parent = gvHeaderRow

    gravDisplay = Instance.new("TextLabel")
    gravDisplay.Size = UDim2.new(0.5, -(BTN_HELP + 10), 1, 0)
    gravDisplay.Position = UDim2.new(0.5, 0, 0, 0)
    gravDisplay.BackgroundTransparency = 1
    gravDisplay.Text = tostring(gravityValue)
    gravDisplay.TextColor3 = COLORS.Accent
    gravDisplay.Font = Enum.Font.GothamBlack
    gravDisplay.TextSize = 16
    gravDisplay.TextXAlignment = Enum.TextXAlignment.Right
    gravDisplay.Parent = gvHeaderRow

    makeHelpBtn(gvHeaderRow, "Что такое Гравитация?",
        "Это сила притяжения во всем мире Roblox.\n\n" ..
        "• Стандарт: 196.2\n" ..
        "• Больше (>200): Вас сильно тянет вниз, падаете быстрее.\n" ..
        "• Меньше (<100): Вы становитесь легкими, как на Луне.\n" ..
        "• Очень мало (<10): Почти невесомость.")

    local gvMidRow = Instance.new("Frame")
    gvMidRow.Size = UDim2.new(1, 0, 0, 32)
    gvMidRow.BackgroundTransparency = 1
    gvMidRow.LayoutOrder = 2
    gvMidRow.Parent = gvcCard

    local gvl = Instance.new("UIListLayout")
    gvl.FillDirection = Enum.FillDirection.Horizontal
    gvl.HorizontalAlignment = Enum.HorizontalAlignment.Center
    gvl.VerticalAlignment = Enum.VerticalAlignment.Center
    gvl.SortOrder = Enum.SortOrder.LayoutOrder
    gvl.Padding = UDim.new(0, 6)
    gvl.Parent = gvMidRow

    local gvBtnMinus = Instance.new("TextButton")
    gvBtnMinus.Size = UDim2.new(0, BTN_CONTROL, 1, 0)
    gvBtnMinus.BackgroundColor3 = COLORS.Glass
    gvBtnMinus.Text = "−"
    gvBtnMinus.TextColor3 = COLORS.Close
    gvBtnMinus.Font = Enum.Font.GothamBold
    gvBtnMinus.TextSize = 18
    gvBtnMinus.LayoutOrder = 1
    gvBtnMinus.Parent = gvMidRow
    local gvmc = Instance.new("UICorner"); gvmc.CornerRadius = UDim.new(0, 6); gvmc.Parent = gvBtnMinus
    local gvms = Instance.new("UIStroke"); gvms.Color = COLORS.Close; gvms.Thickness = 1; gvms.Transparency = 0.5; gvms.Parent = gvBtnMinus

    gvBtnMinus.Activated:Connect(function()
        applyGravity(gravityValue - 20)
        notify("Gravity: " .. gravityValue)
    end)

    gravInputBox = Instance.new("TextBox")
    gravInputBox.Size = UDim2.new(0, 64, 1, 0)
    gravInputBox.BackgroundColor3 = COLORS.Glass
    gravInputBox.Text = tostring(gravityValue)
    gravInputBox.TextColor3 = COLORS.Text
    gravInputBox.PlaceholderText = "..."
    gravInputBox.Font = Enum.Font.GothamSemibold
    gravInputBox.TextSize = 14
    gravInputBox.ClearTextOnFocus = true
    gravInputBox.LayoutOrder = 2
    gravInputBox.Parent = gvMidRow
    local gvibc = Instance.new("UICorner"); gvibc.CornerRadius = UDim.new(0, 6); gvibc.Parent = gravInputBox
    local gvibs = Instance.new("UIStroke"); gvibs.Color = COLORS.Accent; gvibs.Thickness = 1; gvibs.Transparency = 0.5; gvibs.Parent = gravInputBox

    gravInputBox.FocusLost:Connect(function(enterPressed)
        if enterPressed then
            local newVal = tonumber(gravInputBox.Text)
            if newVal then
                applyGravity(newVal)
                notify("Gravity установлено: " .. gravityValue)
            else
                applyGravity(gravityValue)
                notify("Ошибка: введите число!", "Close")
            end
        else
            applyGravity(gravityValue)
        end
    end)

    local gvBtnPlus = Instance.new("TextButton")
    gvBtnPlus.Size = UDim2.new(0, BTN_CONTROL, 1, 0)
    gvBtnPlus.BackgroundColor3 = COLORS.Glass
    gvBtnPlus.Text = "+"
    gvBtnPlus.TextColor3 = COLORS.Good
    gvBtnPlus.Font = Enum.Font.GothamBold
    gvBtnPlus.TextSize = 18
    gvBtnPlus.LayoutOrder = 3
    gvBtnPlus.Parent = gvMidRow
    local gvpc = Instance.new("UICorner"); gvpc.CornerRadius = UDim.new(0, 6); gvpc.Parent = gvBtnPlus
    local gvps = Instance.new("UIStroke"); gvps.Color = COLORS.Good; gvps.Thickness = 1; gvps.Transparency = 0.5; gvps.Parent = gvBtnPlus

    gvBtnPlus.Activated:Connect(function()
        applyGravity(gravityValue + 20)
        notify("Gravity: " .. gravityValue)
    end)

    local gvBotRow = Instance.new("Frame")
    gvBotRow.Size = UDim2.new(1, 0, 0, 24)
    gvBotRow.BackgroundTransparency = 1
    gvBotRow.LayoutOrder = 3
    gvBotRow.Parent = gvcCard

    local gvbl = Instance.new("UIListLayout")
    gvbl.FillDirection = Enum.FillDirection.Horizontal
    gvbl.HorizontalAlignment = Enum.HorizontalAlignment.Center
    gvbl.SortOrder = Enum.SortOrder.LayoutOrder
    gvbl.Padding = UDim.new(0, 4)
    gvbl.Parent = gvBotRow

    local gvPresets = {
        {txt="Earth", val=196.2},
        {txt="Mars", val=100},
        {txt="Moon", val=30},
        {txt="Zero", val=1}
    }

    for _, pr in ipairs(gvPresets) do
        local pb = Instance.new("TextButton")
        pb.Size = UDim2.new(0, BTN_PRESET, 1, 0)
        pb.BackgroundColor3 = COLORS.Glass
        pb.Text = pr.txt
        pb.TextColor3 = COLORS.TextDim
        pb.Font = Enum.Font.GothamSemibold
        pb.TextSize = PRESET_TEXT
        pb.LayoutOrder = 1
        pb.Parent = gvBotRow
        local pbc = Instance.new("UICorner"); pbc.CornerRadius = UDim.new(0, 12); pbc.Parent = pb

        pb.Activated:Connect(function()
            applyGravity(pr.val)
            notify("Пресет: " .. pr.txt)
        end)
    end

    -- 4. CARD NOCLIP (TOGGLE)
    local ncCard = createAutoCard(tabMain, 5, "НОКЛИП")

    local ncTopRow = Instance.new("Frame")
    ncTopRow.Size = UDim2.new(1, 0, 0, 26)
    ncTopRow.BackgroundTransparency = 1
    ncTopRow.LayoutOrder = 1
    ncTopRow.Parent = ncCard

    local ncLblName = Instance.new("TextLabel")
    ncLblName.Size = UDim2.new(0.5, 0, 1, 0)
    ncLblName.BackgroundTransparency = 1
    ncLblName.Text = "NoClip:"
    ncLblName.TextColor3 = COLORS.TextDim
    ncLblName.Font = Enum.Font.Gotham
    ncLblName.TextSize = 12
    ncLblName.TextXAlignment = Enum.TextXAlignment.Left
    ncLblName.Parent = ncTopRow

    makeHelpBtn(ncTopRow, "Что такое NoClip?",
        "Позволяет проходить сквозь стены и объекты.\n\n" ..
        "• ВКЛ: столкновения персонажа отключены.\n" ..
        "• ВЫКЛ: столкновения возвращаются.\n" ..
        "• Работает только на твоём клиенте.\n" ..
        "• В некоторых играх стоит защита — там не сработает.")

    local ncMidRow = Instance.new("Frame")
    ncMidRow.Size = UDim2.new(1, 0, 0, 28)
    ncMidRow.BackgroundTransparency = 1
    ncMidRow.LayoutOrder = 2
    ncMidRow.Parent = ncCard

    noclipToggle = Instance.new("TextButton")
    noclipToggle.Size = UDim2.new(0, 44, 0, 22)
    noclipToggle.AnchorPoint = Vector2.new(1, 0.5)
    noclipToggle.Position = UDim2.new(1, -2, 0.5, 0)
    noclipToggle.BackgroundColor3 = COLORS.Glass
    noclipToggle.Text = ""
    noclipToggle.AutoButtonColor = false
    noclipToggle.Parent = ncMidRow
    local ncc = Instance.new("UICorner"); ncc.CornerRadius = UDim.new(1, 0); ncc.Parent = noclipToggle
    local ncs = Instance.new("UIStroke"); ncs.Color = COLORS.TextDim; ncs.Thickness = 1; ncs.Transparency = 0.5; ncs.Parent = noclipToggle

    noclipKnob = Instance.new("Frame")
    noclipKnob.Size = UDim2.fromOffset(16, 16)
    noclipKnob.AnchorPoint = Vector2.new(0, 0.5)
    noclipKnob.Position = UDim2.new(0, 3, 0.5, 0)
    noclipKnob.BackgroundColor3 = COLORS.TextDim
    noclipKnob.BorderSizePixel = 0
    noclipKnob.ZIndex = 2
    noclipKnob.Parent = noclipToggle
    local nkc = Instance.new("UICorner"); nkc.CornerRadius = UDim.new(1, 0); nkc.Parent = noclipKnob

    noclipStatus = Instance.new("TextLabel")
    noclipStatus.Size = UDim2.new(0, 70, 1, 0)
    noclipStatus.AnchorPoint = Vector2.new(1, 0.5)
    noclipStatus.Position = UDim2.new(1, -(44 + 8), 0.5, 0)
    noclipStatus.BackgroundTransparency = 1
    noclipStatus.Text = "ВЫКЛ"
    noclipStatus.TextColor3 = COLORS.TextDim
    noclipStatus.Font = Enum.Font.GothamBold
    noclipStatus.TextSize = 12
    noclipStatus.TextXAlignment = Enum.TextXAlignment.Right
    noclipStatus.Parent = ncMidRow

    noclipToggle.Activated:Connect(function()
        setNoclip(not noclipOn)
        if noclipOn then
            notify("NoClip включен", "Good")
        else
            notify("NoClip выключен")
        end
    end)

    updateNoclipUI()

    -- 5. CARD ESP (TOGGLE)
    local espCard = createAutoCard(tabMain, 6, "ПОДСВЕТКА ИГРОКОВ")

    local esTopRow = Instance.new("Frame")
    esTopRow.Size = UDim2.new(1, 0, 0, 26)
    esTopRow.BackgroundTransparency = 1
    esTopRow.LayoutOrder = 1
    esTopRow.Parent = espCard

    local esLblName = Instance.new("TextLabel")
    esLblName.Size = UDim2.new(0.5, 0, 1, 0)
    esLblName.BackgroundTransparency = 1
    esLblName.Text = "ESP:"
    esLblName.TextColor3 = COLORS.TextDim
    esLblName.Font = Enum.Font.Gotham
    esLblName.TextSize = 12
    esLblName.TextXAlignment = Enum.TextXAlignment.Left
    esLblName.Parent = esTopRow

    makeHelpBtn(esTopRow, "Что такое ESP?",
        "Подсвечивает игроков сквозь стены фиолетовой рамкой.\n\n" ..
        "• ВКЛ: все игроки видны через препятствия.\n" ..
        "• ВЫКЛ: подсветка убирается.\n" ..
        "• Работает только на твоём клиенте — другие игроки подсветку не видят.\n" ..
        "• Твой персонаж не подсвечивается.")

    makeGearBtn(esTopRow, showEspSettings)

    local esMidRow = Instance.new("Frame")
    esMidRow.Size = UDim2.new(1, 0, 0, 28)
    esMidRow.BackgroundTransparency = 1
    esMidRow.LayoutOrder = 2
    esMidRow.Parent = espCard

    espToggle = Instance.new("TextButton")
    espToggle.Size = UDim2.new(0, 44, 0, 22)
    espToggle.AnchorPoint = Vector2.new(1, 0.5)
    espToggle.Position = UDim2.new(1, -2, 0.5, 0)
    espToggle.BackgroundColor3 = COLORS.Glass
    espToggle.Text = ""
    espToggle.AutoButtonColor = false
    espToggle.Parent = esMidRow
    local eac = Instance.new("UICorner"); eac.CornerRadius = UDim.new(1, 0); eac.Parent = espToggle
    local eas = Instance.new("UIStroke"); eas.Color = COLORS.TextDim; eas.Thickness = 1; eas.Transparency = 0.5; eas.Parent = espToggle

    espKnob = Instance.new("Frame")
    espKnob.Size = UDim2.fromOffset(16, 16)
    espKnob.AnchorPoint = Vector2.new(0, 0.5)
    espKnob.Position = UDim2.new(0, 3, 0.5, 0)
    espKnob.BackgroundColor3 = COLORS.TextDim
    espKnob.BorderSizePixel = 0
    espKnob.ZIndex = 2
    espKnob.Parent = espToggle
    local ekc = Instance.new("UICorner"); ekc.CornerRadius = UDim.new(1, 0); ekc.Parent = espKnob

    espStatus = Instance.new("TextLabel")
    espStatus.Size = UDim2.new(0, 70, 1, 0)
    espStatus.AnchorPoint = Vector2.new(1, 0.5)
    espStatus.Position = UDim2.new(1, -(44 + 8), 0.5, 0)
    espStatus.BackgroundTransparency = 1
    espStatus.Text = "ВЫКЛ"
    espStatus.TextColor3 = COLORS.TextDim
    espStatus.Font = Enum.Font.GothamBold
    espStatus.TextSize = 12
    espStatus.TextXAlignment = Enum.TextXAlignment.Right
    espStatus.Parent = esMidRow

    espToggle.Activated:Connect(function()
        setEsp(not espOn)
        if espOn then
            notify("ESP включен", "Good")
        else
            notify("ESP выключен")
        end
    end)

    updateEspUI()

    -- 6. CARD FLY (TOGGLE + SPEED)
    local flyCard = createAutoCard(tabMain, 7, "ПОЛЕТ")

    local flTopRow = Instance.new("Frame")
    flTopRow.Size = UDim2.new(1, 0, 0, 26)
    flTopRow.BackgroundTransparency = 1
    flTopRow.LayoutOrder = 1
    flTopRow.Parent = flyCard

    local flLblName = Instance.new("TextLabel")
    flLblName.Size = UDim2.new(0.5, 0, 1, 0)
    flLblName.BackgroundTransparency = 1
    flLblName.Text = "Fly:"
    flLblName.TextColor3 = COLORS.TextDim
    flLblName.Font = Enum.Font.Gotham
    flLblName.TextSize = 12
    flLblName.TextXAlignment = Enum.TextXAlignment.Left
    flLblName.Parent = flTopRow

    makeHelpBtn(flTopRow, "Что такое Полет?",
        "Позволяет летать в любом направлении.\n\n" ..
        "• Тумблер: включить/выключить полет.\n" ..
        "• Джойстик Roblox: летишь туда, куда направлен джойстик.\n" ..
        "• Смотри вниз и иди вперед — полетишь вниз.\n" ..
        "• Стоишь на месте — висишь в воздухе, не падаешь.\n" ..
        "• Тело стоит ровно и наклоняется в сторону камеры.\n" ..
        "• Поле ниже: скорость полета (1–500).\n" ..
        "• Работает только на твоем клиенте.")

    makeGearBtn(flTopRow, showFlySettings)

    local flMidRow = Instance.new("Frame")
    flMidRow.Size = UDim2.new(1, 0, 0, 28)
    flMidRow.BackgroundTransparency = 1
    flMidRow.LayoutOrder = 2
    flMidRow.Parent = flyCard

    flyToggle = Instance.new("TextButton")
    flyToggle.Size = UDim2.new(0, 44, 0, 22)
    flyToggle.AnchorPoint = Vector2.new(1, 0.5)
    flyToggle.Position = UDim2.new(1, -2, 0.5, 0)
    flyToggle.BackgroundColor3 = COLORS.Glass
    flyToggle.Text = ""
    flyToggle.AutoButtonColor = false
    flyToggle.Parent = flMidRow
    local flc = Instance.new("UICorner"); flc.CornerRadius = UDim.new(1, 0); flc.Parent = flyToggle
    local fls = Instance.new("UIStroke"); fls.Color = COLORS.TextDim; fls.Thickness = 1; fls.Transparency = 0.5; fls.Parent = flyToggle

    flyKnob = Instance.new("Frame")
    flyKnob.Size = UDim2.fromOffset(16, 16)
    flyKnob.AnchorPoint = Vector2.new(0, 0.5)
    flyKnob.Position = UDim2.new(0, 3, 0.5, 0)
    flyKnob.BackgroundColor3 = COLORS.TextDim
    flyKnob.BorderSizePixel = 0
    flyKnob.ZIndex = 2
    flyKnob.Parent = flyToggle
    local fkc = Instance.new("UICorner"); fkc.CornerRadius = UDim.new(1, 0); fkc.Parent = flyKnob

    flyStatus = Instance.new("TextLabel")
    flyStatus.Size = UDim2.new(0, 70, 1, 0)
    flyStatus.AnchorPoint = Vector2.new(1, 0.5)
    flyStatus.Position = UDim2.new(1, -(44 + 8), 0.5, 0)
    flyStatus.BackgroundTransparency = 1
    flyStatus.Text = "ВЫКЛ"
    flyStatus.TextColor3 = COLORS.TextDim
    flyStatus.Font = Enum.Font.GothamBold
    flyStatus.TextSize = 12
    flyStatus.TextXAlignment = Enum.TextXAlignment.Right
    flyStatus.Parent = flMidRow

    local flSpeedRow = Instance.new("Frame")
    flSpeedRow.Size = UDim2.new(1, 0, 0, 32)
    flSpeedRow.BackgroundTransparency = 1
    flSpeedRow.LayoutOrder = 3
    flSpeedRow.Parent = flyCard

    local fll = Instance.new("UIListLayout")
    fll.FillDirection = Enum.FillDirection.Horizontal
    fll.HorizontalAlignment = Enum.HorizontalAlignment.Center
    fll.VerticalAlignment = Enum.VerticalAlignment.Center
    fll.SortOrder = Enum.SortOrder.LayoutOrder
    fll.Padding = UDim.new(0, 6)
    fll.Parent = flSpeedRow

    local flSpdLbl = Instance.new("TextLabel")
    flSpdLbl.Size = UDim2.new(0, 80, 1, 0)
    flSpdLbl.BackgroundTransparency = 1
    flSpdLbl.Text = "Скорость:"
    flSpdLbl.TextColor3 = COLORS.TextDim
    flSpdLbl.Font = Enum.Font.Gotham
    flSpdLbl.TextSize = 12
    flSpdLbl.TextXAlignment = Enum.TextXAlignment.Right
    flSpdLbl.LayoutOrder = 1
    flSpdLbl.Parent = flSpeedRow

    local flBtnMinus = Instance.new("TextButton")
    flBtnMinus.Size = UDim2.new(0, BTN_CONTROL, 1, 0)
    flBtnMinus.BackgroundColor3 = COLORS.Glass
    flBtnMinus.Text = "−"
    flBtnMinus.TextColor3 = COLORS.Close
    flBtnMinus.Font = Enum.Font.GothamBold
    flBtnMinus.TextSize = 18
    flBtnMinus.LayoutOrder = 2
    flBtnMinus.Parent = flSpeedRow
    local flmc = Instance.new("UICorner"); flmc.CornerRadius = UDim.new(0, 6); flmc.Parent = flBtnMinus
    local flms = Instance.new("UIStroke"); flms.Color = COLORS.Close; flms.Thickness = 1; flms.Transparency = 0.5; flms.Parent = flBtnMinus

    flBtnMinus.Activated:Connect(function()
        applyFlySpeed(flySpeed - 5)
        notify("Fly: " .. flySpeed)
    end)

    flySpeedBox = Instance.new("TextBox")
    flySpeedBox.Size = UDim2.new(0, 64, 1, 0)
    flySpeedBox.BackgroundColor3 = COLORS.Glass
    flySpeedBox.Text = tostring(flySpeed)
    flySpeedBox.TextColor3 = COLORS.Text
    flySpeedBox.PlaceholderText = "..."
    flySpeedBox.Font = Enum.Font.GothamSemibold
    flySpeedBox.TextSize = 14
    flySpeedBox.ClearTextOnFocus = true
    flySpeedBox.LayoutOrder = 3
    flySpeedBox.Parent = flSpeedRow
    local fibc = Instance.new("UICorner"); fibc.CornerRadius = UDim.new(0, 6); fibc.Parent = flySpeedBox
    local fibs = Instance.new("UIStroke"); fibs.Color = COLORS.Accent; fibs.Thickness = 1; fibs.Transparency = 0.5; fibs.Parent = flySpeedBox

    flySpeedBox.FocusLost:Connect(function(enterPressed)
        if enterPressed then
            local newVal = tonumber(flySpeedBox.Text)
            if newVal then
                applyFlySpeed(newVal)
                notify("Скорость полета: " .. flySpeed)
            else
                applyFlySpeed(flySpeed)
                notify("Ошибка: введите число!", "Close")
            end
        else
            applyFlySpeed(flySpeed)
        end
    end)

    local flBtnPlus = Instance.new("TextButton")
    flBtnPlus.Size = UDim2.new(0, BTN_CONTROL, 1, 0)
    flBtnPlus.BackgroundColor3 = COLORS.Glass
    flBtnPlus.Text = "+"
    flBtnPlus.TextColor3 = COLORS.Good
    flBtnPlus.Font = Enum.Font.GothamBold
    flBtnPlus.TextSize = 18
    flBtnPlus.LayoutOrder = 4
    flBtnPlus.Parent = flSpeedRow
    local flpc = Instance.new("UICorner"); flpc.CornerRadius = UDim.new(0, 6); flpc.Parent = flBtnPlus
    local flps = Instance.new("UIStroke"); flps.Color = COLORS.Good; flps.Thickness = 1; flps.Transparency = 0.5; flps.Parent = flBtnPlus

    flBtnPlus.Activated:Connect(function()
        applyFlySpeed(flySpeed + 5)
        notify("Fly: " .. flySpeed)
    end)

    flyToggle.Activated:Connect(function()
        setFly(not flyOn)
        if flyOn then
            notify("Полет включен", "Good")
        else
            notify("Полет выключен")
        end
    end)

    --=== ХЕЛПЕРЫ 4.40: универсальные карточки ===
    local function makeSimpleToggleCard(order, title, labelText, helpTitle, helpDesc, isOn, applyOn, onMsg, offMsg)
        local card = createAutoCard(tabMain, order, title)
        local topRow = Instance.new("Frame")
        topRow.Size = UDim2.new(1, 0, 0, 26)
        topRow.BackgroundTransparency = 1
        topRow.LayoutOrder = 1
        topRow.Parent = card
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0.5, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = labelText
        lbl.TextColor3 = COLORS.TextDim
        lbl.Font = Enum.Font.Gotham
        lbl.TextSize = 12
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = topRow
        makeHelpBtn(topRow, helpTitle, helpDesc)
        local midRow = Instance.new("Frame")
        midRow.Size = UDim2.new(1, 0, 0, 28)
        midRow.BackgroundTransparency = 1
        midRow.LayoutOrder = 2
        midRow.Parent = card
        local status = Instance.new("TextLabel")
        status.Size = UDim2.new(0, 70, 1, 0)
        status.AnchorPoint = Vector2.new(1, 0.5)
        status.Position = UDim2.new(1, -(44 + 8), 0.5, 0)
        status.BackgroundTransparency = 1
        status.Text = "ВЫКЛ"
        status.TextColor3 = COLORS.TextDim
        status.Font = Enum.Font.GothamBold
        status.TextSize = 12
        status.TextXAlignment = Enum.TextXAlignment.Right
        status.Parent = midRow
        local tog = Instance.new("TextButton")
        tog.Size = UDim2.new(0, 44, 0, 22)
        tog.AnchorPoint = Vector2.new(1, 0.5)
        tog.Position = UDim2.new(1, -2, 0.5, 0)
        tog.BackgroundColor3 = COLORS.Glass
        tog.Text = ""
        tog.AutoButtonColor = false
        tog.Parent = midRow
        local tgc = Instance.new("UICorner"); tgc.CornerRadius = UDim.new(1, 0); tgc.Parent = tog
        local tgs = Instance.new("UIStroke"); tgs.Color = COLORS.TextDim; tgs.Thickness = 1; tgs.Transparency = 0.5; tgs.Parent = tog
        local knob = Instance.new("Frame")
        knob.Size = UDim2.fromOffset(16, 16)
        knob.AnchorPoint = Vector2.new(0, 0.5)
        knob.Position = UDim2.new(0, 3, 0.5, 0)
        knob.BackgroundColor3 = COLORS.TextDim
        knob.BorderSizePixel = 0
        knob.ZIndex = 2
        knob.Parent = tog
        local knc = Instance.new("UICorner"); knc.CornerRadius = UDim.new(1, 0); knc.Parent = knob
        local function refresh()
            local on = isOn()
            tog.BackgroundColor3 = on and COLORS.Good or COLORS.Glass
            tgs.Color = on and COLORS.Good or COLORS.TextDim
            knob.Position = on and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
            knob.BackgroundColor3 = on and COLORS.Text or COLORS.TextDim
            status.Text = on and "ВКЛ" or "ВЫКЛ"
            status.TextColor3 = on and COLORS.Good or COLORS.TextDim
        end
        tog.Activated:Connect(function()
            applyOn(not isOn())
            refresh()
            if isOn() then
                notify(onMsg, "Good")
            else
                notify(offMsg)
            end
        end)
        refresh()
        return card
    end

    local function makeButtonCard(order, title, labelText, helpTitle, helpDesc, rows)
        local card = createAutoCard(tabMain, order, title)
        local topRow = Instance.new("Frame")
        topRow.Size = UDim2.new(1, 0, 0, 26)
        topRow.BackgroundTransparency = 1
        topRow.LayoutOrder = 1
        topRow.Parent = card
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0.5, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = labelText
        lbl.TextColor3 = COLORS.TextDim
        lbl.Font = Enum.Font.Gotham
        lbl.TextSize = 12
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = topRow
        makeHelpBtn(topRow, helpTitle, helpDesc)
        for ri, rowBtns in ipairs(rows) do
            local brow = Instance.new("Frame")
            brow.Size = UDim2.new(1, 0, 0, 30)
            brow.BackgroundTransparency = 1
            brow.LayoutOrder = 1 + ri
            brow.Parent = card
            local bl = Instance.new("UIListLayout")
            bl.FillDirection = Enum.FillDirection.Horizontal
            bl.HorizontalAlignment = Enum.HorizontalAlignment.Center
            bl.VerticalAlignment = Enum.VerticalAlignment.Center
            bl.SortOrder = Enum.SortOrder.LayoutOrder
            bl.Padding = UDim.new(0, 6)
            bl.Parent = brow
            for bi, btn in ipairs(rowBtns) do
                local b = Instance.new("TextButton")
                b.Size = UDim2.fromOffset(btn.w or 110, 28)
                b.BackgroundColor3 = COLORS.Glass
                b.Text = btn.txt
                b.TextColor3 = COLORS.Text
                b.Font = Enum.Font.GothamSemibold
                b.TextSize = 12
                b.AutoButtonColor = false
                b.LayoutOrder = bi
                b.Parent = brow
                local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 8); bc.Parent = b
                local bs = Instance.new("UIStroke"); bs.Color = COLORS.Accent; bs.Thickness = 1; bs.Transparency = 0.5; bs.Parent = b
                b.Activated:Connect(btn.act)
            end
        end
        return card
    end

    -- 3. CARD INFINITY JUMP (TOGGLE) — под Прыжком
    makeSimpleToggleCard(3, "INFINITY JUMP", "Бесконечный прыжок:",
        "Что такое Infinity Jump?",
        "Позволяет прыгать прямо в воздухе — сколько угодно раз подряд.\n\n" ..
        "• ВКЛ: тапай кнопку прыжка даже когда ты в воздухе.\n" ..
        "• ВЫКЛ: обычный прыжок.\n" ..
        "• Работает и на земле, и в полёте, и над пропастью.",
        function() return NF.infJumpOn end,
        function(v) setInfJump(v) end,
        "Infinity Jump включён", "Infinity Jump выключен")

    -- 8. CARD ANTI-AFK
    makeSimpleToggleCard(8, "ANTI-AFK", "Не выкидывать за простой:",
        "Что такое Anti-AFK?",
        "Не даёт Roblox выкинуть тебя из игры за простой (AFK-кик).\n\n" ..
        "• ВКЛ: хаб имитирует активность, когда ты не трогаешь планшет.\n" ..
        "• Полезно для долгого фарма и пока ты спишь/учишься.\n" ..
        "• Работает всегда, пока открыт хаб.",
        function() return NF.antiAfkOn end,
        function(v) setAntiAfk(v) end,
        "Anti-AFK включён — за простой не выкинет", "Anti-AFK выключен")

    -- 9. CARD FULLBRIGHT
    makeSimpleToggleCard(9, "FULLBRIGHT", "Полная яркость:",
        "Что такое Fullbright?",
        "Убирает всю темноту — мир полностью освещён.\n\n" ..
        "• ВКЛ: яркость максимальная, тени выключены.\n" ..
        "• ВЫКЛ: освещение игры возвращается.\n" ..
        "• Видно только тебе — другие игроки не заметят.\n" ..
        "• Идеально для тёмных игр и подвалов.",
        function() return NF.fullbrightOn end,
        function(v) setFullbright(v) end,
        "Fullbright включён — темноты больше нет", "Fullbright выключен — освещение игры вернулось")

    -- 10. CARD NO FOG
    makeSimpleToggleCard(10, "NO FOG", "Убрать туман:",
        "Что такое No Fog?",
        "Убирает туман и атмосферную дымку — вид открывается далеко.\n\n" ..
        "• ВКЛ: туман снят, горизонт чистый.\n" ..
        "• ВЫКЛ: туман возвращается.\n" ..
        "• В связке с Fullbright видно максимально далеко.\n" ..
        "• Видно только тебе.",
        function() return NF.noFogOn end,
        function(v) setNoFog(v) end,
        "No Fog включён — туман убран", "No Fog выключен — туман вернулся")

    -- 11. CARD NO EFFECTS
    makeSimpleToggleCard(11, "БЕЗ ЭФФЕКТОВ", "Убрать экранные эффекты:",
        "Что убирает «Без эффектов»?",
        "Отключает экранные эффекты игры: блюр, цветокоррекцию, солнечные лучи, блум и глубину резкости.\n\n" ..
        "• ВКЛ: картинка чистая, ничего не заслоняет экран.\n" ..
        "• ВЫКЛ: эффекты игры возвращаются.\n" ..
        "• Также поднимает FPS в играх с тяжёлыми эффектами.",
        function() return NF.noEffectsOn end,
        function(v) setNoEffects(v) end,
        "Экранные эффекты отключены", "Экранные эффекты возвращены")

    -- 12. CARD ZOOM UNLOCK (4.44: только ОТДАЛЕНИЕ камеры, третье лицо)
    makeSimpleToggleCard(12, "ЗУМ КАМЕРЫ", "Отдаление камеры (пинч):",
        "Что такое Отдаление камеры?",
        "Снимает лимит камеры и позволяет ОТДАЛЯТЬСЯ в третьем лице.\n\n" ..
        "• Третье лицо: разведи двумя пальцами — отдаляйся до 5000 стадов;\n  сводь — приближайся обратно.\n" ..
        "• Работает только на ОТДАЛЕНИЕ (третье лицо).\n" ..
        "• Приближение-бинокль (первое лицо) — отдельный тумблер ниже:\n  у него своя мини-панель на экране с кнопками + и −.\n" ..
        "• ВЫКЛ: стандартные лимиты камеры игры.",
        function() return NF.zoomUnlockedOn end,
        function(v) setZoomUnlock(v) end,
        "Зум-отдаление: пинч двумя пальцами до 5000 стадов", "Зум возвращён к лимитам камеры игры")

    -- 13. CARD ЗУМ ПЕРВОГО ЛИЦА (4.44 — отдельная мини-панель на экране)
    makeSimpleToggleCard(13, "ЗУМ ПЕРВОГО ЛИЦА", "Бинокль (+/−):",
        "Что такое Зум первого лица?",
        "Приближает изображение как БИНОКЛЬ — через мини-панель на экране.\n\n" ..
        "• ВКЛ: на экране появится маленькая панелька «ЗУМ»:\n  «+» — приблизить (шаги x1.5, x2, x3, x4, x6, x8, x10);\n  «−» — отдалить обратно до нормального обзора.\n" ..
        "• Панельку можно перетаскивать пальцем с любого места — даже взявшись\n  за кнопку (тап = нажатие, движение пальцем = перетаскивание).\n" ..
        "• Работает в ПЕРВОМ ЛИЦЕ — изображение приближается.\n" ..
        "• Отдаление камеры (третье лицо) — отдельный тумблер выше.\n" ..
        "• ВЫКЛ: панелька исчезает, обзор возвращается к норме.",
        function() return FZ.on end,
        function(v) setFpZoom(v) end,
        "Зум первого лица ВКЛ — панелька «+» на экране", "Зум первого лица выключен — обзор вернулся")

    -- 14. CARD ВРЕМЯ СУТОК
    local timeCard = makeSimpleToggleCard(14, "ВРЕМЯ СУТОК", "Своё время суток:",
        "Что такое Смена времени суток?",
        "Меняет время суток — только на твоём экране.\n\n" ..
        "• ВКЛ: применяет выбранное время (по умолчанию — ночь со звёздами).\n" ..
        "• Кнопки ниже: Ночь (0:00), Рассвет (6:00), День (12:00), Закат (18:00).\n" ..
        "• ВЫКЛ: время игры возвращается.\n" ..
        "• Красиво подсвечивает неон тайкунов ночью.",
        function() return NF.timeCustomOn end,
        function(v) setTimeCustom(v) end,
        "Своё время суток включено", "Время суток игры возвращено")

    local timePresRow = Instance.new("Frame")
    timePresRow.Size = UDim2.new(1, 0, 0, 30)
    timePresRow.BackgroundTransparency = 1
    timePresRow.LayoutOrder = 3
    timePresRow.Parent = timeCard
    local tpl = Instance.new("UIListLayout")
    tpl.FillDirection = Enum.FillDirection.Horizontal
    tpl.HorizontalAlignment = Enum.HorizontalAlignment.Center
    tpl.VerticalAlignment = Enum.VerticalAlignment.Center
    tpl.SortOrder = Enum.SortOrder.LayoutOrder
    tpl.Padding = UDim.new(0, 6)
    tpl.Parent = timePresRow
    local timePresets = {
        { txt = "Ночь", val = 0 },
        { txt = "Рассвет", val = 6 },
        { txt = "День", val = 12 },
        { txt = "Закат", val = 18 }
    }
    for _, pr in ipairs(timePresets) do
        local pb = Instance.new("TextButton")
        pb.Size = UDim2.new(0, 72, 0, 28)
        pb.BackgroundColor3 = COLORS.Glass
        pb.Text = pr.txt
        pb.TextColor3 = COLORS.Text
        pb.Font = Enum.Font.GothamSemibold
        pb.TextSize = 12
        pb.AutoButtonColor = false
        pb.Parent = timePresRow
        local pbc = Instance.new("UICorner"); pbc.CornerRadius = UDim.new(0, 8); pbc.Parent = pb
        local pbs = Instance.new("UIStroke"); pbs.Color = COLORS.Accent; pbs.Thickness = 1; pbs.Transparency = 0.5; pbs.Parent = pb
        pb.Activated:Connect(function()
            applyTimePreset(pr.val)
            notify("Время: " .. pr.txt)
        end)
    end

    -- 14. CARD МЕТКИ (WAYPOINTS)
    makeButtonCard(15, "МЕТКИ — ТОЧКИ ВОЗВРАТА", "Метка на карте:",
        "Как работают Метки?",
        "Метки-точки возврата: поставь метку в любом месте и вернись в неё телепортом.\n\n" ..
        "• «Метка в руку» — выдаёт предмет GLUH Метка: возьми его в руку и тапни по карте — метка поставится в место прицела.\n" ..
        "• «Метка тут» — ставит метку прямо под тобой.\n" ..
        "• «К метке» — телепорт к последней поставленной метке.\n" ..
        "• «Убрать» — удаляет все метки.\n" ..
        "• Метки видны только тебе.",
        {
            {
                { txt = "Метка в руку", w = 120, act = giveWaypointTool },
                { txt = "Метка тут", w = 100, act = function()
                    local pos = raycastPlacePos()
                    if pos then placeWaypointAt(pos) end
                end }
            },
            {
                { txt = "К метке", w = 100, act = teleportToWaypoint },
                { txt = "Убрать метки", w = 120, act = clearWaypoints }
            }
        })

    -- 16. CARD REJOIN
    makeButtonCard(16, "REJOIN", "Перезайти на сервер:",
        "Что делает Rejoin?",
        "Перезапускает тебя на сервер этой же игры.\n\n" ..
        "• Полезно при лагах, багах или если застрял в текстурах.\n" ..
        "• ВНИМАНИЕ: в тайкунах прогресс хранится на сервере — после перезахода тайкун начнётся заново!\n" ..
        "• Купленное за Robux и данные профиля НЕ теряются.",
        {
            {
                { txt = "Перезайти на сервер", w = 180, act = rejoinServer }
            }
        })

    updateFlyUI()
end

buildMainTab()

-- 5.23: секция обернута в do..end — верхнеуровневые переменные этой секции освобождаются
-- в конце блока (лимит Luau: 200 регистров на чанк).
local unloadAllGameScripts -- нужна обработчику закрытия хаба (объявлена заранее)
do
--=== ИГРОВЫЕ СКРИПТЫ (вкладка «Игры») — 5.1 ===========================
-- Каждый игровой скрипт ВЫКЛЮЧЕН, пока не нажата его кнопка «ЗАПУСТИТЬ».
-- Новая игра = одна запись registerGameScript{ ... } ниже.

local gameScripts = {}
local gameCards = {}
local GAME_BTN_COLOR = Color3.fromRGB(255, 140, 50) -- большая оранжевая плитка
local GAME_BTN_EDGE = Color3.fromRGB(255, 185, 105)

local function setGameCardUI(def)
    local ui = gameCards[def]
    if not ui then return end
    -- 5.7: на плитке название игры; у запущенного — метка «● ВКЛ»
    if ui.label then
        if def.loaded then
            ui.label.Text = def.title .. " · ● ВКЛ"
        else
            ui.label.Text = def.title
        end
    end
    if def.loaded then
        ui.stroke.Color = COLORS.Good
        ui.stroke.Transparency = 0
    elseif def.comingSoon then
        ui.stroke.Color = COLORS.TextDim
        ui.stroke.Transparency = 0.4
    else
        ui.stroke.Color = GAME_BTN_EDGE
        ui.stroke.Transparency = 0.25
    end
end

unloadAllGameScripts = function()
    for _, def in ipairs(gameScripts) do
        if def.loaded and def.unload then
            pcall(def.unload)
        end
        def.loaded = false
        def.loading = false
        setGameCardUI(def)
    end
end

local function registerGameScript(def)
    def.loaded = false
    def.loading = false
    table.insert(gameScripts, def)
    return def
end

-- сетка плиток: 3 кнопки в ряд
local gamesGrid = Instance.new("Frame")
gamesGrid.Size = UDim2.new(1, 0, 0, 0)
gamesGrid.AutomaticSize = Enum.AutomaticSize.Y
gamesGrid.BackgroundTransparency = 1
gamesGrid.LayoutOrder = 1
gamesGrid.Parent = tabGames

local ggl = Instance.new("UIGridLayout")
ggl.CellSize = UDim2.new(0, 116, 0, 150) -- 5.10: фиксированный размер, не тянется при resize хаба
ggl.CellPadding = UDim2.new(0, 4, 0, 8)
ggl.HorizontalAlignment = Enum.HorizontalAlignment.Left
ggl.SortOrder = Enum.SortOrder.LayoutOrder
ggl.Parent = gamesGrid

local function makeGameTile(order, def)
    -- 5.8: контейнер — плитка сверху, название ПОД плиткой (не на обложке)
    local tile = Instance.new("Frame")
    tile.Name = "GameTile"
    tile.LayoutOrder = order
    tile.BackgroundTransparency = 1
    tile.Parent = gamesGrid

    local btn = Instance.new("TextButton")
    btn.Name = "GameBtn"
    btn.Size = UDim2.new(0, 116, 0, 116) -- 5.10: фиксированная квадратная плитка
    -- 5.10: у игры с обложкой кнопка = сама иконка (оранжевый не виден);
    -- оранжевый остаётся только на плитках-заглушках (игра ещё в работе)
    if def.icon then
        btn.BackgroundColor3 = COLORS.Panel
    else
        btn.BackgroundColor3 = GAME_BTN_COLOR
    end
    btn.BackgroundTransparency = 0
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = tile
    local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 10); bc.Parent = btn
    local bs = Instance.new("UIStroke")
    bs.Thickness = 1
    bs.Parent = btn

    -- 5.7: обложка (настоящая иконка плейса) на всю плитку
    local icon = Instance.new("ImageLabel")
    icon.Name = "GameIcon"
    icon.Size = UDim2.new(1, 0, 1, 0)
    icon.Position = UDim2.new(0, 0, 0, 0)
    icon.BackgroundTransparency = 1
    icon.ScaleType = Enum.ScaleType.Fit -- 5.9: пропорции настоящей иконки игры сохраняются
    if def.icon then
        icon.Image = def.icon
    end
    icon.Parent = btn
    local ic = Instance.new("UICorner"); ic.CornerRadius = UDim.new(0, 10); ic.Parent = icon

    -- 5.8: название игры ПОД плиткой; AutoLocalize=false — Roblox НЕ переводит его
    local nameLbl = Instance.new("TextLabel")
    nameLbl.Name = "GameName"
    nameLbl.Size = UDim2.new(0, 116, 0, 30) -- 5.10: по ширине плитки, до 2 строк
    nameLbl.Position = UDim2.new(0, 0, 0, 120)
    nameLbl.BackgroundTransparency = 1
    nameLbl.AutoLocalize = false
    nameLbl.Font = Enum.Font.GothamSemibold -- 5.9: как в полях ввода функций
    nameLbl.TextSize = 14
    nameLbl.TextColor3 = COLORS.Text
    nameLbl.TextScaled = false
    nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
    nameLbl.TextWrapped = true
    nameLbl.Parent = tile

    gameCards[def] = { btn = btn, stroke = bs, label = nameLbl, icon = icon }
    setGameCardUI(def)

    btn.Activated:Connect(function()
        if def.comingSoon then
            notify("Скрипт для «" .. def.title .. "» ещё в разработке — следи за обновлениями!", "Warn")
            return
        end
        if not def.loaded then
            if def.loading then return end
            if def.placeIds or def.gameIds then -- 5.24: gameIds = вселенная (лобби+Отель+Шахты)
                local okPlace = false
                if def.gameIds then
                    for _, gid in ipairs(def.gameIds) do
                        if game.GameId == gid then okPlace = true end
                    end
                end
                if not okPlace and def.placeIds then
                    for _, pid in ipairs(def.placeIds) do
                        if game.PlaceId == pid then okPlace = true end
                    end
                end
                if not okPlace then
                    notify("Это скрипт для «" .. def.title .. "» — зайди в эту игру и запусти его здесь.", "Warn")
                    return
                end
            end
            def.loading = true
            tSpawn(function()
                local ok, err = pcall(def.load)
                def.loading = false
                if ok then
                    def.loaded = true
                    setGameCardUI(def)
                    notify("Скрипт «" .. def.title .. "» загружен.", "Good")
                else
                    notify("Ошибка загрузки «" .. def.title .. "»: " .. tostring(err), "Close")
                end
            end)
        else
            local ok, err = pcall(def.unload or function() end)
            def.loaded = false
            setGameCardUI(def)
            if ok then
                notify("Скрипт «" .. def.title .. "» выключен.", "Close")
            else
                notify("Ошибка выключения «" .. def.title .. "»: " .. tostring(err), "Warn")
            end
        end
    end)
end

--=== ПОДСКРИПТ DOORS (5.11) — окно в стиле Отеля ====================
-- Фон — САМИ ФОТО Отеля из DOORS: грузятся из GitHub (HttpGet +
-- writefile + getcustomasset, всё через pcall). Фолбэк — тёмная цветовая тема.
-- Фото меняются каждые 12 секунд, пока окно открыто.

local DOORS_BG_URLS = {
    "https://raw.githubusercontent.com/hhyhhgbdg/Guiding-Light-Universal-Hub-GLUH-Mistral-AI-/main/assets/doors_bg1.jpg",
    "https://raw.githubusercontent.com/hhyhhgbdg/Guiding-Light-Universal-Hub-GLUH-Mistral-AI-/main/assets/doors_bg2.jpg",
    "https://raw.githubusercontent.com/hhyhhgbdg/Guiding-Light-Universal-Hub-GLUH-Mistral-AI-/main/assets/doors_bg3.jpg",
}
local DOORS_GOLD = Color3.fromRGB(214, 178, 106)

local doorsPanel = nil
local doorsBgImg = nil
local doorsDef = nil
local doorsDragConn = nil
local doorsFpsConn = nil
local doorsBoostWin = nil -- 5.25: отдельное GUI-окно бустера
local doorsSetWin = nil -- 5.28: отдельное окно настроек бустера
local doorsHelpWin = nil -- 5.28: отдельное окно «i» (описание функции)
local doorsBoostLiveConn = nil -- 5.27: мгновенная обработка новых объектов
local doorsBoostLiveQueue = {} -- 5.27: очередь новых объектов

local doorsBoostBackup = {}
local doorsBoostCullTouched = {}
local doorsBoostCullCache = {}

-- 5.29: параметры бустера. ВАЖНО: объявлены ДО doorsBoostScan/doorsBoostDeepScan —
-- в 5.28 конфиг стоял ниже по коду, сканы видели nil и падали (свет не гасился).
local doorsBoostCfg = {
    on = false, watchRun = false, cullRun = false, -- 5.65fix: было отдельными local (лимит регистров)
    cullR = 300,         -- радиус чистки дальних комнат (авто, без кнопок)
    lampOff = true,      -- гасить лампы целиком
    texOff = true,       -- чистить текстуры и декали
    matOff = true,       -- упрощать материалы
    liveClean = true,    -- мгновенная чистка новых комнат
    atmOff = true,       -- атмосфера и облака
    coreguiOff = true,   -- отключать чат/лист игроков/эмоции
    namesOff = true,     -- прятать ники игроков
    charSimplify = true, -- прятать аксессуары чужих персонажей
    soundOff = false,    -- глушить звуки мира
    sndDiag = false,     -- 5.35: диагностика звуков (показывать имена, не глушить)
}

--=== 5.18: НАСТОЯЩИЙ FPS BOOST (DOORS) ==================================
-- Гасим всё, что жрёт кадры: тени, туман, пост-эффекты, частицы, декорации.
-- Всё сохраняется и возвращается при выключении. Новые эффекты глушатся сами.

local function boostBackupSet(obj, prop)
    local ok, val = pcall(function() return obj[prop] end)
    if ok then
        table.insert(doorsBoostBackup, { o = obj, p = prop, v = val })
    end
end

-- 5.33: защита Путеводного Света — его звуки и частицы НЕ глушим (подсказка у ключей, стёжка при побеге от Сика)
local function doorsBoostIsGuiding(obj)
    local pA = obj
    local hops = 0
    while pA and pA ~= workspace and hops < 8 do
        local pnm = string.lower(tostring(pA.Name))
        if string.find(pnm, "guiding", 1, true)
            or string.find(pnm, "help", 1, true) -- 5.37: HelpParticle / HelpfulLight
            or string.find(pnm, "lightattach", 1, true) then -- 5.37: LightAttach
            return true
        end
        pA = pA.Parent
        hops = hops + 1
    end
    return false
end

-- 5.34: табличка с НИКОМ игрока (по тексту внутри) — работает даже если тег висит в отдельной папке
local function doorsBoostIsNameTag(obj)
    local names = {}
    for _, pl in ipairs(Players:GetPlayers()) do
        names[string.lower(tostring(pl.Name))] = true
        names[string.lower(tostring(pl.DisplayName))] = true
    end
    local function scanT(o)
        for _, ch in ipairs(o:GetChildren()) do
            if ch:IsA("TextLabel") or ch:IsA("TextBox") then
                local tx = string.lower(tostring(ch.Text))
                if tx ~= "" and names[tx] then
                    return true
                end
            end
            if scanT(ch) then
                return true
            end
        end
        return false
    end
    return scanT(obj)
end

-- 5.33: true, если объект висит над ЧУЖИМ персонажем (модель с Humanoid, не наша)
local function doorsBoostOtherCharTag(obj)
    local myCh = Players.LocalPlayer and Players.LocalPlayer.Character
    local pA = obj.Parent
    local hops = 0
    while pA and pA ~= workspace and hops < 8 do
        if myCh and pA == myCh then
            return false
        end
        if pA:IsA("Model") and pA:FindFirstChildOfClass("Humanoid") then
            return true
        end
        pA = pA.Parent
        hops = hops + 1
    end
    return false
end

-- 5.35: true, если звук играет РЯДОМ с игроком (< 50 studs) или позицию понять нельзя — подсказки Света не глушим
local doorsSndDiagSeen = {}

-- 5.44: SoundId звука — у одноимённых «PlaySound» различает аудиофайлы, по id найдём звон
 doorsBoostSoundId = function(obj)
	local okI, vI = pcall(function() return obj.SoundId end)
	if okI and type(vI) == "string" and #vI > 0 then return vI end
	return "?"
end

-- 5.44: цепочка родителей (до 4 уровней) — покажет, от ключа/предмета ли звук
 doorsBoostChain = function(obj)
	local partsC, pC, nC = {}, obj.Parent, 0
	while pC and nC < 4 do
		table.insert(partsC, tostring(pC.Name))
		pC = pC.Parent
		nC = nC + 1
	end
	if #partsC == 0 then return "?" end
	return table.concat(partsC, " > ")
end

-- 5.40: ловушка звона — событие Played срабатывает ИМЕННО в момент запуска звука (звон Света больше не проскочит)
local function doorsBoostHookSound(obj)
    if obj:GetAttribute("GLUHHooked") then return end
    pcall(function() obj:SetAttribute("GLUHHooked", true) end)
    pcall(function()
        obj.Played:Connect(function()
            if not doorsBoostCfg.on or not doorsBoostCfg.soundOff then return end
            local isW = false
            local nmH = string.lower(tostring(obj.Name))
            if string.find(nmH, "rush", 1, true) or string.find(nmH, "ambush", 1, true) or string.find(nmH, "screech", 1, true) or doorsBoostIsGuiding(obj) then
                isW = true
            end
            if not isW then
                local pA = obj.Parent
                local hops = 0
                while pA and pA ~= workspace and hops < 6 do
                    local pnm = string.lower(tostring(pA.Name))
                    if string.find(pnm, "rush", 1, true) or string.find(pnm, "ambush", 1, true) or string.find(pnm, "screech", 1, true) then
                        isW = true
                        break
                    end
                    pA = pA.Parent
                    hops = hops + 1
                end
            end
            -- 5.40: в ДЕВ-КОНСОЛЬ (F9) пишем ВСЕГДА и БЕЗ троттлинга — так точно найдём звон
            print("[GLUH-ЗВУК] «" .. tostring(obj.Name) .. "» ← «" .. tostring(obj.Parent and obj.Parent.Name or "?") .. "» · id: " .. doorsBoostSoundId(obj) .. " · цепочка: " .. doorsBoostChain(obj) .. (isW and " · ЗАЩИЩЁН (Свет/опасность)" or (doorsBoostCfg.sndDiag and " · ИГРАЕТ (диагностика не глушит)" or " · заглушен"))) -- 5.43
            if not isW and not doorsBoostCfg.sndDiag then -- 5.43: в диагностике НЕ глушим — слушаем звон и ловим его имя
                table.insert(doorsBoostBackup, { o = obj, p = "Playing", v = true })
                pcall(function() obj:Stop() end)
            end
            if doorsBoostCfg.sndDiag then
                local keyS = tostring(obj.Name) .. "|" .. tostring(obj.Parent and obj.Parent.Name or "?")
                if not doorsSndDiagSeen[keyS] or tick() - doorsSndDiagSeen[keyS] > 30 then
                    doorsSndDiagSeen[keyS] = tick()
                    notify("🎼 «" .. tostring(obj.Name) .. "» ← «" .. tostring(obj.Parent and obj.Parent.Name or "?") .. "»" .. (isW and " · ЗАЩИЩЁН" or " · играет"), "Warn")
                end
            end
        end)
    end)
end

-- 5.41: расширяем ловушку звука на SoundService и PlayerGui — звон может играть НЕ из workspace
local doorsBoostExtraConns = {}
local function doorsBoostHookExtraRoots(on)
    for _, c in ipairs(doorsBoostExtraConns) do
        pcall(function() c:Disconnect() end)
    end
    doorsBoostExtraConns = {}
    if not on then return end
    local rootsX = { Lighting, game:GetService("SoundService") }
    local lp = Players.LocalPlayer
    if lp and lp:FindFirstChild("PlayerGui") then
        table.insert(rootsX, lp.PlayerGui)
    end
    for _, root in ipairs(rootsX) do
        pcall(function()
            for _, obj in ipairs(root:GetDescendants()) do
                if obj:IsA("Sound") then
                    doorsBoostHookSound(obj)
                end
            end
            table.insert(doorsBoostExtraConns, root.DescendantAdded:Connect(function(obj)
                if obj:IsA("Sound") then
                    doorsBoostHookSound(obj)
                end
            end))
        end)
    end
    -- 5.41: контрольная строка — чтобы точно знать, что лог работает
    print("[GLUH-ЗВУК] ловушка активна: workspace + Lighting + SoundService + PlayerGui (5.41)")
end

local function doorsBoostSoundNear(obj)
    local myCh = Players.LocalPlayer and Players.LocalPlayer.Character
    local myRoot = myCh and myCh:FindFirstChild("HumanoidRootPart")
    if not myRoot then
        return true
    end
    local pP = obj.Parent
    if not pP then
        return true
    end
    local okD, posD = pcall(function()
        if pP:IsA("BasePart") then
            return pP.Position
        elseif pP:IsA("Model") then
            return pP:GetPivot().Position
        elseif pP:IsA("Attachment") then
            return pP.WorldPosition
        end
        return nil
    end)
    if not okD or not posD then
        return true
    end
    local okM, distM = pcall(function() return (posD - myRoot.Position).Magnitude end)
    if not okM then
        return true
    end
    return distM < 50
end

local function doorsBoostScan()
    local roots = { Lighting, workspace }
    for _, root in ipairs(roots) do
        for _, obj in ipairs(root:GetDescendants()) do
            local cn = obj.ClassName
            if cn == "BloomEffect" or cn == "BlurEffect" or cn == "SunRaysEffect"
                or cn == "ColorCorrectionEffect" or cn == "DepthOfFieldEffect" then
                local ok, val = pcall(function() return obj.Enabled end)
                if ok and val then
                    table.insert(doorsBoostBackup, { o = obj, p = "Enabled", v = true })
                    pcall(function() obj.Enabled = false end)
                end
            elseif cn == "ParticleEmitter" or cn == "Fire" or cn == "Smoke" or cn == "Sparkles" then
                if doorsBoostIsGuiding(obj) then
                    -- 5.33: частицы Путеводного Света НЕ глушим (подсказки у ключей, стёжка от Сика)
                elseif doorsBoostCfg.sndDiag then
                    -- 5.42: амбиентные частицы (дым/листья/дождь/искры/огонь/снег) НЕ показываем — они и создавали ПОТОК
                    local nmP = string.lower(tostring(obj.Name))
                    if not (string.find(nmP, "smoke", 1, true) or string.find(nmP, "leaf", 1, true) or string.find(nmP, "rain", 1, true) or string.find(nmP, "spark", 1, true) or string.find(nmP, "fire", 1, true) or string.find(nmP, "snow", 1, true)) then
                        local keyP = "P|" .. tostring(obj.Name) .. "|" .. tostring(obj.Parent and obj.Parent.Name or "?")
                        if not doorsSndDiagSeen[keyP] or tick() - doorsSndDiagSeen[keyP] > 30 then
                            doorsSndDiagSeen[keyP] = tick()
                            print("[GLUH-ЧАСТИЦА] «" .. tostring(obj.Name) .. "» ← «" .. tostring(obj.Parent and obj.Parent.Name or "?") .. "» · была бы выключена")
                            notify("🔇 «" .. tostring(obj.Name) .. "» ← «" .. tostring(obj.Parent and obj.Parent.Name or "?") .. "» · частица (была бы выключена)", "Warn")
                        end
                    end
                else
                    local ok, val = pcall(function() return obj.Enabled end)
                    if ok and val then
                        table.insert(doorsBoostBackup, { o = obj, p = "Enabled", v = true })
                        pcall(function() obj.Enabled = false end)
                    end
                end
            elseif cn == "PointLight" or cn == "SpotLight" or cn == "SurfaceLight" then
                if doorsBoostIsGuiding(obj) then
                    -- 5.37: голубое СВЕЧЕНИЕ Путеводного Света не трогаем (ни тени, ни сам свет)
                else
                    local ok, val = pcall(function() return obj.Shadows end)
                    if ok and val then
                        table.insert(doorsBoostBackup, { o = obj, p = "Shadows", v = true })
                        pcall(function() obj.Shadows = false end)
                    end
                    -- 5.27: лампы гасим ЦЕЛИКОМ (главный пожиратель FPS в DOORS)
                    local okE, valE = pcall(function() return obj.Enabled end)
                    if doorsBoostCfg.lampOff and okE and valE then -- 5.28: параметр
                        table.insert(doorsBoostBackup, { o = obj, p = "Enabled", v = true })
                        pcall(function() obj.Enabled = false end)
                    end
                end
            end
        end
    end
end

-- 5.19: МАКСИМАЛЬНЫЙ уровень — текстуры, материалы, отражения, тени деталей
local function doorsBoostDeepScan()
    tSpawn(function()
        local objs = workspace:GetDescendants()
        for i, obj in ipairs(objs) do
            if not doorsBoostCfg.on then return end
            local cn = obj.ClassName
            if cn == "Decal" or cn == "Texture" then
                local ok, val = pcall(function() return obj.Transparency end)
                if doorsBoostCfg.texOff and ok and val < 1 then -- 5.28: параметр
                    table.insert(doorsBoostBackup, { o = obj, p = "Transparency", v = val })
                    pcall(function() obj.Transparency = 1 end)
                end
            elseif cn == "MeshPart" then
                local ok, val = pcall(function() return obj.TextureID end)
                if doorsBoostCfg.texOff and ok and val ~= "" then -- 5.28: параметр
                    table.insert(doorsBoostBackup, { o = obj, p = "TextureID", v = val })
                    pcall(function() obj.TextureID = "" end)
                end
                local ok2, cs = pcall(function() return obj.CastShadow end)
                if ok2 and cs then
                    table.insert(doorsBoostBackup, { o = obj, p = "CastShadow", v = true })
                    pcall(function() obj.CastShadow = false end)
                end
            elseif cn == "Part" or cn == "WedgePart" or cn == "TrussPart"
                or cn == "CornerWedgePart" or cn == "UnionOperation"
                or cn == "Seat" or cn == "VehicleSeat" then
                local ok, mat = pcall(function() return obj.Material end)
                if doorsBoostCfg.matOff and ok and mat ~= Enum.Material.SmoothPlastic then -- 5.28: параметр
                    table.insert(doorsBoostBackup, { o = obj, p = "Material", v = mat })
                    pcall(function() obj.Material = Enum.Material.SmoothPlastic end)
                end
                local ok3, refl = pcall(function() return obj.Reflectance end)
                if doorsBoostCfg.matOff and ok3 and refl and refl > 0 then -- 5.28: параметр
                    table.insert(doorsBoostBackup, { o = obj, p = "Reflectance", v = refl })
                    pcall(function() obj.Reflectance = 0 end)
                end
                local ok4, cs2 = pcall(function() return obj.CastShadow end)
                if ok4 and cs2 then
                    table.insert(doorsBoostBackup, { o = obj, p = "CastShadow", v = true })
                    pcall(function() obj.CastShadow = false end)
                end
            elseif cn == "Humanoid" then
                local ok5, dd = pcall(function() return obj.DisplayDistanceType end)
                if doorsBoostCfg.namesOff and ok5 and dd ~= Enum.HumanoidDisplayDistanceType.None then -- 5.28: параметр
                    table.insert(doorsBoostBackup, { o = obj, p = "DisplayDistanceType", v = dd })
                    pcall(function() obj.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end)
                end
            elseif cn == "BillboardGui" then
                -- 5.33/5.34: ники — кастомные BillboardGui; 5.34: прячем и ПО ТЕКСТУ (теги бывают в отдельной папке)
                if doorsBoostCfg.namesOff and tostring(obj.Name) ~= "HubESPTag" then
                    local okB, enB = pcall(function() return obj.Enabled end)
                    if okB and enB and (doorsBoostOtherCharTag(obj) or doorsBoostIsNameTag(obj)) then
                        table.insert(doorsBoostBackup, { o = obj, p = "Enabled", v = true })
                        pcall(function() obj.Enabled = false end)
                    end
                end
            elseif cn == "Accessory" then
                -- 5.28: прячем аксессуары ЧУЖИХ персонажей (свой не трогаем)
                local h = obj:FindFirstChild("Handle")
                if doorsBoostCfg.charSimplify and h then
                    local myCh = Players.LocalPlayer and Players.LocalPlayer.Character
                    if not myCh or not h:IsDescendantOf(myCh) then
                        local ok7, tr7 = pcall(function() return h.Transparency end)
                        if ok7 and tr7 < 1 then
                            table.insert(doorsBoostBackup, { o = h, p = "Transparency", v = tr7 })
                            pcall(function() h.Transparency = 1 end)
                        end
                    end
                end
            elseif cn == "Sound" then
                doorsBoostHookSound(obj) -- 5.40: ловим момент запуска (звон Света)
                -- 5.28: глушим звуки мира (по параметру)
                if doorsBoostCfg.soundOff then
                    -- 5.32: Rush/Ambush/Screech НЕ глушим — проверяем имя звука И всю цепочку родителей (модель сущности)
                    local isWarn = false
                    local nmD = string.lower(tostring(obj.Name))
                    if string.find(nmD, "rush", 1, true) or string.find(nmD, "ambush", 1, true) or string.find(nmD, "screech", 1, true) or doorsBoostIsGuiding(obj) then -- 5.33: Путеводный Свет не глушим
                        isWarn = true
                    end
                    if not isWarn then
                        local pA = obj.Parent
                        local hops = 0
                        while pA and pA ~= workspace and hops < 6 do
                            local pnm = string.lower(tostring(pA.Name))
                            if string.find(pnm, "rush", 1, true) or string.find(pnm, "ambush", 1, true) or string.find(pnm, "screech", 1, true) then
                                isWarn = true
                                break
                            end
                            pA = pA.Parent
                            hops = hops + 1
                        end
                    end
                    local ok8, pl8 = pcall(function() return obj.IsPlaying end)
                    local ok9, lp9 = pcall(function() return obj.Looped end)
                    if doorsBoostCfg.sndDiag then
                        -- 5.43: диагностика НЕ глушит — все звуки играют, консоль пишет имя КАЖДОГО (звон найдём по имени)
                        if ok8 and pl8 then
                            print("[GLUH-ЗВУК] «" .. tostring(obj.Name) .. "» ← «" .. tostring(obj.Parent and obj.Parent.Name or "?") .. "» · id: " .. doorsBoostSoundId(obj) .. (isWarn and " · ЗАЩИЩЁН" or " · играет (скан)"))
                            local keyS = tostring(obj.Name) .. "|" .. tostring(obj.Parent and obj.Parent.Name or "?")
                            if not doorsSndDiagSeen[keyS] or tick() - doorsSndDiagSeen[keyS] > 30 then
                                doorsSndDiagSeen[keyS] = tick()
                                notify("🎼 «" .. tostring(obj.Name) .. "» ← «" .. tostring(obj.Parent and obj.Parent.Name or "?") .. "» · играет", "Warn")
                            end
                        end
                    elseif not isWarn then
                        -- 5.38: глушим ВСЁ, КРОМЕ Путеводного Света (защита в isWarn) и предупреждений Rush/Ambush/Screech
                        if ok8 and pl8 then
                            table.insert(doorsBoostBackup, { o = obj, p = "Playing", v = true })
                            pcall(function() obj:Stop() end)
                        end
                    end
                end
            elseif obj:IsA("BasePart") then
                local ok6, cs3 = pcall(function() return obj.CastShadow end)
                if ok6 and cs3 then
                    table.insert(doorsBoostBackup, { o = obj, p = "CastShadow", v = true })
                    pcall(function() obj.CastShadow = false end)
                end
            end
            if i % 200 == 0 then
                tWait(0.03)
            end
        end
    end)
end

-- 5.20: БЕСКОНЕЧНАЯ СИЛА — кулинг по дистанции: далёкие детали не рисуются вообще
local function doorsBoostCullRebuild()
    local list = {}
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            local okP, pos = pcall(function() return obj.Position end)
            if okP then
                table.insert(list, { o = obj, pos = pos })
            end
        end
        if #list % 400 == 0 then
            tWait(0.02)
        end
    end
    doorsBoostCullCache = list
end

local function doorsBoostCullTick()
    pcall(function()
        local cam = workspace.CurrentCamera
        if not cam then return end
        local cp = cam.CFrame.Position
        local myChar = Players.LocalPlayer and Players.LocalPlayer.Character
        for _, it in ipairs(doorsBoostCullCache) do
            if not doorsBoostCfg.on then return end
            -- 5.21: позиция из кэша — не читаем свойство на каждом тике
            local d = (it.pos - cp).Magnitude
            local touched = doorsBoostCullTouched[it.o]
            if d > doorsBoostCfg.cullR and not touched then
                if not myChar or not it.o:IsDescendantOf(myChar) then
                    local cur = it.o.LocalTransparencyModifier
                    if cur == 0 then
                        it.o.LocalTransparencyModifier = 1
                        doorsBoostCullTouched[it.o] = true
                    end
                end
            elseif d < doorsBoostCfg.cullR - 40 and touched then
                it.o.LocalTransparencyModifier = 0
                doorsBoostCullTouched[it.o] = nil
            end
        end
    end)
end

-- 5.27: мгновенное глушение НОВОГО объекта
local function doorsBoostMuteNew(obj)
    local cn = obj.ClassName
    local nmM = string.lower(tostring(obj.Name))
    if string.find(nmM, "help", 1, true) or string.find(nmM, "lightattach", 1, true) or string.find(nmM, "guiding", 1, true) then
        print("[GLUH-СВЕТ] «" .. tostring(obj.Name) .. "» ← «" .. tostring(obj.Parent and obj.Parent.Name or "?") .. "» · появился (Свет рядом) — 5.43")
    end
    if cn == "Decal" or cn == "Texture" then
        local ok, val = pcall(function() return obj.Transparency end)
        if doorsBoostCfg.texOff and ok and val == 0 then -- 5.28: параметр
            table.insert(doorsBoostBackup, { o = obj, p = "Transparency", v = 0 })
            pcall(function() obj.Transparency = 1 end)
        end
    elseif cn == "ParticleEmitter" or cn == "Fire" or cn == "Smoke" or cn == "Sparkles"
        or cn == "Beam" or cn == "Trail" then
        if doorsBoostIsGuiding(obj) then
            -- 5.33: частицы/лучи Путеводного Света НЕ глушим
        elseif doorsBoostCfg.sndDiag then
            -- 5.42: амбиентные частицы НЕ показываем (поток); остальное — в консоль и уведомления
            local nmP = string.lower(tostring(obj.Name))
            if not (string.find(nmP, "smoke", 1, true) or string.find(nmP, "leaf", 1, true) or string.find(nmP, "rain", 1, true) or string.find(nmP, "spark", 1, true) or string.find(nmP, "fire", 1, true) or string.find(nmP, "snow", 1, true)) then
                local keyP = "P|" .. tostring(obj.Name) .. "|" .. tostring(obj.Parent and obj.Parent.Name or "?")
                if not doorsSndDiagSeen[keyP] or tick() - doorsSndDiagSeen[keyP] > 30 then
                    doorsSndDiagSeen[keyP] = tick()
                    print("[GLUH-ЧАСТИЦА] «" .. tostring(obj.Name) .. "» ← «" .. tostring(obj.Parent and obj.Parent.Name or "?") .. "» · был(а) бы выключен(а)")
                    notify("🔇 «" .. tostring(obj.Name) .. "» ← «" .. tostring(obj.Parent and obj.Parent.Name or "?") .. "» · частица/луч (был бы выключен)", "Warn")
                end
            end
        else
            local ok, val = pcall(function() return obj.Enabled end)
            if ok and val then
                table.insert(doorsBoostBackup, { o = obj, p = "Enabled", v = true })
                pcall(function() obj.Enabled = false end)
            end
        end
    elseif cn == "PointLight" or cn == "SpotLight" or cn == "SurfaceLight" then
        if doorsBoostIsGuiding(obj) then
            -- 5.37: голубое СВЕЧЕНИЕ Путеводного Света не трогаем (ни тени, ни сам свет)
        else
            local ok, val = pcall(function() return obj.Shadows end)
            if ok and val then
                table.insert(doorsBoostBackup, { o = obj, p = "Shadows", v = true })
                pcall(function() obj.Shadows = false end)
            end
            local okE, valE = pcall(function() return obj.Enabled end)
            if doorsBoostCfg.lampOff and okE and valE then -- 5.28: параметр
                table.insert(doorsBoostBackup, { o = obj, p = "Enabled", v = true })
                pcall(function() obj.Enabled = false end)
            end
        end
    elseif cn == "MeshPart" then
        local okT, valT = pcall(function() return obj.TextureID end)
        if doorsBoostCfg.texOff and okT and valT ~= "" then -- 5.28: параметр
            table.insert(doorsBoostBackup, { o = obj, p = "TextureID", v = valT })
            pcall(function() obj.TextureID = "" end)
        end
        local okS, valS = pcall(function() return obj.CastShadow end)
        if okS and valS then
            table.insert(doorsBoostBackup, { o = obj, p = "CastShadow", v = true })
            pcall(function() obj.CastShadow = false end)
        end
    elseif cn == "Accessory" then
        -- 5.28: аксессуары чужих прячем сразу при появлении
        local h = obj:FindFirstChild("Handle")
        if doorsBoostCfg.charSimplify and h then
            local myCh = Players.LocalPlayer and Players.LocalPlayer.Character
            if not myCh or not h:IsDescendantOf(myCh) then
                local okH, trH = pcall(function() return h.Transparency end)
                if okH and trH < 1 then
                    table.insert(doorsBoostBackup, { o = h, p = "Transparency", v = trH })
                    pcall(function() h.Transparency = 1 end)
                end
            end
        end
    elseif cn == "Sound" then
        doorsBoostHookSound(obj) -- 5.40: ловим момент запуска (звон Света)
        -- 5.28: звуки мира глушим сразу (по параметру)
        if doorsBoostCfg.soundOff then
            -- 5.32: Rush/Ambush/Screech НЕ глушим — проверяем имя звука И всю цепочку родителей (модель сущности)
            local isWarn = false
            local nmL = string.lower(tostring(obj.Name))
            if string.find(nmL, "rush", 1, true) or string.find(nmL, "ambush", 1, true) or string.find(nmL, "screech", 1, true) or doorsBoostIsGuiding(obj) then -- 5.33: Путеводный Свет не глушим
                isWarn = true
            end
            if not isWarn then
                local pA = obj.Parent
                local hops = 0
                while pA and pA ~= workspace and hops < 6 do
                    local pnm = string.lower(tostring(pA.Name))
                    if string.find(pnm, "rush", 1, true) or string.find(pnm, "ambush", 1, true) or string.find(pnm, "screech", 1, true) then
                        isWarn = true
                        break
                    end
                    pA = pA.Parent
                    hops = hops + 1
                end
            end
            local okP, plP = pcall(function() return obj.IsPlaying end)
            local okQ, lpQ = pcall(function() return obj.Looped end)
            if doorsBoostCfg.sndDiag then
                -- 5.43: диагностика НЕ глушит — только лог и уведомления
                print("[GLUH-ЗВУК] «" .. tostring(obj.Name) .. "» ← «" .. tostring(obj.Parent and obj.Parent.Name or "?") .. "» · id: " .. doorsBoostSoundId(obj) .. (isWarn and " · ЗАЩИЩЁН (новый)" or " · появился (играет?)"))
                local keyS = tostring(obj.Name) .. "|" .. tostring(obj.Parent and obj.Parent.Name or "?")
                if not doorsSndDiagSeen[keyS] or tick() - doorsSndDiagSeen[keyS] > 30 then
                    doorsSndDiagSeen[keyS] = tick()
                    notify("🎼 «" .. tostring(obj.Name) .. "» ← «" .. tostring(obj.Parent and obj.Parent.Name or "?") .. "» · появился", "Warn")
                end
            elseif not isWarn then
                -- 5.38: глушим ВСЁ, КРОМЕ Путеводного Света (защита в isWarn) и предупреждений Rush/Ambush/Screech
                if okP and plP then
                    table.insert(doorsBoostBackup, { o = obj, p = "Playing", v = true })
                    pcall(function() obj:Stop() end)
                end
            end
        end
    elseif cn == "BillboardGui" then
        -- 5.33/5.34: ники новых игроков; 5.34: прячем и ПО ТЕКСТУ
        if doorsBoostCfg.namesOff and tostring(obj.Name) ~= "HubESPTag" then
            local okB, enB = pcall(function() return obj.Enabled end)
            if okB and enB and (doorsBoostOtherCharTag(obj) or doorsBoostIsNameTag(obj)) then
                table.insert(doorsBoostBackup, { o = obj, p = "Enabled", v = true })
                pcall(function() obj.Enabled = false end)
            end
        end
    elseif obj:IsA("BasePart") then
        local okS, valS = pcall(function() return obj.CastShadow end)
        if okS and valS then
            table.insert(doorsBoostBackup, { o = obj, p = "CastShadow", v = true })
            pcall(function() obj.CastShadow = false end)
        end
    end
end


-- 5.64: ШПИОН — ловим, ЧТО меняет сторонний ноклип-скрипт (Twinkhook), чтобы повторить его трюк
-- 5.65fix: состояния шпиона в одной таблице (лимит регистров Luau 200)
local doorsSpyState = { on = false, conn = nil, last = nil }
local function setDoorsSpy(on)
    if on == doorsSpyState.on then return doorsSpyState.on end
    doorsSpyState.on = on
    if doorsSpyState.conn then
        pcall(function() doorsSpyState.conn:Disconnect() end)
        doorsSpyState.conn = nil
    end
    if on then
        doorsSpyState.last = nil
        pcall(function()
            print("[GLUH-ШПИОН] ====== ШПИОН ВКЛ. Включи ноклип Twinkhook и пройди сквозь стену ======")
            for _, rootName in ipairs({"StarterGui", "ReplicatedFirst"}) do
                local root = game:FindFirstChild(rootName)
                if root then
                    for _, d in ipairs(root:GetDescendants()) do
                        if d:IsA("LocalScript") then
                            print("[GLUH-ШПИОН] скрипт в " .. rootName .. ": " .. d:GetFullName())
                        end
                    end
                end
            end
        end)
        doorsSpyState.conn = RunService.Heartbeat:Connect(function()
            local c = LP.Character
            if not c then return end
            local hum = c:FindFirstChildOfClass("Humanoid")
            local hrp = c:FindFirstChild("HumanoidRootPart")
            if not hum or not hrp then return end
            local snap = { collides = {}, cgroups = {} }
            snap.state = tostring(hum:GetState())
            snap.hip = string.format("%.2f", hum.HipHeight)
            snap.plat = tostring(hum.PlatformStand)
            snap.vel = string.format("%.1f", hrp.AssemblyLinearVelocity.Magnitude)
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") then
                    snap.collides[p.Name] = tostring(p.CanCollide)
                    local okG, g = pcall(function() return p.CollisionGroup end)
                    snap.cgroups[p.Name] = okG and tostring(g) or "?"
                end
            end
            if doorsSpyState.last then
                local function say(msg)
                    print("[GLUH-ШПИОН] " .. msg)
                end
                if doorsSpyState.last.state ~= snap.state then
                    say("Humanoid.State: " .. doorsSpyState.last.state .. "  ->  " .. snap.state)
                end
                if doorsSpyState.last.hip ~= snap.hip then
                    say("HipHeight: " .. doorsSpyState.last.hip .. "  ->  " .. snap.hip)
                end
                if doorsSpyState.last.plat ~= snap.plat then
                    say("PlatformStand: " .. doorsSpyState.last.plat .. "  ->  " .. snap.plat)
                end
                if doorsSpyState.last.vel ~= snap.vel then
                    say("Скорость HRP: " .. doorsSpyState.last.vel .. "  ->  " .. snap.vel)
                end
                for name, v in pairs(snap.collides) do
                    local pv = doorsSpyState.last.collides[name]
                    if pv and pv ~= v then
                        say("CanCollide " .. name .. ": " .. pv .. "  ->  " .. v)
                    end
                    local pg = doorsSpyState.last.cgroups[name]
                    local ng = snap.cgroups[name]
                    if pg and ng ~= "?" and pg ~= ng then
                        say("CollisionGroup " .. name .. ": " .. pg .. "  ->  " .. ng)
                    end
                end
            end
            doorsSpyState.last = snap
        end)
        notify("🕵️ Шпион ВКЛ: теперь включи ноклип в Twinkhook и пройди сквозь стену. Все изменения — в консоли F9, пришли мне скрин.", "Good")
    else
        notify("🕵️ Шпион ВЫКЛ.", "Close")
    end
    return doorsSpyState.on
end

-- 5.71: НОКЛИП 9.0 «ФИНАЛ» — ПОСЛЕДНЯЯ ПОПЫТКА: комбинация лучшего (5.68 давал ~20% проходов):
-- CollisionGroup "None" + мгновенный рывок 85 при упоре + МЕЛКИЙ дрейф ТОЛЬКО в момент упора.
-- CanCollide=false только на время упора. WalkSpeed не трогаем!
-- 5.65fix: состояния ноклипа в одной таблице (лимит регистров Luau 200)
local doorsNoclipState = { on = false, conn = nil, blast = false, saved = {} }
local function setDoorsNoclip(on)
    if on == doorsNoclipState.on then return doorsNoclipState.on end
    doorsNoclipState.on = on
    if doorsNoclipState.conn then
        pcall(function() doorsNoclipState.conn:Disconnect() end)
        doorsNoclipState.conn = nil
    end
    if on then
        doorsNoclipState.blast = false
        doorsNoclipState.saved = {}
        doorsNoclipState.conn = RunService.Heartbeat:Connect(function()
            local c = LP.Character
            if not c then return end
            local hum = c:FindFirstChildOfClass("Humanoid")
            local hrp = c:FindFirstChild("HumanoidRootPart")
            if not hum or not hrp then return end
            -- 5.71: ПОСЛЕДНЯЯ КОМБИНАЦИЯ «ФИНАЛ»: лучшее из 5.68 (~20% проходов) + подтяг:
            -- 1) группы коллизий "None" (Шпион видел у Twinkhook Handle: Default -> None);
            -- 2) мгновенный рывок 85 при упоре в стену; 3) МЕЛКИЙ дрейф вперёд ТОЛЬКО в момент упора
            -- (не постоянный!) — подталкивает тем же способом, что и рывок. CanCollide=false тоже только
            -- на время упора — пол остаётся твёрдым, провалиться нельзя
            local dir = hum.MoveDirection
            local moving = dir.Magnitude > 0.1
            local blocked = false
            if moving then
                local params = RaycastParams.new()
                params.FilterType = Enum.RaycastFilterType.Exclude
                params.FilterDescendantsInstances = { c }
                local okR, res = pcall(function()
                    return workspace:Raycast(hrp.Position, dir * 3, params)
                end)
                blocked = okR and res ~= nil
            end
            if blocked then
                pcall(function()
                    hrp.AssemblyLinearVelocity = Vector3.new(dir.X * 85, hrp.AssemblyLinearVelocity.Y, dir.Z * 85)
                end)
                pcall(function()
                    hrp.CFrame = hrp.CFrame + dir * (5 * (1 / 60))
                end)
                for _, p in ipairs(c:GetDescendants()) do
                    if p:IsA("BasePart") then
                        if doorsNoclipState.saved[p] == nil then
                            local okG, g = pcall(function() return p.CollisionGroup end)
                            doorsNoclipState.saved[p] = okG and g or "Default"
                        end
                        pcall(function() p.CollisionGroup = "None" end)
                        pcall(function() p.CanCollide = false end)
                    end
                end
                doorsNoclipState.blast = true
            elseif doorsNoclipState.blast then
                doorsNoclipState.blast = false
                pcall(function()
                    local v = hrp.AssemblyLinearVelocity
                    hrp.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
                end)
                for p, g in pairs(doorsNoclipState.saved) do
                    if p and p.Parent then
                        pcall(function() p.CollisionGroup = g end)
                        if p.Name ~= "HumanoidRootPart" then
                            pcall(function() p.CanCollide = true end)
                        end
                    end
                end
                doorsNoclipState.saved = {}
            end
        end)
        notify("👻 Ноклип 9.0 «ФИНАЛ» ВКЛ: просто ИДИ В СТЕНУ — рывок + подтяг + группы «None» пронесут. Если не пропустило с первого раза — отойди и зайди снова. Осторожно: Rush, ямы и пустота!", "Good")
    else
        if doorsNoclipState.blast then
            pcall(function()
                local c = LP.Character
                if c then
                    local hrp = c:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local v = hrp.AssemblyLinearVelocity
                        hrp.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
                    end
                end
            end)
        end
        doorsNoclipState.blast = false
        pcall(function()
            for p, g in pairs(doorsNoclipState.saved) do
                if p and p.Parent then
                    pcall(function() p.CollisionGroup = g end)
                end
            end
        end)
        doorsNoclipState.saved = {}
        notify("👻 Ноклип 9.0 ВЫКЛ: стены вернулись.", "Close")
    end
    return doorsNoclipState.on
end

local function setDoorsFpsBoost(on)
    if on == doorsBoostCfg.on then return end
    doorsBoostCfg.on = on
    doorsBoostHookExtraRoots(on) -- 5.41: ловим звуки также в SoundService/PlayerGui
    if on then
        doorsBoostBackup = {}
        local okCap = pcall(function() setfpscap(0) end) -- 5.32: 0 = СОВСЕМ без лимита кадров
        if not okCap then
            pcall(function() setfpscap(999) end)
        end
        pcall(function() settings().Rendering.QualityLevel = 1 end)
        pcall(function()
            UserSettings():GetService("UserGameSettings").SavedQualityLevel = Enum.SavedQualitySetting.QualityLevel1
        end)
        boostBackupSet(Lighting, "GlobalShadows")
        pcall(function() Lighting.GlobalShadows = false end)
        boostBackupSet(Lighting, "ShadowSoftness") -- 5.28: ещё злее
        pcall(function() Lighting.ShadowSoftness = 0 end)
        boostBackupSet(Lighting, "FogEnd")
        pcall(function() Lighting.FogEnd = 100000 end)
        boostBackupSet(Lighting, "EnvironmentDiffuseScale")
        pcall(function() Lighting.EnvironmentDiffuseScale = 0 end)
        boostBackupSet(Lighting, "EnvironmentSpecularScale")
        pcall(function() Lighting.EnvironmentSpecularScale = 0 end)
        local terrain = workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            boostBackupSet(terrain, "Decoration")
            pcall(function() terrain.Decoration = false end)
            boostBackupSet(terrain, "WaterWave")
            pcall(function() terrain.WaterWave = false end)
            boostBackupSet(terrain, "WaterReflection")
            pcall(function() terrain.WaterReflection = false end)
            boostBackupSet(terrain, "WaterRefraction")
            pcall(function() terrain.WaterRefraction = false end)
        end
        doorsBoostScan()
        doorsBoostDeepScan()
        if doorsBoostCfg.coreguiOff then -- 5.28: параметр
            pcall(function()
                local StarterGui = game:GetService("StarterGui")
                for _, ct in ipairs({ Enum.CoreGuiType.Chat, Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.EmotesMenu }) do
                    local okC, curC = pcall(function() return StarterGui:GetCoreGuiEnabled(ct) end)
                    if okC then
                        table.insert(doorsBoostBackup, { o = ct, p = "__coregui", v = curC })
                        pcall(function() StarterGui:SetCoreGuiEnabled(ct, false) end)
                    end
                end
            end)
        end
        boostBackupSet(workspace, "InterpolationThrottling")
        pcall(function() workspace.InterpolationThrottling = Enum.InterpolationThrottlingMode.Disabled end)
        -- 5.27: атмосфера и облака (5.28: параметр)
        if doorsBoostCfg.atmOff then
            pcall(function()
                local atm = Lighting:FindFirstChildOfClass("Atmosphere")
                if atm then
                    boostBackupSet(atm, "Density")
                    atm.Density = 0
                end
            end)
            pcall(function()
                local clouds = workspace:FindFirstChildOfClass("Clouds")
                if clouds then
                    boostBackupSet(clouds, "Enabled")
                    clouds.Enabled = false
                end
            end)
        end
        -- 5.27: мгновенная чистка новых комнат
        doorsBoostLiveQueue = {}
        doorsBoostLiveConn = workspace.DescendantAdded:Connect(function(obj)
            table.insert(doorsBoostLiveQueue, obj)
        end)
        doorsBoostCfg.watchRun = true
        doorsBoostCfg.cullRun = true
        tSpawn(function() -- 5.27: порции по 80 объектов за кадр
            while doorsBoostCfg.on do
                RunService.Heartbeat:Wait()
                local limit = math.min(#doorsBoostLiveQueue, 120) -- 5.28: порция больше
                for _ = 1, limit do
                    local obj = table.remove(doorsBoostLiveQueue, 1)
                    if obj and obj.Parent and doorsBoostCfg.liveClean then -- 5.28: параметр
                        pcall(doorsBoostMuteNew, obj)
                    end
                end
            end
        end)
        tSpawn(function()
            while doorsBoostCfg.cullRun do
                -- 5.21/5.28: пересборка кэша раз в 3 сек (ещё злее)
                doorsBoostCullRebuild()
                local t0 = 0
                while doorsBoostCfg.cullRun and t0 < 3 do
                    tWait(1)
                    t0 = t0 + 1
                    if doorsBoostCfg.cullRun then
                        doorsBoostCullTick()
                    end
                end
            end
        end)
        tSpawn(function()
            while doorsBoostCfg.watchRun do
                tWait(2)
                if doorsBoostCfg.watchRun and doorsBoostCfg.on then
                    doorsBoostScan()
                    doorsBoostDeepScan()
                end
            end
        end)
        notify("DOORS FPS Boost ВКЛ: лампы, тени, туман и эффекты погашены; новые комнаты чистятся мгновенно.", "Good")
    else
        doorsBoostCfg.watchRun = false
        doorsBoostCfg.cullRun = false
        if doorsBoostLiveConn then -- 5.27
            pcall(function() doorsBoostLiveConn:Disconnect() end)
            doorsBoostLiveConn = nil
        end
        doorsBoostLiveQueue = {}
        for obj, _ in pairs(doorsBoostCullTouched) do
            pcall(function() obj.LocalTransparencyModifier = 0 end)
        end
        doorsBoostCullTouched = {}
        doorsBoostCullCache = {}
        for _, b in ipairs(doorsBoostBackup) do
            if b.p == "__coregui" then
                pcall(function()
                    game:GetService("StarterGui"):SetCoreGuiEnabled(b.o, b.v)
                end)
            else
                pcall(function() b.o[b.p] = b.v end)
            end
        end
        doorsBoostBackup = {}
        notify("DOORS FPS Boost ВЫКЛ: настройки графики возвращены.", "Warn")
    end
end

-- 5.51: АВТОХОДЬБА К ДВЕРИ (идея пользователя) — персонаж сам идёт к выходной двери
-- со скоростью РОВНО обычной ходьбы (16) по прямой: для античита это обычная ходьба, ТП нет.
local function destroyDoorsPanel()
    if doorsFpsConn then
        pcall(function() doorsFpsConn:Disconnect() end)
        doorsFpsConn = nil
    end
    setDoorsFpsBoost(false)
    if doorsBoostWin then -- 5.25: закрыть и окно бустера
        pcall(function() doorsBoostWin:Destroy() end)
        doorsBoostWin = nil
    end
    if doorsSetWin then -- 5.28: закрыть окно настроек
        pcall(function() doorsSetWin:Destroy() end)
        doorsSetWin = nil
    end
    if doorsHelpWin then -- 5.28: закрыть окно «i»
        pcall(function() doorsHelpWin:Destroy() end)
        doorsHelpWin = nil
    end
    if doorsDragConn then
        pcall(function() doorsDragConn:Disconnect() end)
        doorsDragConn = nil
    end
    if doorsPanel then
        pcall(function() doorsPanel:Destroy() end)
        doorsPanel = nil
        doorsBgImg = nil
    end
    if doorsDef then
        doorsDef.loaded = false
        setGameCardUI(doorsDef)
        doorsDef = nil
    end
end

-- 5.13: фикс фото-цикла — каждое фото пишется в СВОЙ файл и получает СВОЙ asset
-- (раньше все фото писались в один файл, а getcustomasset кэширует по пути,
-- поэтому картинка не менялась). Все три фото грузятся один раз.
local doorsBgAssets = {}
local doorsPreloaded = false -- 5.16: предзагрузка один раз при старте

local function preloadDoorsBgs()
    if doorsPreloaded then return end
    doorsPreloaded = true
    for i, url in ipairs(DOORS_BG_URLS) do
        tSpawn(function()
            local ok, content = pcall(function()
                return game:HttpGet(url)
            end)
            if ok and content then
                pcall(function()
                    local path = "gluh_doors_bg" .. i .. ".jpg"
                    writefile(path, content)
                    local asset = getcustomasset(path)
                    if asset then
                        doorsBgAssets[i] = asset
                    end
                end)
            end
        end)
    end
end

local function setDoorsBg(idx)
    if doorsBgImg and doorsBgAssets[idx] then
        doorsBgImg.Image = doorsBgAssets[idx]
    end
end

local function buildDoorsPanel(def)
    if doorsPanel then
        pcall(function() doorsPanel:Destroy() end)
        doorsPanel = nil
        doorsBgImg = nil
    end
    doorsDef = def

    local panel = Instance.new("Frame")
    panel.Name = "DoorsPanel"
    panel.Size = UDim2.new(0, 520, 0, 420) -- 5.12: окно расширено
    panel.Position = UDim2.new(0.5, 0, 0.5, 0)
    panel.AnchorPoint = Vector2.new(0.5, 0.5)
    panel.BackgroundColor3 = Color3.fromRGB(14, 10, 6)
    panel.BackgroundTransparency = 0.08
    panel.BorderSizePixel = 0
    panel.Active = true
    panel.ZIndex = 900
    panel.Parent = gui
    local pc = Instance.new("UICorner"); pc.CornerRadius = UDim.new(0, 14); pc.Parent = panel
    local ps = Instance.new("UIStroke"); ps.Color = DOORS_GOLD; ps.Thickness = 1.5; ps.Transparency = 0.35; ps.Parent = panel

    local bg = Instance.new("ImageLabel")
    bg.Name = "HotelBg"
    bg.Size = UDim2.new(1, 0, 1, 0)
    bg.BackgroundTransparency = 1
    bg.ImageTransparency = 0 -- 5.12: затемнение картинки убрано — фото видно полностью
    bg.ZIndex = 901
    bg.Parent = panel
    local bgc = Instance.new("UICorner"); bgc.CornerRadius = UDim.new(0, 14); bgc.Parent = bg

    doorsPanel = panel
    doorsBgImg = bg


    -- 5.28: СТРУКТУРА КАК В ОСНОВНОМ ХАБЕ — две колонки: слева вкладки, справа функции.
    -- Строки функций ПРОЗРАЧНЫЕ, тумблер у правого края, «i» открывает ОТДЕЛЬНОЕ окно описания.
    local funcsScroll = Instance.new("ScrollingFrame")
    funcsScroll.Name = "DoorsFuncs"
    funcsScroll.Size = UDim2.new(1, -170, 1, -76)
    funcsScroll.Position = UDim2.new(1, -14, 0, 56)
    funcsScroll.AnchorPoint = Vector2.new(1, 0)
    funcsScroll.BackgroundTransparency = 1
    funcsScroll.BorderSizePixel = 0
    funcsScroll.Active = true -- 5.30: прокрутка пальцем гарантирована
    funcsScroll.ScrollBarThickness = 3
    funcsScroll.ScrollBarImageColor3 = DOORS_GOLD
    funcsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    funcsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    funcsScroll.ZIndex = 902
    funcsScroll.Parent = panel
    local ffl = Instance.new("UIListLayout")
    ffl.Padding = UDim.new(0, 8)
    ffl.SortOrder = Enum.SortOrder.LayoutOrder
    ffl.Parent = funcsScroll

    -- 5.28: колонка ВКЛАДОК (как в хабе)
    local tabsCol = Instance.new("Frame")
    tabsCol.Name = "DoorsTabs"
    tabsCol.Size = UDim2.new(0, 128, 1, -76)
    tabsCol.Position = UDim2.new(0, 14, 0, 56)
    tabsCol.BackgroundTransparency = 1
    tabsCol.BorderSizePixel = 0
    tabsCol.ZIndex = 902
    tabsCol.Parent = panel
    local tcl = Instance.new("UIListLayout")
    tcl.Padding = UDim.new(0, 8)
    tcl.SortOrder = Enum.SortOrder.LayoutOrder
    tcl.Parent = tabsCol

    -- 5.28: вкладка «Инфо»
    local infoPanel = Instance.new("ScrollingFrame")
    infoPanel.Name = "DoorsInfoTab"
    infoPanel.Size = UDim2.new(1, -170, 1, -76)
    infoPanel.Position = UDim2.new(1, -14, 0, 56)
    infoPanel.AnchorPoint = Vector2.new(1, 0)
    infoPanel.BackgroundTransparency = 1
    infoPanel.BorderSizePixel = 0
    infoPanel.Active = true -- 5.30: прокрутка пальцем гарантирована
    infoPanel.ScrollBarThickness = 3
    infoPanel.ScrollBarImageColor3 = DOORS_GOLD
    infoPanel.CanvasSize = UDim2.new(0, 0, 0, 0)
    infoPanel.AutomaticCanvasSize = Enum.AutomaticSize.Y
    infoPanel.Visible = false
    infoPanel.ZIndex = 902
    infoPanel.Parent = panel
    local ipl = Instance.new("UIListLayout")
    ipl.Padding = UDim.new(0, 10)
    ipl.SortOrder = Enum.SortOrder.LayoutOrder
    ipl.Parent = infoPanel

    local infoText = Instance.new("TextLabel")
    infoText.Size = UDim2.new(1, -8, 0, 0)
    infoText.AutomaticSize = Enum.AutomaticSize.Y
    infoText.BackgroundTransparency = 1
    infoText.Font = Enum.Font.Gotham
    infoText.TextSize = 13
    infoText.TextColor3 = COLORS.Text
    infoText.TextXAlignment = Enum.TextXAlignment.Left
    infoText.TextYAlignment = Enum.TextYAlignment.Top
    infoText.TextWrapped = true
    infoText.Text = ""
    infoText.LayoutOrder = 1
    infoText.ZIndex = 903
    infoText.Parent = infoPanel

    local curTab = "funcs"
    local tabBtns = {}
    local function selectTab(name)
        curTab = name
        funcsScroll.Visible = (name == "funcs")
        infoPanel.Visible = (name == "info")
        for tn, bb in pairs(tabBtns) do
            pcall(function()
                if tn == name then
                    bb.BackgroundColor3 = Color3.fromRGB(48, 34, 14)
                    bb.BackgroundTransparency = 1 -- 5.29: фон вкладок убран — виден основной фон подскрипта
                    bb.TextColor3 = DOORS_GOLD
                else
                    bb.BackgroundColor3 = Color3.fromRGB(48, 34, 14)
                    bb.BackgroundTransparency = 1 -- 5.29
                    bb.TextColor3 = COLORS.TextDim
                end
                local tst = bb:FindFirstChildOfClass("UIStroke")
                if tst then
                    tst.Transparency = (tn == name) and 0.15 or 0.6 -- 5.29: активная вкладка подсвечена рамкой
                end
            end)
        end
    end
    local function addTabBtn(order, name, label)
        local tb = Instance.new("TextButton")
        tb.Size = UDim2.new(1, 0, 0, 42)
        tb.BackgroundColor3 = Color3.fromRGB(48, 34, 14)
        tb.BackgroundTransparency = 1
        tb.BorderSizePixel = 0
        tb.Font = Enum.Font.GothamBold
        tb.TextSize = 14
        tb.TextColor3 = COLORS.TextDim
        tb.Text = label
        tb.AutoButtonColor = false
        tb.ZIndex = 903
        tb.LayoutOrder = order
        tb.Parent = tabsCol
        local tbc = Instance.new("UICorner"); tbc.CornerRadius = UDim.new(0, 10); tbc.Parent = tb
        local tbs = Instance.new("UIStroke"); tbs.Color = DOORS_GOLD; tbs.Thickness = 1; tbs.Transparency = 0.6; tbs.Parent = tb
        tabBtns[name] = tb
        tb.Activated:Connect(function()
            selectTab(name)
        end)
    end
    addTabBtn(1, "info", "Инфо") -- 5.29: поменяны местами
    addTabBtn(2, "funcs", "Функции") -- 5.29
    selectTab("funcs")

    infoText.Text = [[🚪 GLUH • DOORS — подскрипт Отеля (LSPLASH)

Структура как в основном хабе: слева вкладки (без фона — виден настоящий фон Отеля), справа функции. «Открыть» — окошко FPS, ⚙ — параметры буста, «i» — описание отдельным окном.

ФУНКЦИИ:
• 🔥 FPS Бустер — гасит лампы и тени, туман, пост-эффекты, частицы, чистит текстуры и материалы дальних комнат, мгновенно глушит эффекты новых комнат, прячет ники и аксессуары чужих игроков, снимает лимит кадров. Тумблер включения — в окошке FPS (кнопка «Открыть»), все параметры — под шестерёнкой ⚙.

Радиус чистки дальних комнат работает автоматически. Отель станет темнее — это нормально, включи Fullbright в основных функциях хаба.

Фото Отеля настоящие и обновляются автоматически. Работает во всех местах DOORS: лобби, Отель, Шахты.

Developer: Vibe Code (Mistral AI)]]

    -- 5.28: «i» — ОТДЕЛЬНОЕ окно описания (механика как в хабе), а не уведомление
    local function openDoorsHelp(titleTxt, descTxt)
        if doorsHelpWin then
            pcall(function() doorsHelpWin:Destroy() end)
            doorsHelpWin = nil
        end
        local overlay = Instance.new("Frame")
        overlay.Name = "DoorsHelpOverlay"
        overlay.Size = UDim2.new(1, 0, 1, 0)
        overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        overlay.BackgroundTransparency = 0.55
        overlay.BorderSizePixel = 0
        overlay.Active = true
        overlay.ZIndex = 920
        overlay.Parent = gui

        local pop = Instance.new("Frame")
        pop.Size = UDim2.new(0, 360, 0, 0)
        pop.AutomaticSize = Enum.AutomaticSize.Y
        pop.AnchorPoint = Vector2.new(0.5, 0.5)
        pop.Position = UDim2.new(0.5, 0, 0.5, 0)
        pop.BackgroundColor3 = Color3.fromRGB(16, 11, 6)
        pop.BackgroundTransparency = 0.03
        pop.BorderSizePixel = 0
        pop.Active = true
        pop.ZIndex = 921
        pop.Parent = overlay
        local ppc = Instance.new("UICorner"); ppc.CornerRadius = UDim.new(0, 12); ppc.Parent = pop
        local pps = Instance.new("UIStroke"); pps.Color = DOORS_GOLD; pps.Thickness = 1.5; pps.Transparency = 0.3; pps.Parent = pop
        local pPad = Instance.new("UIPadding")
        pPad.PaddingTop = UDim.new(0, 12)
        pPad.PaddingBottom = UDim.new(0, 12)
        pPad.PaddingLeft = UDim.new(0, 14)
        pPad.PaddingRight = UDim.new(0, 14)
        pPad.Parent = pop
        local pList = Instance.new("UIListLayout")
        pList.Padding = UDim.new(0, 10)
        pList.SortOrder = Enum.SortOrder.LayoutOrder
        pList.HorizontalAlignment = Enum.HorizontalAlignment.Center
        pList.Parent = pop

        local ph = Instance.new("TextLabel")
        ph.Size = UDim2.new(1, 0, 0, 22)
        ph.BackgroundTransparency = 1
        ph.Font = Enum.Font.GothamBlack
        ph.TextSize = 15
        ph.TextColor3 = DOORS_GOLD
        ph.TextXAlignment = Enum.TextXAlignment.Left
        ph.TextTruncate = Enum.TextTruncate.AtEnd
        ph.Text = titleTxt
        ph.LayoutOrder = 1
        ph.ZIndex = 922
        ph.Parent = pop

        local pb = Instance.new("TextLabel")
        pb.Size = UDim2.new(1, 0, 0, 0)
        pb.AutomaticSize = Enum.AutomaticSize.Y
        pb.BackgroundTransparency = 1
        pb.Font = Enum.Font.Gotham
        pb.TextSize = 13
        pb.TextColor3 = COLORS.Text
        pb.TextXAlignment = Enum.TextXAlignment.Left
        pb.TextYAlignment = Enum.TextYAlignment.Top
        pb.TextWrapped = true
        pb.Text = descTxt
        pb.LayoutOrder = 2
        pb.ZIndex = 922
        pb.Parent = pop

        local closeB = Instance.new("TextButton")
        closeB.Size = UDim2.new(1, 0, 0, 34)
        closeB.BackgroundColor3 = Color3.fromRGB(48, 34, 14)
        closeB.BorderSizePixel = 0
        closeB.Font = Enum.Font.GothamBold
        closeB.TextSize = 13
        closeB.TextColor3 = DOORS_GOLD
        closeB.Text = "Закрыть"
        closeB.AutoButtonColor = false
        closeB.LayoutOrder = 3
        closeB.ZIndex = 922
        closeB.Parent = pop
        local cbc = Instance.new("UICorner"); cbc.CornerRadius = UDim.new(0, 8); cbc.Parent = closeB

        closeB.Activated:Connect(function()
            pcall(function() overlay:Destroy() end)
            if doorsHelpWin == overlay then
                doorsHelpWin = nil
            end
        end)

        doorsHelpWin = overlay
    end

    -- 5.25/5.28: ОТДЕЛЬНОЕ GUI-окно БУСТЕРА — компактное: живой FPS + тумблер
    local function openBoosterWindow()
        if doorsBoostWin then
            notify("Окно бустера уже открыто.", "Warn")
            return
        end
        -- 5.32: снимаем лимит кадров сразу при открытии окна — счётчик показывает реальный максимум
        local okCapW = pcall(function() setfpscap(0) end)
        if not okCapW then
            pcall(function() setfpscap(999) end)
        end
        local win = Instance.new("Frame")
        win.Name = "DoorsBoosterWin"
        win.Size = UDim2.new(0, 200, 0, 148) -- 5.28: компактнее (радиус уехал в настройки)
        win.Position = UDim2.new(0.5, 70, 0.5, 60)
        win.BackgroundColor3 = Color3.fromRGB(16, 11, 6)
        win.BackgroundTransparency = 0.05
        win.BorderSizePixel = 0
        win.Active = true
        win.ZIndex = 910
        win.Parent = gui
        local wic = Instance.new("UICorner"); wic.CornerRadius = UDim.new(0, 12); wic.Parent = win
        local wis = Instance.new("UIStroke"); wis.Color = DOORS_GOLD; wis.Thickness = 1.5; wis.Transparency = 0.3; wis.Parent = win

        local wHead = Instance.new("TextLabel")
        wHead.Size = UDim2.new(1, -46, 0, 18)
        wHead.Position = UDim2.new(0, 8, 0, 5)
        wHead.BackgroundTransparency = 1
        wHead.Font = Enum.Font.GothamBold
        wHead.TextSize = 12
        wHead.TextColor3 = DOORS_GOLD
        wHead.TextXAlignment = Enum.TextXAlignment.Left
        wHead.Text = "🔥 FPS БУСТЕР"
        wHead.ZIndex = 911
        wHead.Parent = win

        local wx = Instance.new("TextButton")
        wx.Size = UDim2.new(0, 24, 0, 24)
        wx.Position = UDim2.new(1, -29, 0, 4)
        wx.BackgroundColor3 = COLORS.Close
        wx.BackgroundTransparency = 0.25
        wx.BorderSizePixel = 0
        wx.Font = Enum.Font.GothamBold
        wx.TextSize = 12
        wx.TextColor3 = Color3.fromRGB(255, 255, 255)
        wx.Text = "X"
        wx.AutoButtonColor = false
        wx.ZIndex = 911
        wx.Parent = win
        local wxc = Instance.new("UICorner"); wxc.CornerRadius = UDim.new(0, 7); wxc.Parent = wx

        local fpsVal = Instance.new("TextLabel")
        fpsVal.Size = UDim2.new(1, -16, 0, 40)
        fpsVal.Position = UDim2.new(0, 8, 0, 24)
        fpsVal.BackgroundTransparency = 1
        fpsVal.Font = Enum.Font.GothamBold
        fpsVal.TextSize = 34
        fpsVal.TextColor3 = COLORS.Text
        fpsVal.TextXAlignment = Enum.TextXAlignment.Left
        fpsVal.Text = "..."
        fpsVal.ZIndex = 911
        fpsVal.Parent = win

        local fpsHint = Instance.new("TextLabel")
        fpsHint.Size = UDim2.new(1, -16, 0, 12)
        fpsHint.Position = UDim2.new(0, 8, 0, 64)
        fpsHint.BackgroundTransparency = 1
        fpsHint.Font = Enum.Font.Gotham
        fpsHint.TextSize = 10
        fpsHint.TextColor3 = DOORS_GOLD
        fpsHint.TextXAlignment = Enum.TextXAlignment.Left
        fpsHint.Text = "НАСТОЯЩИЙ FPS · лимит кадров снят"
        fpsHint.ZIndex = 911
        fpsHint.Parent = win

        local boostBtn = Instance.new("TextButton")
        boostBtn.Size = UDim2.new(1, -12, 0, 30)
        boostBtn.Position = UDim2.new(0, 6, 1, -36)
        boostBtn.BackgroundColor3 = Color3.fromRGB(40, 30, 16)
        boostBtn.BorderSizePixel = 0
        boostBtn.Font = Enum.Font.GothamBold
        boostBtn.TextSize = 12
        boostBtn.TextColor3 = DOORS_GOLD
        boostBtn.Text = "FPS Boost: ВЫКЛ"
        boostBtn.AutoButtonColor = false
        boostBtn.ZIndex = 911
        boostBtn.Parent = win
        local wbc = Instance.new("UICorner"); wbc.CornerRadius = UDim.new(0, 7); wbc.Parent = boostBtn

        local function syncBtn()
            if doorsBoostCfg.on then
                boostBtn.Text = "FPS Boost: ВКЛ"
                boostBtn.BackgroundColor3 = COLORS.Good
                boostBtn.TextColor3 = Color3.fromRGB(10, 30, 20)
            else
                boostBtn.Text = "FPS Boost: ВЫКЛ"
                boostBtn.BackgroundColor3 = Color3.fromRGB(40, 30, 16)
                boostBtn.TextColor3 = DOORS_GOLD
            end
        end
        boostBtn.Activated:Connect(function()
            setDoorsFpsBoost(not doorsBoostCfg.on)
            syncBtn()
        end)
        syncBtn()

        local fpsFrames = 0
        local fpsAcc = 0
        doorsFpsConn = RunService.RenderStepped:Connect(function(dt)
            fpsFrames = fpsFrames + 1
            fpsAcc = fpsAcc + dt
            if fpsAcc >= 0.5 then
                local fps = fpsFrames / fpsAcc -- 5.32: десятые доли — видно реальное значение, без округления до ровных чисел
                fpsVal.Text = string.format("%.1f", fps)
                fpsFrames = 0
                fpsAcc = 0
            end
        end)

        wx.Activated:Connect(function()
            if doorsFpsConn then
                pcall(function() doorsFpsConn:Disconnect() end)
                doorsFpsConn = nil
            end
            doorsBoostWin = nil
            win:Destroy()
            notify("Окно бустера закрыто.", "Close")
        end)

        -- перетаскивание окна пальцем (как у панели DOORS)
        local bDragOn = false
        local bDragStart, bStartPos
        win.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
                bDragOn = true
                bDragStart = input.Position
                bStartPos = win.Position
            end
        end)
        win.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
                bDragOn = false
            end
        end)
        local bDragConn = UIS.InputChanged:Connect(function(input)
            if bDragOn and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
                local delta = input.Position - bDragStart
                win.Position = UDim2.new(bStartPos.X.Scale, bStartPos.X.Offset + delta.X, bStartPos.Y.Scale, bStartPos.Y.Offset + delta.Y)
            end
        end)
        win.Destroying:Connect(function()
            pcall(function() bDragConn:Disconnect() end)
        end)

        doorsBoostWin = win
        notify("FPS Бустер открыт — тумблер внутри.", "Good")
    end

    -- 5.28: НАСТРОЙКИ БУСТЕРА — отдельное окно с параметрами буста
    local function openSettingsWindow()
        if doorsSetWin then
            notify("Окно настроек уже открыто.", "Warn")
            return
        end
        local win = Instance.new("Frame")
        win.Name = "DoorsBoostSettings"
        -- 5.32: окно живёт ВНУТРИ панели подскрипта — не выходит за рамки и масштабируется при resize
        win.Size = UDim2.new(1, -24, 1, -90)
        win.AnchorPoint = Vector2.new(0.5, 0.5)
        win.Position = UDim2.new(0.5, 0, 0.5, 0)
        win.BackgroundColor3 = Color3.fromRGB(16, 11, 6)
        win.BackgroundTransparency = 0.04
        win.BorderSizePixel = 0
        win.Active = true
        win.ZIndex = 910
        win.Parent = panel
        local wic = Instance.new("UICorner"); wic.CornerRadius = UDim.new(0, 12); wic.Parent = win
        local wis = Instance.new("UIStroke"); wis.Color = DOORS_GOLD; wis.Thickness = 1.5; wis.Transparency = 0.3; wis.Parent = win

        local wHead = Instance.new("TextLabel")
        wHead.Size = UDim2.new(1, -46, 0, 20)
        wHead.Position = UDim2.new(0, 10, 0, 6)
        wHead.BackgroundTransparency = 1
        wHead.Font = Enum.Font.GothamBold
        wHead.TextSize = 13
        wHead.TextColor3 = DOORS_GOLD
        wHead.TextXAlignment = Enum.TextXAlignment.Left
        wHead.Text = "⚙ НАСТРОЙКИ FPS БУСТЕРА"
        wHead.ZIndex = 911
        wHead.Parent = win

        local wx = Instance.new("TextButton")
        wx.Size = UDim2.new(0, 26, 0, 26)
        wx.Position = UDim2.new(1, -32, 0, 5)
        wx.BackgroundColor3 = COLORS.Close
        wx.BackgroundTransparency = 0.25
        wx.BorderSizePixel = 0
        wx.Font = Enum.Font.GothamBold
        wx.TextSize = 13
        wx.TextColor3 = Color3.fromRGB(255, 255, 255)
        wx.Text = "X"
        wx.AutoButtonColor = false
        wx.ZIndex = 911
        wx.Parent = win
        local wxc = Instance.new("UICorner"); wxc.CornerRadius = UDim.new(0, 7); wxc.Parent = wx

        local body = Instance.new("ScrollingFrame")
        body.Name = "SetBody"
        body.Size = UDim2.new(1, -16, 1, -66)
        body.Position = UDim2.new(0, 8, 0, 34)
        body.BackgroundTransparency = 1
        body.BorderSizePixel = 0
        body.ScrollBarThickness = 3
        body.ScrollBarImageColor3 = DOORS_GOLD
        body.CanvasSize = UDim2.new(0, 0, 0, 0)
        body.AutomaticCanvasSize = Enum.AutomaticSize.Y
        body.ZIndex = 911
        body.Parent = win
        local bl = Instance.new("UIListLayout")
        bl.Padding = UDim.new(0, 6)
        bl.SortOrder = Enum.SortOrder.LayoutOrder
        bl.Parent = body

        -- при включённом бусте параметр применяется сразу: короткий перезапуск буста
        local function applyNow()
            if doorsBoostCfg.on then
                setDoorsFpsBoost(false)
                setDoorsFpsBoost(true)
            end
        end

        local setOrder = 1
        local function addSet(label, help, key)
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, -6, 0, 40)
            row.BackgroundTransparency = 1 -- 5.28: прозрачные строки как в хабе
            row.BorderSizePixel = 0
            row.ZIndex = 912
            row.LayoutOrder = setOrder
            setOrder = setOrder + 1
            row.Parent = body

            local rl = Instance.new("TextLabel")
            rl.Size = UDim2.new(1, -100, 1, 0)
            rl.Position = UDim2.new(0, 4, 0, 0)
            rl.BackgroundTransparency = 1
            rl.Font = Enum.Font.Gotham
            rl.TextSize = 12
            rl.TextColor3 = COLORS.Text
            rl.TextXAlignment = Enum.TextXAlignment.Left
            rl.TextWrapped = true
            rl.Text = label
            rl.ZIndex = 913
            rl.Parent = row

            local ri = Instance.new("TextButton")
            ri.Size = UDim2.new(0, 20, 0, 20)
            ri.Position = UDim2.new(1, -62, 0.5, 0)
            ri.AnchorPoint = Vector2.new(0, 0.5)
            ri.BackgroundTransparency = 1
            ri.Font = Enum.Font.GothamBold
            ri.TextSize = 12
            ri.TextColor3 = DOORS_GOLD
            ri.Text = "i"
            ri.AutoButtonColor = false
            ri.ZIndex = 913
            ri.Parent = row
            ri.Activated:Connect(function()
                openDoorsHelp(label, help)
            end)

            local pill = Instance.new("TextButton")
            pill.Size = UDim2.new(0, 44, 0, 22)
            pill.Position = UDim2.new(1, -4, 0.5, 0)
            pill.AnchorPoint = Vector2.new(1, 0.5)
            pill.BackgroundColor3 = Color3.fromRGB(60, 45, 22)
            pill.BorderSizePixel = 0
            pill.Text = ""
            pill.AutoButtonColor = false
            pill.ZIndex = 913
            pill.Parent = row
            local pc2 = Instance.new("UICorner"); pc2.CornerRadius = UDim.new(0, 11); pc2.Parent = pill
            local knob = Instance.new("Frame")
            knob.Size = UDim2.new(0, 16, 0, 16)
            knob.AnchorPoint = Vector2.new(0, 0.5)
            knob.Position = UDim2.new(0, 3, 0.5, 0)
            knob.BackgroundColor3 = DOORS_GOLD
            knob.BorderSizePixel = 0
            knob.ZIndex = 914
            knob.Parent = pill
            local kc2 = Instance.new("UICorner"); kc2.CornerRadius = UDim.new(0, 8); kc2.Parent = knob
            local function syncP()
                pcall(function()
                    if doorsBoostCfg[key] then
                        pill.BackgroundColor3 = COLORS.Good
                        knob.Position = UDim2.new(0, 25, 0.5, 0)
                        knob.BackgroundColor3 = Color3.fromRGB(10, 30, 20)
                    else
                        pill.BackgroundColor3 = Color3.fromRGB(60, 45, 22)
                        knob.Position = UDim2.new(0, 3, 0.5, 0)
                        knob.BackgroundColor3 = DOORS_GOLD
                    end
                end)
            end
            pill.Activated:Connect(function()
                doorsBoostCfg[key] = not doorsBoostCfg[key]
                syncP()
                applyNow()
            end)
            syncP()
        end

        addSet("Гасить лампы целиком", "Лампы и свет полностью выключаются — главный пожиратель FPS в Отеле. Отель станет темнее: это нормально. Хочешь яркость — включи Fullbright в основных функциях хаба.", "lampOff")
        addSet("Чистить текстуры и декали", "Декали, наклейки и текстуры мешей делаются невидимыми — меньше работы для видеокарты.", "texOff")
        addSet("Упрощать материалы", "Все материалы переводятся на дешёвый гладкий пластик, отражения убираются — заметный прирост FPS.", "matOff")
        addSet("Мгновенная чистка новых комнат", "Когда сервер подгружает новую комнату, все её эффекты, лампы и текстуры глушатся сразу, ещё до того, как ты увидишь просадку.", "liveClean")
        addSet("Атмосфера и облака", "Плотность атмосферы = 0 и облака выключены — меньше расчётов неба и дымки.", "atmOff")
        addSet("Откл. чат, лист игроков, эмоции", "Отключает системные окна Roblox (чат, список игроков, эмоции) — они тоже тратят ресурсы. Вернутся при выключении буста.", "coreguiOff")
        addSet("Прятать ники игроков", "Имена и здоровье над головами других игроков не рисуются.", "namesOff")
        addSet("Прятать аксессуары чужих", "Шляпы, волосы и другие аксессуары других игроков скрываются — в Отеле с игроками это большой прирост FPS. Твой персонаж не трогается.", "charSimplify")
        addSet("Глушить звуки мира", "5.38: глушит ВСЕ звуки DOORS — эмбиент отеля, гром, двери, подсказки. ОСТАЮТСЯ только звуки Путеводного Света (звон, подсказки) и предупреждения опасности Rush/Ambush/Screech.", "soundOff")
        addSet("Диагностика звуков", "5.44: ловим КАЖДЫЙ запуск звука. В дев-консоль (меню → F9) пишется [GLUH-ЗВУК] «имя» ← «родитель» · id: … · цепочка: … — id различает одинаковые «PlaySound», цепочка показывает, от ключа/предмета ли звук. Услышал звон — открой консоль и пришли строки вокруг этого момента.", "sndDiag")

        wx.Activated:Connect(function()
            pcall(function() win:Destroy() end)
            if doorsSetWin == win then
                doorsSetWin = nil
            end
            notify("Настройки бустера закрыты.", "Close")
        end)

-- 5.32: окно внутри панели — двигается вместе с ней, отдельный drag не нужен

        doorsSetWin = win
        notify("Настройки бустера открыты.", "Good")
    end

    -- 5.28: прозрачная строка функции (название слева, «i» и кнопка/тумблер справа)
    local function addFuncRow(order, title, help, kind, act)
        local card = Instance.new("Frame")
        card.Name = "FuncRow_" .. tostring(order)
        card.Size = UDim2.new(1, -6, 0, 46)
        card.BackgroundTransparency = 1
        card.BorderSizePixel = 0
        card.LayoutOrder = order
        card.ZIndex = 902
        card.Parent = funcsScroll

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -110, 1, 0)
        lbl.Position = UDim2.new(0, 2, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.Gotham
        lbl.TextSize = 13
        lbl.TextColor3 = Color3.fromRGB(235, 245, 255)
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextWrapped = true
        lbl.Text = title
        lbl.ZIndex = 902
        lbl.Parent = card

        local ib = Instance.new("TextButton")
        ib.Size = UDim2.new(0, 26, 0, 26)
        ib.Position = UDim2.new(1, -62, 0.5, 0)
        ib.AnchorPoint = Vector2.new(0, 0.5)
        ib.BackgroundTransparency = 1
        ib.Font = Enum.Font.GothamBold
        ib.TextSize = 14
        ib.TextColor3 = DOORS_GOLD
        ib.Text = "i"
        ib.ZIndex = 903
        ib.Parent = card
        ib.Activated:Connect(function()
            openDoorsHelp(title, help)
        end)

        if kind == "boost" then
            -- 5.29: шестерёнка настроек — левее кнопки «Открыть» (как ⚙ в основном хабе)
            local gb = Instance.new("TextButton")
            gb.Size = UDim2.new(0, 30, 0, 26)
            gb.Position = UDim2.new(1, -106, 0.5, 0)
            gb.AnchorPoint = Vector2.new(1, 0.5)
            gb.BackgroundColor3 = Color3.fromRGB(40, 30, 16)
            gb.Font = Enum.Font.GothamBold
            gb.TextSize = 14
            gb.TextColor3 = DOORS_GOLD
            gb.Text = "⚙"
            gb.AutoButtonColor = false
            gb.ZIndex = 903
            gb.Parent = card
            local gbc = Instance.new("UICorner"); gbc.CornerRadius = UDim.new(0, 8); gbc.Parent = gb
            gb.Activated:Connect(function()
                pcall(openSettingsWindow)
            end)
            ib.AnchorPoint = Vector2.new(1, 0.5) -- 5.30: «i» снова ВИДНА (в 5.29 пряталась за шестерёнкой)
            ib.Position = UDim2.new(1, -142, 0.5, 0)
            lbl.Size = UDim2.new(1, -174, 1, 0)
        end
        local ab = Instance.new("TextButton")
        ab.Size = UDim2.new(0, 92, 0, 26)
        ab.Position = UDim2.new(1, -10, 0.5, 0)
        ab.AnchorPoint = Vector2.new(1, 0.5)
        ab.BackgroundColor3 = DOORS_GOLD
        ab.Font = Enum.Font.GothamBold
        ab.TextSize = 12
        ab.TextColor3 = Color3.fromRGB(30, 22, 10)
        ab.Text = "Открыть"
        ab.AutoButtonColor = false
        ab.ZIndex = 903
        ab.Parent = card
        local ac = Instance.new("UICorner"); ac.CornerRadius = UDim.new(0, 8); ac.Parent = ab
        if kind == "noclip" then
            ab.Text = "ВЫКЛ"
            ab.Activated:Connect(function()
                local on = setDoorsNoclip(not doorsNoclipState.on)
                ab.Text = on and "ВКЛ" or "ВЫКЛ"
            end)
        end
        if kind == "spy" then
            ab.Text = "ВЫКЛ"
            ab.Activated:Connect(function()
                local on = setDoorsSpy(not doorsSpyState.on)
                ab.Text = on and "ВКЛ" or "ВЫКЛ"
            end)
        else
            ab.Activated:Connect(function()
                if act then pcall(act) end
            end)
        end
    end

    -- 5.29: ОДНА строка функции — тумблер-строка и отдельная строка настроек убраны
    addFuncRow(1, "🔥 FPS Бустер", "FPS БУСТЕР: гасит лампы и тени, туман, пост-эффекты, частицы, чистит текстуры и материалы дальних комнат, мгновенно глушит эффекты новых комнат, прячет ники и аксессуары чужих игроков, снимает лимит кадров. «Открыть» — окошко FPS с живым счётчиком и тумблером буста. ⚙ — параметры буста. «i» — это описание.", "boost", openBoosterWindow)
    addFuncRow(2, "👻 Ноклип", "НОКЛИП 9.0 «ФИНАЛ» — комбинация лучшего: группы коллизий «None» + рывок 85 + мелкий подтяг только у стены. Если не пропустило — отойди и зайди снова. Сервер проверяет позицию лишь ~20 раз/с и НЕ ВИДИТ тонкую стену между проверками. WalkSpeed остаётся 16, телепортов нет. После прохода всё возвращается. Осторожно: за стенами Rush, ямы и пустота!", "noclip", nil)
    addFuncRow(2, "🕵️ Шпион", "ШПИОН — тумблер. ВКЛ: хаб записывает ВСЕ изменения персонажа (коллизии, группы коллизий, состояние физики, скорость) и печатает их в консоль F9 с тегом [GLUH-ШПИОН]. Включи шпиона, затем включи ноклип в Twinkhook и пройди сквозь стену — по строчкам я увижу его трюк и повторю его в нашем хабе.", "spy", nil)
    local head = Instance.new("TextLabel")
    head.Name = "DoorsHead"
    head.Size = UDim2.new(1, -60, 0, 26)
    head.Position = UDim2.new(0, 16, 0, 10)
    head.BackgroundTransparency = 1
    head.Font = Enum.Font.GothamBold
    head.TextSize = 18
    head.TextColor3 = DOORS_GOLD
    head.TextXAlignment = Enum.TextXAlignment.Left
    head.Text = "🚪 GLUH • DOORS"
    head.ZIndex = 903
    head.Parent = panel

    local sub = Instance.new("TextLabel")
    sub.Name = "DoorsSub"
    sub.Size = UDim2.new(1, -32, 0, 16)
    sub.Position = UDim2.new(0, 16, 0, 38)
    sub.BackgroundTransparency = 1
    sub.Font = Enum.Font.Gotham
    sub.TextSize = 12
    sub.TextColor3 = COLORS.TextDim
    sub.TextXAlignment = Enum.TextXAlignment.Left
    sub.Text = "Подскрипт Отеля • LSPLASH"
    sub.ZIndex = 903
    sub.Parent = panel

    local xbtn = Instance.new("TextButton")
    xbtn.Name = "DoorsClose"
    xbtn.Size = UDim2.new(0, 32, 0, 32)
    xbtn.Position = UDim2.new(1, -42, 0, 10)
    xbtn.BackgroundColor3 = COLORS.Close
    xbtn.BackgroundTransparency = 0.25
    xbtn.BorderSizePixel = 0
    xbtn.Font = Enum.Font.GothamBold
    xbtn.TextSize = 16
    xbtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    xbtn.Text = "X"
    xbtn.AutoButtonColor = false
    xbtn.ZIndex = 903
    xbtn.Parent = panel
    local xbc = Instance.new("UICorner"); xbc.CornerRadius = UDim.new(0, 8); xbc.Parent = xbtn
    -- 5.12: кнопка РАЗМЕРА как в хабе — циклически меняет размер окна
    -- 5.17: порядок — нормальный -> БОЛЬШЕ -> ВО ВЕСЬ ЭКРАН -> снова нормальный
    local doorsSizes = {
        { s = UDim2.new(0, 520, 0, 420), full = false },
        { s = UDim2.new(0, 640, 0, 500), full = false },
        { s = UDim2.new(1, 0, 1, 0), full = true },
    }
    local doorsSizeIdx = 1
    local sizeBtn = Instance.new("TextButton")
    sizeBtn.Name = "DoorsResize"
    sizeBtn.Size = UDim2.new(0, 32, 0, 32)
    sizeBtn.Position = UDim2.new(1, -80, 0, 10)
    sizeBtn.BackgroundColor3 = Color3.fromRGB(40, 30, 16)
    sizeBtn.BackgroundTransparency = 0.15
    sizeBtn.BorderSizePixel = 0
    sizeBtn.Font = Enum.Font.GothamBold
    sizeBtn.TextSize = 14
    sizeBtn.TextColor3 = DOORS_GOLD
    sizeBtn.Text = "[ ]"
    sizeBtn.AutoButtonColor = false
    sizeBtn.ZIndex = 903
    sizeBtn.Parent = panel
    local sbc = Instance.new("UICorner"); sbc.CornerRadius = UDim.new(0, 8); sbc.Parent = sizeBtn
    sizeBtn.Activated:Connect(function()
        doorsSizeIdx = doorsSizeIdx + 1
        if doorsSizeIdx > #doorsSizes then doorsSizeIdx = 1 end
        local pick = doorsSizes[doorsSizeIdx]
        panel.Size = pick.s
        if pick.full then
            -- 5.16: во весь экран — привязка к левому верхнему углу
            panel.AnchorPoint = Vector2.new(0, 0)
            panel.Position = UDim2.new(0, 0, 0, 0)
        else
            panel.AnchorPoint = Vector2.new(0.5, 0.5)
            panel.Position = UDim2.new(0.5, 0, 0.5, 0)
        end
    end)

    xbtn.Activated:Connect(function()
        destroyDoorsPanel()
        notify("DOORS-подскрипт выключен.", "Close")
    end)


    -- 5.13: кнопка СВЁРТЫВАНИЯ «—» как в хабе
    local doorsMin = false
    local minBtn = Instance.new("TextButton")
    minBtn.Name = "DoorsMin"
    minBtn.Size = UDim2.new(0, 32, 0, 32)
    minBtn.Position = UDim2.new(1, -118, 0, 10)
    minBtn.BackgroundColor3 = Color3.fromRGB(40, 30, 16)
    minBtn.BackgroundTransparency = 0.15
    minBtn.BorderSizePixel = 0
    minBtn.Font = Enum.Font.GothamBold
    minBtn.TextSize = 16
    minBtn.TextColor3 = DOORS_GOLD
    minBtn.Text = "—"
    minBtn.AutoButtonColor = false
    minBtn.ZIndex = 903
    minBtn.Parent = panel
    local mbc = Instance.new("UICorner"); mbc.CornerRadius = UDim.new(0, 8); mbc.Parent = minBtn
    minBtn.Activated:Connect(function()
        doorsMin = not doorsMin
        if doorsMin then
            panel:SetAttribute("DoorsPrevW", panel.Size.X.Offset)
            panel:SetAttribute("DoorsPrevH", panel.Size.Y.Offset)
            panel.Size = UDim2.new(0, 300, 0, 56)
            minBtn.Position = UDim2.new(1, -80, 0, 10) -- 5.14: «—» ровно рядом с крестом, без сдвига
            head.TextSize = 14 -- 5.14: заголовок в свёрнутом виде мельче
            sub.Visible = false
            sizeBtn.Visible = false
            funcsScroll.Visible = false
            tabsCol.Visible = false -- 5.28: вкладки/инфо тоже прячем
            infoPanel.Visible = false -- 5.28
            if doorsSetWin then -- 5.32: при свёртывании закрываем окно настроек
                pcall(function() doorsSetWin:Destroy() end)
                doorsSetWin = nil
            end
        else
            local pw = panel:GetAttribute("DoorsPrevW")
            local ph = panel:GetAttribute("DoorsPrevH")
            if pw and ph then
                panel.Size = UDim2.new(0, pw, 0, ph)
            else
                panel.Size = UDim2.new(0, 520, 0, 420)
            end
            minBtn.Position = UDim2.new(1, -118, 0, 10) -- 5.14: возврат на место
            head.TextSize = 18 -- 5.14: заголовок обратно
            sub.Visible = true
            sizeBtn.Visible = true
            funcsScroll.Visible = true
            tabsCol.Visible = true -- 5.28
            infoPanel.Visible = (curTab == "info") -- 5.28
        end
    end)

    -- перетаскивание пальцем за верхнюю часть окна
    -- 5.30: в полноэкранном режиме почти вся панель под элементами — тянуть можно и за шапку, и за подзаголовок
    local dragOn = false
    local dragStart, startPos
    local function dragBegin(input)
        if doorsSizeIdx >= #doorsSizes then return end -- 5.31: в полноэкранном режиме НЕ перетаскиваем
        dragOn = true
        dragStart = input.Position
        startPos = panel.Position
    end
    local function dragEnd()
        dragOn = false
    end
    local function isTouch(input)
        return input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1
    end
    panel.InputBegan:Connect(function(input)
        if isTouch(input) then dragBegin(input) end
    end)
    head.InputBegan:Connect(function(input)
        if isTouch(input) then dragBegin(input) end
    end)
    sub.InputBegan:Connect(function(input)
        if isTouch(input) then dragBegin(input) end
    end)
    panel.InputEnded:Connect(function(input)
        if isTouch(input) then dragEnd() end
    end)
    head.InputEnded:Connect(function(input)
        if isTouch(input) then dragEnd() end
    end)
    sub.InputEnded:Connect(function(input)
        if isTouch(input) then dragEnd() end
    end)
    doorsDragConn = UIS.InputChanged:Connect(function(input)
        if dragOn and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
            local delta = input.Position - dragStart
            panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    -- 5.16: фото уже предзагружены при старте хаба — первое ставится мгновенно
    setDoorsBg(1)
    local bi = 1
    tSpawn(function()
        while doorsPanel do
            setDoorsBg(bi)
            bi = bi + 1
            if bi > #DOORS_BG_URLS then bi = 1 end
            local waited = 0
            while doorsPanel and waited < 12 do
                tWait(0.5)
                waited = waited + 0.5
            end
        end
    end)
end

--=== РЕЕСТР ИГРОВЫХ СКРИПТОВ ==========================================
-- Новая игра = одна запись. Когда скрипт игры готов — добавляем
-- load = function() ... end, unload = function() ... end и место placeIds.

local DOORS_DEF = registerGameScript{
    title = "DOORS",
    emoji = "🚪",
    comingSoon = false,
    placeIds = { 6516141723 },
    gameIds = { 2440500124 }, -- 5.24: вся вселенная DOORS (лобби, Отель, Шахты...)
    load = function()
        buildDoorsPanel(DOORS_DEF)
    end,
    unload = function()
        destroyDoorsPanel()
    end,
    icon = "rbxthumb://type=GameIcon&id=2440500124&w=150&h=150",
    help = "Игровой скрипт для DOORS от LSPLASH (Отель и Шахты).\n\nВ разработке. Именно с DOORS-версией мы планируем настоящий FPS Boost — он переедет сюда из общих функций. Скрипт привязан к плейсу (GameId 2440500124): запустится в любом месте DOORS — лобби, Отель, Шахты.",
}

registerGameScript{
    title = "Super Power Tycoon",
    emoji = "💪",
    comingSoon = true,
    help = "Игровой профиль для Super Power Tycoon (Rainbow Studio).\n\nСкрипт в разработке — здесь появятся функции, заточенные именно под эту игру. Когда будет готов: кнопка «ЗАПУСТИТЬ» включит его, «ВЫКЛЮЧИТЬ» — выключит, а при закрытии хаба он выключится сам.",
}

registerGameScript{
    title = "Игра №3 (скоро)",
    emoji = "🌙",
    comingSoon = true,
    help = "Слот под третий игровой скрипт.",
}



-- строим карточки по реестру
for gi, def in ipairs(gameScripts) do
    makeGameTile(gi, def)
end

-- 5.16: фото Отеля грузятся сразу при запуске хаба — к открытию окна уже готовы
preloadDoorsBgs()

--=== 5.9: ЖИВОЕ ОБНОВЛЕНИЕ ОБЛОЖЕК ================================
-- Если Roblox меняет иконку игры — хаб сам подтягивает свежую картинку:
-- MarketplaceService:GetProductInfo(placeId) -> IconImageAssetId.
local function refreshGameIcons()
    for _, def in ipairs(gameScripts) do
        local ui = gameCards[def]
        if ui and ui.icon and def.placeIds and def.placeIds[1] then
            tSpawn(function()
                local ok, info = pcall(function()
                    return MarketplaceService:GetProductInfo(def.placeIds[1], Enum.InfoType.Game)
                end)
                if ok and type(info) == "table" and info.IconImageAssetId and info.IconImageAssetId > 0 then
                    pcall(function()
                        ui.icon.Image = "rbxassetid://" .. tostring(info.IconImageAssetId)
                    end)
                end
            end)
        end
    end
end

refreshGameIcons()
tSpawn(function()
    while true do
        tWait(300) -- проверка раз в 5 минут
        if not gamesGrid.Parent then break end
        refreshGameIcons()
    end
end)

end -- 5.23: конец do..end игровых скриптов/DOORS

switchTab("Info")

--=== RESIZE ================================================
do -- 5.23: секция resize/перетаскивания в do..end (экономия регистров Luau)
local resizeState = 1
local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local dragging = false
local isMinimized = false

-- Масштаб, при котором окно w×h влезает в экран.
-- ВАЖНО: UIScale растягивает окно от его левого ВЕРХНЕГО угла, а не от центра.
-- Левый верхний угол окна = центр экрана + (ox, oy), значит правый край
-- = vp.X/2 + ox + w*scale — его и держим в пределах экрана с запасом m.
local function fitScaleFor(w, h, ox, oy)
    local s = uiBoost
    pcall(function()
        local cam = workspace.CurrentCamera
        if cam then
            local vp = cam.ViewportSize
            local m = 12
            local sx = (vp.X / 2 - ox - m) / w
            local sy = (vp.Y / 2 - oy - m) / h
            if sx < s then s = sx end
            if sy < s then s = sy end
        end
    end)
    if s < 0.5 then s = 0.5 end
    if s > uiBoost then s = uiBoost end
    return s
end

resizeBtn.Activated:Connect(function()
    if isMinimized then return end
    dragging = false
    resizeState = resizeState + 1
    if resizeState > 3 then resizeState = 1 end
    if resizeState == 1 then
        TweenService:Create(uiScale, tweenInfo, {Scale = fitScaleFor(480, 300, -240, -150)}):Play()
        TweenService:Create(mainFrame, tweenInfo, {Size = UDim2.new(0, 480, 0, 300), Position = UDim2.new(0.5, -240, 0.5, -150)}):Play()
    elseif resizeState == 2 then
        -- Масштаб подбирается так, чтобы 700x450 влезло в экран с учётом того,
        -- что UIScale растягивает окно от левого верхнего угла (а не от центра)
        TweenService:Create(uiScale, tweenInfo, {Scale = fitScaleFor(700, 450, -350, -225)}):Play()
        TweenService:Create(mainFrame, tweenInfo, {Size = UDim2.new(0, 700, 0, 450), Position = UDim2.new(0.5, -350, 0.5, -225)}):Play()
    else
        -- Полный экран: масштаб сбрасываем в 1, иначе UIScale (x1.25)
        -- растянет окно до 125% экрана и правый край уедет за границы
        TweenService:Create(uiScale, tweenInfo, {Scale = 1}):Play()
        TweenService:Create(mainFrame, tweenInfo, {Size = UDim2.new(1, 0, 1, 0), Position = UDim2.new(0, 0, 0, 0)}):Play()
    end
end)

--=== ЛОГИКА СВЕРНУТЬ/РАЗВЕРНУТЬ (FIXED: resizeState сброс) ===
minimizeBtn.Activated:Connect(function()
    if isMinimized then
        isMinimized = false
        minimizeBtn.Text = "—"
        resizeState = 1

        TweenService:Create(uiScale, tweenInfo, {Scale = uiBoost}):Play()
        TweenService:Create(mainFrame, tweenInfo, {
            Size = UDim2.new(0, 480, 0, 300),
            Position = UDim2.new(0.5, -240, 0.5, -150)
        }):Play()

        sidebar.Visible = true
        contentArea.Visible = true
        title.Text = HUB.Name

        notify("Хаб развернут")
    else
        isMinimized = true
        minimizeBtn.Text = "▲"
        resizeState = 1

        TweenService:Create(uiScale, tweenInfo, {Scale = uiBoost}):Play()
        TweenService:Create(mainFrame, tweenInfo, {
            Size = UDim2.new(0, 300, 0, 40),
            Position = UDim2.new(0.5, -150, 0.5, -20)
        }):Play()

        sidebar.Visible = false
        contentArea.Visible = false
        title.Text = HUB.Name

        notify("Хаб свернут")
    end
end)

--=== DRAG ==================================================
local dragStart, startPos, touchInput = nil, nil, nil

local function clampPos(pos)
    local cam = workspace.CurrentCamera
    if not cam then return pos end
    local vp = cam.ViewportSize
    local sz = mainFrame.AbsoluteSize
    local x = pos.X.Scale * vp.X + pos.X.Offset
    local y = pos.Y.Scale * vp.Y + pos.Y.Offset
    x = math.clamp(x, 70 - sz.X, vp.X - 70)
    y = math.clamp(y, 0, vp.Y - 40)
    return UDim2.new(0, x, 0, y)
end

local function moveTo(cur)
    local d = cur - dragStart
    mainFrame.Position = clampPos(UDim2.new(
        startPos.X.Scale, startPos.X.Offset + d.X,
        startPos.Y.Scale, startPos.Y.Offset + d.Y))
end

dragHandle.InputBegan:Connect(function(input)
    if resizeState == 3 then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging, touchInput = true, nil
        dragStart, startPos = input.Position, mainFrame.Position
    elseif input.UserInputType == Enum.UserInputType.Touch then
        dragging, touchInput = true, input
        dragStart, startPos = input.Position, mainFrame.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if not dragging or not dragStart then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement and touchInput == nil then
        moveTo(input.Position)
    elseif input.UserInputType == Enum.UserInputType.Touch and input == touchInput then
        moveTo(input.Position)
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 and touchInput == nil then
        dragging = false
    elseif input.UserInputType == Enum.UserInputType.Touch and input == touchInput then
        dragging, touchInput = false, nil
    end
end)

end -- 5.23: конец do..end resize

--=== SHOW/HIDE =============================================
local showHub = function()
    mainFrame.Visible = true
    if CONFIG.Animations then
        uiScale.Scale = uiBoost * 0.86
        mainFrame.BackgroundTransparency = 1
        topBar.BackgroundTransparency = 1
        sidebar.BackgroundTransparency = 1
        title.TextTransparency = 1
        for _, n in ipairs(tabOrder) do
            tabs[n].Scale.Scale = 0.5
            tabs[n].Button.TextTransparency = 1
        end

        TweenService:Create(uiScale, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = uiBoost}):Play()
        TweenService:Create(mainFrame, TweenInfo.new(0.25), {BackgroundTransparency = 0}):Play()
        TweenService:Create(topBar, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.05), {BackgroundTransparency = 0.7}):Play()
        TweenService:Create(sidebar, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.05), {BackgroundTransparency = 0.6}):Play()
        TweenService:Create(title, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.15), {TextTransparency = 0}):Play()
        TweenService:Create(mainStroke, TweenInfo.new(0.4), {Transparency = 0}):Play()
        tDelay(0.4, function()
            TweenService:Create(mainStroke, TweenInfo.new(0.5), {Transparency = 0.3}):Play()
        end)

        for i, n in ipairs(tabOrder) do
            local d = tabs[n]
            TweenService:Create(d.Scale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, 0.08 + i * 0.06), {Scale = 1}):Play()
            TweenService:Create(d.Button, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.08 + i * 0.06), {TextTransparency = 0}):Play()
        end
    else
        uiScale.Scale = uiBoost
        mainFrame.BackgroundTransparency = 0
        topBar.BackgroundTransparency = 0.7
        sidebar.BackgroundTransparency = 0.6
        title.TextTransparency = 0
        for _, n in ipairs(tabOrder) do
            tabs[n].Scale.Scale = 1
            tabs[n].Button.TextTransparency = 0
        end
    end
end

local hideHub = function(cb)
    if not CONFIG.Animations then
        mainFrame.Visible = false
        if cb then cb() end
        return
    end
    local t = TweenService:Create(uiScale, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Scale = uiBoost * 0.85})
    t.Completed:Connect(function()
        mainFrame.Visible = false
        if cb then cb() end
    end)
    t:Play()
end

--=== ЗАКРЫТИЕ СКРИПТА (RESET VALUES) =======================
closeBtn.Activated:Connect(function()
    setNoclip(false)
    setEsp(false)
    setFly(false)
    resetAllNewFeatures()
    unloadAllGameScripts()

    local char = LP.Character
    if char and char:FindFirstChildOfClass("Humanoid") then
        char.Humanoid.WalkSpeed = 16
        if char.Humanoid.UseJumpPower == false then
            char.Humanoid.UseJumpPower = true
        end
        char.Humanoid.JumpPower = 50
    end

    workspace.Gravity = 196.2

    hideHub(function()
        gui:Destroy()
    end)

    print("[HUB UI] ✅ Script stopped and values reset.")
end)

--=== BOOT LOADER (LONG VERSION - 10 SEC) ===================
local buildLoader = function()
    local card = Instance.new("Frame")
    card.Size = UDim2.new(0, 320, 0, 132)
    card.Position = UDim2.new(0.5, -160, 0.5, -66)
    card.BackgroundColor3 = COLORS.BgDark
    card.BorderSizePixel = 0
    card.ZIndex = 50
    card.Parent = gui
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 12); c.Parent = card
    local st = Instance.new("UIStroke"); st.Color = COLORS.Accent; st.Thickness = 2; st.Transparency = 0.3; st.Parent = card
    local s = Instance.new("UIScale"); s.Scale = 0.85; s.Parent = card

    makeMoon(card, 44, UDim2.new(0, 12, 0, 12), 51)

    local lt = Instance.new("TextLabel")
    lt.Size = UDim2.new(1, -120, 0, 20)
    lt.Position = UDim2.new(0, 66, 0, 14)
    lt.BackgroundTransparency = 1
    lt.Text = HUB.Name
    lt.TextColor3 = COLORS.Text
    lt.Font = Enum.Font.GothamBold
    lt.TextSize = 16
    lt.TextXAlignment = Enum.TextXAlignment.Left
    lt.ZIndex = 52
    lt.Parent = card

    local lv = Instance.new("TextLabel")
    lv.Size = UDim2.new(1, -120, 0, 16)
    lv.Position = UDim2.new(0, 66, 0, 34)
    lv.BackgroundTransparency = 1
    lv.Text = HUB.Version
    lv.TextColor3 = COLORS.TextDim
    lv.Font = Enum.Font.Gotham
    lv.TextSize = 12
    lv.TextXAlignment = Enum.TextXAlignment.Left
    lv.ZIndex = 52
    lv.Parent = card

    local spin = Instance.new("Frame")
    spin.Size = UDim2.new(0, 24, 0, 24)
    spin.Position = UDim2.new(1, -38, 0, 14)
    spin.BackgroundColor3 = COLORS.Accent
    spin.BorderSizePixel = 0
    spin.ZIndex = 52
    spin.Parent = card
    local sc = Instance.new("UICorner"); sc.CornerRadius = UDim.new(1, 0); sc.Parent = spin
    local sg = Instance.new("UIGradient")
    sg.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, COLORS.Accent),
        ColorSequenceKeypoint.new(1, COLORS.BgDark)
    })
    sg.Parent = spin
    local inner = Instance.new("Frame")
    inner.Size = UDim2.new(0, 14, 0, 14)
    inner.Position = UDim2.new(0.5, -7, 0.5, -7)
    inner.BackgroundColor3 = COLORS.BgDark
    inner.BorderSizePixel = 0
    inner.ZIndex = 53
    inner.Parent = spin
    local ic = Instance.new("UICorner"); ic.CornerRadius = UDim.new(1, 0); ic.Parent = inner
    if CONFIG.Animations then
        TweenService:Create(spin, TweenInfo.new(0.8, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), {Rotation = 360}):Play()
    end

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, -80, 0, 18)
    status.Position = UDim2.new(0, 12, 0, 64)
    status.BackgroundTransparency = 1
    status.Text = "Инициализация..."
    status.TextColor3 = COLORS.TextDim
    status.Font = Enum.Font.Gotham
    status.TextSize = 12
    status.TextXAlignment = Enum.TextXAlignment.Left
    status.ZIndex = 52
    status.Parent = card

    local percent = Instance.new("TextLabel")
    percent.Size = UDim2.new(0, 56, 0, 18)
    percent.Position = UDim2.new(1, -68, 0, 64)
    percent.BackgroundTransparency = 1
    percent.Text = "0%"
    percent.TextColor3 = COLORS.Accent
    percent.Font = Enum.Font.GothamBold
    percent.TextSize = 12
    percent.TextXAlignment = Enum.TextXAlignment.Right
    percent.ZIndex = 52
    percent.Parent = card

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -24, 0, 6)
    track.Position = UDim2.new(0, 12, 0, 92)
    track.BackgroundColor3 = COLORS.Panel
    track.BorderSizePixel = 0
    track.ZIndex = 52
    track.Parent = card
    local tc2 = Instance.new("UICorner"); tc2.CornerRadius = UDim.new(1, 0); tc2.Parent = track

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = COLORS.Accent
    fill.BorderSizePixel = 0
    fill.ZIndex = 53
    fill.Parent = track
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(1, 0); fc.Parent = fill

    local prog = Instance.new("NumberValue")
    prog.Value = 0
    prog.Parent = card
    prog.Changed:Connect(function(v)
        fill.Size = UDim2.new(v, 0, 1, 0)
        percent.Text = math.floor(v * 100) .. "%"
    end)

    return { card = card, scale = s, status = status, prog = prog }
end

local boot = function()
    local L = buildLoader()
    if CONFIG.Animations then
        TweenService:Create(L.scale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
    else
        L.scale.Scale = 1
    end

    local steps = {
        {text = "Проверка целостности памяти...", time = 1.5},
        {text = "Обход серверных проверок...", time = 2.0},
        {text = "Инъекция ядра Universal Hub...", time = 2.5},
        {text = "Загрузка модулей интерфейса...", time = 2.0},
        {text = "Финальная калибровка...", time = 1.0},
        {text = "Готово ✔", time = 1.0}
    }

    tSpawn(function()
        local totalSteps = #steps
        for i, step in ipairs(steps) do
            -- 5.22: шаг под защитой — ошибка шага не убивает загрузку
            pcall(function()
                L.status.Text = step.text
                local targetPercent = i / totalSteps
                if CONFIG.Animations then
                    TweenService:Create(L.prog, TweenInfo.new(step.time, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {Value = targetPercent}):Play()
                else
                    L.prog.Value = targetPercent
                end
            end)
            tWait(step.time)
        end
        tWait(0.5)

        local function openHub()
            -- 5.22: если открытие падает — сообщаем ТОЧНУЮ ошибку
            local okOpen, errOpen = pcall(function()
                L.card:Destroy()
                showHub()
                notify("✦ Universal Hub загружен")
            end)
            if not okOpen then
                print("[HUB UI] ❌ ОШИБКА ОТКРЫТИЯ: " .. tostring(errOpen))
                pcall(function()
                    notify("Ошибка открытия: " .. tostring(errOpen), "Close")
                end)
                pcall(function()
                    setclipboard("[GLUH 5.22 open] " .. tostring(errOpen))
                end)
            end
        end

        if CONFIG.Animations then
            local t = TweenService:Create(L.scale, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Scale = 0.6})
            t.Completed:Connect(openHub)
            t:Play()
        else
            openHub()
        end
    end)
end

--=== LIVE STATS LOOP (REAL FPS ONLY) =======================
tSpawn(function()
    local lastTime = tick()
    local frames = 0

    while gui.Parent do
        frames = frames + 1

        local currentTime = tick()
        if currentTime - lastTime >= 0.5 then
            local fps = math.floor(frames / (currentTime - lastTime))
            if fpsLbl and fpsLbl.Parent then
                fpsLbl.Text = "FPS: " .. tostring(fps)

                if fps < 30 then
                    fpsLbl.TextColor3 = COLORS.Close
                elseif fps < 60 then
                    fpsLbl.TextColor3 = COLORS.Warn
                else
                    fpsLbl.TextColor3 = COLORS.Good
                end
            end

            frames = 0
            lastTime = currentTime
        end

        RunService.RenderStepped:Wait()
    end
end)

-- 5.22: ДИАГНОСТИКА ЗАПУСКА — точная ошибка показывается и копируется в буфер обмена
local bootOk, bootErr = pcall(boot)
if bootOk then
    print("[HUB UI] ✅ 5.71 BETA loaded.")
else
    print("[HUB UI] ❌ ОШИБКА ЗАПУСКА: " .. tostring(bootErr))
    pcall(function()
        notify("Ошибка запуска: " .. tostring(bootErr), "Close")
    end)
    pcall(function()
        setclipboard("[GLUH 5.22 boot] " .. tostring(bootErr))
    end)
end