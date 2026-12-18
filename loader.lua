--[[
    Define Hub — Splash Screen Loader
    Fully procedural splash screen (no external assets) with live telemetry,
    staged progress animation and automatic bundle launching.
--]]

local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local Config = {
    Title = "Define Hub",
    Subtitle = "Universal & Game Script Suite",
    Version = "v1.0.0",
    RepoLabel = "https://github.com/Anton1234123/Define-Hub",
    MainScriptUrl = "https://raw.githubusercontent.com/Anton1234123/Define-hub/main/dist/main.lua",
    InitialDelay = 1.0,
    TestMode = false,
    Palette = {
        Background = Color3.fromRGB(16, 17, 23),
        Card = Color3.fromRGB(23, 25, 35),
        Border = Color3.fromRGB(48, 52, 68),
        Terminal = Color3.fromRGB(11, 12, 16),
        Text = Color3.fromRGB(245, 246, 250),
        SubText = Color3.fromRGB(145, 150, 165),
        AccentStart = Color3.fromRGB(88, 130, 255),
        AccentEnd = Color3.fromRGB(160, 110, 255),
        Success = Color3.fromRGB(74, 222, 128),
        Error = Color3.fromRGB(255, 85, 95),
    },
}

local Palette = Config.Palette
local MonoFont = Enum.Font.RobotoMono or Enum.Font.Code

-- 1. Container and duplicate protection

local huiOk, hiddenGui = pcall(function()
    if type(gethui) == "function" then
        return gethui()
    end
    return nil
end)

local Container = (huiOk and hiddenGui) or CoreGui:FindFirstChild("RobloxGui") or CoreGui

local existing = Container:FindFirstChild("DefineHubLoader")
if existing then
    existing:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DefineHubLoader"
ScreenGui.IgnoreGuiInset = true
ScreenGui.ResetOnSpawn = false
ScreenGui.DisplayOrder = 100
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = Container

-- 2. Window

local Window = Instance.new("Frame")
Window.Name = "Window"
Window.AnchorPoint = Vector2.new(0.5, 0.5)
Window.Position = UDim2.fromScale(0.5, 0.5)
Window.Size = UDim2.fromOffset(440, 240)
Window.BackgroundColor3 = Palette.Background
Window.BackgroundTransparency = 0
Window.BorderSizePixel = 0
Window.Parent = ScreenGui

local WindowCorner = Instance.new("UICorner")
WindowCorner.CornerRadius = UDim.new(0, 16)
WindowCorner.Parent = Window

local WindowGradient = Instance.new("UIGradient")
WindowGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(214, 220, 255)),
})
WindowGradient.Rotation = 90
WindowGradient.Parent = Window

local WindowStroke = Instance.new("UIStroke")
WindowStroke.Color = Palette.Border
WindowStroke.Transparency = 0.2
WindowStroke.Thickness = 1
WindowStroke.Parent = Window

local WindowScale = Instance.new("UIScale")
WindowScale.Scale = 0.92
WindowScale.Parent = Window

-- 3. Header

local Logo = Instance.new("Frame")
Logo.Name = "Logo"
Logo.Position = UDim2.fromOffset(20, 14)
Logo.Size = UDim2.fromOffset(38, 38)
Logo.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Logo.BorderSizePixel = 0
Logo.Parent = Window

local LogoCorner = Instance.new("UICorner")
LogoCorner.CornerRadius = UDim.new(0, 10)
LogoCorner.Parent = Logo

local LogoGradient = Instance.new("UIGradient")
LogoGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(42, 52, 92)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 20, 32)),
})
LogoGradient.Rotation = 135
LogoGradient.Parent = Logo

local LogoStroke = Instance.new("UIStroke")
LogoStroke.Color = Color3.fromRGB(112, 148, 255)
LogoStroke.Transparency = 0.2
LogoStroke.Thickness = 1.4
LogoStroke.Parent = Logo

