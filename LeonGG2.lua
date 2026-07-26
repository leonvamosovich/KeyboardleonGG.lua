1-- LeonPROGG Hub v2.1 (Fixed Teleports, Fixed Fly Direction, Adjustable Fly Speed)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local VirtualUser = game:GetService("VirtualUser")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

local flightSpeed = 50
local currentWalkSpeed = 32
local isFlying = false
local isSpeedEnabled = false
local isNoclipEnabled = false
local isAutofarmEnabled = false
local isAdminPassEnabled = false
local isMenuVisible = true

local bodyVelocity, bodyGyro
local noclipConnection

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "LeonPROGG_TabbedMenu"
screenGui.ResetOnSpawn = false

pcall(function()
    screenGui.Parent = CoreGui
end)
if not screenGui.Parent then
    screenGui.Parent = player:WaitForChild("PlayerGui")
end

-- Плавающая кнопка "LP"
local toggleButton = Instance.new("TextButton")
toggleButton.Name = "ToggleMenu"
toggleButton.Size = UDim2.new(0, 50, 0, 50)
toggleButton.Position = UDim2.new(0, 30, 0, 150)
toggleButton.BackgroundColor3 = Color3.fromRGB(10, 25, 45)
toggleButton.Text = "LP"
toggleButton.TextColor3 = Color3.fromRGB(0, 240, 255)
toggleButton.TextSize = 18
toggleButton.Font = Enum.Font.GothamBold
toggleButton.Active = true
toggleButton.Draggable = true
toggleButton.Parent = screenGui

Instance.new("UICorner", toggleButton).CornerRadius = UDim.new(1, 0)
local toggleStroke = Instance.new("UIStroke", toggleButton)
toggleStroke.Color = Color3.fromRGB(0, 240, 255)
toggleStroke.Thickness = 2

-- Главное окно меню
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 320, 0, 320)
mainFrame.Position = UDim2.new(0, 95, 0, 150)
mainFrame.BackgroundColor3 = Color3.fromRGB(12, 18, 30)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 10)
local mainStroke = Instance.new("UIStroke", mainFrame)
mainStroke.Color = Color3.fromRGB(0, 170, 255)
mainStroke.Thickness = 2

-- Заголовок
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 0, 35)
titleLabel.BackgroundColor3 = Color3.fromRGB(16, 28, 48)
titleLabel.Text = "⚡ LeonPROGG Hub ⚡"
titleLabel.TextColor3 = Color3.fromRGB(0, 240, 255)
titleLabel.TextSize = 15
titleLabel.Font = Enum.Font.GothamBold
titleLabel.Parent = mainFrame
Instance.new("UICorner", titleLabel).CornerRadius = UDim.new(0, 10)

-- Панель вкладок
local tabPlayer = Instance.new("TextButton")
tabPlayer.Size = UDim2.new(0, 95, 0, 30)
tabPlayer.Position = UDim2.new(0, 10, 0, 42)
tabPlayer.Text = "Player"
tabPlayer.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
tabPlayer.TextColor3 = Color3.fromRGB(255, 255, 255)
tabPlayer.TextSize = 13
tabPlayer.Font = Enum.Font.GothamBold
tabPlayer.Parent = mainFrame
Instance.new("UICorner", tabPlayer).CornerRadius = UDim.new(0, 6)

local tabTeleports = Instance.new("TextButton")
tabTeleports.Size = UDim2.new(0, 95, 0, 30)
tabTeleports.Position = UDim2.new(0, 112, 0, 42)
tabTeleports.Text = "Teleports"
tabTeleports.BackgroundColor3 = Color3.fromRGB(25, 38, 60)
tabTeleports.TextColor3 = Color3.fromRGB(180, 200, 220)
tabTeleports.TextSize = 13
tabTeleports.Font = Enum.Font.GothamBold
tabTeleports.Parent = mainFrame
Instance.new("UICorner", tabTeleports).CornerRadius = UDim.new(0, 6)

