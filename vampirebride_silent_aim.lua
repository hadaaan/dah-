-- VampireBride Silent Aim
-- Based on Silent Lock Script with custom GUI

-- Anti-kick for Da Hood
loadstring(game:HttpGet('https://raw.githubusercontent.com/SUUUUUS00000/MEGGD-Anti-kick/refs/heads/main/MEGGD%20Best%20Anti-kick.lua'))()

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Camera = workspace.CurrentCamera

-- ==========================================
-- SETTINGS
-- ==========================================
local Settings = {
    LockKey = "Q",
    PredictionX = 0.12,
    PredictionY = 0.12,
    HighlightColor = Color3.fromRGB(138, 43, 226),
    HighlightThickness = 2,
    FOV = 100,
    SilentFOV = 50,
    HitPart = "HumanoidRootPart",
    TeamCheck = false,
    VisibleCheck = false,
}

-- ==========================================
-- STATE
-- ==========================================
local LockedTarget = nil
local LockActive = false
local HighlightInstances = {}
local IsDragging = false
local DragStart = nil
local DragStartPosition = nil

-- ==========================================
-- GUI SETUP
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "VampireBrideSilentAim"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game:GetService("CoreGui")

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 380, 0, 450)
mainFrame.Position = UDim2.new(0.5, -190, 0.5, -225)
mainFrame.BackgroundColor3 = Color3.fromRGB(15, 10, 25)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = ScreenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(100, 50, 150)
mainStroke.Thickness = 2
mainStroke.Parent = mainFrame

local titleFrame = Instance.new("Frame")
titleFrame.Name = "TitleFrame"
titleFrame.Size = UDim2.new(1, 0, 0, 40)
titleFrame.BackgroundColor3 = Color3.fromRGB(25, 15, 45)
titleFrame.BorderSizePixel = 0
titleFrame.Parent = mainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 12)
titleCorner.Parent = titleFrame

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -20, 0, 30)
titleLabel.Position = UDim2.new(0, 10, 0, 5)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "VampireBride silent aim"
titleLabel.TextColor3 = Color3.fromRGB(180, 100, 220)
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 18
titleLabel.Parent = titleFrame

local statusIndicator = Instance.new("Frame")
statusIndicator.Name = "StatusIndicator"
statusIndicator.Size = UDim2.new(0, 14, 0, 14)
statusIndicator.Position = UDim2.new(1, -25, 0.5, -7)
statusIndicator.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
statusIndicator.BorderSizePixel = 0
statusIndicator.Parent = titleFrame

local statusCorner = Instance.new("UICorner")
statusCorner.CornerRadius = UDim.new(0, 7)
statusCorner.Parent = statusIndicator

local tabFrame = Instance.new("Frame")
tabFrame.Name = "TabFrame"
tabFrame.Size = UDim2.new(1, -20, 0, 35)
tabFrame.Position = UDim2.new(0, 10, 0, 45)
tabFrame.BackgroundTransparency = 1
tabFrame.Parent = mainFrame

local tabs = {"Silent Aim", "Prediction", "Settings"}
local currentTab = "Silent Aim"

local function createTabButton(name, xPos)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 110, 0, 30)
    btn.Position = UDim2.new(0, xPos, 0, 0)
    btn.BackgroundColor3 = Color3.fromRGB(35, 20, 55)
    btn.TextColor3 = Color3.fromRGB(200, 150, 230)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 13
    btn.Text = name
    btn.BorderSizePixel = 0
    btn.Parent = tabFrame

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = btn

    return btn
end

local silentAimTab = createTabButton("Silent Aim", 0)
local predictionTab = createTabButton("Prediction", 120)
local settingsTab = createTabButton("Settings", 240)

local contentFrame = Instance.new("Frame")
contentFrame.Name = "ContentFrame"
contentFrame.Size = UDim2.new(1, -20, 0, 365)
contentFrame.Position = UDim2.new(0, 10, 0, 85)
contentFrame.BackgroundColor3 = Color3.fromRGB(20, 12, 35)
contentFrame.BorderSizePixel = 0
contentFrame.Parent = mainFrame

local contentCorner = Instance.new("UICorner")
contentCorner.CornerRadius = UDim.new(0, 10)
contentCorner.Parent = contentFrame