local LogoLetter = Instance.new("TextLabel")
LogoLetter.Name = "Emblem"
LogoLetter.Size = UDim2.fromScale(1, 1)
LogoLetter.BackgroundTransparency = 1
LogoLetter.Text = "D"
LogoLetter.Font = Enum.Font.GothamBlack
LogoLetter.TextSize = 25
LogoLetter.TextColor3 = Color3.fromRGB(245, 247, 255)
LogoLetter.TextXAlignment = Enum.TextXAlignment.Center
LogoLetter.TextYAlignment = Enum.TextYAlignment.Center
LogoLetter.Parent = Logo

local LogoAccent = Instance.new("Frame")
LogoAccent.Name = "Accent"
LogoAccent.AnchorPoint = Vector2.new(0.5, 0.5)
LogoAccent.Position = UDim2.new(1, -7, 1, -7)
LogoAccent.Size = UDim2.fromOffset(7, 7)
LogoAccent.BackgroundColor3 = Palette.AccentEnd
LogoAccent.BorderSizePixel = 0
LogoAccent.Rotation = 45
LogoAccent.Parent = Logo

local LogoAccentCorner = Instance.new("UICorner")
LogoAccentCorner.CornerRadius = UDim.new(0, 1)
LogoAccentCorner.Parent = LogoAccent

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Name = "Title"
TitleLabel.Position = UDim2.fromOffset(68, 14)
TitleLabel.Size = UDim2.fromOffset(220, 21)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = Config.Title
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 19
TitleLabel.TextColor3 = Palette.Text
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.TextYAlignment = Enum.TextYAlignment.Center
TitleLabel.Parent = Window

local SubtitleLabel = Instance.new("TextLabel")
SubtitleLabel.Name = "Subtitle"
SubtitleLabel.Position = UDim2.fromOffset(68, 35)
SubtitleLabel.Size = UDim2.fromOffset(230, 16)
SubtitleLabel.BackgroundTransparency = 1
SubtitleLabel.Text = Config.Subtitle
SubtitleLabel.Font = Enum.Font.Gotham
SubtitleLabel.TextSize = 12
SubtitleLabel.TextColor3 = Palette.SubText
SubtitleLabel.TextXAlignment = Enum.TextXAlignment.Left
SubtitleLabel.TextYAlignment = Enum.TextYAlignment.Center
SubtitleLabel.Parent = Window

local VersionBadge = Instance.new("Frame")
VersionBadge.Name = "VersionBadge"
VersionBadge.AnchorPoint = Vector2.new(1, 0)
VersionBadge.Position = UDim2.new(1, -20, 0, 23)
VersionBadge.Size = UDim2.fromOffset(126, 22)
VersionBadge.BackgroundColor3 = Palette.Card
VersionBadge.BorderSizePixel = 0
VersionBadge.Parent = Window

local VersionBadgeCorner = Instance.new("UICorner")
VersionBadgeCorner.CornerRadius = UDim.new(1, 0)
VersionBadgeCorner.Parent = VersionBadge

local VersionBadgeStroke = Instance.new("UIStroke")
VersionBadgeStroke.Color = Palette.Border
VersionBadgeStroke.Transparency = 0.25
VersionBadgeStroke.Thickness = 1
VersionBadgeStroke.Parent = VersionBadge

local VersionLabel = Instance.new("TextLabel")
VersionLabel.Name = "Version"
VersionLabel.Position = UDim2.fromOffset(10, 0)
VersionLabel.Size = UDim2.fromOffset(52, 22)
VersionLabel.BackgroundTransparency = 1
VersionLabel.Text = Config.Version
VersionLabel.Font = Enum.Font.GothamSemibold
VersionLabel.TextSize = 10
VersionLabel.TextColor3 = Palette.Text
VersionLabel.TextXAlignment = Enum.TextXAlignment.Left
VersionLabel.TextYAlignment = Enum.TextYAlignment.Center
VersionLabel.Parent = VersionBadge

