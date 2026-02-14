local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Packages.Knit)
local CardStats = require(ReplicatedStorage.Configs.CardStats)

local UnitHealthGui = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("GUIs"):WaitForChild("UnitHealthGui")
local UnitGuiController = Knit.CreateController {
    Name = "UnitGuiController"
}

-- 初始化事件 (單位生成時的 GUI 添加)
function UnitGuiController:initUnitGuiGen(unitService)
    unitService.onUnitAdded:Connect(function(model: Model)
        local isOurTeam = model:GetAttribute("Team") == Players.LocalPlayer:GetAttribute("Team")
        local healthGui = UnitHealthGui:Clone()
        healthGui.HealthBar.Progress.BackgroundColor3 = if isOurTeam 
            then Color3.fromRGB(0, 87, 127) 
            else Color3.fromRGB(127, 0, 0)
        healthGui.Parent = model

        local maxHealth = CardStats[model.Name].Health
        model:GetAttributeChangedSignal("Health"):Connect(function()
            local newHealth = model:GetAttribute("Health")
            healthGui.HealthBar.Progress.Size = UDim2.fromScale(newHealth / maxHealth, 1)
        end)
    end)
end

function UnitGuiController:KnitInit()
    
end

function UnitGuiController:KnitStart()
    local UnitService = Knit.GetService("UnitService")
    self:initUnitGuiGen(UnitService)
end

return UnitGuiController