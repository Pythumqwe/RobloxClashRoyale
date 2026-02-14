local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseComponent = require(script.Parent.BaseComponent)
local Entity = require(script.Parent.Parent.Based.Entity)
local Signal = require(ReplicatedStorage.Packages.Signal)
local Enumerable = require(ReplicatedStorage.Utils.Enumerable.Enumerable)
local Helper = require(ReplicatedStorage.Utils.Helper)
local Enums = require(ReplicatedStorage.Enums)

local TargetComponent = setmetatable({}, BaseComponent)
TargetComponent.__index = TargetComponent

export type TargetComponent = BaseComponent.BaseComponent & {
    attackRange: number,
    targetType: string,
    currentTarget: Model?,
    onTargetDecided: Signal.Signal
} & typeof(TargetComponent)

function TargetComponent.new(parent: Entity.Entity, targetType: string)
    local self = BaseComponent.new(parent)
    self.componentName = "TargetComponent"
    self.targetType = targetType
    self.currentTarget = nil

    self.onTargetDecided = Signal.new()
    
    return setmetatable(self, TargetComponent)
end

function TargetComponent:setTarget(target: Model): ()
    self:set("currentTarget", target)
    self.onTargetDecided:Fire(target)
end

-- 兩點的距離
function TargetComponent:dist(a: Vector3, b: Vector3): number
    return (a - b).Magnitude
end

-- 找到距離人物最近的敵方單位
function TargetComponent:findNearestOpponentTarget(inRange: {[Model]: Model}): Model
    return Enumerable.byDict(inRange)
        :filter(function(unit: Model) return self:isTargetable(unit) end)
        :preview()
        :minBy(function(unit: Model)
            local a = self.parent.model.PrimaryPart.Position
            local b = unit.PrimaryPart.Position
            return self:dist(a, b)
        end)
    end

-- 返回最近的敵方塔
function TargetComponent:findNearestOpponentTower(): Model
    local opponentSide = Helper.opponentSide(self.parent.placer)
    local arena = workspace:FindFirstChild("Arena"):FindFirstChild(opponentSide)
    local nearest = Enumerable
        .byArr(arena:GetChildren())
        :filter(function(child: Instance) return child:IsA("Model") end)
        :map(function(model: Model) return model:FindFirstChild("Center") end)
        :minBy(function(center: Part) 
            local rootPosition: Vector3 = self.parent.model.PrimaryPart.Position   
            return (center.Position - rootPosition).Magnitude
        end)

    return nearest.Parent
end

-- 檢查該單位是不是可以鎖定的
function TargetComponent:isTargetable(model: Model): boolean
    local enemyUnitType = model:GetAttribute("UnitType")
    if self.targetType == Enums.UnitTargetType.GroundAndAir then
        return true
    end

    if self.targetType == Enums.UnitTargetType.Build and enemyUnitType == Enums.UnitType.Build then
        return true
    end

    if self.targetType == Enums.UnitTargetType.Ground and (enemyUnitType == Enums.UnitType.Troop or enemyUnitType == Enums.UnitType.Build) then
        return true
    end

    return false
end

-- 檢查有沒有目標
function TargetComponent:hasTarget(): boolean
    return self.currentTarget ~= nil
end

-- 檢查該模型是不是塔
function TargetComponent:isTower(model: Model): boolean
    return model:HasTag("Tower")
end

-- 檢查該模型是不是單位
function TargetComponent:isUnit(model: Model): boolean
    return model:HasTag("Unit")
end

function TargetComponent:onStart()

end

function TargetComponent:onUpdate(dt: number)
    
end

function TargetComponent:onUnitPlaced(location: CFrame)
    
end

function TargetComponent:onDestroy()
    
end

return TargetComponent