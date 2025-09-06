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

local TargetPart = "Head"
local FOVRadius = 100
local BulletSpeed = 300

--// GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = game:GetService("CoreGui")
ScreenGui.ResetOnSpawn = false

-- Main Frame
local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 300, 0, 420)
Frame.Position = UDim2.new(0.5, -150, 0.5, -210)
Frame.BackgroundColor3 = Color3.fromRGB(245,245,245) -- พื้นหลังขาว
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.Draggable = true
Frame.Parent = ScreenGui

-- มุมมน Frame
local UICornerFrame = Instance.new("UICorner")
UICornerFrame.CornerRadius = UDim.new(0,15)
UICornerFrame.Parent = Frame

-- Title
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1,0,0,40)
Title.Position = UDim2.new(0,0,0,0)
Title.Text = "🔥 Keng & G Pro Script"
Title.TextColor3 = Color3.fromRGB(30,30,30)
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.BackgroundTransparency = 1
Title.Parent = Frame

-- Lock GUI Button
local LockButton = Instance.new("TextButton")
LockButton.Size = UDim2.new(0.5, -5,0,30)
LockButton.Position = UDim2.new(0,0,0,40)
LockButton.Text = "🔒 Lock GUI : OFF"
LockButton.BackgroundColor3 = Color3.fromRGB(230,230,230)
LockButton.TextColor3 = Color3.fromRGB(30,30,30)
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
ShowGuiButton.BackgroundColor3 = Color3.fromRGB(230,230,230)
ShowGuiButton.TextColor3 = Color3.fromRGB(30,30,30)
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
    btn.TextColor3 = Color3.fromRGB(30,30,30)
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

-- Toggles with emoji
CreateToggle("AimLock", "🎯", AimLockEnabled, function(val) AimLockEnabled = val end)
CreateToggle("ESP", "👁️", ESPEnabled, function(val) ESPEnabled = val end)
CreateToggle("Team Check", "👥", TeamCheck, function(val) TeamCheck = val end)
CreateToggle("Wall Check", "🧱", WallCheck, function(val) WallCheck = val end)
CreateToggle("Prediction", "⚡", PredictionEnabled, function(val) PredictionEnabled = val end)
CreateToggle("FOV", "🔵", FOVEnabled, function(val) FOVEnabled = val end)
CreateToggle("Auto Fire", "🔫", AutoFireEnabled, function(val) AutoFireEnabled = val end)
