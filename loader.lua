--[[
    Define Hub — Splash Screen Loader
    Modern procedural UI loading sequence with TweenService and loadstring integration.
--]]

local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local Config = {
    Title = "Define Hub",
    Version = "v1.0.1",
    MainScriptUrl = "https://raw.githubusercontent.com/Anton1234123/Define-hub/main/dist/main.lua",
    InitialDelay = 1.0,
    TestMode = false,
    
    Colors = {
        Background = Color3.fromRGB(16, 17, 22),
        Stroke = Color3.fromRGB(48, 52, 68),
        TextPrimary = Color3.fromRGB(255, 255, 255),
        TextSecondary = Color3.fromRGB(145, 150, 165),
        AccentStart = Color3.fromRGB(88, 130, 255),
        AccentEnd = Color3.fromRGB(135, 175, 255),
        Error = Color3.fromRGB(255, 85, 95),
    }
}

-- 1. Clean up duplicate GUI
local ParentContainer
if type(gethui) == "function" then
    local ok, hidden = pcall(gethui)
    if ok and hidden then
        ParentContainer = hidden
    end
end
ParentContainer = ParentContainer or CoreGui:FindFirstChild("RobloxGui") or CoreGui
local Existing = ParentContainer:FindFirstChild("DefineHubLoader")
if Existing then
    Existing:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DefineHubLoader"
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = ParentContainer

-- Protect GUI if executor supports it
local ProtectGui = protectgui or (syn and syn.protect_gui) or function() end
ProtectGui(ScreenGui)

-- 2. Main Card
local MainCard = Instance.new("Frame")
MainCard.Name = "MainCard"
MainCard.AnchorPoint = Vector2.new(0.5, 0.5)
MainCard.Position = UDim2.fromScale(0.5, 0.5)
MainCard.Size = UDim2.fromOffset(350, 135)
MainCard.BackgroundColor3 = Config.Colors.Background
MainCard.BackgroundTransparency = 1 -- Start transparent for fade-in
MainCard.BorderSizePixel = 0
MainCard.Parent = ScreenGui

local CardCorner = Instance.new("UICorner")
CardCorner.CornerRadius = UDim.new(0, 12)
CardCorner.Parent = MainCard

local CardStroke = Instance.new("UIStroke")
CardStroke.Thickness = 1.2
CardStroke.Color = Config.Colors.Stroke
CardStroke.Transparency = 1
CardStroke.Parent = MainCard

local UIScale = Instance.new("UIScale")
UIScale.Scale = 0.92
UIScale.Parent = MainCard

-- 3. Header
local TitleLabel = Instance.new("TextLabel")
TitleLabel.Name = "TitleLabel"
TitleLabel.AnchorPoint = Vector2.new(0, 0)
TitleLabel.Position = UDim2.fromOffset(20, 18)
TitleLabel.Size = UDim2.new(1, -40, 0, 24)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.Text = Config.Title
TitleLabel.TextColor3 = Config.Colors.TextPrimary
TitleLabel.TextSize = 20
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.TextTransparency = 1
TitleLabel.Parent = MainCard

local VersionBadge = Instance.new("TextLabel")
VersionBadge.Name = "VersionBadge"
VersionBadge.AnchorPoint = Vector2.new(1, 0)
VersionBadge.Position = UDim2.new(1, -20, 0, 20)
VersionBadge.Size = UDim2.fromOffset(50, 20)
VersionBadge.BackgroundTransparency = 1
VersionBadge.Font = Enum.Font.GothamMedium
VersionBadge.Text = Config.Version
VersionBadge.TextColor3 = Config.Colors.TextSecondary
VersionBadge.TextSize = 12
VersionBadge.TextXAlignment = Enum.TextXAlignment.Right
VersionBadge.TextTransparency = 1
VersionBadge.Parent = MainCard

-- 4. Status & Percent Row
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Name = "StatusLabel"
StatusLabel.Position = UDim2.fromOffset(20, 56)
StatusLabel.Size = UDim2.new(1, -100, 0, 16)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.Text = "Initializing..."
StatusLabel.TextColor3 = Config.Colors.TextSecondary
StatusLabel.TextSize = 13
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.TextTransparency = 1
StatusLabel.Parent = MainCard

local PercentLabel = Instance.new("TextLabel")
PercentLabel.Name = "PercentLabel"
PercentLabel.AnchorPoint = Vector2.new(1, 0)
PercentLabel.Position = UDim2.new(1, -20, 0, 56)
PercentLabel.Size = UDim2.fromOffset(60, 16)
PercentLabel.BackgroundTransparency = 1
PercentLabel.Font = Enum.Font.GothamMedium
PercentLabel.Text = "0%"
PercentLabel.TextColor3 = Config.Colors.AccentStart
PercentLabel.TextSize = 13
PercentLabel.TextXAlignment = Enum.TextXAlignment.Right
PercentLabel.TextTransparency = 1
PercentLabel.Parent = MainCard

-- 5. Progress Bar Track & Fill
local Track = Instance.new("Frame")
Track.Name = "Track"
Track.Position = UDim2.fromOffset(20, 88)
Track.Size = UDim2.new(1, -40, 0, 6)
Track.BackgroundColor3 = Color3.fromRGB(25, 27, 36)
Track.BackgroundTransparency = 1
Track.BorderSizePixel = 0
Track.Parent = MainCard

local TrackCorner = Instance.new("UICorner")
TrackCorner.CornerRadius = UDim.new(1, 0)
TrackCorner.Parent = Track

local Fill = Instance.new("Frame")
Fill.Name = "Fill"
Fill.Size = UDim2.new(0, 0, 1, 0)
Fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Fill.BackgroundTransparency = 1
Fill.BorderSizePixel = 0
Fill.Parent = Track

