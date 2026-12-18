local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Character = require(script.Parent.Character)
local Loop = require(script.Parent.Loop)

local DEFAULT_WALKSPEED = 16
local DEFAULT_JUMPPOWER = 50
local FLY_MAX_FORCE = 9e9
local FLY_GYRO_P = 9e4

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

-- Shared per-frame connection for features that must re-apply every frame.
local updateConnection = nil
local updateMovement

local function refreshUpdateConnection()
    local shouldRun = Movement.WalkSpeedEnabled or Movement.JumpPowerEnabled or Movement.FlyEnabled
    if shouldRun then
        if not updateConnection then
            updateConnection = RunService.RenderStepped:Connect(function(dt)
                updateMovement(dt)
            end)
        end
    elseif updateConnection then
        updateConnection:Disconnect()
        updateConnection = nil
    end
end

-- Character / humanoid property binding

local boundHumanoid = nil
local walkSpeedSignal = nil
local jumpPowerSignal = nil
local useJumpPowerSignal = nil

local function disconnectHumanoidSignals()
    if walkSpeedSignal then
        pcall(function()
            walkSpeedSignal:Disconnect()
        end)
        walkSpeedSignal = nil
    end
    if jumpPowerSignal then
        pcall(function()
            jumpPowerSignal:Disconnect()
        end)
        jumpPowerSignal = nil
    end
    if useJumpPowerSignal then
        pcall(function()
            useJumpPowerSignal:Disconnect()
        end)
        useJumpPowerSignal = nil
    end
end

local function applyWalkSpeed(humanoid)
    if not humanoid or not Movement.WalkSpeedEnabled then
        return
    end
    local target = tonumber(Movement.WalkSpeed) or DEFAULT_WALKSPEED
    if humanoid.WalkSpeed ~= target then
        humanoid.WalkSpeed = target
    end
end

local function applyJumpPower(humanoid)
    if not humanoid or not Movement.JumpPowerEnabled then
        return
    end
    local target = tonumber(Movement.JumpPower) or DEFAULT_JUMPPOWER
    if humanoid.UseJumpPower ~= true then
        humanoid.UseJumpPower = true
    end
    if humanoid.JumpPower ~= target then
        humanoid.JumpPower = target
    end
end

local function bindHumanoid(humanoid)
    if humanoid == boundHumanoid then
        return
    end

    disconnectHumanoidSignals()
    boundHumanoid = humanoid
    if not humanoid then
        return
    end

    pcall(function()
        walkSpeedSignal = humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
            applyWalkSpeed(humanoid)
        end)
    end)
    pcall(function()
        jumpPowerSignal = humanoid:GetPropertyChangedSignal("JumpPower"):Connect(function()
            applyJumpPower(humanoid)
        end)
    end)
    pcall(function()
        useJumpPowerSignal = humanoid:GetPropertyChangedSignal("UseJumpPower"):Connect(function()
            applyJumpPower(humanoid)
        end)
    end)
end

-- WalkSpeed

function Movement.SetWalkSpeedEnabled(enabled)
    enabled = enabled == true
    local wasEnabled = Movement.WalkSpeedEnabled
    Movement.WalkSpeedEnabled = enabled

    local humanoid = Character.GetHumanoid()
    if humanoid then
        bindHumanoid(humanoid)
    end

    if enabled then
        applyWalkSpeed(humanoid)
    elseif wasEnabled and humanoid then
        humanoid.WalkSpeed = DEFAULT_WALKSPEED
    end

    refreshUpdateConnection()
end

function Movement.SetWalkSpeed(value)
    Movement.WalkSpeed = tonumber(value) or Movement.WalkSpeed
    if Movement.WalkSpeedEnabled then
        applyWalkSpeed(Character.GetHumanoid())
    end
end

-- JumpPower

