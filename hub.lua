--=============================================================
--   UNIVERSAL HUB UI (4.38) • MOON & SPACE THEME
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
    Version = "4.38",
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

    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 40)
    card.BackgroundColor3 = COLORS.Panel
    card.BorderSizePixel = 0
    card.ZIndex = 61
    card.Parent = toastHolder
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = card
    local st = Instance.new("UIStroke"); st.Color = tone; st.Thickness = 1; st.Transparency = 0.4; st.Parent = card
    local s = Instance.new("UIScale"); s.Scale = 0.85; s.Parent = card
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -20, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = COLORS.Text
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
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
    llbl.Text = "• 4.38: ПОСЛЕДНЯЯ попытка FE — REMOTE-движок: клиентские пути исчерпаны, поэтому хаб заставляет СЕРВЕР проиграть анимацию — сканирует родные RemoteEvent'ы игры (эмоуты, танцы, способности: Emote/Anim/Dance/Sit + Play/Skill/Ability/Power) и аккуратно вызывает их по одному (1 вызов в 1.2 сек, только «сильные» имена, все аргументы безопасно в pcall), статус каждого вызова виден в диагностике (REMOTE: вызван «имя»); новая кнопка «Скан эмоутов» в настройках полёта показывает ВСЕ найденные серверные анимационные RemoteEvent'ы игры — пришли скриншот списка, и мы вызовем нужный точечно; кнопка «На стул» сажает в ближайший стул карты БЕЗ ограничений (включая закреплённые — серверное сиденье реплицируется всегда, даже Anchored), до 80 стадов, с подсказкой расстояния; физика полёта и все локальные слои позы не тронуты.\n• 4.37: Попытка №3 из 3 — SEAT-движок 2.0: клиентские сиденья не реплицируются (4.36), поэтому сажаем персонажа в НАСТОЯЩЕЕ сиденье карты (Seat/VehicleSeat из workspace) — серверное сидение реплицируется само, позу видят ВСЕ игроки, а физика полёта везёт сиденье вместе с телом; если рядом нет свободных незакреплённых сидений, хаб скажет об этом и поза останется локальной.\n• 4.36: Попытка №2 из 3 — SEAT-движок: под персонажем создаётся настоящее невидимое сиденье (Seat), посадка идёт через seat:Sit() — с реальным SeatPart состояние Seated СТАБИЛЬНО (в 4.35 без сиденья humanoid мгновенно вставал, поэтому позы не было даже у тебя), Animate-скрипт играет родную sit-анимацию, а состояние и анимацию реплицирует сама система Roblox; сиденье невидимо, без коллизий и без веса, физика полёта не тронута; при выключении позы сиденье удаляется — персонаж встаёт.\n• 4.35: Попытка №1 из 3 — SIT-движок: при включённой FE-позе персонаж переводится в состояние Seated (hum.Sit) — сидячую анимацию играет штатный Animate-скрипт, а состояние и анимацию реплицирует сама система Roblox (ровно так же, как обычное сидение на стуле), поэтому её должны видеть другие игроки; джойстик работает и в сидении (вектор движения берётся напрямую из PlayerModule); трек и Motor6D-поза остаются фолбэком, если сидение не сработает.\n• 4.34: НОВЫЙ слой FE — ANIMATE-SWAP: подменяем AnimationId прямо внутри папки Animate твоего персонажа, поэтому позу проигрывает ванильный Animate-скрипт штатным путём репликации; при стиле «Свободное» полёт принудительно держит состояние Swimming (бассейное состояние реплицируется), все ID восстанавливаются при выключении.\n• 4.33: FE-поза переписана: загрузка трека идёт асинхронно и не блокирует полёт, трек больше не бракуется по Length, при включении приходит разовая диагностика (инжектор, Animator, кандидаты, результат), локальная фолбэк-поза глушит анимации игры и видна всегда.\n• 4.32: Убран бесконечный поток уведомлений FE-позы — уведомление о треке приходит один раз при включении позы или смене стиля; перезагрузка трека и безуспешные попытки загрузки больше не вызывают повторных уведомлений.\n• 4.31: Движок FE-позы стал трёхслойным: сначала анимации из твоего персонажа (R15), затем встроенные анимации Roblox по ID (sit, swimidle, swim), затем локальная поза; при включении приходит уведомление, какой трек реально играет; «Свободное парение» теперь играет swimidle (парение на спине), чтобы точно отличаться от обычного полёта.\n• 4.30: FE-поза теперь НАСТОЯЩИЙ FE — поза проигрывается как реальная анимация на Animator персонажа, и Roblox сам реплицирует её другим игрокам; «Свободное парение» и «Мудрая левитация» используют стандартные анимации персонажа, работают почти во всех играх; если игра блокирует анимации — поза остаётся локальной с уведомлением.\n• 4.29: Новая настройка «FE-поза» в полёте (⚙) — поза, которую видят другие игроки: «Свободное парение» и «Мудрая левитация» (скрещенные ноги, руки сложены впереди), с плавным покачиванием; стиль меняется на лету.\n• 4.28: «Плавность поворота» в полёте стала ещё мягче — тело доворачивается за камерой более плавно.\n• 4.27: У «Полёта» теперь 2 подсказки: «i» на карточке описывает сам полёт, а «i» в настройках (⚙) — режим «Полёт + ноклип»; добавлены настройки «Плавность поворота» и «Наклон тела за камерой»; окно настроек полёта прокручивается и не выходит за рамку хаба.\n• 4.26: Шестерёнка настроек (⚙) у Полёта — режим «Полёт + ноклип»: в полёте пролетаешь сквозь стены.\n• 4.25: У Полёта появились кнопки − и + для быстрого изменения скорости (как у Скорости и Прыжка).\n• 4.24: Убрано шатание персонажа в полёте — поворот тела теперь держит жёсткий физический констрейнт (AlignOrientation).\n• 4.23: Полёт переработан — на месте персонаж висит в воздухе и не падает; тело стоит ровно и плавно наклоняется в сторону камеры.\n• 4.22: Полёт управляется только джойстиком Roblox (относительно камеры); кнопка прыжка больше не поднимает вверх.\n• 4.21: Все текстовые поля уменьшены и сделаны одного компактного размера; гравитация больше не показывает длинное число (196.1999...).\n• 4.20: Новый модуль Полет — тумблер ВКЛ/ВЫКЛ и текстовое поле скорости (1–500).\n• 4.19: В графе разработчиков указан Vibe Code (Mistral AI).\n• 4.18: Исправлен выход за экран при 2-м размере — масштаб считается от левого верхнего угла окна (так растягивает UIScale).\n• 4.17: Хаб больше не выходит за экран при 2-м размере; текст в окнах 'i' больше не налезает на кнопку — окно расширено.\n• 4.16: Окно настроек ESP не выходит за рамку хаба и прокручивается; прозрачность до 100%.\n• 4.15: Настройки ESP: 15 цветов, поле «Прозрачность», убран пункт Neutral.\n• 4.14: Настройки ESP: радужный режим, показ расстояния до игрока, 10 цветов; убраны «Только рамка» и Team Check.\n• 4.13: Ещё больше прозрачности; на небе 44 звезды и 7 пузырей.\n• 4.12: Панели ещё прозрачнее; фон стал более сине-тёмным.\n• 4.11: Космический фон виден сквозь карточку и сайдбар (полупрозрачные панели).\n• 4.10: Новый дизайн «Луна и космос» — тёмно-синяя тема, мерцающие звёзды, пузыри, большая луна.\n• 4.9: Тумблер NoClip у правого края; ESP-дистанция обновляется в реальном времени; Team Check, пропуск Neutral, ник+HP.\n• 4.8: Окно настроек ESP (⚙): цвет, только рамка, макс. дистанция.\n• 4.7: Шестерёнка настроек перенесена к ESP; тумблер ESP у правого края.\n• 4.6: Модуль ESP — тумблер, подсветка игроков сквозь стены.\n• 4.5: Компактная карточка NoClip, кнопка настроек (⚙) у функции.\n• 4.4: Новый модуль NoClip — тумблер ВКЛ/ВЫКЛ под гравитацией.\n• 4.3: Кнопка 'i' у правого края карточки, на высоте названия функции.\n• 4.2: Фикс полноэкранного режима — окно больше не выезжает за экран.\n• v3.9.2: Кнопки окна не смещаются при resize; прокрутка функций усилена.\n• v3.9.1: Тач-адаптация, фикс notify и JumpPower.\n• v3.9: Иконки помощи 'i' для Speed, Jump и Gravity.\n• v3.8: Модуль Gravity.\n• v3.7: Reset значений при закрытии."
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
local flyPoseOn = false
local flyPoseStyle = "free"
-- SEAT-движок (4.36): невидимое сиденье для стабильного Seated-состояния
local poseSeat = nil
local poseSeatTriedAt = 0
local poseSeatFails = 0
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