local OnlineLabel = Instance.new("TextLabel")
OnlineLabel.Name = "Online"
OnlineLabel.AnchorPoint = Vector2.new(1, 0)
OnlineLabel.Position = UDim2.new(1, -10, 0, 0)
OnlineLabel.Size = UDim2.fromOffset(80, 22)
OnlineLabel.BackgroundTransparency = 1
OnlineLabel.Text = "● ONLINE"
OnlineLabel.Font = Enum.Font.GothamBold
OnlineLabel.TextSize = 10
OnlineLabel.TextColor3 = Palette.Success
OnlineLabel.TextXAlignment = Enum.TextXAlignment.Right
OnlineLabel.TextYAlignment = Enum.TextYAlignment.Center
OnlineLabel.Parent = VersionBadge

-- 4. Telemetry cards

local function createCard(index, x, caption, value)
    local Card = Instance.new("Frame")
    Card.Name = "Card" .. tostring(index)
    Card.Position = UDim2.fromOffset(x, 62)
    Card.Size = UDim2.fromOffset(130, 42)
    Card.BackgroundColor3 = Palette.Card
    Card.BorderSizePixel = 0
    Card.Parent = Window

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 8)
    Corner.Parent = Card

    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Palette.Border
    Stroke.Transparency = 0.25
    Stroke.Thickness = 1
    Stroke.Parent = Card

    local CaptionLabel = Instance.new("TextLabel")
    CaptionLabel.Name = "Caption"
    CaptionLabel.Position = UDim2.fromOffset(8, 5)
    CaptionLabel.Size = UDim2.fromOffset(114, 11)
    CaptionLabel.BackgroundTransparency = 1
    CaptionLabel.Text = caption
    CaptionLabel.Font = Enum.Font.GothamBold
    CaptionLabel.TextSize = 9
    CaptionLabel.TextColor3 = Palette.SubText
    CaptionLabel.TextXAlignment = Enum.TextXAlignment.Left
    CaptionLabel.TextYAlignment = Enum.TextYAlignment.Center
    CaptionLabel.Parent = Card

    local ValueLabel = Instance.new("TextLabel")
    ValueLabel.Name = "Value"
    ValueLabel.Position = UDim2.fromOffset(8, 18)
    ValueLabel.Size = UDim2.fromOffset(114, 16)
    ValueLabel.BackgroundTransparency = 1
    ValueLabel.Text = value
    ValueLabel.Font = Enum.Font.GothamSemibold
    ValueLabel.TextSize = 11
    ValueLabel.TextColor3 = Palette.Text
    ValueLabel.TextTruncate = Enum.TextTruncate.AtEnd
    ValueLabel.TextXAlignment = Enum.TextXAlignment.Left
    ValueLabel.TextYAlignment = Enum.TextYAlignment.Center
    ValueLabel.Parent = Card

    return Card, ValueLabel
end

local executorName = "Roblox Studio"
if type(identifyexecutor) == "function" then
    local ok, name = pcall(identifyexecutor)
    if ok and type(name) == "string" and name ~= "" then
        executorName = name
    end
end

local _, EnvironmentValue = createCard(1, 20, "ENVIRONMENT", executorName)
local _, ExperienceValue = createCard(2, 155, "EXPERIENCE", "Loading...")
local _, LicenseValue = createCard(3, 290, "LICENSE", "Open Source • GPL-3.0")

task.spawn(function()
    local ok, name = pcall(function()
        local MarketplaceService = game:GetService("MarketplaceService")
        local info = MarketplaceService:GetProductInfo(game.PlaceId)
        return info and info.Name
    end)
    if ok and type(name) == "string" and name ~= "" then
        pcall(function()
            if ExperienceValue.Parent then
                ExperienceValue.Text = name
            end
        end)
    else
        pcall(function()
            if ExperienceValue.Parent then
                ExperienceValue.Text = "Unknown Experience"
            end
        end)
    end
end)

-- 5. Live terminal

local Terminal = Instance.new("Frame")
Terminal.Name = "Terminal"
Terminal.Position = UDim2.fromOffset(20, 112)
Terminal.Size = UDim2.fromOffset(400, 54)
Terminal.BackgroundColor3 = Palette.Terminal
Terminal.BorderSizePixel = 0
Terminal.Parent = Window

