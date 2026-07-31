-- ============================================
-- 🔥 МЕНЮ ДЛЯ ТЕЛЕФОНА + ESP
-- Нажми на кружок МЕНЮ в правом нижнем углу
-- ============================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Workspace = game:GetService("Workspace")

-- ===== НАСТРОЙКИ =====
local Settings = {
    ESP_KILLER = true,      
    ESP_SURVIVOR = true,    
    Wallhack = true,        
    NameTags = true,        
    HealthBar = false,      
    Fly = false,            
}

local MenuOpen = false
local Flying = false
local FlySpeed = 30

-- ===== FLY =====
local BodyVelocity = nil
local BodyGyro = nil

local function ToggleFly()
    Flying = not Flying
    Settings.Fly = Flying
    
    local char = LocalPlayer.Character
    if not char then return end
    
    local humanoid = char:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    if Flying then
        humanoid.PlatformStand = true
        humanoid.AutoRotate = false
        
        BodyVelocity = Instance.new("BodyVelocity")
        BodyVelocity.Velocity = Vector3.new(0, 0, 0)
        BodyVelocity.MaxForce = Vector3.new(4000, 4000, 4000)
        BodyVelocity.Parent = char:FindFirstChild("HumanoidRootPart")
        
        BodyGyro = Instance.new("BodyGyro")
        BodyGyro.MaxTorque = Vector3.new(4000, 4000, 4000)
        BodyGyro.Parent = char:FindFirstChild("HumanoidRootPart")
        
        local function onTouch(input)
            if input.UserInputType == Enum.UserInputType.Touch then
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if not hrp or not Flying then return end
                local cam = Workspace.CurrentCamera
                local direction = cam.CFrame.LookVector * Vector3.new(1, 0, 1)
                direction = direction.Unit * FlySpeed
                BodyVelocity.Velocity = direction
            end
        end
        
        UserInputService.InputBegan:Connect(onTouch)
    else
        humanoid.PlatformStand = false
        humanoid.AutoRotate = true
        if BodyVelocity then BodyVelocity:Destroy() end
        if BodyGyro then BodyGyro:Destroy() end
        BodyVelocity = nil
        BodyGyro = nil
    end
end

-- ===== GUI =====
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = LocalPlayer.PlayerGui
ScreenGui.ResetOnSpawn = false

-- ===== КНОПКА МЕНЮ (круглая) =====
local MenuBtn = Instance.new("ImageButton")
MenuBtn.Size = UDim2.new(0, 75, 0, 75)
MenuBtn.Position = UDim2.new(0.87, -40, 0.88, -40)
MenuBtn.BackgroundColor3 = Color3.fromRGB(120, 70, 255)
MenuBtn.BackgroundTransparency = 0.1
MenuBtn.BorderSizePixel = 3
MenuBtn.BorderColor3 = Color3.fromRGB(255, 255, 255)
MenuBtn.Image = "rbxassetid://6023420154"
MenuBtn.ImageColor3 = Color3.fromRGB(255, 255, 255)
MenuBtn.Parent = ScreenGui

local BtnText = Instance.new("TextLabel")
BtnText.Size = UDim2.new(1, 0, 0.5, 0)
BtnText.Position = UDim2.new(0, 0, 0.25, 0)
BtnText.BackgroundTransparency = 1
BtnText.Text = "МЕНЮ"
BtnText.TextColor3 = Color3.fromRGB(255, 255, 255)
BtnText.TextScaled = true
BtnText.Font = Enum.Font.GothamBold
BtnText.TextStrokeTransparency = 0.3
BtnText.Parent = MenuBtn

-- ===== САМО МЕНЮ =====
local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0.9, 0, 0.7, 0)
Frame.Position = UDim2.new(0.05, 0, 0.15, 0)
Frame.BackgroundColor3 = Color3.fromRGB(10, 10, 25)
Frame.BackgroundTransparency = 0.05
Frame.BorderSizePixel = 3
Frame.BorderColor3 = Color3.fromRGB(180, 100, 255)
Frame.Active = true
Frame.Draggable = true
Frame.Visible = false
Frame.Parent = ScreenGui

-- Заголовок
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 55)
Title.BackgroundColor3 = Color3.fromRGB(50, 20, 100)
Title.Text = "⚡ RB MENU"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.Parent = Frame