--=== FE-ПОЗА (настоящий FE: AnimationTrack на своём Animator) ===
-- Анимации, запущенные клиентом на Humanoid своего персонажа, Roblox
-- реплицирует другим игрокам автоматически. Motor6D.Transform из LocalScript
-- НЕ реплицируется — он оставлен только как локальный фолбэк.
local poseChar = nil
local poseJoints = nil
local poseTrack = nil
local poseTrackReady = false
local poseLoading = false
local poseSrcKey = nil
local poseWarned = false
local poseWarnChar = nil
local poseNotifyAt = 0
local poseRetryAt = 0
local poseAttempt = 0
local poseDiagKey = nil
local poseDiagState = nil
local poseDiagTrack = nil
local poseDiagCands = 0
-- REMOTE-движок (4.38): заставляем СЕРВЕР проиграть анимацию через родные
-- RemoteEvent'ы игры — клиентские пути в этом окружении не реплицируются,
-- а серверная анимация реплицируется ВСЕГДА.
local poseRemotes = nil
local poseScanBusy = false
local poseRemoteFired = {}
local poseRemoteFiredCount = 0
local poseRemoteFiredAt = 0
local poseRemoteDiagSet = false
local poseRemoteNames = nil
local unpackF = table.unpack or unpack

--=== ANIMATE-SWAP: подмена AnimationId внутри папки char.Animate ===
-- Ванильный Animate-скрипт персонажа проигрывает анимации из СВОИХ объектов
-- Animation, и их проигрывание реплицируется штатным путём Roblox. Мы меняем
-- идентификаторы прямо в этих объектах — остаётся родной путь репликации.
local swapSaved = nil
local swapKey = nil

local SWAP_IDS = {
    free = "rbxassetid://913389285",
    wise = "rbxassetid://2506281703"
}

local SWAP_KEYS = {
    free = { "swim", "fall", "freefall", "idle" },
    wise = { "sit", "seat" }
}

local function animateSwapRestore()
    if swapSaved then
        for _, e in ipairs(swapSaved) do
            pcall(function() e.inst.AnimationId = e.old end)
        end
    end
    swapSaved = nil
    swapKey = nil
end