local silentAimContent = Instance.new("ScrollingFrame")
silentAimContent.Name = "SilentAimContent"
silentAimContent.Size = UDim2.new(1, -10, 1, -10)
silentAimContent.Position = UDim2.new(0, 5, 0, 5)
silentAimContent.BackgroundTransparency = 1
silentAimContent.ScrollBarThickness = 4
silentAimContent.ScrollBarImageColor3 = Color3.fromRGB(100, 50, 150)
silentAimContent.Parent = contentFrame

local predictionContent = Instance.new("ScrollingFrame")
predictionContent.Name = "PredictionContent"
predictionContent.Size = UDim2.new(1, -10, 1, -10)
predictionContent.Position = UDim2.new(0, 5, 0, 5)
predictionContent.BackgroundTransparency = 1
predictionContent.ScrollBarThickness = 4
predictionContent.ScrollBarImageColor3 = Color3.fromRGB(100, 50, 150)
predictionContent.Visible = false
predictionContent.Parent = contentFrame

local settingsContent = Instance.new("ScrollingFrame")
settingsContent.Name = "SettingsContent"
settingsContent.Size = UDim2.new(1, -10, 1, -10)
settingsContent.Position = UDim2.new(0, 5, 0, 5)
settingsContent.BackgroundTransparency = 1
settingsContent.ScrollBarThickness = 4
settingsContent.ScrollBarImageColor3 = Color3.fromRGB(100, 50, 150)
settingsContent.Visible = false
settingsContent.Parent = contentFrame

local function updateTabs()
    silentAimTab.BackgroundColor3 = currentTab == "Silent Aim" and Color3.fromRGB(100, 50, 150) or Color3.fromRGB(35, 20, 55)
    predictionTab.BackgroundColor3 = currentTab == "Prediction" and Color3.fromRGB(100, 50, 150) or Color3.fromRGB(35, 20, 55)
    settingsTab.BackgroundColor3 = currentTab == "Settings" and Color3.fromRGB(100, 50, 150) or Color3.fromRGB(35, 20, 55)

    silentAimContent.Visible = currentTab == "Silent Aim"
    predictionContent.Visible = currentTab == "Prediction"
    settingsContent.Visible = currentTab == "Settings"
end

silentAimTab.MouseButton1Click:Connect(function()
    currentTab = "Silent Aim"
    updateTabs()
end)

predictionTab.MouseButton1Click:Connect(function()
    currentTab = "Prediction"
    updateTabs()
end)

settingsTab.MouseButton1Click:Connect(function()
    currentTab = "Settings"
    updateTabs()
end)

-- Target Display
local targetFrame = Instance.new("Frame")
targetFrame.Size = UDim2.new(1, -10, 0, 50)
targetFrame.Position = UDim2.new(0, 5, 0, 10)
targetFrame.BackgroundColor3 = Color3.fromRGB(35, 20, 55)
targetFrame.BorderSizePixel = 0
targetFrame.Parent = silentAimContent

local targetCorner = Instance.new("UICorner")
targetCorner.CornerRadius = UDim.new(0, 8)
targetCorner.Parent = targetFrame

local targetLabel = Instance.new("TextLabel")
targetLabel.Size = UDim2.new(1, -20, 1, 0)
targetLabel.Position = UDim2.new(0, 10, 0, 0)
targetLabel.BackgroundTransparency = 1
targetLabel.Text = "Target: None"
targetLabel.TextColor3 = Color3.fromRGB(220, 200, 240)
targetLabel.Font = Enum.Font.GothamBold
targetLabel.TextSize = 15
targetLabel.TextXAlignment = Enum.TextXAlignment.Left
targetLabel.Parent = targetFrame

