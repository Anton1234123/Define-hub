local Library = require(script.Library)
local SaveManager = require(script.Addons.SaveManager)
local InterfaceManager = require(script.Addons.InterfaceManager)

local SupportedGames = {
    [2753919741] = "BloxFruits",
    [444227218] = "BloxFruits",
    [7449423635] = "BloxFruits",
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

local gameKey = SupportedGames[game.PlaceId]

if gameKey and script.Games:FindFirstChild(gameKey) then
    require(script.Games[gameKey]).init(Library, Window)
else
    Library:Notify({
        Title = "Define Hub",
        Content = "Эта игра не поддерживается. Доступен только Blox Fruits.",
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