function Movement.SetJumpPowerEnabled(enabled)
    enabled = enabled == true
    local wasEnabled = Movement.JumpPowerEnabled
    Movement.JumpPowerEnabled = enabled

    local humanoid = Character.GetHumanoid()
    if humanoid then
        bindHumanoid(humanoid)
    end

    if enabled then
        applyJumpPower(humanoid)
    elseif wasEnabled and humanoid then
        humanoid.UseJumpPower = true
        humanoid.JumpPower = DEFAULT_JUMPPOWER
    end

    refreshUpdateConnection()
end

function Movement.SetJumpPower(value)
    Movement.JumpPower = tonumber(value) or Movement.JumpPower
    if Movement.JumpPowerEnabled then
        applyJumpPower(Character.GetHumanoid())
    end
end

-- Infinite Jump

local infiniteJumpConnection

function Movement.SetInfiniteJumpEnabled(enabled)
    Movement.InfiniteJumpEnabled = enabled == true

    if Movement.InfiniteJumpEnabled then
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

-- Fly (Fly GUI V3 style: BodyVelocity + BodyGyro, camera relative controls)

local flyVelocity = nil
local flyGyro = nil
local flyRoot = nil
local flySpeed = 0

local function destroyFlyInstances()
    if flyVelocity then
        pcall(function()
            flyVelocity:Destroy()
        end)
        flyVelocity = nil
    end
    if flyGyro then
        pcall(function()
            flyGyro:Destroy()
        end)
        flyGyro = nil
    end
    flyRoot = nil
end

local function ensureFlyInstances(root)
    if flyRoot == root and flyVelocity and flyGyro then
        return flyVelocity, flyGyro
    end

    destroyFlyInstances()
    if not root then
        return nil
    end

    local ok, bodyVelocity, bodyGyro = pcall(function()
        local velocity = Instance.new("BodyVelocity")
        velocity.Name = "DefineHubFlyVelocity"
        velocity.MaxForce = Vector3.new(FLY_MAX_FORCE, FLY_MAX_FORCE, FLY_MAX_FORCE)
        velocity.Velocity = Vector3.new(0, 0, 0)
        velocity.Parent = root

        local gyro = Instance.new("BodyGyro")
        gyro.Name = "DefineHubFlyGyro"
        gyro.MaxTorque = Vector3.new(FLY_MAX_FORCE, FLY_MAX_FORCE, FLY_MAX_FORCE)
        gyro.P = FLY_GYRO_P
        gyro.D = 500
        gyro.CFrame = root.CFrame
        gyro.Parent = root

        return velocity, gyro
    end)

    if ok then
        flyVelocity = bodyVelocity
        flyGyro = bodyGyro
        flyRoot = root
        return flyVelocity, flyGyro
    end

    destroyFlyInstances()
    return nil
end

local function flyStep(dt)
    if not Movement.FlyEnabled then
        return
    end

    local root = Character.GetRoot()
    local humanoid = Character.GetHumanoid()
    if not root or not humanoid or humanoid.Health <= 0 then
        flySpeed = 0
        destroyFlyInstances()
        return
    end

    if humanoid.PlatformStand ~= true then
        humanoid.PlatformStand = true
    end

    local camera = Workspace.CurrentCamera
    if not camera then
        return
    end

    local bodyVelocity, bodyGyro = ensureFlyInstances(root)
    if not bodyVelocity or not bodyGyro then
        return
    end

    local forward = 0
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then
        forward += 1
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then
        forward -= 1
    end

    local strafe = 0
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then
        strafe += 1
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then
        strafe -= 1
    end

    local vertical = 0
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
        vertical += 1
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
        vertical -= 1
    end

    local camCF = camera.CFrame
    local direction = (camCF.LookVector * forward)
        + (camCF.RightVector * strafe)
        + (Vector3.new(0, vertical, 0))
    local isMoving = direction.Magnitude > 0.0001
    if isMoving then
        direction = direction.Unit
    end

    local maxSpeed = math.max(tonumber(Movement.FlySpeed) or 60, 1)
    local step = 1
    if type(dt) == "number" and dt > 0 then
        step = math.clamp(dt * 60, 0, 4)
    end

    if isMoving then
        flySpeed = math.clamp(flySpeed + (0.5 + flySpeed / maxSpeed) * step, 0, maxSpeed)
    else
        flySpeed = math.clamp(flySpeed - step, 0, maxSpeed)
    end

    local velocity = Vector3.new(0, 0, 0)
    if isMoving and flySpeed > 0 then
        velocity = direction * flySpeed
    end

    bodyVelocity.MaxForce = Vector3.new(FLY_MAX_FORCE, FLY_MAX_FORCE, FLY_MAX_FORCE)
    bodyVelocity.Velocity = velocity
    bodyGyro.MaxTorque = Vector3.new(FLY_MAX_FORCE, FLY_MAX_FORCE, FLY_MAX_FORCE)
    bodyGyro.P = FLY_GYRO_P
    bodyGyro.CFrame = camCF
        * CFrame.Angles(-math.rad(forward * 50 * (flySpeed / maxSpeed)), 0, 0)
