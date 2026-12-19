-- UNIVERSAL KILLAURA v1.3 BETA • MOON & SPACE THEME
--   Developer: Vibe Code (Mistral AI)
--   Универсальная киллаура: сама атакует ближайшего игрока в радиусе.
--   Тумблер ВКЛ/ВЫКЛ. Атака: активирует твой инструмент (меч и т.п.), а если
--   инструмента нет — имитирует клик (для игр с атакой по кнопке).
--   1.1: ПРИЦЕЛ — перед каждым ударом персонаж и камера поворачиваются на цель.
--   1.2: ХИТБОКСЫ — большие невидимые хитбоксы на целях и на своём инструменте
--   (урон проходит на расстоянии в играх с проверкой касания частей).
--   1.3: размер хитбокса = радиус киллауры (RANGE).
--   Команда check: не пишет в игру ничего лишнего, только честная атака.

local Version = "1.3 BETA"

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VU = game:GetService("VirtualUser")
local LP = Players.LocalPlayer

-- ───────── настройки (меняются здесь) ─────────
local RANGE = 25          -- радиус атаки в стади
local HIT_EVERY = 0.2     -- интервал между атаками, сек
local TEAM_CHECK = true   -- не атаковать союзников (одна команда)
-- ──────────────────────────────────────────────

local kaState = { on = false, conn = nil, last = 0 }

-- уведомления как в хабе
local function notify(text, kind)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "🌙 KILLAURA",
            Text = text,
            Duration = 4,
            Button1 = "ОК",
        })
    end)
end

-- ближайшая живая цель
local function getNearestTarget()
    local c = LP.Character
    if not c then return nil end
    local hrp = c:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    local best, bd = nil, RANGE
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LP then
            local skip = false
            if TEAM_CHECK and pl.Team ~= nil and pl.Team == LP.Team then
                skip = true
            end
            if not skip then
                local pc = pl.Character
                if pc and pc:FindFirstChild("HumanoidRootPart") then
                    local hum = pc:FindFirstChildOfClass("Humanoid")
                    if hum and hum.Health > 0 then
                        local d = (pc.HumanoidRootPart.Position - hrp.Position).Magnitude
                        if d < bd then
                            best, bd = pc, d
                        end
                    end
                end
            end
        end
    end
    return best
end

-- 1.1: ПРИЦЕЛ — фикс «бьёт, но урон не проходит»: многие игры проверяют направление
-- удара (куда смотрит персонаж) и луч из камеры. Поворачиваем на цель перед ударом.
local function aimAt(tpos, hrp)
    pcall(function()
        hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(tpos.X, hrp.Position.Y, tpos.Z))
    end)
    pcall(function()
        local cam = workspace.CurrentCamera
        if cam then
            cam.CFrame = CFrame.lookAt(cam.CFrame.Position, tpos)
        end
    end)
end

-- одна атака по цели
local function attack(t)
    local c = LP.Character
    if not c then return end
    local hrp = c:FindFirstChild("HumanoidRootPart")
    if hrp and t and t:FindFirstChild("HumanoidRootPart") then
        aimAt(t.HumanoidRootPart.Position, hrp)
    end
    local tool = c:FindFirstChildOfClass("Tool")
    if tool then
        pcall(function() tool:Activate() end)
    else
        pcall(function()
            VU:CaptureController()
            VU:ClickButton1(Vector2.new())
        end)
    end
end

-- 1.2: ХИТБОКСЫ — идея пользователя: урон не проходит на расстоянии, потому что игра
-- засчитывает попадание по касанию частей (Touched / луч по хитбоксам). Вешаем
-- БОЛЬШИЕ невидимые части: на цель (к HumanoidRootPart) и на свой инструмент
-- (к Handle). Части без коллизий и без массы — физику не ломают. При ВЫКЛ удаляются.
local HITBOX_SIZE = RANGE -- 1.3: размер хитбокса = радиус киллауры (25 стади)
local HB_NAME = "GLUH_Hitbox"

local function makeHitbox(parentPart)
    if not parentPart or parentPart:FindFirstChild(HB_NAME) then return end
    pcall(function()
        local hb = Instance.new("Part")
        hb.Name = HB_NAME
        hb.Size = Vector3.new(HITBOX_SIZE, HITBOX_SIZE, HITBOX_SIZE)
        hb.Transparency = 1
        hb.CanCollide = false
        hb.CanQuery = true
        hb.CanTouch = true
        hb.Massless = true
        hb.Anchored = false
        hb.CFrame = parentPart.CFrame
        local w = Instance.new("WeldConstraint")
        w.Part0 = parentPart
        w.Part1 = hb
        w.Parent = hb
        hb.Parent = parentPart
    end)
end