local TerminalCorner = Instance.new("UICorner")
TerminalCorner.CornerRadius = UDim.new(0, 8)
TerminalCorner.Parent = Terminal

local TerminalStroke = Instance.new("UIStroke")
TerminalStroke.Color = Palette.Border
TerminalStroke.Transparency = 0.4
TerminalStroke.Thickness = 1
TerminalStroke.Parent = Terminal

local LogLabels = {}
for i = 1, 3 do
    local LogLabel = Instance.new("TextLabel")
    LogLabel.Name = "Log" .. tostring(i)
    LogLabel.Position = UDim2.fromOffset(10, 5 + (i - 1) * 14)
    LogLabel.Size = UDim2.fromOffset(380, 13)
    LogLabel.BackgroundTransparency = 1
    LogLabel.Text = ""
    LogLabel.Font = MonoFont
    LogLabel.TextSize = 11
    LogLabel.TextColor3 = Palette.SubText
    LogLabel.TextTruncate = Enum.TextTruncate.AtEnd
    LogLabel.TextXAlignment = Enum.TextXAlignment.Left
    LogLabel.TextYAlignment = Enum.TextYAlignment.Center
    LogLabel.Parent = Terminal
    LogLabels[i] = LogLabel
end

-- 6. Footer and progress

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Name = "Status"
StatusLabel.Position = UDim2.fromOffset(20, 174)
StatusLabel.Size = UDim2.fromOffset(300, 14)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Initializing..."
StatusLabel.Font = Enum.Font.GothamSemibold
StatusLabel.TextSize = 11
StatusLabel.TextColor3 = Palette.Text
StatusLabel.TextTruncate = Enum.TextTruncate.AtEnd
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.TextYAlignment = Enum.TextYAlignment.Center
StatusLabel.Parent = Window

local PercentLabel = Instance.new("TextLabel")
PercentLabel.Name = "Percent"
PercentLabel.Position = UDim2.fromOffset(320, 174)
PercentLabel.Size = UDim2.fromOffset(100, 14)
PercentLabel.BackgroundTransparency = 1
PercentLabel.Text = "0%"
PercentLabel.Font = Enum.Font.GothamSemibold
PercentLabel.TextSize = 11
PercentLabel.TextColor3 = Palette.Text
PercentLabel.TextXAlignment = Enum.TextXAlignment.Right
PercentLabel.TextYAlignment = Enum.TextYAlignment.Center
PercentLabel.Parent = Window

local ProgressTrack = Instance.new("Frame")
ProgressTrack.Name = "ProgressTrack"
ProgressTrack.Position = UDim2.fromOffset(20, 192)
ProgressTrack.Size = UDim2.fromOffset(400, 6)
ProgressTrack.BackgroundColor3 = Palette.Card
ProgressTrack.BorderSizePixel = 0
ProgressTrack.ClipsDescendants = true
ProgressTrack.Parent = Window

local ProgressTrackCorner = Instance.new("UICorner")
ProgressTrackCorner.CornerRadius = UDim.new(1, 0)
ProgressTrackCorner.Parent = ProgressTrack

local ProgressTrackStroke = Instance.new("UIStroke")
ProgressTrackStroke.Color = Palette.Border
ProgressTrackStroke.Transparency = 0.35
ProgressTrackStroke.Thickness = 1
ProgressTrackStroke.Parent = ProgressTrack

local ProgressFill = Instance.new("Frame")
ProgressFill.Name = "Fill"
ProgressFill.Size = UDim2.new(0, 0, 1, 0)
ProgressFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
ProgressFill.BorderSizePixel = 0
ProgressFill.Parent = ProgressTrack

local ProgressFillCorner = Instance.new("UICorner")
ProgressFillCorner.CornerRadius = UDim.new(1, 0)
ProgressFillCorner.Parent = ProgressFill

