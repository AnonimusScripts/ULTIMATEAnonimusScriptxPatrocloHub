-- Patroclo's Hub Aim - Clean Version (Aimlock + Dual ESP)
-- Aimlock Nearest/Focus + ESP All + ESP Selected (multi-select)
-- RGB Borders, Minimize (- / +), Close (×), FPS/Ping
-- INSERT = Toggle Aimlock | Click Focus para lista aimlock

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Variables
local AimlockEnabled = false
local AimlockFocusPlayer = nil
local ESPAllEnabled = false
local ESPSelectedEnabled = false
local SelectedESPPlayers = {}  -- Tabla de jugadores seleccionados para ESP
local IsMinimized = false
local ESPHighlights = {}       -- Para limpiar ESP
local ESPBillboards = {}

-- Rainbow RGB
local function RainbowStroke(stroke)
    spawn(function()
        local hue = 0
        while stroke and stroke.Parent do
            stroke.Color = Color3.fromHSV(hue, 1, 1)
            hue = (hue + 0.01) % 1
            task.wait(0.03)
        end
    end)
end

-- Crear GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PatrocloHub"
ScreenGui.Parent = game:GetService("CoreGui")
ScreenGui.ResetOnSpawn = false

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
MainFrame.BackgroundTransparency = 0.05
MainFrame.BorderSizePixel = 0
MainFrame.Position = UDim2.new(0, 15, 0, 15)
MainFrame.Size = UDim2.new(0, 220, 0, 220)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.ClipsDescendants = true

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 12)
UICorner.Parent = MainFrame

local UIStroke = Instance.new("UIStroke")
UIStroke.Thickness = 2
UIStroke.Transparency = 0.3
UIStroke.Parent = MainFrame
RainbowStroke(UIStroke)

-- Title Bar
local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Parent = MainFrame
TitleBar.BackgroundTransparency = 1
TitleBar.Size = UDim2.new(1, 0, 0, 35)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Parent = TitleBar
TitleLabel.BackgroundTransparency = 1
TitleLabel.Position = UDim2.new(0, 10, 0, 0)
TitleLabel.Size = UDim2.new(1, -80, 1, 0)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.Text = "Patroclo's Hub"
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.TextScaled = true
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left

-- Minimize Button
local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Parent = TitleBar
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
MinimizeBtn.Position = UDim2.new(1, -50, 0, 8)
MinimizeBtn.Size = UDim2.new(0, 18, 0, 18)
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.Text = "-"
MinimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinimizeBtn.TextScaled = true
MinimizeBtn.BorderSizePixel = 0

local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0, 4)
MinCorner.Parent = MinimizeBtn

local MinStroke = Instance.new("UIStroke")
MinStroke.Thickness = 1
MinStroke.Parent = MinimizeBtn
RainbowStroke(MinStroke)

-- Close Button
local CloseBtn = Instance.new("TextButton")
CloseBtn.Parent = TitleBar
CloseBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
CloseBtn.Position = UDim2.new(1, -25, 0, 8)
CloseBtn.Size = UDim2.new(0, 18, 0, 18)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Text = "×"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.TextScaled = true
CloseBtn.BorderSizePixel = 0

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 4)
CloseCorner.Parent = CloseBtn

local CloseStroke = Instance.new("UIStroke")
CloseStroke.Thickness = 1
CloseStroke.Parent = CloseBtn
RainbowStroke(CloseStroke)

-- Content Frame
local ContentFrame = Instance.new("Frame")
ContentFrame.Parent = MainFrame
ContentFrame.BackgroundTransparency = 1
ContentFrame.Position = UDim2.new(0, 0, 0, 35)
ContentFrame.Size = UDim2.new(1, 0, 1, -35)

-- Aimlock Toggle
local AimlockToggle = Instance.new("TextButton")
AimlockToggle.Parent = ContentFrame
AimlockToggle.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
AimlockToggle.Position = UDim2.new(0, 10, 0, 5)
AimlockToggle.Size = UDim2.new(0.78, 0, 0, 25)
AimlockToggle.Font = Enum.Font.GothamSemibold
AimlockToggle.Text = "Aimlock: OFF"
AimlockToggle.TextColor3 = Color3.fromRGB(255, 100, 100)
AimlockToggle.TextScaled = true
AimlockToggle.BorderSizePixel = 0