local tabSettings = Instance.new("TextButton")
tabSettings.Size = UDim2.new(0, 95, 0, 30)
tabSettings.Position = UDim2.new(0, 214, 0, 42)
tabSettings.Text = "Settings"
tabSettings.BackgroundColor3 = Color3.fromRGB(25, 38, 60)
tabSettings.TextColor3 = Color3.fromRGB(180, 200, 220)
tabSettings.TextSize = 13
tabSettings.Font = Enum.Font.GothamBold
tabSettings.Parent = mainFrame
Instance.new("UICorner", tabSettings).CornerRadius = UDim.new(0, 6)

-- Страницы
local pagePlayer = Instance.new("ScrollingFrame")
pagePlayer.Size = UDim2.new(1, -20, 1, -85)
pagePlayer.Position = UDim2.new(0, 10, 0, 78)
pagePlayer.BackgroundTransparency = 1
pagePlayer.CanvasSize = UDim2.new(0, 0, 0, 350)
pagePlayer.ScrollBarThickness = 4
pagePlayer.Visible = true
pagePlayer.Parent = mainFrame

local pageTeleports = Instance.new("ScrollingFrame")
pageTeleports.Size = UDim2.new(1, -20, 1, -85)
pageTeleports.Position = UDim2.new(0, 10, 0, 78)
pageTeleports.BackgroundTransparency = 1
pageTeleports.CanvasSize = UDim2.new(0, 0, 0, 320)
pageTeleports.ScrollBarThickness = 4
pageTeleports.Visible = false
pageTeleports.Parent = mainFrame

local pageSettings = Instance.new("ScrollingFrame")
pageSettings.Size = UDim2.new(1, -20, 1, -85)
pageSettings.Position = UDim2.new(0, 10, 0, 78)
pageSettings.BackgroundTransparency = 1
pageSettings.CanvasSize = UDim2.new(0, 0, 0, 220)
pageSettings.ScrollBarThickness = 4
pageSettings.Visible = false
pageSettings.Parent = mainFrame

local function switchTab(activeTab)
    pagePlayer.Visible = (activeTab == "Player")
    pageTeleports.Visible = (activeTab == "Teleports")
    pageSettings.Visible = (activeTab == "Settings")
    
    tabPlayer.BackgroundColor3 = (activeTab == "Player") and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(25, 38, 60)
    tabTeleports.BackgroundColor3 = (activeTab == "Teleports") and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(25, 38, 60)
    tabSettings.BackgroundColor3 = (activeTab == "Settings") and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(25, 38, 60)
end

tabPlayer.MouseButton1Click:Connect(function() switchTab("Player") end)
tabTeleports.MouseButton1Click:Connect(function() switchTab("Teleports") end)
tabSettings.MouseButton1Click:Connect(function() switchTab("Settings") end)

-- ==================== ВКЛАДКА PLAYER ====================
local flyButton = Instance.new("TextButton")
flyButton.Size = UDim2.new(1, 0, 0, 32)
flyButton.Position = UDim2.new(0, 0, 0, 5)
flyButton.Text = "Fly: OFF"
flyButton.BackgroundColor3 = Color3.fromRGB(22, 32, 52)
flyButton.TextColor3 = Color3.fromRGB(220, 240, 255)
flyButton.TextSize = 13
flyButton.Font = Enum.Font.GothamSemibold
flyButton.Parent = pagePlayer
Instance.new("UICorner", flyButton).CornerRadius = UDim.new(0, 6)

-- Регулировка скорости полета
local flyMinus = Instance.new("TextButton")
flyMinus.Size = UDim2.new(0.48, 0, 0, 26)
flyMinus.Position = UDim2.new(0, 0, 0, 42)
flyMinus.Text = "Fly Speed -"
flyMinus.BackgroundColor3 = Color3.fromRGB(30, 45, 70)
flyMinus.TextColor3 = Color3.fromRGB(255, 255, 255)
flyMinus.TextSize = 11
flyMinus.Font = Enum.Font.GothamSemibold
flyMinus.Parent = pagePlayer
Instance.new("UICorner", flyMinus).CornerRadius = UDim.new(0, 6)

