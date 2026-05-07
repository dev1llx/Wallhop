local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

-- --- UIの作成 (Zynx WallHop - コンパクト) ---
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ZynxWallHopGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

-- メインボタン (小さくてモダン)
local MainButton = Instance.new("TextButton")
MainButton.Size = UDim2.new(0, 130, 0, 45)
MainButton.Position = UDim2.new(0.5, -65, 0.85, 0)
MainButton.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
MainButton.BackgroundTransparency = 0.1
MainButton.Text = "ZYNX | OFF"
MainButton.TextColor3 = Color3.fromRGB(200, 200, 220)
MainButton.Font = Enum.Font.GothamBold
MainButton.TextSize = 14
MainButton.BorderSizePixel = 0
MainButton.Parent = ScreenGui

-- 角丸
local ButtonCorner = Instance.new("UICorner")
ButtonCorner.CornerRadius = UDim.new(0, 22)
ButtonCorner.Parent = MainButton

-- ボーダー
local ButtonStroke = Instance.new("UIStroke")
ButtonStroke.Thickness = 1.5
ButtonStroke.Color = Color3.fromRGB(140, 90, 255)
ButtonStroke.Transparency = 0.7
ButtonStroke.Parent = MainButton

-- グローエフェクト
local Glow = Instance.new("Frame")
Glow.Size = MainButton.Size
Glow.Position = MainButton.Position
Glow.BackgroundColor3 = Color3.fromRGB(140, 90, 255)
Glow.BackgroundTransparency = 0.85
Glow.BorderSizePixel = 0
Glow.Parent = ScreenGui

local GlowCorner = Instance.new("UICorner")
GlowCorner.CornerRadius = UDim.new(0, 25)
GlowCorner.Parent = Glow

-- ステータスドット
local StatusDot = Instance.new("Frame")
StatusDot.Size = UDim2.new(0, 8, 0, 8)
StatusDot.Position = UDim2.new(1, -18, 0.5, -4)
StatusDot.BackgroundColor3 = Color3.fromRGB(255, 40, 40)
StatusDot.BorderSizePixel = 0
StatusDot.Parent = MainButton

local DotCorner = Instance.new("UICorner")
DotCorner.CornerRadius = UDim.new(1, 0)
DotCorner.Parent = StatusDot

local DotGlow = Instance.new("UIStroke")
DotGlow.Thickness = 1.5
DotGlow.Color = Color3.fromRGB(255, 40, 40)
DotGlow.Transparency = 0.4
DotGlow.Parent = StatusDot

-- --- ロジック ---
local isWallHopEnabled = false
local isFlicking = false
local lastFlickTime = 0
local Camera = workspace.CurrentCamera

local function performVideoFlick()
    if isFlicking then return end
    isFlicking = true
    
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChild("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp then isFlicking = false return end

    hum:ChangeState(Enum.HumanoidStateType.Jumping)
    hrp.Velocity = Vector3.new(hrp.Velocity.X, 50, hrp.Velocity.Z)

    local startCFrame = Camera.CFrame
    Camera.CFrame = startCFrame * CFrame.Angles(0, math.rad(180), 0)
    
    task.wait(0.01)
    
    Camera.CFrame = startCFrame
    
    isFlicking = false
end

local lastHitInstance = nil
RunService.Heartbeat:Connect(function()
    if not isWallHopEnabled then return end
    
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local raycastParams = RaycastParams.new()
    raycastParams.FilterDescendantsInstances = {char}
    raycastParams.FilterType = Enum.RaycastFilterType.Exclude

    local result = workspace:Raycast(hrp.Position, Camera.CFrame.LookVector * 3, raycastParams)

    if result and result.Instance.CanCollide then
        if lastHitInstance and lastHitInstance ~= result.Instance then
            if tick() - lastFlickTime > 0.05 then
                lastFlickTime = tick()
                performVideoFlick()
            end
        end
        lastHitInstance = result.Instance
    else
        lastHitInstance = nil
    end
end)

-- ボタンクリックで切り替え (スムーズアニメーション)
MainButton.MouseButton1Click:Connect(function()
    isWallHopEnabled = not isWallHopEnabled
    
    if isWallHopEnabled then
        -- ON状態
        MainButton.Text = "ZYNX | ON"
        TweenService:Create(MainButton, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {BackgroundColor3 = Color3.fromRGB(60, 40, 110)}):Play()
        TweenService:Create(ButtonStroke, TweenInfo.new(0.2), {Color = Color3.fromRGB(140, 90, 255), Transparency = 0.3}):Play()
        TweenService:Create(StatusDot, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(80, 255, 80)}):Play()
        TweenService:Create(DotGlow, TweenInfo.new(0.2), {Color = Color3.fromRGB(80, 255, 80)}):Play()
        TweenService:Create(Glow, TweenInfo.new(0.2), {BackgroundTransparency = 0.75}):Play()
    else
        -- OFF状態
        MainButton.Text = "ZYNX | OFF"
        TweenService:Create(MainButton, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {BackgroundColor3 = Color3.fromRGB(25, 25, 30)}):Play()
        TweenService:Create(ButtonStroke, TweenInfo.new(0.2), {Color = Color3.fromRGB(140, 90, 255), Transparency = 0.7}):Play()
        TweenService:Create(StatusDot, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(255, 40, 40)}):Play()
        TweenService:Create(DotGlow, TweenInfo.new(0.2), {Color = Color3.fromRGB(255, 40, 40)}):Play()
        TweenService:Create(Glow, TweenInfo.new(0.2), {BackgroundTransparency = 0.85}):Play()
    end
end)

-- ホバーアニメーション
MainButton.MouseEnter:Connect(function()
    TweenService:Create(MainButton, TweenInfo.new(0.15), {Size = UDim2.new(0, 135, 0, 48)}):Play()
    TweenService:Create(Glow, TweenInfo.new(0.15), {Size = UDim2.new(0, 135, 0, 48)}):Play()
end)

MainButton.MouseLeave:Connect(function()
    TweenService:Create(MainButton, TweenInfo.new(0.15), {Size = UDim2.new(0, 130, 0, 45)}):Play()
    TweenService:Create(Glow, TweenInfo.new(0.15), {Size = UDim2.new(0, 130, 0, 45)}):Play()
end)

-- --- ドラッグ機能 ---
local dragging, dragStart, startPos
MainButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainButton.Position
        TweenService:Create(MainButton, TweenInfo.new(0.1), {BackgroundTransparency = 0.05}):Play()
        TweenService:Create(Glow, TweenInfo.new(0.1), {BackgroundTransparency = 0.7}):Play()
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        MainButton.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        Glow.Position = MainButton.Position
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
        TweenService:Create(MainButton, TweenInfo.new(0.15), {BackgroundTransparency = 0.1}):Play()
        TweenService:Create(Glow, TweenInfo.new(0.15), {BackgroundTransparency = isWallHopEnabled and 0.75 or 0.85}):Play()
    end
end)