local AimlockCorner = Instance.new("UICorner")
AimlockCorner.CornerRadius = UDim.new(0, 8)
AimlockCorner.Parent = AimlockToggle

local AimlockStroke = Instance.new("UIStroke")
AimlockStroke.Thickness = 1.5
AimlockStroke.Parent = AimlockToggle
RainbowStroke(AimlockStroke)

-- Aimlock Focus Button
local AimlockFocusBtn = Instance.new("TextButton")
AimlockFocusBtn.Parent = ContentFrame
AimlockFocusBtn.BackgroundColor3 = Color3.fromRGB(30, 50, 30)
AimlockFocusBtn.Position = UDim2.new(0, 10, 0, 35)
AimlockFocusBtn.Size = UDim2.new(0.78, 0, 0, 20)
AimlockFocusBtn.Font = Enum.Font.Gotham
AimlockFocusBtn.Text = "Aimlock Focus: Nearest"
AimlockFocusBtn.TextColor3 = Color3.fromRGB(100, 255, 100)
AimlockFocusBtn.TextScaled = true
AimlockFocusBtn.BorderSizePixel = 0

local FocusCorner = Instance.new("UICorner")
FocusCorner.CornerRadius = UDim.new(0, 6)
FocusCorner.Parent = AimlockFocusBtn

local FocusStroke = Instance.new("UIStroke")
FocusStroke.Thickness = 1
FocusStroke.Parent = AimlockFocusBtn
RainbowStroke(FocusStroke)

-- ESP All Toggle
local ESPAllToggle = Instance.new("TextButton")
ESPAllToggle.Parent = ContentFrame
ESPAllToggle.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
ESPAllToggle.Position = UDim2.new(0, 10, 0, 65)
ESPAllToggle.Size = UDim2.new(0.78, 0, 0, 25)
ESPAllToggle.Font = Enum.Font.GothamSemibold
ESPAllToggle.Text = "ESP All: OFF"
ESPAllToggle.TextColor3 = Color3.fromRGB(255, 100, 100)
ESPAllToggle.TextScaled = true
ESPAllToggle.BorderSizePixel = 0

local ESPAllCorner = Instance.new("UICorner")
ESPAllCorner.CornerRadius = UDim.new(0, 8)
ESPAllCorner.Parent = ESPAllToggle

local ESPAllStroke = Instance.new("UIStroke")
ESPAllStroke.Thickness = 1.5
ESPAllStroke.Parent = ESPAllToggle
RainbowStroke(ESPAllStroke)

-- ESP Selected Toggle
local ESPSelectedToggle = Instance.new("TextButton")
ESPSelectedToggle.Parent = ContentFrame
ESPSelectedToggle.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
ESPSelectedToggle.Position = UDim2.new(0, 10, 0, 95)
ESPSelectedToggle.Size = UDim2.new(0.78, 0, 0, 25)
ESPSelectedToggle.Font = Enum.Font.GothamSemibold
ESPSelectedToggle.Text = "ESP Selected: OFF"
ESPSelectedToggle.TextColor3 = Color3.fromRGB(255, 100, 100)
ESPSelectedToggle.TextScaled = true
ESPSelectedToggle.BorderSizePixel = 0

local ESPSelectedCorner = Instance.new("UICorner")
ESPSelectedCorner.CornerRadius = UDim.new(0, 8)
ESPSelectedCorner.Parent = ESPSelectedToggle

local ESPSelectedStroke = Instance.new("UIStroke")
ESPSelectedStroke.Thickness = 1.5
ESPSelectedStroke.Parent = ESPSelectedToggle
RainbowStroke(ESPSelectedStroke)

-- FPS & Ping
local FPSLabel = Instance.new("TextLabel")
FPSLabel.Parent = ContentFrame
FPSLabel.BackgroundTransparency = 1
FPSLabel.Position = UDim2.new(0, 10, 0, 125)
FPSLabel.Size = UDim2.new(0.48, 0, 0, 20)
FPSLabel.Font = Enum.Font.Gotham
FPSLabel.Text = "FPS: --"
FPSLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
FPSLabel.TextScaled = true
FPSLabel.TextXAlignment = Enum.TextXAlignment.Left

