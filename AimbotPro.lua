--// Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

--// SETTINGS
local AimLockEnabled = true
local ESPEnabled = true
local TeamCheck = true
local WallCheck = true
local PredictionEnabled = true
local FOVEnabled = true
local AutoFireEnabled = false
local EmojiEnabled = true

local TargetPart = "Head"
local FOVRadius = 100
local BulletSpeed = 300

--// GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = game:GetService("CoreGui")
ScreenGui.ResetOnSpawn = false

-- Main Frame
local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 300, 0, 450)
Frame.Position = UDim2.new(0.5, -150, 0.5, -225)
Frame.BackgroundColor3 = Color3.fromRGB(40,40,40)
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.Draggable = true
Frame.Parent = ScreenGui

local UICornerFrame = Instance.new("UICorner")
UICornerFrame.CornerRadius = UDim.new(0,15)
UICornerFrame.Parent = Frame

-- Title
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1,0,0,40)
Title.Position = UDim2.new(0,0,0,0)
Title.Text = "🔥 Keng & G Pro Script"
Title.TextColor3 = Color3.fromRGB(255,255,255)
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.BackgroundTransparency = 1
Title.Parent = Frame

-- Lock GUI Button
local LockButton = Instance.new("TextButton")
LockButton.Size = UDim2.new(0.5, -5,0,30)
LockButton.Position = UDim2.new(0,0,0,40)
LockButton.Text = "🔒 Lock GUI : OFF"
LockButton.BackgroundColor3 = Color3.fromRGB(60,60,60)
LockButton.TextColor3 = Color3.fromRGB(255,255,255)
LockButton.BorderSizePixel = 0
LockButton.Parent = Frame

local LockUICorner = Instance.new("UICorner")
LockUICorner.CornerRadius = UDim.new(0,10)
LockUICorner.Parent = LockButton

local GUI_Locked = false
LockButton.MouseButton1Click:Connect(function()
    GUI_Locked = not GUI_Locked
    Frame.Draggable = not GUI_Locked
    LockButton.Text = "🔒 Lock GUI : "..(GUI_Locked and "ON" or "OFF")
end)

-- Show/Hide GUI Button
local ShowGuiButton = Instance.new("TextButton")
ShowGuiButton.Size = UDim2.new(0,120,0,30)
ShowGuiButton.Position = UDim2.new(0,10,0,10)
ShowGuiButton.Text = "👁️ Hide GUI"
ShowGuiButton.BackgroundColor3 = Color3.fromRGB(60,60,60)
ShowGuiButton.TextColor3 = Color3.fromRGB(255,255,255)
ShowGuiButton.BorderSizePixel = 0
ShowGuiButton.Parent = ScreenGui

local ShowUICorner = Instance.new("UICorner")
ShowUICorner.CornerRadius = UDim.new(0,10)
ShowUICorner.Parent = ShowGuiButton

local GuiVisible = true
ShowGuiButton.MouseButton1Click:Connect(function()
    GuiVisible = not GuiVisible
    Frame.Visible = GuiVisible
    ShowGuiButton.Text = GuiVisible and "👁️ Hide GUI" or "👁️ Show GUI"
end)

-- Layout for toggles
local ToggleFrame = Instance.new("Frame")
ToggleFrame.Size = UDim2.new(1,-20,1,-80)
ToggleFrame.Position = UDim2.new(0,10,0,80)
ToggleFrame.BackgroundTransparency = 1
ToggleFrame.Parent = Frame

local UIListLayout = Instance.new("UIListLayout", ToggleFrame)
UIListLayout.Padding = UDim.new(0,5)
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder

-- Toggle Function
local function CreateToggle(name, emoji, default, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1,0,0,35)
    btn.Text = emoji.." "..name
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.TextColor3 = Color3.fromRGB(255,255,255)
    btn.Font = Enum.Font.Gotham
    btn.TextScaled = true
    btn.BackgroundColor3 = default and Color3.fromRGB(0,200,0) or Color3.fromRGB(200,0,0)
    btn.BorderSizePixel = 0

    local UICorner = Instance.new("UICorner")
    UICorner.CornerRadius = UDim.new(0,10)
    UICorner.Parent = btn

    btn.Parent = ToggleFrame

    btn.MouseButton1Click:Connect(function()
        default = not default
        btn.BackgroundColor3 = default and Color3.fromRGB(0,200,0) or Color3.fromRGB(200,0,0)
        callback(default)
    end)