local flyPlus = Instance.new("TextButton")
flyPlus.Size = UDim2.new(0.48, 0, 0, 26)
flyPlus.Position = UDim2.new(0.52, 0, 0, 42)
flyPlus.Text = "Fly Speed +"
flyPlus.BackgroundColor3 = Color3.fromRGB(30, 45, 70)
flyPlus.TextColor3 = Color3.fromRGB(255, 255, 255)
flyPlus.TextSize = 11
flyPlus.Font = Enum.Font.GothamSemibold
flyPlus.Parent = pagePlayer
Instance.new("UICorner", flyPlus).CornerRadius = UDim.new(0, 6)

local flySpeedInfo = Instance.new("TextLabel")
flySpeedInfo.Size = UDim2.new(1, 0, 0, 18)
flySpeedInfo.Position = UDim2.new(0, 0, 0, 72)
flySpeedInfo.BackgroundTransparency = 1
flySpeedInfo.Text = "Fly Speed: 50"
flySpeedInfo.TextColor3 = Color3.fromRGB(150, 200, 255)
flySpeedInfo.TextSize = 11
flySpeedInfo.Font = Enum.Font.Gotham
flySpeedInfo.Parent = pagePlayer

local speedButton = Instance.new("TextButton")
speedButton.Size = UDim2.new(1, 0, 0, 32)
speedButton.Position = UDim2.new(0, 0, 0, 94)
speedButton.Text = "Speedhack: OFF"
speedButton.BackgroundColor3 = Color3.fromRGB(22, 32, 52)
speedButton.TextColor3 = Color3.fromRGB(220, 240, 255)
speedButton.TextSize = 13
speedButton.Font = Enum.Font.GothamSemibold
speedButton.Parent = pagePlayer
Instance.new("UICorner", speedButton).CornerRadius = UDim.new(0, 6)

local speedMinus = Instance.new("TextButton")
speedMinus.Size = UDim2.new(0.48, 0, 0, 26)
speedMinus.Position = UDim2.new(0, 0, 0, 131)
speedMinus.Text = "WalkSpeed -"
speedMinus.BackgroundColor3 = Color3.fromRGB(30, 45, 70)
speedMinus.TextColor3 = Color3.fromRGB(255, 255, 255)
speedMinus.TextSize = 11
speedMinus.Font = Enum.Font.GothamSemibold
speedMinus.Parent = pagePlayer
Instance.new("UICorner", speedMinus).CornerRadius = UDim.new(0, 6)

local speedPlus = Instance.new("TextButton")
speedPlus.Size = UDim2.new(0.48, 0, 0, 26)
speedPlus.Position = UDim2.new(0.52, 0, 0, 131)
speedPlus.Text = "WalkSpeed +"
speedPlus.BackgroundColor3 = Color3.fromRGB(30, 45, 70)
speedPlus.TextColor3 = Color3.fromRGB(255, 255, 255)
speedPlus.TextSize = 11
speedPlus.Font = Enum.Font.GothamSemibold
speedPlus.Parent = pagePlayer
Instance.new("UICorner", speedPlus).CornerRadius = UDim.new(0, 6)

local speedInfo = Instance.new("TextLabel")
speedInfo.Size = UDim2.new(1, 0, 0, 18)
speedInfo.Position = UDim2.new(0, 0, 0, 161)
speedInfo.BackgroundTransparency = 1
speedInfo.Text = "WalkSpeed: 32"
speedInfo.TextColor3 = Color3.fromRGB(150, 200, 255)
speedInfo.TextSize = 11
speedInfo.Font = Enum.Font.Gotham
speedInfo.Parent = pagePlayer

