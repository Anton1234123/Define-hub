local Movement = require(script.Modules.Movement)
local AntiAFK = require(script.Modules.AntiAFK)

local BloxFruits = {}

function BloxFruits.init(Library, Window)
    local Tab = Window:AddTab({ Title = "Blox Fruits", Icon = "swords" })

    local FarmSection = Tab:AddSection("Main Farm")

    FarmSection:AddToggle("AutoFarmToggle", {
        Title = "Auto Farm Level",
        Default = false,
        Callback = function(Value)
            print("Auto Farm Level:", Value)
        end,
    })

    FarmSection:AddDropdown("SelectQuest", {
        Title = "Select Quest",
        Values = { "Bandit [Lv. 5]", "Monkey [Lv. 14]", "Gorilla [Lv. 20]" },
        Default = 1,
        Callback = function(Value)
            print("Selected Quest:", Value)
        end,
    })

    local MovementSection = Tab:AddSection("Movement")

    MovementSection:AddToggle("WalkSpeedToggle", {
        Title = "WalkSpeed",
        Description = "Changes your character walk speed.",
        Default = false,
        Callback = function(Value)
            Movement.SetWalkSpeedEnabled(Value)
        end,
    })

    MovementSection:AddSlider("WalkSpeedValue", {
        Title = "WalkSpeed Value",
        Description = "Walk speed in studs per second.",
        Default = 60,
        Min = 16,
        Max = 500,
        Rounding = 0,
        Callback = function(Value)
            Movement.SetWalkSpeed(Value)
        end,
    })

    MovementSection:AddToggle("JumpPowerToggle", {
        Title = "JumpPower",
        Description = "Changes your character jump power.",
        Default = false,
        Callback = function(Value)
            Movement.SetJumpPowerEnabled(Value)
        end,
    })

    MovementSection:AddSlider("JumpPowerValue", {
        Title = "JumpPower Value",
        Description = "Jump power value.",
        Default = 100,
        Min = 50,
        Max = 500,
        Rounding = 0,
        Callback = function(Value)
            Movement.SetJumpPower(Value)
        end,
    })

    MovementSection:AddToggle("InfiniteJumpToggle", {
        Title = "Infinite Jump",
        Description = "Allows you to jump again while in mid-air.",
        Default = false,
        Callback = function(Value)
            Movement.SetInfiniteJumpEnabled(Value)
        end,
    })

    MovementSection:AddToggle("FlyToggle", {
        Title = "Fly",
        Description = "WASD to move, Space up, LeftCtrl down.",
        Default = false,
        Callback = function(Value)
            Movement.SetFlyEnabled(Value)
        end,
    })

    MovementSection:AddSlider("FlySpeedValue", {
        Title = "Fly Speed",
        Description = "Fly speed in studs per second.",
        Default = 60,
        Min = 20,
        Max = 300,
        Rounding = 0,
        Callback = function(Value)
            Movement.SetFlySpeed(Value)
        end,
    })

    MovementSection:AddToggle("NoclipToggle", {
        Title = "Noclip",
        Description = "Walk through walls and objects.",
        Default = false,
        Callback = function(Value)
            Movement.SetNoclipEnabled(Value)
        end,
    })

    local PlayerSection = Tab:AddSection("Player")

    PlayerSection:AddToggle("AntiAFKToggle", {
        Title = "Anti-AFK",
        Description = "Prevents you from being kicked for being idle.",
        Default = false,
        Callback = function(Value)
            AntiAFK.SetEnabled(Value)
        end,
    })
end

return BloxFruits
