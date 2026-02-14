local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local Knit = require(ReplicatedStorage.Packages.Knit)

Knit.AddControllers(StarterPlayer.StarterPlayerScripts.Constrollers)
Knit.AddControllers(StarterPlayer.StarterPlayerScripts.GuiControllers)

Knit.Start():andThen(function()
    print("Client init successful")
end)