local ProgressGradient = Instance.new("UIGradient")
ProgressGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Palette.AccentStart),
    ColorSequenceKeypoint.new(1, Palette.AccentEnd),
})
ProgressGradient.Parent = ProgressFill

local RepoLabel = Instance.new("TextLabel")
RepoLabel.Name = "RepoLabel"
RepoLabel.Position = UDim2.fromOffset(20, 210)
RepoLabel.Size = UDim2.fromOffset(270, 12)
RepoLabel.BackgroundTransparency = 1
RepoLabel.Text = Config.RepoLabel
RepoLabel.Font = Enum.Font.Gotham
RepoLabel.TextSize = 10
RepoLabel.TextColor3 = Palette.SubText
RepoLabel.TextTruncate = Enum.TextTruncate.AtEnd
RepoLabel.TextXAlignment = Enum.TextXAlignment.Left
RepoLabel.TextYAlignment = Enum.TextYAlignment.Center
RepoLabel.Parent = Window

local AutoLaunchLabel = Instance.new("TextLabel")
AutoLaunchLabel.Name = "AutoLaunch"
AutoLaunchLabel.Position = UDim2.fromOffset(280, 210)
AutoLaunchLabel.Size = UDim2.fromOffset(140, 12)
AutoLaunchLabel.BackgroundTransparency = 1
AutoLaunchLabel.Text = "Auto-launching..."
AutoLaunchLabel.Font = Enum.Font.Gotham
AutoLaunchLabel.TextSize = 10
AutoLaunchLabel.TextColor3 = Palette.SubText
AutoLaunchLabel.TextXAlignment = Enum.TextXAlignment.Right
AutoLaunchLabel.TextYAlignment = Enum.TextYAlignment.Center
AutoLaunchLabel.Parent = Window

-- 7. Fade helpers

local FadeItems = {}

local function trackTransparency(object)
    if object:IsA("GuiObject") then
        if object.BackgroundTransparency < 1 then
            table.insert(FadeItems, { Object = object, Property = "BackgroundTransparency", Value = object.BackgroundTransparency })
        end
        if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
            if object.TextTransparency < 1 then
                table.insert(FadeItems, { Object = object, Property = "TextTransparency", Value = object.TextTransparency })
            end
        end
        if object:IsA("ImageLabel") or object:IsA("ImageButton") then
            if object.ImageTransparency < 1 then
                table.insert(FadeItems, { Object = object, Property = "ImageTransparency", Value = object.ImageTransparency })
            end
        end
    elseif object:IsA("UIStroke") then
        if object.Transparency < 1 then
            table.insert(FadeItems, { Object = object, Property = "Transparency", Value = object.Transparency })
        end
    end
end

trackTransparency(Window)
for _, descendant in ipairs(Window:GetDescendants()) do
    trackTransparency(descendant)
end

for _, item in ipairs(FadeItems) do
    item.Object[item.Property] = 1
end

-- 8. Loading state and live logs

local StartClock = 0
local Logs = {}
local LogColors = {
    SYS = Color3.fromRGB(156, 170, 200),
    NET = Color3.fromRGB(130, 175, 255),
    MOD = Color3.fromRGB(180, 150, 255),
    ERR = Palette.Error,
}

local function refreshLogs()
    for i = 1, 3 do
        local label = LogLabels[i]
        local entry = Logs[i]
        if entry then
            label.Text = entry.Text
            label.TextColor3 = LogColors[entry.Tag] or Palette.Text
        else
            label.Text = ""
        end
    end
end

local function addLog(tag, message)
    local elapsed = math.max(0, os.clock() - StartClock)
    local minutes = math.floor(elapsed / 60)
    local seconds = elapsed - minutes * 60
    local stamp = string.format("%02d:%04.1f", minutes, seconds)
    table.insert(Logs, {
        Tag = tag,
        Text = string.format("[%s] [%s] %s", stamp, tag, message),
    })
    if #Logs > 3 then
        table.remove(Logs, 1)
    end
    refreshLogs()
end

