local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Knit = require(ReplicatedStorage.Packages.Knit)

local EnergyService = Knit.CreateService {
    Name = "EnergyService",
    Client = {
        onEnergySpend = Knit.CreateSignal()
    }
}

EnergyService.blue = {
    player = nil :: Player,
    currentEnergy = 5
}
EnergyService.red = {
    player = nil :: Player,
    currentEnergy = 5
}
EnergyService.maxEnergy = 10
EnergyService.regenSpeed = 0.35
EnergyService.regenSpeedMultiplier = 1

-- 初始化能量再生邏輯
function EnergyService:setupEnergyRegenLogic()
    RunService.Heartbeat:Connect(function(dt)
        local blue = self.blue.currentEnergy + self.regenSpeed * self.regenSpeedMultiplier * dt
        local red = self.red.currentEnergy + self.regenSpeed * self.regenSpeedMultiplier * dt
        self.blue.currentEnergy = math.min(self.maxEnergy, blue)
        self.red.currentEnergy = math.min(self.maxEnergy, red)
    end)
end

-- 消耗能量, 並返回是否成功
function EnergyService:spendEnergy(player: Player, energy: number): boolean
    local temp = player:GetAttribute("Team")
    local team = temp:sub(1, 1):lower() .. temp:sub(2, #temp)
    if self[team].currentEnergy < energy then return false end

    self[team].currentEnergy -= energy
    self.Client.onEnergySpend:Fire(player, self[team].currentEnergy)
    return true
end

-- 修改能量再生倍率
function EnergyService:setupRegenMultiplier(multiplier: number)
    self.regenSpeedMultiplier = multiplier
end

function EnergyService:KnitInit()
    
end

function EnergyService:KnitStart()
    local MatchService = Knit.GetService("MatchService")

    MatchService.onPrepare:Connect(function(blue: Player, red: Player)
        self.blue.player = blue
        self.red.player = red
    end)

    MatchService.onGameBegan:Connect(function()
        self:setupEnergyRegenLogic()
    end)
end

return EnergyService