local PingLabel = Instance.new("TextLabel")
PingLabel.Parent = ContentFrame
PingLabel.BackgroundTransparency = 1
PingLabel.Position = UDim2.new(0.52, -10, 0, 125)
PingLabel.Size = UDim2.new(0.48, 0, 0, 20)
PingLabel.Font = Enum.Font.Gotham
PingLabel.Text = "Ping: -- ms"
PingLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
PingLabel.TextScaled = true
PingLabel.TextXAlignment = Enum.TextXAlignment.Left

-- Player List Popup (común para Aimlock Focus y ESP Selected)
local ListFrame = Instance.new("Frame")
ListFrame.Parent = ScreenGui
ListFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
ListFrame.Position = UDim2.new(0, 250, 0, 15)
ListFrame.Size = UDim2.new(0, 200, 0, 300)
ListFrame.Visible = false
ListFrame.Active = true
ListFrame.Draggable = true

local ListCorner = Instance.new("UICorner")
ListCorner.CornerRadius = UDim.new(0, 12)
ListCorner.Parent = ListFrame

local ListStroke = Instance.new("UIStroke")
ListStroke.Thickness = 2
ListStroke.Parent = ListFrame
RainbowStroke(ListStroke)

local ListTitle = Instance.new("TextLabel")
ListTitle.Parent = ListFrame
ListTitle.BackgroundTransparency = 1
ListTitle.Size = UDim2.new(1, 0, 0, 30)
ListTitle.Font = Enum.Font.GothamBold
ListTitle.Text = "Selecciona Jugador"
ListTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
ListTitle.TextScaled = true

local ListCloseBtn = Instance.new("TextButton")
ListCloseBtn.Parent = ListFrame
ListCloseBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
ListCloseBtn.Position = UDim2.new(1, -25, 0, 5)
ListCloseBtn.Size = UDim2.new(0, 18, 0, 18)
ListCloseBtn.Font = Enum.Font.GothamBold
ListCloseBtn.Text = "×"
ListCloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ListCloseBtn.TextScaled = true
ListCloseBtn.BorderSizePixel = 0

local ListCloseCorner = Instance.new("UICorner")
ListCloseCorner.CornerRadius = UDim.new(0, 4)
ListCloseCorner.Parent = ListCloseBtn

local ListCloseStroke = Instance.new("UIStroke")
ListCloseStroke.Thickness = 1
ListCloseStroke.Parent = ListCloseBtn
RainbowStroke(ListCloseStroke)

local ScrollingFrame = Instance.new("ScrollingFrame")
ScrollingFrame.Parent = ListFrame
ScrollingFrame.BackgroundTransparency = 1
ScrollingFrame.Position = UDim2.new(0, 0, 0, 30)
ScrollingFrame.Size = UDim2.new(1, 0, 1, -30)
ScrollingFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
ScrollingFrame.ScrollBarThickness = 6

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Parent = ScrollingFrame
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 2)

-- Funciones Update
local function UpdateAimlockToggle()
    AimlockToggle.Text = AimlockEnabled and "Aimlock: ON" or "Aimlock: OFF"
    AimlockToggle.TextColor3 = AimlockEnabled and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(255, 100, 100)
    AimlockToggle.BackgroundColor3 = AimlockEnabled and Color3.fromRGB(30, 60, 30) or Color3.fromRGB(60, 30, 30)
end

local function UpdateAimlockFocusText()
    AimlockFocusBtn.Text = AimlockFocusPlayer and ("Focus: " .. AimlockFocusPlayer.Name) or "Aimlock Focus: Nearest"
end

local function UpdateESPAllToggle()
    ESPAllToggle.Text = ESPAllEnabled and "ESP All: ON" or "ESP All: OFF"
    ESPAllToggle.TextColor3 = ESPAllEnabled and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(255, 100, 100)
    ESPAllToggle.BackgroundColor3 = ESPAllEnabled and Color3.fromRGB(30, 60, 30) or Color3.fromRGB(60, 30, 30)
