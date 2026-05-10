local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local UserInputService = game:GetService("UserInputService")

local UI_NAME = "Xeno_Final_Overlay"
local LocalPlayer = Players.LocalPlayer

local oldUI = CoreGui:FindFirstChild(UI_NAME) or LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild(UI_NAME)
if oldUI then oldUI:Destroy() end

local frames = 0
local stableFPS = 0
local stableCPU = 0
local currentPos = "0, 0, 0"

RunService.RenderStepped:Connect(function()
    frames = frames + 1
end)

local StatUI = Instance.new("ScreenGui")
StatUI.Name = UI_NAME
StatUI.IgnoreGuiInset = true
StatUI.ResetOnSpawn = false

local success, err = pcall(function() StatUI.Parent = CoreGui end)
if not success then StatUI.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local Background = Instance.new("Frame")
Background.Name = "MainFrame"
Background.Size = UDim2.new(0, 220, 0, 190)
Background.Position = UDim2.new(0, 20, 0, 20)
Background.BackgroundColor3 = Color3.fromRGB(10, 10, 15)
Background.BackgroundTransparency = 0.2
Background.BorderSizePixel = 0
Background.Active = true 
Background.Parent = StatUI

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 10)
UICorner.Parent = Background

local UIStroke = Instance.new("UIStroke")
UIStroke.Color = Color3.fromRGB(0, 200, 255)
UIStroke.Thickness = 2.5
UIStroke.Parent = Background

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 5)
UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
UIListLayout.Parent = Background

local function createLabel(name, text, order)
    local label = Instance.new("TextLabel")
    label.Name = name
    label.Size = UDim2.new(0, 190, 0, 25)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.Code
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextSize = 14
    label.Text = text
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.LayoutOrder = order
    label.Parent = Background
    return label
end

local FpsLabel = createLabel("FpsLabel", " ⚡ FPS: --", 1)
local CpuLabel = createLabel("CpuLabel", " 🖥️ CPU: --", 2)
local PingLabel = createLabel("PingLabel", " 🌐 PING: --", 3)
local XyzLabel = createLabel("XyzLabel", " 📍 XYZ: --", 4)

local CopyBtn = Instance.new("TextButton")
CopyBtn.Name = "CopyBtn"
CopyBtn.Size = UDim2.new(0, 180, 0, 35)
CopyBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
CopyBtn.BorderSizePixel = 0
CopyBtn.Font = Enum.Font.SourceSansBold
CopyBtn.Text = "COPY COORDS"
CopyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CopyBtn.TextSize = 14
CopyBtn.LayoutOrder = 5
CopyBtn.Parent = Background

local BtnCorner = Instance.new("UICorner")
BtnCorner.CornerRadius = UDim.new(0, 6)
BtnCorner.Parent = CopyBtn

CopyBtn.MouseButton1Click:Connect(function()
    if setclipboard then
        setclipboard(currentPos)
        CopyBtn.Text = "COPIED!"
        CopyBtn.TextColor3 = Color3.fromRGB(0, 255, 150)
        task.wait(1)
        CopyBtn.Text = "COPY COORDS"
        CopyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    end
end)

local dragging, dragInput, dragStart, startPos
Background.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = Background.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        Background.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

task.spawn(function()
    while true do
        stableFPS = frames
        frames = 0
        pcall(function() stableCPU = math.floor(Stats.Workspace.Heartbeat:GetValue() * 1000) end)
        FpsLabel.Text = " ⚡ FPS: " .. tostring(stableFPS)
        CpuLabel.Text = " 🖥️ CPU: " .. tostring(stableCPU) .. "ms"
        task.wait(1)
    end
end)

RunService.RenderStepped:Connect(function()
    local ping = 0
    pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
    PingLabel.Text = " 🌐 PING: " .. tostring(ping) .. "ms"
    
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        local pos = char.HumanoidRootPart.Position
        currentPos = string.format("%.1f, %.1f, %.1f", pos.X, pos.Y, pos.Z)
        XyzLabel.Text = " 📍 XYZ: " .. currentPos
    end
end)