local FillCorner = Instance.new("UICorner")
FillCorner.CornerRadius = UDim.new(1, 0)
FillCorner.Parent = Fill

local UIGradient = Instance.new("UIGradient")
UIGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Config.Colors.AccentStart),
    ColorSequenceKeypoint.new(1, Config.Colors.AccentEnd)
})
UIGradient.Parent = Fill

-- Helper function to fade all components
local function setTransparency(transparency, strokeTransparency)
    TweenService:Create(MainCard, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {BackgroundTransparency = transparency == 1 and 1 or 0.05}):Play()
    TweenService:Create(CardStroke, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {Transparency = strokeTransparency}):Play()
    TweenService:Create(TitleLabel, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {TextTransparency = transparency}):Play()
    TweenService:Create(VersionBadge, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {TextTransparency = transparency}):Play()
    TweenService:Create(StatusLabel, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {TextTransparency = transparency}):Play()
    TweenService:Create(PercentLabel, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {TextTransparency = transparency}):Play()
    TweenService:Create(Track, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {BackgroundTransparency = transparency == 1 and 1 or 0.7}):Play()
    TweenService:Create(Fill, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {BackgroundTransparency = transparency}):Play()
end

-- Fade-in entrance animation
setTransparency(0, 0.2)
TweenService:Create(UIScale, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Scale = 1.0}):Play()

-- Progress Update Function with RenderStepped percentage count
local function updateProgress(targetPercent, statusText, duration, isError)
    StatusLabel.Text = statusText
    
    local startPercent = tonumber(PercentLabel.Text:match("%d+")) or 0
    local startTime = os.clock()
    
    local goalSize = UDim2.new(targetPercent / 100, 0, 1, 0)
    TweenService:Create(Fill, TweenInfo.new(duration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = goalSize}):Play()
    
    if isError then
        PercentLabel.TextColor3 = Config.Colors.Error
        Fill.BackgroundColor3 = Config.Colors.Error
        UIGradient.Color = ColorSequence.new(Config.Colors.Error)
    end

    local connection
    connection = RunService.RenderStepped:Connect(function()
        local elapsed = os.clock() - startTime
        local alpha = math.clamp(elapsed / duration, 0, 1)
        local currentPercent = math.floor(startPercent + (targetPercent - startPercent) * alpha)
        PercentLabel.Text = currentPercent .. "%"
        
        if alpha >= 1 then
            PercentLabel.Text = targetPercent .. "%"
            connection:Disconnect()
        end
    end)
    
    task.wait(duration)
end

-- Execution Flow
task.spawn(function()
    task.wait(Config.InitialDelay)
    
    -- Stage 1: Checking environment
    updateProgress(30, "Checking environment...", 0.45, false)
    
    -- Stage 2: Fetching Define Hub
    updateProgress(65, "Fetching Define Hub...", 0.50, false)
    
    local success, result
    if Config.TestMode then
        task.wait(0.5)
        success, result = true, "print('Define Hub Test Mode Loaded!')"
    else
        success, result = pcall(function()
            -- Second argument asks the executor (Real, etc.) to bypass its HTTP cache
            return game:HttpGet(Config.MainScriptUrl .. "?v=" .. tostring(os.time()), true)
        end)
    end
    
    if not success or type(result) ~= "string" or result == "" then
        updateProgress(65, "Connection failed", 0.3, true)
        task.wait(2.5)
        
        -- Fade-out error exit
        setTransparency(1, 1)
        TweenService:Create(UIScale, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {Scale = 0.94}):Play()
        task.wait(0.3)
        ScreenGui:Destroy()
        return
    end
    
    -- Stage 3: Ready
    updateProgress(100, "Ready!", 0.35, false)
    task.wait(0.3)
    
    -- Compile before closing the splash so errors stay visible
    local fn, compileErr = loadstring(result)
    if not fn then
        updateProgress(100, "Compilation error", 0.3, true)
        StatusLabel.Position = UDim2.fromOffset(20, 50)
        StatusLabel.Size = UDim2.new(1, -40, 0, 62)
        StatusLabel.TextSize = 11
        StatusLabel.TextWrapped = true
        StatusLabel.TextYAlignment = Enum.TextYAlignment.Top
        StatusLabel.Text = "Compilation error: " .. tostring(compileErr)
        Track.Visible = false
        warn("[Define Hub Compilation Error]: " .. tostring(compileErr))
        task.wait(10.0)
        setTransparency(1, 1)
        TweenService:Create(UIScale, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {Scale = 0.94}):Play()
        task.wait(0.3)
        ScreenGui:Destroy()
        return
    end
    
    -- Launch Define Hub while the splash is still visible so runtime errors can be read
    local runSuccess, runErr = pcall(fn)
    if not runSuccess then
        updateProgress(100, "Runtime error", 0.3, true)
        StatusLabel.Position = UDim2.fromOffset(20, 50)
        StatusLabel.Size = UDim2.new(1, -40, 0, 62)
        StatusLabel.TextSize = 11
        StatusLabel.TextWrapped = true
        StatusLabel.TextYAlignment = Enum.TextYAlignment.Top
        StatusLabel.Text = "Runtime error: " .. tostring(runErr)
        Track.Visible = false
        warn("[Define Hub Runtime Error]: " .. tostring(runErr))
        task.wait(10.0)
        setTransparency(1, 1)
        TweenService:Create(UIScale, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {Scale = 0.94}):Play()
        task.wait(0.3)
        ScreenGui:Destroy()
        return
    end

    -- Fade-out success exit
    setTransparency(1, 1)
    TweenService:Create(UIScale, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {Scale = 0.94}):Play()
    task.wait(0.3)
    ScreenGui:Destroy()
end)