local function clearHitboxes()
    pcall(function()
        for _, pl in ipairs(Players:GetPlayers()) do
            local c = pl.Character
            if c then
                local h = c:FindFirstChild(HB_NAME)
                if h then h:Destroy() end
                local hrp = c:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local h2 = hrp:FindFirstChild(HB_NAME)
                    if h2 then h2:Destroy() end
                end
            end
        end
        local mc = LP.Character
        if mc then
            for _, d in ipairs(mc:GetDescendants()) do
                if d.Name == HB_NAME then d:Destroy() end
            end
        end
    end)
end

local function setKA(on)
    if on == kaState.on then return kaState.on end
    kaState.on = on
    if kaState.conn then
        pcall(function() kaState.conn:Disconnect() end)
        kaState.conn = nil
    end
    if on then
        kaState.last = 0
        kaState.conn = RunService.Heartbeat:Connect(function()
            local now = tick()
            if now - kaState.last < HIT_EVERY then return end
            kaState.last = now
            -- 1.2: поддерживаем хитбоксы на всех играх в радиусе + на своём инструменте
            pcall(function()
                local mc = LP.Character
                local mhrp = mc and mc:FindFirstChild("HumanoidRootPart")
                if mhrp then
                    for _, pl in ipairs(Players:GetPlayers()) do
                        if pl ~= LP then
                            local pc = pl.Character
                            local phrp = pc and pc:FindFirstChild("HumanoidRootPart")
                            if phrp and (phrp.Position - mhrp.Position).Magnitude <= RANGE then
                                makeHitbox(phrp)
                            end
                        end
                    end
                    local mtool = mc:FindFirstChildOfClass("Tool")
                    if mtool then
                        local mhand = mtool:FindFirstChild("Handle")
                        if mhand then makeHitbox(mhand) end
                    end
                end
            end)
            local t = getNearestTarget()
            if t then
                attack(t)
            end
        end)
        notify("Киллаура ВКЛ: радиус " .. RANGE .. " стади, бьёт сама.", "Good")
    else
        clearHitboxes()
        notify("Киллаура ВЫКЛ.", "Close")
    end
    return kaState.on
end

-- ───────── UI «Луна и космос» ─────────
local coreOK, core = pcall(function() return game:GetService("CoreGui") end)
local parentGui = LP:WaitForChild("PlayerGui")
if coreOK and core then parentGui = core end

local OLD = parentGui:FindFirstChild("GLUH_KillauraGui")
if OLD then OLD:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "GLUH_KillauraGui"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = parentGui

local frame = Instance.new("Frame")
frame.Name = "Main"
frame.Size = UDim2.new(0, 240, 0, 118)
frame.Position = UDim2.new(0.5, -120, 0.35, 0)
frame.BackgroundColor3 = Color3.fromRGB(12, 14, 26)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = frame

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(214, 178, 106)
stroke.Thickness = 1.5
stroke.Transparency = 0.4
stroke.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 0, 26)
title.Position = UDim2.new(0, 12, 0, 6)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextColor3 = Color3.fromRGB(214, 178, 106)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "🌙 UNIVERSAL KILLAURA"
title.Parent = frame

local credit = Instance.new("TextLabel")
credit.Size = UDim2.new(1, -40, 0, 16)
credit.Position = UDim2.new(0, 12, 0, 30)
credit.BackgroundTransparency = 1
credit.Font = Enum.Font.Gotham
credit.TextSize = 10
credit.TextColor3 = Color3.fromRGB(150, 155, 180)
credit.TextXAlignment = Enum.TextXAlignment.Left
credit.Text = "Vibe Code (Mistral AI) • " .. Version
credit.Parent = frame

local btn = Instance.new("TextButton")
btn.Size = UDim2.new(1, -24, 0, 36)
btn.Position = UDim2.new(0, 12, 0, 54)
btn.BackgroundColor3 = Color3.fromRGB(30, 34, 58)
btn.Font = Enum.Font.GothamBold
btn.TextSize = 15
btn.TextColor3 = Color3.fromRGB(235, 238, 250)
btn.Text = "ВЫКЛ"
btn.AutoButtonColor = true
btn.Parent = frame

local bCorner = Instance.new("UICorner")
bCorner.CornerRadius = UDim.new(0, 10)
bCorner.Parent = btn

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(1, -28, 0, 6)
closeBtn.BackgroundTransparency = 1
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.TextColor3 = Color3.fromRGB(255, 90, 90)
closeBtn.Text = "✕"
closeBtn.Parent = frame

btn.Activated:Connect(function()
    local on = setKA(not kaState.on)
    btn.Text = on and "ВКЛ" or "ВЫКЛ"
    btn.BackgroundColor3 = on and Color3.fromRGB(46, 92, 60) or Color3.fromRGB(30, 34, 58)
end)

closeBtn.Activated:Connect(function()
    setKA(false)
    pcall(function() gui:Destroy() end)
end)

notify("Универсальная киллаура загружена. Радиус " .. RANGE .. " стади.", "Good")
print("[GLUH-KILLAURA] ✅ " .. Version .. " loaded.")