local function createCheckbox(label, yPos, configKey, parent)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -10, 0, 30)
    frame.Position = UDim2.new(0, 5, 0, yPos)
    frame.BackgroundTransparency = 1
    frame.Parent = parent

    local checkbox = Instance.new("TextButton")
    checkbox.Size = UDim2.new(0, 24, 0, 24)
    checkbox.Position = UDim2.new(0, 0, 0, 3)
    checkbox.BackgroundColor3 = Settings[configKey] and Color3.fromRGB(100, 50, 150) or Color3.fromRGB(40, 25, 60)
    checkbox.Text = ""
    checkbox.BorderSizePixel = 0
    checkbox.Parent = frame

    local checkCorner = Instance.new("UICorner")
    checkCorner.CornerRadius = UDim.new(0, 6)
    checkCorner.Parent = checkbox

    local textLabel = Instance.new("TextLabel")
    textLabel.Size = UDim2.new(1, -35, 1, 0)
    textLabel.Position = UDim2.new(0, 30, 0, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.Text = label
    textLabel.TextColor3 = Color3.fromRGB(220, 200, 240)
    textLabel.TextXAlignment = Enum.TextXAlignment.Left
    textLabel.Font = Enum.Font.Gotham
    textLabel.TextSize = 14
    textLabel.Parent = frame

    checkbox.MouseButton1Click:Connect(function()
        Settings[configKey] = not Settings[configKey]
        checkbox.BackgroundColor3 = Settings[configKey] and Color3.fromRGB(100, 50, 150) or Color3.fromRGB(40, 25, 60)
    end)

    return checkbox
end

local function createSlider(label, yPos, minVal, maxVal, defaultVal, configKey, parent)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -10, 0, 45)
    frame.Position = UDim2.new(0, 5, 0, yPos)
    frame.BackgroundTransparency = 1
    frame.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 18)
    label.Position = UDim2.new(0, 0, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = label .. ": " .. string.format("%.3f", defaultVal)
    label.TextColor3 = Color3.fromRGB(220, 200, 240)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.Parent = frame

    local sliderBg = Instance.new("TextButton")
    sliderBg.Name = "SliderBg"
    sliderBg.Size = UDim2.new(1, 0, 0, 8)
    sliderBg.Position = UDim2.new(0, 0, 0, 25)
    sliderBg.BackgroundColor3 = Color3.fromRGB(40, 25, 60)
    sliderBg.BorderSizePixel = 0
    sliderBg.Text = ""
    sliderBg.AutoButtonColor = false
    sliderBg.Parent = frame

    local bgCorner = Instance.new("UICorner")
    bgCorner.CornerRadius = UDim.new(0, 4)
    bgCorner.Parent = sliderBg

    local sliderFill = Instance.new("Frame")
    sliderFill.Name = "SliderFill"
    sliderFill.Size = UDim2.new((defaultVal - minVal) / (maxVal - minVal), 0, 1, 0)
    sliderFill.BackgroundColor3 = Color3.fromRGB(100, 50, 150)
    sliderFill.BorderSizePixel = 0
    sliderFill.Parent = sliderBg

    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(0, 4)
    fillCorner.Parent = sliderFill

    local sliderHandle = Instance.new("Frame")
    sliderHandle.Name = "SliderHandle"
    sliderHandle.Size = UDim2.new(0, 16, 0, 16)
    sliderHandle.Position = UDim2.new((defaultVal - minVal) / (maxVal - minVal), -8, 0.5, -8)
    sliderHandle.BackgroundColor3 = Color3.fromRGB(180, 100, 220)
    sliderHandle.BorderSizePixel = 0
    sliderHandle.Parent = sliderBg

    local handleCorner = Instance.new("UICorner")
    handleCorner.CornerRadius = UDim.new(0, 8)
    handleCorner.Parent = sliderHandle

    local isDragging = false
    local inputConnection = nil

    local function updateSlider()
        local mousePos = UserInputService:GetMouseLocation()
        local relativeX = math.clamp((mousePos.X - sliderBg.AbsolutePosition.X) / sliderBg.AbsoluteSize.X, 0, 1)
        local value = minVal + (maxVal - minVal) * relativeX

        sliderFill.Size = UDim2.new(relativeX, 0, 1, 0)
        sliderHandle.Position = UDim2.new(relativeX, -8, 0.5, -8)
        label.Text = label .. ": " .. string.format("%.3f", value)
        Settings[configKey] = value
    end

    sliderBg.MouseButton1Down:Connect(function()
        isDragging = true
        updateSlider()
        inputConnection = UserInputService.InputChanged:Connect(function(input)
            if isDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                updateSlider()
            end
        end)
    end)

    sliderBg.MouseButton1Up:Connect(function()
        isDragging = false
        if inputConnection then
            inputConnection:Disconnect()
            inputConnection = nil
        end
    end)

    return sliderBg
end

local function createDropdown(label, yPos, options, defaultOption, configKey, parent)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -10, 0, 35)
    frame.Position = UDim2.new(0, 5, 0, yPos)
    frame.BackgroundTransparency = 1
    frame.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, 100, 1, 0)
    label.Position = UDim2.new(0, 0, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = label
    label.TextColor3 = Color3.fromRGB(220, 200, 240)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.Parent = frame

    local dropdown = Instance.new("TextButton")
    dropdown.Size = UDim2.new(1, -110, 0, 28)
    dropdown.Position = UDim2.new(0, 105, 0, 3)
    dropdown.BackgroundColor3 = Color3.fromRGB(40, 25, 60)
    dropdown.TextColor3 = Color3.fromRGB(200, 150, 230)
    dropdown.Font = Enum.Font.Gotham
    dropdown.TextSize = 13
    dropdown.Text = defaultOption
    dropdown.BorderSizePixel = 0
    dropdown.Parent = frame

    local dropCorner = Instance.new("UICorner")
    dropCorner.CornerRadius = UDim.new(0, 6)
    dropCorner.Parent = dropdown

    dropdown.MouseButton1Click:Connect(function()
        local currentIndex = table.find(options, Settings[configKey]) or 1
        local nextIndex = currentIndex + 1
        if nextIndex > #options then
            nextIndex = 1
        end
        Settings[configKey] = options[nextIndex]
        dropdown.Text = Settings[configKey]
    end)

    return dropdown
end

local function createButton(label, yPos, callback, parent)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 35)
    btn.Position = UDim2.new(0, 5, 0, yPos)
    btn.BackgroundColor3 = Color3.fromRGB(180, 60, 80)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 14
    btn.Text = label
    btn.BorderSizePixel = 0
    btn.Parent = parent

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 8)
    btnCorner.Parent = btn

    btn.MouseButton1Click:Connect(callback)

    return btn
