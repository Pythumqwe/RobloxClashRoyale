local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Knit = require(ReplicatedStorage.Packages.Knit)

Knit.AddServices(ServerStorage.Services)

Knit.Start():andThen(function()
    print("Server init successful")
end)
