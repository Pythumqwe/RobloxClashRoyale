local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Entity = require(ReplicatedStorage.Classess.Based.Entity)
local DeployComponent = require(ReplicatedStorage.Classess.Components.DeployComponent)
local CardStats = require(ReplicatedStorage.Configs.CardStats)
local MovementComponent = require(ReplicatedStorage.Classess.Components.MovementComponent)
local DetectionComponent = require(ReplicatedStorage.Classess.Components.DetectionComponent)
local AIComponent = require(ReplicatedStorage.Classess.Components.AIComponent)
local Helper = require(ReplicatedStorage.Utils.Helper)
local TargetComponent = require(ReplicatedStorage.Classess.Components.TargetComponent)

local Knight = setmetatable({}, Entity)
Knight.__index = Knight

function Knight.new(placer: Player)
    local self = Entity.new(placer)

    self.unitType = CardStats.Knight.UnitType
    self.model = CardStats.Knight.Model:Clone()
    self.cost = CardStats.Knight.Cost

    self:appendComponent(DeployComponent.new(self, CardStats.Knight.DeployTime))
    self:appendComponent(MovementComponent.new(self, CardStats.Knight.Speed, CardStats.Knight.MoveType))
    self:appendComponent(DetectionComponent.new(self, 5.5))
    self:appendComponent(AIComponent.new(self))
    self:appendComponent(TargetComponent.new(self, CardStats.Knight.TargetType))
    
    self.model:SetAttribute("UnitType", self.unitType)

    return setmetatable(self, Knight)
end

function Knight:placeAt(location: CFrame)
    Helper.troopPlaceAnimation(self.model, location, function()
        self:onUnitPlaced(location)
    end)
end

return Knight