end

local hitParts = {"Head", "HumanoidRootPart", "UpperTorso", "LowerTorso"}

createCheckbox("Team Check", 70, "TeamCheck", silentAimContent)
createCheckbox("Visible Check", 110, "VisibleCheck", silentAimContent)
createDropdown("Hit Part", 150, hitParts, Settings.HitPart, "HitPart", silentAimContent)
createButton("Unlock Target", 195, function()
    if LockActive then
        lockTarget()
    end
end, silentAimContent)

createSlider("Prediction X", 10, 0, 0.5, Settings.PredictionX, "PredictionX", predictionContent)
createSlider("Prediction Y", 65, 0, 0.5, Settings.PredictionY, "PredictionY", predictionContent)

local function createBindBox(label, yPos, parent)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -10, 0, 35)
    frame.Position = UDim2.new(0, 5, 0, yPos)
    frame.BackgroundTransparency = 1
    frame.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, 100, 1, 0)
    label.Position = UDim2.new(0, 0, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = label
    label.TextColor3 = Color3.fromRGB(220, 200, 240)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.Parent = frame

    local bindBox = Instance.new("TextButton")
    bindBox.Size = UDim2.new(1, -110, 0, 28)
    bindBox.Position = UDim2.new(0, 105, 0, 3)
    bindBox.BackgroundColor3 = Color3.fromRGB(40, 25, 60)
    bindBox.TextColor3 = Color3.fromRGB(200, 150, 230)
    bindBox.Font = Enum.Font.Gotham
    bindBox.TextSize = 13
    bindBox.Text = Settings.LockKey
    bindBox.BorderSizePixel = 0
    bindBox.Parent = frame

    local bindCorner = Instance.new("UICorner")
    bindCorner.CornerRadius = UDim.new(0, 6)
    bindCorner.Parent = bindBox

    local binding = false

    bindBox.MouseButton1Click:Connect(function()
        if binding then return end
        binding = true
        bindBox.Text = "[...]"
        bindBox.BackgroundColor3 = Color3.fromRGB(100, 50, 150)
        
        local inputConnection
        inputConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if not gameProcessed and input.UserInputType == Enum.UserInputType.Keyboard then
                Settings.LockKey = input.KeyCode.Name
                bindBox.Text = Settings.LockKey
                bindBox.BackgroundColor3 = Color3.fromRGB(40, 25, 60)
                binding = false
                inputConnection:Disconnect()
            end
        end)
    end)

    return bindBox
end

createSlider("FOV", 10, 10, 200, Settings.FOV, "FOV", settingsContent)
createBindBox("Lock Key", 65, settingsContent)