local noclipButton = Instance.new("TextButton")
noclipButton.Size = UDim2.new(1, 0, 0, 32)
noclipButton.Position = UDim2.new(0, 0, 0, 183)
noclipButton.Text = "Noclip: OFF"
noclipButton.BackgroundColor3 = Color3.fromRGB(22, 32, 52)
noclipButton.TextColor3 = Color3.fromRGB(220, 240, 255)
noclipButton.TextSize = 13
noclipButton.Font = Enum.Font.GothamSemibold
noclipButton.Parent = pagePlayer
Instance.new("UICorner", noclipButton).CornerRadius = UDim.new(0, 6)

local autofarmButton = Instance.new("TextButton")
autofarmButton.Size = UDim2.new(1, 0, 0, 32)
autofarmButton.Position = UDim2.new(0, 0, 0, 220)
autofarmButton.Text = "Autofarm (Speed): OFF"
autofarmButton.BackgroundColor3 = Color3.fromRGB(22, 32, 52)
autofarmButton.TextColor3 = Color3.fromRGB(220, 240, 255)
autofarmButton.TextSize = 13
autofarmButton.Font = Enum.Font.GothamSemibold
autofarmButton.Parent = pagePlayer
Instance.new("UICorner", autofarmButton).CornerRadius = UDim.new(0, 6)

local adminPassButton = Instance.new("TextButton")
adminPassButton.Size = UDim2.new(1, 0, 0, 32)
adminPassButton.Position = UDim2.new(0, 0, 0, 257)
adminPassButton.Text = "Admin Passes (Free): OFF"
adminPassButton.BackgroundColor3 = Color3.fromRGB(22, 32, 52)
adminPassButton.TextColor3 = Color3.fromRGB(220, 240, 255)
adminPassButton.TextSize = 13
adminPassButton.Font = Enum.Font.GothamSemibold
adminPassButton.Parent = pagePlayer
Instance.new("UICorner", adminPassButton).CornerRadius = UDim.new(0, 6)

-- ==================== ВКЛАДКА TELEPORTS (Поиск этапов) ====================
local function createAutoTpButton(name, posY, keyword)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 35)
    btn.Position = UDim2.new(0, 0, 0, posY)
    btn.Text = "TP to " .. name
    btn.BackgroundColor3 = Color3.fromRGB(22, 32, 52)
    btn.TextColor3 = Color3.fromRGB(220, 240, 255)
    btn.TextSize = 13
    btn.Font = Enum.Font.GothamSemibold
    btn.Parent = pageTeleports
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    
    btn.MouseButton1Click:Connect(function()
        local found = false
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj.Name:lower():find(keyword) then
                local targetPart = nil
                if obj:IsA("BasePart") then
                    targetPart = obj
                elseif obj:IsA("Model") and obj.PrimaryPart then
                    targetPart = obj.PrimaryPart
                else
                    for _, child in ipairs(obj:GetChildren()) do
                        if child:IsA("BasePart") then
                            targetPart = child
                            break
                        end
                    end
                end
                
                if targetPart and rootPart then
                    -- Безопасный телепорт чуть выше объекта, чтобы не кидало под карту
                    rootPart.CFrame = targetPart.CFrame + Vector3.new(0, 5, 0)
                    found = true
                    break
                end
            end
        end
        if not found and rootPart then
            -- Запасной вариант движения вперед по трассе если имя не найдено
            rootPart.CFrame = rootPart.CFrame + (rootPart.CFrame.LookVector * 100)
        end
    end)
end

createAutoTpButton("Stage 1 / Start", 5, "stage1")
createAutoTpButton("Stage 2", 45, "stage2")
createAutoTpButton("Stage 3", 85, "stage3")
createAutoTpButton("Stage 4", 125, "stage4")
createAutoTpButton("Stage 5", 165, "stage5")
createAutoTpButton("Stage 6", 205, "stage6")
createAutoTpButton("End / Winner", 245, "win")