end

local function UpdateESPSelectedToggle()
    ESPSelectedToggle.Text = ESPSelectedEnabled and "ESP Selected: ON" or "ESP Selected: OFF"
    ESPSelectedToggle.TextColor3 = ESPSelectedEnabled and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(255, 100, 100)
    ESPSelectedToggle.BackgroundColor3 = ESPSelectedEnabled and Color3.fromRGB(30, 60, 30) or Color3.fromRGB(60, 30, 30)
end

local function GetClosestPlayer()
    local closest, shortest = nil, math.huge
    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then return nil end
    local myRoot = LocalPlayer.Character.HumanoidRootPart.Position
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Head") then
            local hum = p.Character:FindFirstChild("Humanoid")
            if hum and hum.Health > 0 then
                local dist = (myRoot - p.Character.HumanoidRootPart.Position).Magnitude
                if dist < shortest then
                    closest = p
                    shortest = dist
                end
            end
        end
    end
    return closest
end

-- Aimlock Loop
RunService.Heartbeat:Connect(function()
    if not AimlockEnabled then return end
    local target = AimlockFocusPlayer or GetClosestPlayer()
    if target and target.Character and target.Character:FindFirstChild("Head") then
        local headPos = target.Character.Head.Position + Vector3.new(0, 0.5, 0)
        Camera.CFrame = Camera.CFrame:Lerp(CFrame.lookAt(Camera.CFrame.Position, headPos), 0.15)
    end
end)

-- ESP Functions
local function CreateESP(player)
    if player == LocalPlayer or not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then return end

    local highlight = Instance.new("Highlight")
    highlight.FillColor = player.Team and player.TeamColor.Color or Color3.fromRGB(255, 0, 0)
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.FillTransparency = 0.6
    highlight.OutlineTransparency = 0.2
    highlight.Parent = player.Character

    local billboard = Instance.new("BillboardGui")
    billboard.Adornee = player.Character:FindFirstChild("Head") or player.Character.HumanoidRootPart
    billboard.Size = UDim2.new(0, 200, 0, 50)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = player.Character

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 0.5, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = player.Name
    nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLabel.TextScaled = true
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.Parent = billboard

    local distLabel = Instance.new("TextLabel")
    distLabel.Size = UDim2.new(1, 0, 0.5, 0)
    distLabel.Position = UDim2.new(0, 0, 0.5, 0)
    distLabel.BackgroundTransparency = 1
    distLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    distLabel.TextScaled = true
    distLabel.Font = Enum.Font.Gotham
    distLabel.Parent = billboard

    ESPHighlights[player] = highlight
    ESPBillboards[player] = billboard

    -- Update distancia
    spawn(function()
        while highlight.Parent do
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                local dist = (LocalPlayer.Character.HumanoidRootPart.Position - player.Character.HumanoidRootPart.Position).Magnitude
                distLabel.Text = math.floor(dist) .. " m"
            end
            task.wait(0.5)
        end
    end)
end

local function RemoveESP(player)
    if ESPHighlights[player] then
        ESPHighlights[player]:Destroy()
        ESPHighlights[player] = nil
    end
    if ESPBillboards[player] then
        ESPBillboards[player]:Destroy()
        ESPBillboards[player] = nil
    end
end

local function RefreshESP()
    for player, _ in pairs(ESPHighlights) do
        RemoveESP(player)
    end
    ESPHighlights = {}
    ESPBillboards = {}

    if ESPAllEnabled then
        for _, p in pairs(Players:GetPlayers()) do
            CreateESP(p)
        end
    elseif ESPSelectedEnabled then
        for _, p in pairs(SelectedESPPlayers) do
            CreateESP(p)
        end
    end
end