silentAimContent.CanvasSize = UDim2.new(0, 0, 0, 250)
predictionContent.CanvasSize = UDim2.new(0, 0, 0, 130)
settingsContent.CanvasSize = UDim2.new(0, 0, 0, 120)

updateTabs()

-- ==========================================
-- NOTIFICATION SYSTEM
-- ==========================================
local NotificationFrame = Instance.new("Frame")
NotificationFrame.Name = "NotificationFrame"
NotificationFrame.Size = UDim2.new(0, 250, 0, 300)
NotificationFrame.Position = UDim2.new(0, 20, 0, 20)
NotificationFrame.BackgroundTransparency = 1
NotificationFrame.Parent = ScreenGui

local NotificationLayout = Instance.new("UIListLayout")
NotificationLayout.Padding = UDim.new(0, 8)
NotificationLayout.Parent = NotificationFrame

local function createNotification(text, color)
    local notification = Instance.new("Frame")
    notification.Size = UDim2.new(1, 0, 0, 35)
    notification.BackgroundColor3 = color or Color3.fromRGB(30, 30, 40)
    notification.BorderSizePixel = 0
    notification.Parent = NotificationFrame
    Instance.new("UICorner", notification).CornerRadius = UDim.new(0, 8)
    
    local stroke = Instance.new("UIStroke")
    stroke.Color = color or Color3.fromRGB(138, 43, 226)
    stroke.Thickness = 1
    stroke.Parent = notification
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -10, 1, 0)
    label.Position = UDim2.new(0, 5, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.new(1, 1, 1)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = notification
    
    notification.Size = UDim2.new(0, 0, 0, 35)
    local tween = TweenService:Create(notification, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(1, 0, 0, 35)
    })
    tween:Play()
    
    task.delay(3, function()
        local fadeOut = TweenService:Create(notification, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Size = UDim2.new(0, 0, 0, 35)
        })
        fadeOut:Play()
        fadeOut.Completed:Connect(function()
            notification:Destroy()
        end)
    end)
end

-- ==========================================
-- HIGHLIGHT SYSTEM
-- ==========================================
local function removeHighlight(character)
    if not character then return end

    local highlight = character:FindFirstChild("SilentLockHighlight")
    if highlight then
        highlight:Destroy()
    end

    for _, part in pairs(character:GetDescendants()) do
        local descHighlight = part:FindFirstChild("SilentLockHighlight")
        if descHighlight then
            descHighlight:Destroy()
        end
    end

    HighlightInstances = {}
end

local function addHighlight(character)
    if not character then return end

    removeHighlight(character)

    local highlight = Instance.new("Highlight")
    highlight.Name = "SilentLockHighlight"
    highlight.FillColor = Settings.HighlightColor
    highlight.OutlineColor = Settings.HighlightColor
    highlight.FillTransparency = 0.7
    highlight.OutlineTransparency = 0
    highlight.Adornee = character
    highlight.Parent = character
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    table.insert(HighlightInstances, highlight)
end

-- ==========================================
-- TARGET SELECTION (MOUSE BASED)
-- ==========================================
local function getTargetUnderMouse()
    local mouse = LocalPlayer:GetMouse()
    local targetPlayer = nil
    local closestDistance = math.huge

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            local shouldSkip = false
            if Settings.TeamCheck and player.Team == LocalPlayer.Team then
                shouldSkip = true
            end
            
            if not shouldSkip then
                local humanoid = player.Character:FindFirstChildWhichIsA("Humanoid")
                if humanoid and humanoid.Health > 0 then
                local bodyParts = {"Head", "HumanoidRootPart", "UpperTorso", "LowerTorso", "LeftArm", "RightArm", "LeftLeg", "RightLeg"}

                for _, partName in pairs(bodyParts) do
                    local part = player.Character:FindFirstChild(partName)
                    if part then
                        local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                        if onScreen then
                            local mousePos = Vector2.new(mouse.X, mouse.Y)
                            local screenPosVec = Vector2.new(screenPos.X, screenPos.Y)
                            local distance = (mousePos - screenPosVec).Magnitude

                            if distance < Settings.FOV and distance < closestDistance then
                                if Settings.VisibleCheck then
                                    local ray = Ray.new(Camera.CFrame.Position, part.Position - Camera.CFrame.Position)
                                    local hit = workspace:FindPartOnRayWithIgnoreList(ray, {LocalPlayer.Character, Camera})
                                    if hit and hit:IsDescendantOf(player.Character) then
                                        closestDistance = distance
                                        targetPlayer = player
                                    end
                                else
                                    closestDistance = distance
                                    targetPlayer = player
                                end
                            end
                        end
                    end
                end
                end
            end
        end
    end

    return targetPlayer