-- Функция создания кнопки
local function MakeBtn(text, y, key, color)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 45)
    btn.Position = UDim2.new(0.05, 0, y, 0)
    btn.BackgroundColor3 = Settings[key] and (color or Color3.fromRGB(0, 180, 0)) or Color3.fromRGB(180, 0, 0)
    btn.Text = (Settings[key] and "✅ " or "❌ ") .. text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextScaled = true
    btn.Font = Enum.Font.GothamBold
    btn.Parent = Frame
    btn.BorderSizePixel = 2
    
    btn.MouseButton1Click:Connect(function()
        Settings[key] = not Settings[key]
        btn.BackgroundColor3 = Settings[key] and (color or Color3.fromRGB(0, 180, 0)) or Color3.fromRGB(180, 0, 0)
        btn.Text = (Settings[key] and "✅ " or "❌ ") .. text
        
        if key == "Fly" then ToggleFly() end
        UpdateAllESP()
    end)
    
    return btn
end

-- Кнопки
MakeBtn("ESP на УБИЙЦ", 0.13, "ESP_KILLER", Color3.fromRGB(200, 40, 40))
MakeBtn("ESP на ВЫЖИВШИХ", 0.22, "ESP_SURVIVOR", Color3.fromRGB(40, 200, 40))
MakeBtn("Wallhack", 0.31, "Wallhack")
MakeBtn("NameTags", 0.40, "NameTags")
MakeBtn("HealthBar", 0.49, "HealthBar")
MakeBtn("FLY (Полёт)", 0.58, "Fly", Color3.fromRGB(255, 200, 0))

-- Кнопка ЗАКРЫТЬ
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0.4, 0, 0, 45)
CloseBtn.Position = UDim2.new(0.3, 0, 0.88, 0)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 30, 30)
CloseBtn.Text = "✕ ЗАКРЫТЬ"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.TextScaled = true
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = Frame

CloseBtn.MouseButton1Click:Connect(function()
    MenuOpen = false
    Frame.Visible = false
end)

-- Информация
local Info = Instance.new("TextLabel")
Info.Size = UDim2.new(0.9, 0, 0, 25)
Info.Position = UDim2.new(0.05, 0, 0.83, 0)
Info.BackgroundTransparency = 1
Info.Text = "👥 Игроков: 0"
Info.TextColor3 = Color3.fromRGB(200, 200, 200)
Info.TextScaled = true
Info.Font = Enum.Font.Gotham
Info.Parent = Frame

-- ===== ОТКРЫТИЕ МЕНЮ =====
MenuBtn.MouseButton1Click:Connect(function()
    MenuOpen = not MenuOpen
    Frame.Visible = MenuOpen
end)

-- ===== ОПРЕДЕЛЕНИЕ УБИЙЦЫ =====
local function IsKiller(player)
    if player == LocalPlayer then return false end
    
    local n = string.lower(player.Name .. " " .. (player.DisplayName or ""))
    if string.find(n, "killer") or string.find(n, "murder") or 
       string.find(n, "убийц") or string.find(n, "маньяк") then
        return true
    end
    
    if player.Team then
        local t = string.lower(player.Team.Name)
        if string.find(t, "killer") or string.find(t, "murder") or 
           string.find(t, "убийц") then
            return true
        end
    end
    
    if player:FindFirstChild("Killer") or player:FindFirstChild("IsKiller") then
        return true
    end
    
    local char = player.Character
    if char then
        for _, child in pairs(char:GetChildren()) do
            if child:IsA("Tool") then
                local name = string.lower(child.Name)
                if string.find(name, "knife") or string.find(name, "sword") or 
                   string.find(name, "gun") or string.find(name, "weapon") or
                   string.find(name, "нож") or string.find(name, "меч") then
                    return true
                end
            end
        end
    end
    
    return false
end

-- ===== ESP =====
local ESPObjects = {}