local function ensureAnimateSwap(ch)
    if not flyPoseOn then return 0 end
    local key = tostring(ch) .. "|" .. flyPoseStyle
    if swapKey == key and swapSaved then return #swapSaved end
    animateSwapRestore()
    local anScript = ch:FindFirstChild("Animate")
    if not anScript then return 0 end
    local want = SWAP_IDS[flyPoseStyle] or SWAP_IDS.free
    local keys = SWAP_KEYS[flyPoseStyle] or SWAP_KEYS.free
    swapSaved = {}
    local function scan(inst)
        for _, obj in ipairs(inst:GetChildren()) do
            if obj:IsA("Animation") then
                local pname = ""
                if obj.Parent then pname = obj.Parent.Name:lower() end
                local hit = false
                for _, k in ipairs(keys) do
                    if pname:find(k, 1, true) then
                        hit = true
                        break
                    end
                end
                if hit then
                    local old = obj.AnimationId
                    swapSaved[#swapSaved + 1] = { inst = obj, old = old }
                    pcall(function() obj.AnimationId = want end)
                end
            else
                scan(obj)
            end
        end
    end
    pcall(function() scan(anScript) end)
    swapKey = key
    return #swapSaved
end

local function findPoseJoints(char)
    local j = {}
    local torso = char:FindFirstChild("Torso")
    if torso then
        j.root = torso:FindFirstChild("RootJoint")
        j.neck = torso:FindFirstChild("Neck")
        j.rs = torso:FindFirstChild("Right Shoulder")
        j.ls = torso:FindFirstChild("Left Shoulder")
        j.rh = torso:FindFirstChild("Right Hip")
        j.lh = torso:FindFirstChild("Left Hip")
        j.re = nil
        j.le = nil
        j.rk = nil
        j.lk = nil
    else
        local lt = char:FindFirstChild("LowerTorso")
        local ut = char:FindFirstChild("UpperTorso")
        local rua = char:FindFirstChild("RightUpperArm")
        local luaArm = char:FindFirstChild("LeftUpperArm")
        local rla = char:FindFirstChild("RightLowerArm")
        local lla = char:FindFirstChild("LeftLowerArm")
        local rul = char:FindFirstChild("RightUpperLeg")
        local lul = char:FindFirstChild("LeftUpperLeg")
        local rll = char:FindFirstChild("RightLowerLeg")
        local lll = char:FindFirstChild("LeftLowerLeg")
        if lt then j.root = lt:FindFirstChild("Root") end
        if ut then j.neck = ut:FindFirstChild("Neck") end
        if rua then j.rs = rua:FindFirstChild("RightShoulder") end
        if luaArm then j.ls = luaArm:FindFirstChild("LeftShoulder") end
        if rla then j.re = rla:FindFirstChild("RightElbow") end
        if lla then j.le = lla:FindFirstChild("LeftElbow") end
        if rul then j.rh = rul:FindFirstChild("RightHip") end
        if lul then j.lh = lul:FindFirstChild("LeftHip") end
        if rll then j.rk = rll:FindFirstChild("RightKnee") end
        if lll then j.lk = lll:FindFirstChild("LeftKnee") end
    end
    return j
end

local function setJ(joint, cf)
    if joint then
        pcall(function() joint.Transform = cf end)
    end
end

local function findAnimateAnim(char, style)
    local anScript = char:FindFirstChild("Animate")
    if not anScript then return nil end
    local prefs
    if style == "wise" then
        prefs = { "sit", "swimidle", "swim" }
    else
        prefs = { "swimidle", "swim", "glide", "fall", "freefall" }
    end
    local found = {}
    local all = {}
    local function scan(inst)
        for _, obj in ipairs(inst:GetChildren()) do
            if obj:IsA("Animation") then
                local pname = ""
                if obj.Parent then pname = obj.Parent.Name:lower() end
                found[#found + 1] = { name = pname, anim = obj }
                all[#all + 1] = obj
            else
                scan(obj)
            end
        end
    end
    pcall(function() scan(anScript) end)
    for _, key in ipairs(prefs) do
        for _, e in ipairs(found) do
            if e.name:find(key, 1, true) then
                return e.anim
            end
        end
    end
    return all[1]
end

local function stopPoseTrack(fade)
    if poseTrack then
        pcall(function() poseTrack:Stop(fade or 0.2) end)
    end
    poseTrack = nil
    poseTrackReady = false
end

local function resetPoseTrack()
    poseAttempt = poseAttempt + 1
    poseLoading = false
    stopPoseTrack(0.15)
    poseChar = nil
end

-- Встроенные Roblox-анимации (Roblox-owned, грузятся почти в любой игре).
local POSE_BUILTIN = {
    free = {
        { id = 913389285, name = "swimidle" },
        { id = 507785072, name = "swimidle-2" },
        { id = 913384386, name = "swim" },
        { id = 507784897, name = "swim-2" },
        { id = 507767968, name = "fall" }
    },
    wise = {
        { id = 2506281703, name = "sit" },
        { id = 507768133, name = "sit-2" },
        { id = 507777268, name = "dance3" },
        { id = 913389285, name = "swimidle" }
    }
}

local function buildPoseCandidates(ch, style)
    local list = {}
    local anim = findAnimateAnim(ch, style)
    if anim then
        list[#list + 1] = { anim = anim, label = "Animate" }
    end
    local builtins = POSE_BUILTIN[style] or POSE_BUILTIN.free
    for _, b in ipairs(builtins) do
        local a = Instance.new("Animation")
        a.AnimationId = "rbxassetid://" .. tostring(b.id)
        list[#list + 1] = { anim = a, label = b.name }
    end
    return list
end

local function ensurePoseTrack(ch, hum)
    if poseChar == ch and poseTrack and poseTrackReady then
        local alive = false
        pcall(function() alive = (poseTrack.Parent ~= nil) end)
        if alive then return poseTrack end
        stopPoseTrack(0.1)
        poseChar = nil
    end
    if poseLoading then return nil end
    if tick() < poseRetryAt then return nil end
    stopPoseTrack(0.1)
    local an = hum:FindFirstChildOfClass("Animator")
    if not an then
        poseChar = nil
        poseRetryAt = tick() + 2
        poseDiagState = "Animator не найден"
        return nil
    end
    local cands = buildPoseCandidates(ch, flyPoseStyle)
    poseDiagCands = #cands
    poseLoading = true
    poseAttempt = poseAttempt + 1
    local myAttempt = poseAttempt
    poseDiagState = "загрузка трека"
    tSpawn(function()
        local chosen, chosenLabel, loadErr = nil, nil, nil
        for _, c in ipairs(cands) do
            if poseAttempt ~= myAttempt then return end
            local ok, tr = pcall(function()
                return an:LoadAnimation(c.anim)
            end)
            if not ok then
                loadErr = tostring(tr)
            elseif tr then
                chosen = tr
                chosenLabel = c.label
                break
            end
        end
        if poseAttempt ~= myAttempt then return end
        poseLoading = false
        if not chosen then
            poseRetryAt = tick() + 2
            poseChar = nil
            poseDiagState = "трек не загрузился" .. (loadErr and (": " .. loadErr) or "")
            return
        end
        pcall(function()
            chosen.Priority = Enum.AnimationPriority.Action4
            chosen.Looped = true
        end)
        poseTrack = chosen
        poseTrackReady = true
        poseChar = ch
        poseDiagState = nil
        poseDiagTrack = chosenLabel
        local key = flyPoseStyle .. "|" .. tostring(chosenLabel)
        if poseSrcKey ~= key and tick() - poseNotifyAt > 3 then
            poseSrcKey = key
            poseNotifyAt = tick()
            notify("FE-поза: трек «" .. tostring(chosenLabel) .. "» — настоящий FE", "Good")
        end
    end)
    tDelay(5, function()
        if poseAttempt == myAttempt and poseLoading then
            poseLoading = false
            poseRetryAt = tick() + 2
            poseChar = nil
            poseDiagState = "загрузка зависла"
        end
    end)
    return nil
end

-- SIT-движок (4.35): вектор стика из PlayerModule — в состоянии Seated
-- Humanoid игнорирует джойстик, поэтому направление полёта берём напрямую
-- из контроллера управления (та же ось, что у обычной ходьбы).
local poseCtlMod = nil
local poseCtlTried = false
local function poseCtlMove()
    if not poseCtlTried then
        poseCtlTried = true
        pcall(function()
            local ps = LP:FindFirstChildOfClass("PlayerScripts")
            local pm = ps and ps:FindFirstChild("PlayerModule")
            if pm then
                local okM, mod = pcall(require, pm)
                if okM and type(mod) == "table" and mod.GetControls then
                    local ctl = mod:GetControls()
                    if ctl and ctl.GetMoveVector then
                        poseCtlMod = ctl
                    end
                end
            end
        end)
    end
    if not poseCtlMod then return nil end
    local okV, v = pcall(function() return poseCtlMod:GetMoveVector() end)
    if okV and v ~= nil then return v end
    return nil
end

-- SEAT-движок (4.36): настоящее невидимое сиденье. С реальным SeatPart состояние
-- Seated СТАБИЛЬНО (в 4.35 без сиденья humanoid мгновенно вставал — поэтому позы
-- не было даже локально), Animate-скрипт играет родную sit-анимацию, а состояние
-- и анимацию реплицирует сама система Roblox — другие игроки видят сидящего.
local function destroyPoseSeat()
    if poseSeat then
        pcall(function() poseSeat:Destroy() end)
        poseSeat = nil
    end
end

-- SEAT-движок 2.0 (4.37): клиентские сиденья не реплицируются (4.36 — сервер о них
-- не узнаёт), поэтому сажаем персонажа в НАСТОЯЩЕЕ сиденье карты (Seat/VehicleSeat
-- из workspace). Серверное сиденье — это ванильное сидение: состояние Seated и
-- sit-анимацию видят ВСЕ игроки, а наша физика полёта везёт сиденье вместе с телом.
local function seatTaken(obj)
    local taken = false
    pcall(function()
        for _, pl in ipairs(Players:GetPlayers()) do
            local c = pl.Character
            local h = c and c:FindFirstChildOfClass("Humanoid")
            if h and h.SeatPart == obj then
                taken = true
                break
            end
        end
    end)
    return taken
end

local function findFreeSeat(root)
    local best = nil
    local bestDist = math.huge
    pcall(function()
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Seat") or obj:IsA("VehicleSeat") then
                local usable = false
                pcall(function()
                    usable = (not obj.Anchored) and (not obj.Disabled) and (not seatTaken(obj))
                end)
                if usable then
                    local d = (obj.Position - root.Position).Magnitude
                    if d < bestDist then
                        best = obj
                        bestDist = d
                    end
                end
            end
        end
    end)
    return best, bestDist
end

--=== REMOTE-движок (4.38): серверные механизмы анимаций ===
-- Клиентские пути (треки, Motor6D, ANIMATE-SWAP, клиентский Seat, серверный Seat)
-- в этом окружении FE не дали. Последний класс механизмов — заставить СЕРВЕР
-- проиграть анимацию самому: сканируем родные RemoteEvent'ы игры (эмоуты, танцы,
-- способности) и аккуратно вызываем их по одному — сервер сам сыграет анимацию.
local REMOTE_PATTS_STRONG = { "[Ee]mote", "[Aa]nim", "[Dd]ance", "[Ss]it" }
local REMOTE_PATTS_SOFT = { "[Pp]lay", "[Ss]kill", "[Aa]bility", "[Pp]ower", "[Ss]pell", "[Mm]ove" }

local function remoteNameMatches(name, pats)
    for _, p in ipairs(pats) do
        if string.find(name, p) then
            return true
        end
    end
    return false
end

local function scanPoseRemotes()
    if poseRemotes then return poseRemotes end
    if poseScanBusy then return nil end
    poseScanBusy = true
    tSpawn(function()
        local found = {}
        local names = {}
        pcall(function()
            local roots = {
                game:GetService("ReplicatedStorage"),
                game:GetService("ReplicatedFirst"),
                workspace
            }
            for _, root in ipairs(roots) do
                local okD, desc = pcall(function() return root:GetDescendants() end)
                if okD and desc then
                    for _, obj in ipairs(desc) do
                        local isRemote = false
                        pcall(function()
                            isRemote = obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") or obj:IsA("UnreliableRemoteEvent")
                        end)
                        if isRemote then
                            local nm = obj.Name
                            local strong = remoteNameMatches(nm, REMOTE_PATTS_STRONG)
                            if strong or remoteNameMatches(nm, REMOTE_PATTS_SOFT) then
                                local already = false
                                for _, e in ipairs(found) do
                                    if e.inst == obj then
                                        already = true
                                        break
                                    end
                                end
                                if not already and #found < 60 then
                                    table.insert(found, { inst = obj, strong = strong })
                                    if #names < 8 then
                                        table.insert(names, nm)
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end)
        poseRemotes = found
        if #names > 0 then
            poseRemoteNames = table.concat(names, ", ")
        else
            poseRemoteNames = nil
        end
        poseScanBusy = false
    end)
    return nil
end

local function firePoseRemotes(ch, hum)
    if not flyPoseOn or not ch or not hum or hum.Health <= 0 then return end
    if hum.Sit then return end
    if tick() - poseRemoteFiredAt < 1.2 then return end
    local list = scanPoseRemotes()
    if not list then
        if not poseRemoteDiagSet then
            poseRemoteDiagSet = true
            poseDiagState = "REMOTE: сканирую RemoteEvent'ы игры..."
        end
        return
    end
    if #list == 0 then
        if not poseRemoteDiagSet then
            poseRemoteDiagSet = true
            poseDiagState = "REMOTE: анимационных RemoteEvent в игре не найдено"
        end
        return
    end
    poseRemoteFiredAt = tick()
    local combos = {
        { hum },
        { ch },
        { "sit" },
        { "dance" }
    }
    for _, e in ipairs(list) do
        if e.strong then
            local r = e.inst
            if r and r.Parent then
                for ci, args in ipairs(combos) do
                    local key = r.Name .. "#" .. ci
                    if not poseRemoteFired[key] then
                        poseRemoteFired[key] = true
                        poseRemoteFiredCount = poseRemoteFiredCount + 1
                        poseDiagState = "REMOTE: вызван «" .. r.Name .. "» (вариант " .. ci .. ")"
                        if r:IsA("RemoteFunction") then
                            tSpawn(function()
                                pcall(function()
                                    r:InvokeServer(unpackF(args))
                                end)
                            end)
                        else
                            pcall(function()
                                r:FireServer(unpackF(args))
                            end)
                        end
                        return
                    end
                end
            end
        end
    end
end

-- Ручная посадка (4.38): ближайший СТУЛ КАРТЫ без ограничений по закреплению —
-- серверное сиденье всегда реплицируется, даже Anchored (проверка FE).
local function manualSitNearestSeat()
    local ch = LP.Character
    if not ch then return end
    local root = ch:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local best = nil
    local bestDist = math.huge
    local bestAnch = false
    pcall(function()
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Seat") or obj:IsA("VehicleSeat") then
                local usable = true
                pcall(function()
                    if obj.Disabled then usable = false end
                end)
                if usable and not seatTaken(obj) then
                    local dd = (obj.Position - root.Position).Magnitude
                    if dd < bestDist then
                        best = obj
                        bestDist = dd
                        bestAnch = obj.Anchored
                    end
                end
            end
        end
    end)
    if not best then
        notify("Стул: в карте вообще нет свободных Seat/VehicleSeat", "Warn")
        return
    end
    if bestDist > 80 then
        notify("Стул: ближайший в " .. string.format("%.0f", bestDist) .. " стадах — подлети ближе и нажми снова", "Warn")
        return
    end
    pcall(function()
        root.CFrame = best.CFrame * CFrame.new(0, 1.6, 0)
    end)
    notify("Стул: сажусь в «" .. best.Name .. "» (" .. string.format("%.0f", bestDist) .. " стадов" .. (bestAnch and ", закреплён" or "") .. ") — серверное сиденье видят все", "Good")
end

local function ensurePoseSeat(ch, hum)
    if not ch or not hum or hum.Health <= 0 then return end
    local root = ch:FindFirstChild("HumanoidRootPart")
    if not root then return end
    -- уже сидим в настоящем сиденье — Seated и sit-анимация реплицируются сами
    if hum.SeatPart and hum.SeatPart.Parent then
        poseDiagState = "SEAT-режим: настоящее сиденье (FE)"
        return
    end
    -- ищем реальное сиденье не чаще раза в 2 секунды
    if tick() - poseSeatTriedAt < 2 then return end
    poseSeatTriedAt = tick()
    local seat, dist = findFreeSeat(root)
    if not seat then
        poseDiagState = "SEAT-режим: свободных (не закреплённых) сидений рядом нет"
        return
    end
    -- ставим персонажа точно в сиденье — касание ног сажает автоматически
    pcall(function()
        root.CFrame = seat.CFrame * CFrame.new(0, 1.6, 0)
    end)
    poseDiagState = "SEAT-режим: сажусь в настоящее сиденье карты"
end

local function zeroPoseJoints()
    if poseJoints then
        local zero = CFrame.new()
        setJ(poseJoints.root, zero)
        setJ(poseJoints.neck, zero)
        setJ(poseJoints.rs, zero)
        setJ(poseJoints.ls, zero)
        setJ(poseJoints.rh, zero)
        setJ(poseJoints.lh, zero)
        setJ(poseJoints.re, zero)
        setJ(poseJoints.le, zero)
        setJ(poseJoints.rk, zero)
        setJ(poseJoints.lk, zero)
    end
    poseJoints = nil
    poseChar = nil
end

local function clearFlyPose()
    stopPoseTrack(0.2)
    animateSwapRestore()
    poseWarned = false
    poseSrcKey = nil
    zeroPoseJoints()
    -- SEAT-движок (4.36): убираем невидимое сиденье (персонаж сам встанет)
    destroyPoseSeat()
    -- SIT-движок (4.35): выходим из Seated-состояния
    pcall(function()
        local ch0 = LP.Character
        local hum0 = ch0 and ch0:FindFirstChildOfClass("Humanoid")
        if hum0 then
            hum0.Sit = false
            hum0:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
    end)
end

local function applyFlyPose()
    if not flyPoseOn then return end
    local ch = LP.Character
    if not ch then return end
    local hum = ch:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return end

    -- SIT-движок (4.35): пока активно сидение, позу играет и реплицирует
    -- ванильная система (состояние Seated + sit-анимация Animate-скрипта),
    -- локальные слои (трек/Motor6D) выключаем, чтобы не мешать.
    if hum.Sit then
        poseDiagState = "Seated-режим (sit)"
        if poseTrack then
            stopPoseTrack(0.2)
        end
        zeroPoseJoints()
        return
    end

    ensureAnimateSwap(ch)

    local t = tick()
    local sway = math.sin(t * 1.6)
    local sway2 = math.sin(t * 1.1 + 1.3)
    local d = math.rad

    -- ОСНОВНОЙ FE-СЛОЙ: настоящая анимация на своём Animator —
    -- Roblox сам реплицирует её другим игрокам.
    local tr = ensurePoseTrack(ch, hum)
    if tr then
        local playing = true
        pcall(function() playing = tr.IsPlaying end)
        if not playing then
            pcall(function() tr:Play(0.2) end)
        end
        pcall(function()
            local an = hum:FindFirstChildOfClass("Animator")
            if not an then return end
            for _, other in ipairs(an:GetPlayingAnimationTracks()) do
                if other ~= tr then
                    pcall(function() other:Stop(0.1) end)
                end
            end
        end)
        pcall(function() tr:AdjustSpeed(0.9 + 0.12 * sway) end)
        return
    end

    -- ФОЛБЭК: Motor6D-поза (видна только тебе — Transform не реплицируется).
    if not poseLoading and (poseWarnChar ~= ch or not poseWarned) then
        poseWarnChar = ch
        poseWarned = true
        notify("FE-поза: трек не играет — локальная поза (только для тебя)", "Warn")
    end

    if poseChar ~= ch or not poseJoints then
        poseChar = ch
        poseJoints = findPoseJoints(ch)
        pcall(function()
            local an = hum:FindFirstChildOfClass("Animator")
            if an then
                for _, other in ipairs(an:GetPlayingAnimationTracks()) do
                    pcall(function() other:Stop(0.1) end)
                end
            end
        end)
    end
    if not poseJoints then return end

    if flyPoseStyle == "wise" then
        setJ(poseJoints.root, CFrame.Angles(0, d(6 * sway), d(2 * sway2)))
        setJ(poseJoints.neck, CFrame.Angles(d(6), 0, d(2 * sway)))
        setJ(poseJoints.rs, CFrame.Angles(d(-50), 0, d(14 + 2 * sway)))
        setJ(poseJoints.ls, CFrame.Angles(d(-50), 0, d(-14 - 2 * sway)))
        setJ(poseJoints.re, CFrame.Angles(d(-70), 0, d(-12)))
        setJ(poseJoints.le, CFrame.Angles(d(-70), 0, d(12)))
        setJ(poseJoints.rh, CFrame.Angles(d(78), 0, d(-16)))
        setJ(poseJoints.lh, CFrame.Angles(d(78), 0, d(16)))
        setJ(poseJoints.rk, CFrame.Angles(d(-84), 0, d(-10)))
        setJ(poseJoints.lk, CFrame.Angles(d(-84), 0, d(10)))
    else
        setJ(poseJoints.root, CFrame.Angles(d(2 * sway), 0, d(2 * sway2)))
        setJ(poseJoints.neck, CFrame.Angles(d(-4), 0, 0))
        setJ(poseJoints.rs, CFrame.Angles(d(-14 + 3 * sway), 0, d(22)))
        setJ(poseJoints.ls, CFrame.Angles(d(-14 + 3 * sway), 0, d(-22)))
        setJ(poseJoints.re, CFrame.Angles(d(-12), 0, 0))
        setJ(poseJoints.le, CFrame.Angles(d(-12), 0, 0))
        setJ(poseJoints.rh, CFrame.Angles(d(10), 0, d(4)))
        setJ(poseJoints.lh, CFrame.Angles(d(10), 0, d(-4)))
        setJ(poseJoints.rk, CFrame.Angles(d(-14), 0, 0))
        setJ(poseJoints.lk, CFrame.Angles(d(-14), 0, 0))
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
                    if flyPoseOn then
                        -- SEAT-движок (4.36): настоящее невидимое сиденье —
                        -- стабильное Seated-состояние + sit-анимация Animate,
                        -- состояние Physics поверх сидения НЕ форсируем.
                        ensurePoseSeat(ch, h)
                        -- REMOTE-движок (4.38): пока НЕ сидим — аккуратно вызываем
                        -- серверные анимационные RemoteEvent'ы игры (по одному).
                        if not h.Sit then
                            firePoseRemotes(ch, h)
                        end
                    elseif h:GetState() ~= Enum.HumanoidStateType.Physics then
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
                if flyPoseOn and h.Sit and mv.Magnitude < 0.05 then
                    -- В Seated Humanoid игнорирует джойстик — берём вектор
                    -- движения напрямую из контроллера PlayerModule.
                    local okCtl, ctlVec = pcall(poseCtlMove)
                    if okCtl and ctlVec and ctlVec.Magnitude > 0.05 then
                        local wv = cam.CFrame:VectorToWorldSpace(Vector3.new(ctlVec.X, 0, ctlVec.Z))
                        wv = Vector3.new(wv.X, 0, wv.Z)
                        if wv.Magnitude > 0.01 then
                            mv = wv.Unit
                        end
                    end
                end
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

                applyFlyPose()
            end)
        end
    else
        if flyConn then
            flyConn:Disconnect()
            flyConn = nil
        end
        clearFlyPose()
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

    -- 4. FE-ПОЗА (ВИДНА ДРУГИМ ИГРОКАМ)
    rowLabel("FE-ПОЗА (ВИДНА ДРУГИМ)", 4, true)

    makeFlyToggle("Включить FE-позу:", 5, flyPoseOn, function()
        flyPoseOn = not flyPoseOn
        if flyPoseOn then
            resetPoseTrack()
            if flyOn then
                notify("FE-поза: ищу настоящее сиденье карты — посадку видят все", "Good")
                poseDiagKey = nil
                tDelay(3.5, function()
                    if not flyPoseOn or not flyOn or poseDiagKey then return end
                    poseDiagKey = "sent"
                    local anOk = "есть"
                    if poseDiagState == "Animator не найден" then anOk = "НЕТ" end
                    notify("FE-диагностика: " .. injectorName .. " · Animator: " .. anOk .. " · кандидатов: " .. tostring(poseDiagCands))
                    local remN = 0
                    pcall(function() remN = poseRemotes and #poseRemotes or 0 end)
                    notify("REMOTE: найдено " .. tostring(remN) .. " · вызвано серверных: " .. tostring(poseRemoteFiredCount) .. " · статус: " .. tostring(poseDiagState or "—"))
                    local seatedReal = false
                    pcall(function()
                        local chd = LP.Character
                        local hd = chd and chd:FindFirstChildOfClass("Humanoid")
                        seatedReal = (hd and hd.SeatPart ~= nil) or false
                    end)
                    if seatedReal then
                        notify("FE-диагностика: SEAT-режим — сидим в настоящем сиденье · позу видят все", "Good")
                    elseif poseTrack and poseTrackReady then
                        notify("FE-диагностика: трек «" .. tostring(poseDiagTrack) .. "» играет только локально — FE-нет", "Warn")
                    else
                        notify("FE-диагностика: трека нет — " .. tostring(poseDiagState or "причина неизвестна"), "Warn")
                    end
                end)
            else
                notify("FE-поза включится при полёте")
            end
        else
            clearFlyPose()
            notify("FE-поза выключена")
        end
        return flyPoseOn
    end,
    "Что такое FE-поза?",
    "Поза в полёте, которую ВИДЯТ другие игроки — настоящий FE. Хаб проигрывает реальную анимацию на Animator твоего персонажа, а Roblox сам передаёт её всем вокруг.\n\n" ..
    "• Свободное парение — поза свободного полёта (как в свободном падении).\n" ..
    "• Мудрая левитация — сидячая поза левитации, как у мудреца.\n" ..
    "• Анимации берутся из набора твоего персонажа (R15), а если он недоступен — из встроенных анимаций Roblox.\n" ..
    "• При включении появится уведомление, какой трек реально играет.\n" ..
    "• Работает только вместе с полётом (тумблер Fly); стиль меняется на лету.")

    local styleRow = Instance.new("Frame")
    styleRow.Size = UDim2.new(1, 0, 0, 30)
    styleRow.BackgroundTransparency = 1
    styleRow.LayoutOrder = 6
    styleRow.Parent = pScroll

    local stLbl = Instance.new("TextLabel")
    stLbl.Size = UDim2.new(1, -190, 1, 0)
    stLbl.BackgroundTransparency = 1
    stLbl.Text = "Стиль позы:"
    stLbl.TextColor3 = COLORS.Text
    stLbl.Font = Enum.Font.Gotham
    stLbl.TextSize = 13
    stLbl.TextXAlignment = Enum.TextXAlignment.Left
    stLbl.ZIndex = 1000
    stLbl.Parent = styleRow

    local function makeStyleBtn(txt, xOff)
        local b = Instance.new("TextButton")
        b.Size = UDim2.fromOffset(88, 24)
        b.AnchorPoint = Vector2.new(1, 0.5)
        b.Position = UDim2.new(1, xOff, 0.5, 0)
        b.BackgroundColor3 = COLORS.Glass
        b.Text = txt
        b.TextColor3 = COLORS.TextDim
        b.Font = Enum.Font.GothamSemibold
        b.TextSize = 12
        b.AutoButtonColor = false
        b.ZIndex = 1000
        b.Parent = styleRow
        local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 6); bc.Parent = b
        local bs = Instance.new("UIStroke"); bs.Color = COLORS.TextDim; bs.Thickness = 1; bs.Transparency = 0.5; bs.Parent = b
        return b, bs
    end

    local btnFree, strokeFree = makeStyleBtn("Свободное", -2)
    local btnWise, strokeWise = makeStyleBtn("Мудрая", -96)

    local function refreshStyleBtns()
        local f = flyPoseStyle == "free"
        btnFree.BackgroundColor3 = f and COLORS.Good or COLORS.Glass
        btnFree.TextColor3 = f and COLORS.Text or COLORS.TextDim
        strokeFree.Color = f and COLORS.Good or COLORS.TextDim
        btnWise.BackgroundColor3 = not f and COLORS.Good or COLORS.Glass
        btnWise.TextColor3 = not f and COLORS.Text or COLORS.TextDim
        strokeWise.Color = not f and COLORS.Good or COLORS.TextDim
    end
    refreshStyleBtns()

    btnFree.Activated:Connect(function()
        flyPoseStyle = "free"
        refreshStyleBtns()
        resetPoseTrack()
        notify("FE-поза: свободное парение")
    end)

    btnWise.Activated:Connect(function()
        flyPoseStyle = "wise"
        refreshStyleBtns()
        resetPoseTrack()
        notify("FE-поза: мудрая левитация")
    end)

    -- REMOTE-кнопки (4.38): скан эмоутов игры + ручная посадка на стул карты
    local remRow = Instance.new("Frame")
    remRow.Size = UDim2.new(1, 0, 0, 30)
    remRow.BackgroundTransparency = 1
    remRow.LayoutOrder = 7
    remRow.Parent = pScroll

    local remLbl = Instance.new("TextLabel")
    remLbl.Size = UDim2.new(1, -220, 1, 0)
    remLbl.BackgroundTransparency = 1
    remLbl.Text = "FE-сервер (4.38):"
    remLbl.TextColor3 = COLORS.Text
    remLbl.Font = Enum.Font.Gotham
    remLbl.TextSize = 13
    remLbl.TextXAlignment = Enum.TextXAlignment.Left
    remLbl.ZIndex = 1000
    remLbl.Parent = remRow

    local function makeRemBtn(txt, xOff, w)
        local b = Instance.new("TextButton")
        b.Size = UDim2.fromOffset(w, 24)
        b.AnchorPoint = Vector2.new(1, 0.5)
        b.Position = UDim2.new(1, xOff, 0.5, 0)
        b.BackgroundColor3 = COLORS.Glass
        b.Text = txt
        b.TextColor3 = COLORS.TextDim
        b.Font = Enum.Font.GothamSemibold
        b.TextSize = 12
        b.AutoButtonColor = false
        b.ZIndex = 1000
        b.Parent = remRow
        local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 6); bc.Parent = b
        local bs = Instance.new("UIStroke"); bs.Color = COLORS.TextDim; bs.Thickness = 1; bs.Transparency = 0.5; bs.Parent = b
        return b
    end

    local btnScan = makeRemBtn("Скан эмоутов", -2, 104)
    local btnChair = makeRemBtn("На стул", -112, 78)

    btnScan.Activated:Connect(function()
        poseRemotes = nil
        poseScanBusy = false
        poseRemoteFired = {}
        poseRemoteFiredCount = 0
        poseRemoteDiagSet = false
        notify("REMOTE: сканирую игру... (5–10 сек)")
        tWait(2)
        local list = scanPoseRemotes()
        local waited = 0
        while not list and waited < 8 do
            tWait(0.5)
            waited = waited + 0.5
            list = scanPoseRemotes()
        end
        if list and #list > 0 then
            local strongN = 0
            for _, e in ipairs(list) do
                if e.strong then
                    strongN = strongN + 1
                end
            end
            notify("REMOTE-скан: найдено " .. tostring(#list) .. " (серверных " .. tostring(strongN) .. "): " .. tostring(poseRemoteNames or ""), "Good")
            notify("REMOTE: очередь вызовов перезапущена — включи полёт + FE-позу")
        else
            notify("REMOTE-скан: анимационных RemoteEvent не найдено", "Warn")
        end
    end)

    btnChair.Activated:Connect(manualSitNearestSeat)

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
    local gvcCard = createAutoCard(tabMain, 3, "ГРАВИТАЦИЯ МИРА")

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
    local ncCard = createAutoCard(tabMain, 4, "НОКЛИП")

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
    local espCard = createAutoCard(tabMain, 5, "ПОДСВЕТКА ИГРОКОВ")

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
    local flyCard = createAutoCard(tabMain, 6, "ПОЛЕТ")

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

    updateFlyUI()
end

buildMainTab()
--=== ОСТАЛЬНОЕ НАПОЛНЕНИЕ (ИГРЫ) ===========================
local gamesPlaceholder = Instance.new("TextLabel")
gamesPlaceholder.Size = UDim2.new(1, 0, 0, 50)
gamesPlaceholder.BackgroundColor3 = COLORS.Panel
gamesPlaceholder.BackgroundTransparency = 0.55
gamesPlaceholder.BorderSizePixel = 0
gamesPlaceholder.Text = "Скрипты для Doors / SPT"
gamesPlaceholder.TextColor3 = COLORS.TextDim
gamesPlaceholder.Font = Enum.Font.Gotham
gamesPlaceholder.TextSize = 14
gamesPlaceholder.LayoutOrder = 1
gamesPlaceholder.Parent = tabGames
local gp = Instance.new("UICorner"); gp.CornerRadius = UDim.new(0, 8); gp.Parent = gamesPlaceholder

switchTab("Info")

--=== RESIZE ================================================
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
            L.status.Text = step.text
            local targetPercent = i / totalSteps
            if CONFIG.Animations then
                TweenService:Create(L.prog, TweenInfo.new(step.time, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {Value = targetPercent}):Play()
            else
                L.prog.Value = targetPercent
            end
            tWait(step.time)
        end
        tWait(0.5)

        local function openHub()
            L.card:Destroy()
            showHub()
            notify("✦ Universal Hub загружен")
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

boot()
print("[HUB UI] ✅ 4.38 loaded.")