end

function Movement.SetFlyEnabled(enabled)
    enabled = enabled == true
    local wasEnabled = Movement.FlyEnabled
    Movement.FlyEnabled = enabled

    if enabled then
        flySpeed = 0
        local humanoid = Character.GetHumanoid()
        if humanoid then
            humanoid.PlatformStand = true
        end
        local root = Character.GetRoot()
        if root then
            ensureFlyInstances(root)
        end
        refreshUpdateConnection()
    else
        flySpeed = 0
        destroyFlyInstances()
        if wasEnabled then
            local humanoid = Character.GetHumanoid()
            if humanoid then
                humanoid.PlatformStand = false
            end
            local root = Character.GetRoot()
            if root then
                pcall(function()
                    root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                end)
                pcall(function()
                    root.Velocity = Vector3.new(0, 0, 0)
                end)
            end
        end
        refreshUpdateConnection()
    end
end

function Movement.SetFlySpeed(value)
    Movement.FlySpeed = tonumber(value) or Movement.FlySpeed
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
            pcall(function()
                part.CanCollide = true
            end)
        end
    end
    table.clear(noclipParts)
end

local noclipLoop = Loop.new(applyNoclip, 0.1)

function Movement.SetNoclipEnabled(enabled)
    local wasEnabled = Movement.NoclipEnabled
    Movement.NoclipEnabled = enabled == true

    if Movement.NoclipEnabled then
        applyNoclip()
        noclipLoop:Start()
    else
        noclipLoop:Stop()
        if wasEnabled then
            restoreNoclip()
        end
    end
end

-- Per-frame enforcement (keeps Roblox / Blox Fruits from overwriting values)

function updateMovement(dt)
    local humanoid = Character.GetHumanoid()
    if humanoid then
        bindHumanoid(humanoid)
        if Movement.WalkSpeedEnabled then
            applyWalkSpeed(humanoid)
        end
        if Movement.JumpPowerEnabled then
            applyJumpPower(humanoid)
        end
    else
        bindHumanoid(nil)
    end

    if Movement.FlyEnabled then
        flyStep(dt)
    end
end

-- Re-apply states on respawn; the frame hook also verifies the new humanoid.
Character.OnAdded(function(char)
    local humanoid = char and char:FindFirstChildOfClass("Humanoid")
    if humanoid then
        bindHumanoid(humanoid)
        if Movement.WalkSpeedEnabled then
            applyWalkSpeed(humanoid)
        end
        if Movement.JumpPowerEnabled then
            applyJumpPower(humanoid)
        end
    end
    if Movement.FlyEnabled and char then
        if humanoid then
            humanoid.PlatformStand = true
        end
        flySpeed = 0
        local root = char:FindFirstChild("HumanoidRootPart")
        if root then
            ensureFlyInstances(root)
        end
    end
end)

return Movement
