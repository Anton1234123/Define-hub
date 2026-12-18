local Library = require(script.Library)
local SaveManager = require(script.Addons.SaveManager)
local InterfaceManager = require(script.Addons.InterfaceManager)

local BLOX_FRUITS_UNIVERSE_ID = 994732206

local SupportedGames = {
    [2753915549] = "BloxFruits", -- Sea 1 / main
    [4442272183] = "BloxFruits", -- Sea 2 / old world
    [7449423635] = "BloxFruits", -- Sea 3
    [85211729168715] = "BloxFruits",
    [79091703265657] = "BloxFruits",
    [100117331123089] = "BloxFruits",
    [113741252407134] = "BloxFruits",
    [114279672983750] = "BloxFruits",
}

local Window = Library:CreateWindow({
    Title = "Define Hub",
    SubTitle = "Blox Fruits Edition",
    TabWidth = 160,
    Size = UDim2.fromOffset(580, 460),
    Acrylic = true,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.RightControl,
})

-- Blox Fruits is the only game module right now, so always show its tab even if
-- the game check fails (e.g. a new place id under the same or another universe).
local gameKey = (game.GameId == BLOX_FRUITS_UNIVERSE_ID and "BloxFruits") or SupportedGames[game.PlaceId] or "BloxFruits"

if gameKey and script.Games:FindFirstChild(gameKey) then
    require(script.Games[gameKey]).init(Library, Window)
else
    Library:Notify({
        Title = "Define Hub",
        Content = "Не удалось загрузить модуль игры.",
        Duration = 6,
    })
end

local Settings = Window:AddTab({ Title = "Settings", Icon = "settings" })
SaveManager:SetLibrary(Library)
InterfaceManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({ "MenuKeybind" })
InterfaceManager:SetFolder("DefineHub")
SaveManager:SetFolder("DefineHub/" .. (gameKey or "Universal"))
InterfaceManager:BuildInterfaceSection(Settings)
SaveManager:BuildConfigSection(Settings)

Window:SelectTab(1)

Library:Notify({
    Title = "Define Hub",
    Content = "Спасибо за использование Define Hub!",
    Duration = 5,
})

return Library