end

-- Toggles
CreateToggle("AimLock", "🎯", AimLockEnabled, function(val) AimLockEnabled = val end)
CreateToggle("ESP", "👁️", ESPEnabled, function(val) ESPEnabled = val end)
CreateToggle("TeamCheck", "👥", TeamCheck, function(val) TeamCheck = val end)
CreateToggle("WallCheck", "🧱", WallCheck, function(val) WallCheck = val end)
CreateToggle("Prediction", "⚡", PredictionEnabled, function(val) PredictionEnabled = val end)
CreateToggle("FOV", "🔵", FOVEnabled, function(val) FOVEnabled = val end)
CreateToggle("Auto Fire", "🔫", AutoFireEnabled, function(val) AutoFireEnabled = val end)
CreateToggle("Emoji 🌟", "🌟", EmojiEnabled, function(val)
    EmojiEnabled = val
    for _, v in pairs(ESPTable) do
        v.Emoji.Enabled = val
    end
end)

-- FOV Circle
local FOVCircle = Drawing.new("Circle")
FOVCircle.Visible = true
FOVCircle.Radius = FOVRadius
FOVCircle.Color = Color3.fromRGB(100,100,100)
FOVCircle.Thickness = 1
FOVCircle.Transparency = 0.5
FOVCircle.Filled = false

-- Aim Line
local AimLine = Drawing.new("Line")
AimLine.Visible = false
AimLine.Color = Color3.fromRGB(255,0,0)
AimLine.Thickness = 2

-- WallCheck
local function IsVisible(targetPart)
    local origin = Camera.CFrame.Position
    local direction = (targetPart.Position - origin)
    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
    raycastParams.FilterDescendantsInstances = {LocalPlayer.Character}
    local result = Workspace:Raycast(origin, direction, raycastParams)
    if result then
        return result.Instance:IsDescendantOf(targetPart.Parent)
    end
    return true
end

-- Get Closest Player
local function GetClosestPlayer()
    local closestPlayer = nil
    local shortestDistance = FOVRadius
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild(TargetPart) then
            if TeamCheck and player.Team == LocalPlayer.Team then continue end
            local headPart = player.Character[TargetPart]
            if WallCheck and not IsVisible(headPart) then continue end
            local screenPos, onScreen = Camera:WorldToViewportPoint(headPart.Position)
            if onScreen then
                local distance = (Vector2.new(screenPos.X,screenPos.Y)-Vector2.new(Camera.ViewportSize.X/2,Camera.ViewportSize.Y/2)).Magnitude
                if distance < shortestDistance then
                    closestPlayer = player
                    shortestDistance = distance
                end
            end
        end
    end
    return closestPlayer
end

-- Prediction
local function PredictPosition(target)
    if not PredictionEnabled then return target.Position end
    local root = target.Parent:FindFirstChild("HumanoidRootPart")
    local velocity = root and root.Velocity or Vector3.new()
    local distance = (Camera.CFrame.Position - target.Position).Magnitude
    BulletSpeed = math.clamp(distance*2,200,1000)
    local travelTime = distance / BulletSpeed
    return target.Position + velocity*travelTime
end

-- Dummy Fire Function
local function Fire(targetPos)
    print("Firing at position:", targetPos)
end

-- ESP Highlight + Emoji
local ESPFolder = Instance.new("Folder", Workspace)
ESPFolder.Name = "ESP"
local ESPTable = {}

local function CreateESP(player)
    if not player.Character then return end

    local highlight = Instance.new("Highlight")
    highlight.FillColor = Color3.fromRGB(255,0,0)
    highlight.FillTransparency = 0.5
    highlight.OutlineColor = Color3.fromRGB(255,255,255)
    highlight.OutlineTransparency = 0
    highlight.Adornee = player.Character
    highlight.Parent = ESPFolder

    local emojiBillboard = Instance.new("BillboardGui")
    emojiBillboard.Size = UDim2.new(0,50,0,50)
    emojiBillboard.AlwaysOnTop = true
    emojiBillboard.Adornee = player.Character:FindFirstChild("Head