end

-- ==========================================
-- LOCK LOGIC
-- ==========================================
local function lockTarget()
    if LockActive then
        LockActive = false
        if LockedTarget and LockedTarget.Character then
            removeHighlight(LockedTarget.Character)
            createNotification("Unlocked: " .. LockedTarget.Name, Color3.fromRGB(180, 60, 80))
        end
        LockedTarget = nil
        targetLabel.Text = "Target: None"
        statusIndicator.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
    else
        local target = getTargetUnderMouse()
        if target then
            LockedTarget = target
            LockActive = true
            targetLabel.Text = "Target: " .. target.Name
            statusIndicator.BackgroundColor3 = Color3.fromRGB(80, 180, 100)

            if target.Character then
                addHighlight(target.Character)
            end

            createNotification("Locked: " .. target.Name, Color3.fromRGB(80, 180, 100))
        else
            createNotification("No target under mouse", Color3.fromRGB(180, 60, 80))
        end
    end
end

-- ==========================================
-- PREDICTION AIM
-- ==========================================
local function getPredictedPosition(target)
    if not target or not target.Character then return nil end

    local targetPart = target.Character:FindFirstChild(Settings.HitPart)
    local hrp = target.Character:FindFirstChild("HumanoidRootPart")
    local humanoid = target.Character:FindFirstChildWhichIsA("Humanoid")

    if not targetPart then
        targetPart = hrp
    end

    if not targetPart or not hrp or not humanoid then return nil end

    local velocity = hrp.Velocity
    local moveDirection = humanoid.MoveDirection

    local predictedPos = targetPart.Position + Vector3.new(
        velocity.X * Settings.PredictionX,
        velocity.Y * Settings.PredictionY,
        velocity.Z * Settings.PredictionX
    )

    if moveDirection.Magnitude > 0 then
        local walkSpeed = humanoid.WalkSpeed
        local movementPrediction = moveDirection * walkSpeed * Settings.PredictionX
        predictedPos = predictedPos + movementPrediction
    end

    if velocity.Y > 0 then
        predictedPos = predictedPos + Vector3.new(0, velocity.Y * Settings.PredictionY * 0.2, 0)
    elseif velocity.Y < -5 then
        predictedPos = predictedPos + Vector3.new(0, velocity.Y * Settings.PredictionY * 0.1, 0)
    end

    local gravity = workspace.Gravity or 196.2
    local gravityCompensation = Vector3.new(0, -gravity * Settings.PredictionX * Settings.PredictionY * 0.2, 0)
    predictedPos = predictedPos + gravityCompensation

    return predictedPos
end

-- ==========================================
-- SILENT AIM SYSTEM (HOOKFUNCTION)
-- ==========================================
local connection = nil
local oldRaycast = nil
local oldFindPartOnRay = nil
local isClicking = false

local _hookfunction = hookfunction
local _getrawmetatable = getrawmetatable
local _setreadonly = setreadonly
local _newcclosure = newcclosure