local ProgressValue = Instance.new("NumberValue")
ProgressValue.Value = 0

local RenderConnection = RunService.RenderStepped:Connect(function()
    local percent = math.clamp(math.floor(ProgressValue.Value * 100 + 0.5), 0, 100)
    if PercentLabel and PercentLabel.Parent then
        PercentLabel.Text = tostring(percent) .. "%"
    end
end)

local function disconnectRender()
    if RenderConnection then
        RenderConnection:Disconnect()
        RenderConnection = nil
    end
end

ScreenGui.Destroying:Connect(function()
    disconnectRender()
end)

local function setProgress(target, duration)
    local info = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    TweenService:Create(ProgressFill, info, {
        Size = UDim2.new(target, 0, 1, 0),
    }):Play()
    TweenService:Create(ProgressValue, info, {
        Value = target,
    }):Play()
end

local function fadeIn()
    local info = TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
    for _, item in ipairs(FadeItems) do
        TweenService:Create(item.Object, info, {
            [item.Property] = item.Value,
        }):Play()
    end
    TweenService:Create(WindowScale, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Scale = 1,
    }):Play()
    task.wait(0.4)
end

local function fadeOut(duration, targetScale)
    disconnectRender()

    local info = TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
    for _, item in ipairs(FadeItems) do
        TweenService:Create(item.Object, info, {
            [item.Property] = 1,
        }):Play()
    end
    TweenService:Create(WindowScale, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        Scale = targetScale,
    }):Play()
    task.wait(duration + 0.02)

    if ScreenGui and ScreenGui.Parent then
        ScreenGui:Destroy()
    end
end

local function showError(reason, tag)
    local text = tostring(reason)
    StatusLabel.Text = text
    StatusLabel.TextColor3 = Palette.Error
    PercentLabel.TextColor3 = Palette.Error
    ProgressGradient.Enabled = false
    ProgressFill.BackgroundColor3 = Palette.Error
    addLog(tag or "ERR", text)
    task.wait(2.5)
    fadeOut(0.25, 0.94)
end

-- 9. Lifecycle

fadeIn()

StartClock = os.clock()
addLog("SYS", "Waiting for initialization...")
task.wait(Config.InitialDelay)

-- Stage 1: 30%
addLog("SYS", "Checking runtime & environment...")
setProgress(0.30, 0.45)
task.wait(0.45)

-- Stage 2: 65% + bundle request
StatusLabel.Text = "Fetching bundle..."
addLog("NET", "Downloading Define Hub bundle...")
setProgress(0.65, 0.50)

local requestStarted = os.clock()
local fetchOk = true
local bundle = nil

if not Config.TestMode then
    fetchOk, bundle = pcall(function()
        return game:HttpGet(Config.MainScriptUrl, true)
    end)
    if fetchOk and (type(bundle) ~= "string" or #bundle == 0) then
        fetchOk = false
        bundle = "Empty response from server"
    end
end

local requestElapsed = os.clock() - requestStarted
if requestElapsed < 0.50 then
    task.wait(0.50 - requestElapsed)
end

if not fetchOk then
    showError("Download failed: " .. tostring(bundle), "NET")
    return
end

local compiledBundle = nil
if not Config.TestMode then
    local compileOk, compileResult, compileError = pcall(loadstring, bundle)
    if not compileOk then
        showError("Compilation failed: " .. tostring(compileResult), "MOD")
        return
    end
    if not compileResult then
        showError("Compilation failed: " .. tostring(compileError), "MOD")
        return
    end
    compiledBundle = compileResult
end

-- Stage 3: 100%
addLog("MOD", "Bundle verified. Launching interface...")
StatusLabel.Text = "Ready!"
setProgress(1.0, 0.35)
task.wait(0.35)

-- Success: brief pause, fade out, destroy, then launch the bundle
task.wait(0.3)
fadeOut(0.25, 0.94)

if compiledBundle then
    local ok, err = pcall(compiledBundle)
    if not ok then
        warn("[Define Hub] Runtime error: " .. tostring(err))
    end
end