-- Populate List (para Aimlock Focus o ESP Selected)
local function PopulateList(isESP)
    for _, child in pairs(ScrollingFrame:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end

    local order = 1
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
            local btn = Instance.new("TextButton")
            btn.Parent = ScrollingFrame
            btn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
            btn.Size = UDim2.new(1, -10, 0, 30)
            btn.Font = Enum.Font.Gotham
            btn.Text = p.Name .. (isESP and (" [" .. (table.find(SelectedESPPlayers, p) and "✓" or "") .. "]") or "")
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            btn.TextScaled = true
            btn.BorderSizePixel = 0
            btn.LayoutOrder = order
            order = order + 1

            local btnCorner = Instance.new("UICorner")
            btnCorner.CornerRadius = UDim.new(0, 6)
            btnCorner.Parent = btn

            local btnStroke = Instance.new("UIStroke")
            btnStroke.Thickness = 1
            btnStroke.Parent = btn
            RainbowStroke(btnStroke)

            btn.MouseButton1Click:Connect(function()
                if isESP then
                    local index = table.find(SelectedESPPlayers, p)
                    if index then
                        table.remove(SelectedESPPlayers, index)
                    else
                        table.insert(SelectedESPPlayers, p)
                    end
                    btn.Text = p.Name .. " [" .. (index and "" or "✓") .. "]"
                    if ESPSelectedEnabled then RefreshESP() end
                else
                    AimlockFocusPlayer = p
                    UpdateAimlockFocusText()
                    ListFrame.Visible = false
                end
            end)
        end
    end
    ScrollingFrame.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y + 10)
end

-- Conexiones
AimlockToggle.MouseButton1Click:Connect(function()
    AimlockEnabled = not AimlockEnabled
    UpdateAimlockToggle()
end)

AimlockFocusBtn.MouseButton1Click:Connect(function()
    ListFrame.Visible = true
    ListTitle.Text = "Aimlock Focus"
    PopulateList(false)
end)

ESPAllToggle.MouseButton1Click:Connect(function()
    ESPAllEnabled = not ESPAllEnabled
    if ESPAllEnabled then ESPSelectedEnabled = false end
    UpdateESPAllToggle()
    UpdateESPSelectedToggle()
    RefreshESP()
end)

ESPSelectedToggle.MouseButton1Click:Connect(function()
    ESPSelectedEnabled = not ESPSelectedEnabled
    if ESPSelectedEnabled then ESPAllEnabled = false end
    UpdateESPAllToggle()
    UpdateESPSelectedToggle()
    if ESPSelectedEnabled then
        ListFrame.Visible = true
        ListTitle.Text = "ESP Selected"
        PopulateList(true)
    else
        RefreshESP()
    end
end)

-- Minimize / Maximize
MinimizeBtn.MouseButton1Click:Connect(function()
    IsMinimized = not IsMinimized
    local targetSize = IsMinimized and UDim2.new(0, 220, 0, 35) or UDim2.new(0, 220, 0, 220)
    TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = targetSize}):Play()
    MinimizeBtn.Text = IsMinimized and "+" or "-"
    ContentFrame.Visible = not IsMinimized
end)

-- Close Hub
CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

-- Close List
ListCloseBtn.MouseButton1Click:Connect(function()
    ListFrame.Visible = false
end)

-- Tecla INSERT para Aimlock
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.Insert then
        AimlockEnabled = not AimlockEnabled
        UpdateAimlockToggle()
    end
end)

-- FPS
local lastTime, frames = tick(), 0
RunService.RenderStepped:Connect(function()
    frames += 1
    if tick() - lastTime >= 1 then
        FPSLabel.Text = "FPS: " .. math.floor(frames)
        frames = 0
        lastTime = tick()
    end
end)

-- Ping
spawn(function()
    while true do
        task.wait(0.5)
        local ping = math.floor(LocalPlayer:GetNetworkPing() * 1000)
        PingLabel.Text = "Ping: " .. ping .. " ms"
        PingLabel.TextColor3 = ping < 50 and Color3.fromRGB(100,255,100) or (ping < 100 and Color3.fromRGB(255,255,100) or Color3.fromRGB(255,100,100))
    end
end)

-- Cleanup cuando jugadores salen/mueren
Players.PlayerRemoving:Connect(function(p)
    RemoveESP(p)
    if AimlockFocusPlayer == p then AimlockFocusPlayer = nil UpdateAimlockFocusText() end
    table.remove(SelectedESPPlayers, table.find(SelectedESPPlayers, p))
end)

-- Inicializar
UpdateAimlockToggle()
UpdateAimlockFocusText()
UpdateESPAllToggle()
