local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Entity = require(ReplicatedStorage.Classess.Based.Entity)
local DeployComponent = require(ReplicatedStorage.Classess.Components.DeployComponent)
local CardStats = require(ReplicatedStorage.Configs.CardStats)
local MovementComponent = require(ReplicatedStorage.Classess.Components.MovementComponent)
local DetectionComponent = require(ReplicatedStorage.Classess.Components.DetectionComponent)
local AIComponent = require(ReplicatedStorage.Classess.Components.AIComponent)
local Helper = require(ReplicatedStorage.Utils.Helper)
local HealthComponent = require(ReplicatedStorage.Classess.Components.HealthComponent)
local TargetComponent = require(ReplicatedStorage.Classess.Components.TargetComponent)

local MiniPekka = setmetatable({}, Entity)
MiniPekka.__index = MiniPekka

function MiniPekka.new(placer: Player)
    local self = Entity.new(placer)

    self.unitType = CardStats.MiniPekka.UnitType
    self.model = CardStats.MiniPekka.Model:Clone()
    self.cost = CardStats.MiniPekka.Cost
    
    self:appendComponent(DeployComponent.new(self, CardStats.MiniPekka.DeployTime))
    self:appendComponent(MovementComponent.new(self, CardStats.MiniPekka.Speed, CardStats.MiniPekka.MoveType))
    self:appendComponent(DetectionComponent.new(self, 5.5))
    self:appendComponent(HealthComponent.new(self, CardStats.MiniPekka.Health))
    self:appendComponent(AIComponent.new(self))
    self:appendComponent(TargetComponent.new(self, CardStats.Knight.TargetType))

    self.model:SetAttribute("UnitType", self.unitType)

    return setmetatable(self, MiniPekka)
end

function MiniPekka:placeAt(location: CFrame)
    Helper.troopPlaceAnimation(self.model, location, function()
        self:onUnitPlaced(location)
    end)
end

return MiniPekka
