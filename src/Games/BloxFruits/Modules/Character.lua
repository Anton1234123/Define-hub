local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local Character = {}

function Character.Get()
    return LocalPlayer.Character
end

function Character.GetHumanoid()
    local char = LocalPlayer.Character
    if not char then
        return nil
    end
    return char:FindFirstChildOfClass("Humanoid")
end

function Character.GetRoot()
    local char = LocalPlayer.Character
    if not char then
        return nil
    end
    return char:FindFirstChild("HumanoidRootPart")
end

function Character.IsAlive()
    local char = LocalPlayer.Character
    if not char then
        return false
    end
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    return humanoid ~= nil and root ~= nil and humanoid.Health > 0
end

function Character.OnAdded(callback)
    if LocalPlayer.Character then
        task.spawn(callback, LocalPlayer.Character)
    end
    return LocalPlayer.CharacterAdded:Connect(callback)
end

function Character.Teleport(cframe)
    local root = Character.GetRoot()
    if root then
        root.CFrame = cframe
    end
end

return Character