-- ==================== ВКЛАДКА SETTINGS ====================
local uninjectButton = Instance.new("TextButton")
uninjectButton.Size = UDim2.new(1, 0, 0, 35)
uninjectButton.Position = UDim2.new(0, 0, 0, 5)
uninjectButton.Text = "Unload / Close Menu"
uninjectButton.BackgroundColor3 = Color3.fromRGB(80, 20, 30)
uninjectButton.TextColor3 = Color3.fromRGB(255, 200, 200)
uninjectButton.TextSize = 13
uninjectButton.Font = Enum.Font.GothamSemibold
uninjectButton.Parent = pageSettings
Instance.new("UICorner", uninjectButton).CornerRadius = UDim.new(0, 6)

uninjectButton.MouseButton1Click:Connect(function()
    screenGui:Destroy()
end)

local creditLabel = Instance.new("TextLabel")
creditLabel.Size = UDim2.new(1, 0, 0, 40)
creditLabel.Position = UDim2.new(0, 0, 0, 50)
creditLabel.BackgroundTransparency = 1
creditLabel.Text = "LeonPROGG Hub v2.1\nFixed Fly & Safe Teleports"
creditLabel.TextColor3 = Color3.fromRGB(150, 170, 200)
creditLabel.TextSize = 12
creditLabel.Font = Enum.Font.Gotham
creditLabel.Parent = pageSettings

-- ==================== ЛОГИКА ФУНКЦИЙ ====================

toggleButton.MouseButton1Click:Connect(function()
    isMenuVisible = not isMenuVisible
    mainFrame.Visible = isMenuVisible
end)

-- Исправленный Флай (исправлено направление вперед/назад)
flyButton.MouseButton1Click:Connect(function()
    isFlying = not isFlying
    if isFlying then
        flyButton.Text = "Fly: ON"
        flyButton.BackgroundColor3 = Color3.fromRGB(0, 100, 150)
        bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.Velocity = Vector3.new(0, 0, 0)
        bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bodyVelocity.Parent = rootPart
        bodyGyro = Instance.new("BodyGyro")
        bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
        bodyGyro.CFrame = rootPart.CFrame
        bodyGyro.Parent = rootPart
        humanoid.PlatformStand = true
    else
        flyButton.Text = "Fly: OFF"
        flyButton.BackgroundColor3 = Color3.fromRGB(22, 32, 52)
        if bodyVelocity then bodyVelocity:Destroy() end
        if bodyGyro then bodyGyro:Destroy() end
        humanoid.PlatformStand = false
    end
end)

flyMinus.MouseButton1Click:Connect(function()
    if flightSpeed > 10 then
        flightSpeed = flightSpeed - 10
        flySpeedInfo.Text = "Fly Speed: " .. flightSpeed
    end
end)

flyPlus.MouseButton1Click:Connect(function()
    flightSpeed = flightSpeed + 10
    flySpeedInfo.Text = "Fly Speed: " .. flightSpeed
end)

speedButton.MouseButton1Click:Connect(function()
    isSpeedEnabled = not isSpeedEnabled
    if isSpeedEnabled then
        speedButton.Text = "Speed: ON"
        speedButton.BackgroundColor3 = Color3.fromRGB(0, 100, 150)
        humanoid.WalkSpeed = currentWalkSpeed
    else
        speedButton.Text = "Speed: OFF"
        speedButton.BackgroundColor3 = Color3.fromRGB(22, 32, 52)
        humanoid.WalkSpeed = 16
    end
end)

speedMinus.MouseButton1Click:Connect(function()
    if currentWalkSpeed > 4 then
        currentWalkSpeed = currentWalkSpeed - 4
        if isSpeedEnabled then humanoid.WalkSpeed = currentWalkSpeed end
        speedInfo.Text = "WalkSpeed: " .. currentWalkSpeed
    end
end)

