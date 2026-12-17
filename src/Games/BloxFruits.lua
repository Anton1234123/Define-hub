local BloxFruits = {}

function BloxFruits.init(Library, Window)
    local Tab = Window:AddTab({ Title = "Blox Fruits", Icon = "swords" })

    local MainSection = Tab:AddSection("Main Farm")

    MainSection:AddToggle("AutoFarmToggle", {
        Title = "Auto Farm Level",
        Default = false,
        Callback = function(Value)
            print("Auto Farm Level:", Value)
        end,
    })

    MainSection:AddDropdown("SelectQuest", {
        Title = "Select Quest",
        Values = { "Bandit [Lv. 5]", "Monkey [Lv. 14]", "Gorilla [Lv. 20]" },
        Default = 1,
        Callback = function(Value)
            print("Selected Quest:", Value)
        end,
    })
end

return BloxFruits
