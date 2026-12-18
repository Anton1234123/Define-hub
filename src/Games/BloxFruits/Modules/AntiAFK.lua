local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local AntiAFK = {
    Enabled = false,
}

local virtualUser
pcall(function()
    virtualUser = game:GetService("VirtualUser")
end)

local connection

local function onIdled()
    if not AntiAFK.Enabled or not virtualUser then
        return
    end
    pcall(function()
        virtualUser:CaptureController()
        virtualUser:ClickButton2(Vector2.new())
    end)
end

function AntiAFK.SetEnabled(enabled)
    AntiAFK.Enabled = enabled

    if enabled then
        if not connection then
            connection = LocalPlayer.Idled:Connect(onIdled)
        end
    elseif connection then
        connection:Disconnect()
        connection = nil
    end
end

return AntiAFK
