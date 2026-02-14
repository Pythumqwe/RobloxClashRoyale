local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Knit = require(ReplicatedStorage.Packages.Knit)

local EnergyGuiController = Knit.CreateController {Name = "EnergyGuiController"}
EnergyGuiController.currentEnergy = 5
EnergyGuiController.maxEnergy = 10
EnergyGuiController.regenSpeed = 0.35
EnergyGuiController.energyProgressBar = Players.LocalPlayer.PlayerGui:WaitForChild("ControlGui"):WaitForChild("EnergyProgressBar")

local function lerp(a: number, b: number, c: number)
    return a + (b - a) * c
end

function EnergyGuiController:setupBarAnimation()
    local display = 0
    local smoothness = 0.15
    
    RunService.RenderStepped:Connect(function(deltaTime)
        self.currentEnergy = math.min(self.currentEnergy + self.regenSpeed * deltaTime, self.maxEnergy)
        self.energyProgressBar.EnergyDisplay.Text = math.modf(self.currentEnergy) .. " / " .. self.maxEnergy
        display = lerp(display, self.currentEnergy, smoothness)
        EnergyGuiController.energyProgressBar.Progress.Size = UDim2.fromScale(display / self.maxEnergy, 1)
    end)
end

-- 更新當前能量
function EnergyGuiController:updateEnergy(newEnergy: number)
    self.currentEnergy = newEnergy
end

function EnergyGuiController:KnitInit()
    
end

function EnergyGuiController:KnitStart()
    local MatchService = Knit.GetService("MatchService")
    local EnergyService = Knit.GetService("EnergyService")

    MatchService.onGameBegan:Connect(function()
        self:setupBarAnimation()
    end)

    EnergyService.onEnergySpend:Connect(function(newEnergy: number)
        self:updateEnergy(newEnergy)
    end)
end

return EnergyGuiController