local function startSilentAim()
    if connection then connection:Disconnect() end

    if _hookfunction then
        local success, err = pcall(function()
            oldRaycast = _hookfunction(workspace.Raycast, function(...)
                local args = {...}
                local origin = args[1]
                local _direction = args[2]
                local raycastParams = args[3]

                if LockActive and LockedTarget and LockedTarget.Character then
                    local predictedPos = getPredictedPosition(LockedTarget)
                    if predictedPos then
                        local newDirection = (predictedPos - origin).Unit
                        return oldRaycast(origin, newDirection * 1000, raycastParams)
                    end
                end

                return oldRaycast(...)
            end)
        end)

        if not success then
            warn("Failed to hook Raycast: " .. tostring(err))
        end
    end

    if _hookfunction and workspace.FindPartOnRay then
        local success, err = pcall(function()
            oldFindPartOnRay = _hookfunction(workspace.FindPartOnRay, function(...)
                local args = {...}
                local origin = args[1]
                local _direction = args[2]
                local ignoreDescendantsInstance = args[3]
                local terrainCellsAreCasters = args[4]
                local ignoreWater = args[5]

                if LockActive and LockedTarget and LockedTarget.Character then
                    local predictedPos = getPredictedPosition(LockedTarget)
                    if predictedPos then
                        local newDirection = (predictedPos - origin).Unit
                        return oldFindPartOnRay(origin, newDirection * 1000, ignoreDescendantsInstance, terrainCellsAreCasters, ignoreWater)
                    end
                end

                return oldFindPartOnRay(...)
            end)
        end)

        if not success then
            warn("Failed to hook FindPartOnRay: " .. tostring(err))
        end
    end

    local mouse = LocalPlayer:GetMouse()
    if _getrawmetatable and _setreadonly and mouse then
        local success, err = pcall(function()
            local oldMeta = _getrawmetatable(mouse)

            if oldMeta then
                _setreadonly(oldMeta, false)
                local oldIndex = oldMeta.__index

                oldMeta.__index = _newcclosure(function(self, key)
                    if key == "UnitRay" and LockActive and LockedTarget and LockedTarget.Character then
                        local predictedPos = getPredictedPosition(LockedTarget)
                        if predictedPos then
                            local origin = Camera.CFrame.Position
                            local direction = (predictedPos - origin).Unit
                            return Ray.new(origin, direction)
                        end
                    end
                    if key == "Hit" and LockActive and LockedTarget and LockedTarget.Character then
                        local predictedPos = getPredictedPosition(LockedTarget)
                        if predictedPos then
                            return CFrame.new(predictedPos)
                        end
                    end
                    return oldIndex(self, key)
                end)
                _setreadonly(oldMeta, true)
            end
        end)

        if not success then
            warn("Failed to hook mouse: " .. tostring(err))
        end
    end

    if _getrawmetatable and _setreadonly and Camera then
        local success, err = pcall(function()
            local oldMeta = _getrawmetatable(Camera)

            if oldMeta then
                _setreadonly(oldMeta, false)
                local oldIndex = oldMeta.__index

                oldMeta.__index = _newcclosure(function(self, key)
                    if key == "CFrame" and LockActive and LockedTarget and LockedTarget.Character and isClicking then
                        local predictedPos = getPredictedPosition(LockedTarget)
                        if predictedPos then
                            return CFrame.lookAt(Camera.CFrame.Position, predictedPos)
                        end
                    end
                    return oldIndex(self, key)
                end)
                _setreadonly(oldMeta, true)
            end
        end)

        if not success then
            warn("Failed to hook Camera.CFrame: " .. tostring(err))
        end
    end

    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            isClicking = true
        end
    end)

    UserInputService.InputEnded:Connect(function(input, gameProcessed)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            isClicking = false
        end
    end)

    connection = RunService.RenderStepped:Connect(function()
    end)
end

-- ==========================================
-- EVENT HANDLERS
-- ==========================================
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if input.UserInputType == Enum.UserInputType.Keyboard then
        if input.KeyCode.Name == Settings.LockKey then
            lockTarget()
        end
    end
end)

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function(character)
        if LockActive and LockedTarget == player then
            addHighlight(character)
        end
    end)
end)

-- Drag functionality
titleFrame.MouseButton1Down:Connect(function()
    IsDragging = true
    DragStart = UserInputService:GetMouseLocation()
    DragStartPosition = mainFrame.Position
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        IsDragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if IsDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = UserInputService:GetMouseLocation() - DragStart
        mainFrame.Position = UDim2.new(
            DragStartPosition.X.Scale,
            DragStartPosition.X.Offset + delta.X,
            DragStartPosition.Y.Scale,
            DragStartPosition.Y.Offset + delta.Y
        )
    end
end)

-- Close on Enter
local guiVisible = true
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if input.KeyCode == Enum.KeyCode.Return then
        guiVisible = not guiVisible
        mainFrame.Visible = guiVisible
    end
end)

startSilentAim()

if LocalPlayer.Character then
    LocalPlayer.CharacterAdded:Connect(function(character)
    end)
end

createNotification("VampireBride Silent Aim Loaded", Color3.fromRGB(138, 43, 226))
createNotification("Press " .. Settings.LockKey .. " to lock target", Color3.fromRGB(180, 100, 220))

print("VampireBride Silent Aim Loaded Successfully!")
