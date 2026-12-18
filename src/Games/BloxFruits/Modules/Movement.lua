local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Character = require(script.Parent.Character)
local Loop = require(script.Parent.Loop)

local DEFAULT_WALKSPEED = 16
local DEFAULT_JUMPPOWER = 50

local Movement = {
    WalkSpeedEnabled = false,
    WalkSpeed = 60,
    JumpPowerEnabled = false,
    JumpPower = 100,
    InfiniteJumpEnabled = false,
    FlyEnabled = false,
    FlySpeed = 60,
    NoclipEnabled = false,
}

-- WalkSpeed

local function applyWalkSpeed()
    if not Movement.WalkSpeedEnabled then
        return
    end
    local humanoid = Character.GetHumanoid()
    if humanoid then
        humanoid.WalkSpeed = Movement.WalkSpeed
    end
end

local walkSpeedLoop = Loop.new(applyWalkSpeed, 0.25)

function Movement.SetWalkSpeedEnabled(enabled)
    local wasEnabled = Movement.WalkSpeedEnabled
    Movement.WalkSpeedEnabled = enabled

    if enabled then
        applyWalkSpeed()
        walkSpeedLoop:Start()
    else
        walkSpeedLoop:Stop()
        if wasEnabled then
            local humanoid = Character.GetHumanoid()
            if humanoid then
                humanoid.WalkSpeed = DEFAULT_WALKSPEED
            end
        end
    end
end

function Movement.SetWalkSpeed(value)
    Movement.WalkSpeed = value
    if Movement.WalkSpeedEnabled then
        applyWalkSpeed()
    end
end

-- JumpPower

local function applyJumpPower()
    if not Movement.JumpPowerEnabled then
        return
    end
    local humanoid = Character.GetHumanoid()
    if humanoid then
        humanoid.UseJumpPower = true
        humanoid.JumpPower = Movement.JumpPower
    end
end

local jumpPowerLoop = Loop.new(applyJumpPower, 0.25)

function Movement.SetJumpPowerEnabled(enabled)
    local wasEnabled = Movement.JumpPowerEnabled
    Movement.JumpPowerEnabled = enabled

    if enabled then
        applyJumpPower()
        jumpPowerLoop:Start()
    else
        jumpPowerLoop:Stop()
        if wasEnabled then
            local humanoid = Character.GetHumanoid()
            if humanoid then
                humanoid.JumpPower = DEFAULT_JUMPPOWER
            end
        end
    end
end

function Movement.SetJumpPower(value)
    Movement.JumpPower = value
    if Movement.JumpPowerEnabled then
        applyJumpPower()
    end
end

-- Infinite Jump

local infiniteJumpConnection

function Movement.SetInfiniteJumpEnabled(enabled)
    Movement.InfiniteJumpEnabled = enabled

    if enabled then
        if not infiniteJumpConnection then
            infiniteJumpConnection = UserInputService.JumpRequest:Connect(function()
                if not Movement.InfiniteJumpEnabled or not Character.IsAlive() then
                    return
                end
                local humanoid = Character.GetHumanoid()
                if humanoid then
                    humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                end
            end)
        end
    elseif infiniteJumpConnection then
        infiniteJumpConnection:Disconnect()
        infiniteJumpConnection = nil
    end
end

-- Fly

local flyConnection

local function flyStep(dt)
    if not Movement.FlyEnabled then
        return
    end

    local root = Character.GetRoot()
    local humanoid = Character.GetHumanoid()
    if not root or not humanoid or humanoid.Health <= 0 then
        return
    end

    local camera = game:GetService("Workspace").CurrentCamera
    if not camera then
        return
    end

    local direction = Vector3.new(0, 0, 0)
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then
        direction += camera.CFrame.LookVector
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then
        direction -= camera.CFrame.LookVector
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then
        direction += camera.CFrame.RightVector
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then
        direction -= camera.CFrame.RightVector
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
        direction += Vector3.new(0, 1, 0)
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
        direction -= Vector3.new(0, 1, 0)
    end

    if direction.Magnitude > 0 then
        root.CFrame = root.CFrame + direction.Unit * (Movement.FlySpeed * dt)
    end
end

function Movement.SetFlyEnabled(enabled)
    local wasEnabled = Movement.FlyEnabled
    Movement.FlyEnabled = enabled

    if enabled then
        local humanoid = Character.GetHumanoid()
        if humanoid then
            humanoid.PlatformStand = true
        end
        if not flyConnection then
            flyConnection = RunService.RenderStepped:Connect(flyStep)
        end
    else
        if flyConnection then
            flyConnection:Disconnect()
            flyConnection = nil
        end
        if wasEnabled then
            local humanoid = Character.GetHumanoid()
            if humanoid then
                humanoid.PlatformStand = false
            end
            local root = Character.GetRoot()
            if root then
                root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
            end
        end
    end
end

function Movement.SetFlySpeed(value)
    Movement.FlySpeed = value
end

-- Noclip

local noclipParts = {}

local function applyNoclip()
    if not Movement.NoclipEnabled then
        return
    end
    local char = Character.Get()
    if not char then
        return
    end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") and part.CanCollide then
            noclipParts[part] = true
            part.CanCollide = false
        end
    end
end

local function restoreNoclip()
    for part in pairs(noclipParts) do
        if part and part.Parent then
            part.CanCollide = true
        end
    end
    table.clear(noclipParts)
end

local noclipLoop = Loop.new(applyNoclip, 0.1)

function Movement.SetNoclipEnabled(enabled)
    local wasEnabled = Movement.NoclipEnabled
    Movement.NoclipEnabled = enabled

    if enabled then
        applyNoclip()
        noclipLoop:Start()
    else
        noclipLoop:Stop()
        if wasEnabled then
            restoreNoclip()
        end
    end
end

-- Re-apply states that are not handled by loops after respawn
Character.OnAdded(function(char)
    if Movement.FlyEnabled then
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.PlatformStand = true
        end
    end
end)

return Movement