local function CreateESP(player)
    if player == LocalPlayer then return end
    if ESPObjects[player] then 
        ESPObjects[player]:Destroy()
        ESPObjects[player] = nil
    end
    
    local char = player.Character
    if not char then return end
    
    local isKiller = IsKiller(player)
    local color, enabled
    
    if isKiller and Settings.ESP_KILLER then
        color = Color3.fromRGB(255, 0, 0)
        enabled = true
    elseif not isKiller and Settings.ESP_SURVIVOR then
        color = Color3.fromRGB(0, 255, 0)
        enabled = true
    else
        color = Color3.fromRGB(255, 255, 255)
        enabled = false
    end
    
    local highlight = Instance.new("Highlight")
    highlight.Parent = char
    highlight.FillColor = color
    highlight.FillTransparency = Settings.Wallhack and 0.3 or 0.7
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.DepthMode = Settings.Wallhack and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
    highlight.Enabled = enabled and (Settings.ESP_KILLER or Settings.ESP_SURVIVOR)
    
    local billboard = Instance.new("BillboardGui")
    billboard.Size = UDim2.new(0, 200, 0, 50)
    billboard.StudsOffset = Vector3.new(0, 2.5, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = char:FindFirstChild("Head") or char
    billboard.Enabled = Settings.NameTags and enabled
    
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 1, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = player.Name .. (isKiller and " 🔪" or " 🏃")
    nameLabel.TextColor3 = isKiller and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(50, 255, 50)
    nameLabel.TextScaled = true
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextStrokeTransparency = 0.3
    nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    nameLabel.Parent = billboard
    
    -- Полоска здоровья
    local healthBar = Instance.new("Frame")
    healthBar.Size = UDim2.new(1, 0, 0, 6)
    healthBar.Position = UDim2.new(0, 0, 1, 2)
    healthBar.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
    healthBar.BorderSizePixel = 0
    healthBar.Parent = billboard
    healthBar.Visible = Settings.HealthBar and enabled
    
    local healthBg = Instance.new("Frame")
    healthBg.Size = UDim2.new(1, 0, 0, 6)
    healthBg.Position = UDim2.new(0, 0, 1, 2)
    healthBg.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    healthBg.BorderSizePixel = 0
    healthBg.Parent = billboard
    healthBg.Visible = Settings.HealthBar and enabled
    
    ESPObjects[player] = {
        Highlight = highlight,
        Billboard = billboard,
        NameLabel = nameLabel,
        HealthBar = healthBar,
        HealthBg = healthBg,
        IsKiller = isKiller,
        Enabled = enabled
    }
    
    -- Обновление здоровья
    RunService.Heartbeat:Connect(function()
        if not ESPObjects[player] then return end
        if Settings.HealthBar and enabled and char:FindFirstChild("Humanoid") then
            local hp = char.Humanoid.Health / char.Humanoid.MaxHealth
            healthBar.Size = UDim2.new(hp, 0, 0, 6)
            healthBar.BackgroundColor3 = hp > 0.5 and Color3.fromRGB(0, 200, 0) or 
                                         hp > 0.25 and Color3.fromRGB(200, 200, 0) or 
                                         Color3.fromRGB(200, 0, 0)
            healthBar.Visible = true
            healthBg.Visible = true
        else
            healthBar.Visible = false
            healthBg.Visible = false
        end
    end)
end

local function UpdateESPColor(player)
    local data = ESPObjects[player]
    if not data then return end
    
    local isKiller = IsKiller(player)
    data.IsKiller = isKiller
    
    local enabled, color
    
    if isKiller and Settings.ESP_KILLER then
        color = Color3.fromRGB(255, 0, 0)
        enabled = true
    elseif not isKiller and Settings.ESP_SURVIVOR then
        color = Color3.fromRGB(0, 255, 0)
        enabled = true
    else
        color = Color3.fromRGB(255, 255, 255)
        enabled = false
    end
    
    data.Enabled = enabled
    data.Highlight.FillColor = color
    data.Highlight.DepthMode = Settings.Wallhack and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
    data.Highlight.Enabled = enabled and (Settings.ESP_KILLER or Settings.ESP_SURVIVOR)
    data.Billboard.Enabled = Settings.NameTags and enabled
    data.HealthBar.Visible = Settings.HealthBar and enabled
    data.HealthBg.Visible = Settings.HealthBar and enabled
    data.NameLabel.TextColor3 = isKiller and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(50, 255, 50)
    data.NameLabel.Text = player.Name .. (isKiller and " 🔪" or " 🏃")
end

local function UpdateAllESP()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            if ESPObjects[player] then
                UpdateESPColor(player)
            else
                CreateESP(player)
            end
        end
    end
end

local function CleanupESP(player)
    if ESPObjects[player] then
        ESPObjects[player].Highlight:Destroy()
        ESPObjects[player].Billboard:Destroy()
        ESPObjects[player] = nil
    end
end

-- События
Players.PlayerRemoving:Connect(CleanupESP)

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        task.wait(0.5)
        CleanupESP(player)
        CreateESP(player)
    end)
    task.wait(0.5)
    CreateESP(player)
end)

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            CleanupESP(player)
            CreateESP(player)
        end
    end
end)

-- Обновление
RunService.Heartbeat:Connect(function()
    UpdateAllESP()
    local count = #Players:GetPlayers() - 1
    Info.Text = "👥 Игроков: " .. count
end)

-- Запуск
task.wait(1)
for _, player in pairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        CreateESP(player)
    end
end

-- Уведомление
game:GetService("StarterGui"):SetCore("SendNotification", {
    Title = "✅ RB MENU",
    Text = "Нажми на кружок МЕНЮ в правом нижнем углу",
    Duration = 4
})

print("✅ RB MENU загружен! Нажми на кнопку МЕНЮ")
