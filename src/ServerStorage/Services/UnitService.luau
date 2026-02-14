local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Knit = require(ReplicatedStorage.Packages.Knit)
local Entity = require(ReplicatedStorage.Classess.Based.Entity)
local Enums = require(ReplicatedStorage.Enums)

local UnitService = Knit.CreateService {
    Name = "UnitService",
    Client = {
        onUnitAdded = Knit.CreateSignal(),
        onUnitRemove = Knit.CreateSignal()
    },
}
UnitService.units = {
    Blue = {},
    Red = {}
}

function UnitService:addUnit(unit: Entity.Entity)
    local team = unit.model:GetAttribute("Team")
    self.units[team][unit.model] = unit
    self.Client.onUnitAdded:FireAll(unit.model)
end

function UnitService:removeUnit(model: Model)
    local team = model:GetAttribute("Team")
    self.units[team][model] = nil
    self.Client.onUnitRemove:FireAll(model)
end

function UnitService:getUnit(model: Model)
    local team = model:GetAttribute("Team")
    return self.units[team][model]
end

function UnitService:KnitInit()
    local red = self.units.Red
    local blue = self.units.Blue
    RunService.Heartbeat:Connect(function(deltaTime)
        for _, unit in pairs(red or {}) do
           unit:onUpdate(deltaTime) 
        end

        for _, unit in pairs(blue or {}) do
            unit:onUpdate(deltaTime)
        end
    end)
end

function UnitService:KnitStart()
    local PlacementService = Knit.GetService("PlacementService")
    
    PlacementService.onPlaceCompleted:Connect(function(_, _, status, unit)
        if status == Enums.PlacementResult.Failed then return end
        self:addUnit(unit)
    end)
end

return UnitService