speedPlus.MouseButton1Click:Connect(function()
    currentWalkSpeed = currentWalkSpeed + 4
    if isSpeedEnabled then humanoid.WalkSpeed = currentWalkSpeed end
    speedInfo.Text = "WalkSpeed: " .. currentWalkSpeed
end)

noclipButton.MouseButton1Click:Connect(function()
    isNoclipEnabled = not isNoclipEnabled
    if isNoclipEnabled then
        noclipButton.Text = "Noclip: ON"
        noclipButton.BackgroundColor3 = Color3.fromRGB(0, 100, 150)
        noclipConnection = RunService.Stepped:Connect(function()
            if character then
                for _, part in ipairs(character:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then
                        part.CanCollide = false
                    end
                end
            end
        end)
    else
        noclipButton.Text = "Noclip: OFF"
        noclipButton.BackgroundColor3 = Color3.fromRGB(22, 32, 52)
        if noclipConnection then
            noclipConnection:Disconnect()
            noclipConnection = nil
        end
    end
end)

autofarmButton.MouseButton1Click:Connect(function()
    isAutofarmEnabled = not isAutofarmEnabled
    if isAutofarmEnabled then
        autofarmButton.Text = "Autofarm (Speed): ON"
        autofarmButton.BackgroundColor3 = Color3.fromRGB(0, 100, 150)
    else
        autofarmButton.Text = "Autofarm (Speed): OFF"
        autofarmButton.BackgroundColor3 = Color3.fromRGB(22, 32, 52)
    end
end)

adminPassButton.MouseButton1Click:Connect(function()
    isAdminPassEnabled = not isAdminPassEnabled
    if isAdminPassEnabled then
        adminPassButton.Text = "Admin Passes (Free): ON"
        adminPassButton.BackgroundColor3 = Color3.fromRGB(0, 100, 150)
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj.Name:lower():find("admin") or obj.Name:lower():find("vip") then
                if obj:IsA("BasePart") then
                    obj.CanCollide = false
                    obj.Transparency = 0.8
                end
            end
        end
    else
        adminPassButton.Text = "Admin Passes (Free): OFF"
        adminPassButton.BackgroundColor3 = Color3.fromRGB(22, 32, 52)
    end
end)

RunService.RenderStepped:Connect(function()
    -- Исправленная логика полета (инвертирован вектор движения на минус, чтобы вперед было вперед)
    if isFlying and bodyVelocity and bodyGyro then
        local camera = workspace.CurrentCamera
        bodyGyro.CFrame = camera.CFrame
        local moveDir = humanoid.MoveDirection
        if moveDir.Magnitude > 0 then
            bodyVelocity.Velocity = camera.CFrame:VectorToWorldSpace(Vector3.new(moveDir.X, 0, -moveDir.Z)) * flightSpeed
        else
            bodyVelocity.Velocity = Vector3.new(0, 0, 0)
        end
    end
    
    if isAutofarmEnabled then
        pcall(function()
            VirtualUser:Button1Down(Vector2.new(500, 500))
            task.wait(0.05)
            VirtualUser:Button1Up(Vector2.new(500, 500))
        end)
    end
end)

player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = newChar:WaitForChild("Humanoid")
    rootPart = newChar:WaitForChild("HumanoidRootPart")
    isFlying = false
    isSpeedEnabled = false
    isNoclipEnabled = false
    if noclipConnection then noclipConnection:Disconnect() end
    flyButton.Text = "Fly: OFF"
    flyButton.BackgroundColor3 = Color3.fromRGB(22, 32, 52)
    speedButton.Text = "Speed: OFF"
    speedButton.BackgroundColor3 = Color3.fromRGB(22, 32, 52)
    noclipButton.Text = "Noclip: OFF"
    noclipButton.BackgroundColor3 = Color3.fromRGB(22, 32, 52)
end)
