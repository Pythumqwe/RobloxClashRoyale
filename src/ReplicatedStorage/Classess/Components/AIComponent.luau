local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseComponent = require(script.Parent.BaseComponent)
local Entity = require(script.Parent.Parent.Based.Entity)
local Enums = require(ReplicatedStorage.Enums)
local Signal = require(ReplicatedStorage.Packages.Signal)
local Helper = require(ReplicatedStorage.Utils.Helper)
local Enumerable = require(ReplicatedStorage.Utils.Enumerable.Enumerable)
local MC = require(script.Parent.MovementComponent)
local DC = require(ReplicatedStorage.Classess.Components.DeployComponent)
local TC = require(ReplicatedStorage.Classess.Components.TargetComponent)
local DETC = require(ReplicatedStorage.Classess.Components.DetectionComponent)

local AIComponent = setmetatable({}, BaseComponent)
AIComponent.__index = AIComponent

export type AIComponent = BaseComponent.BaseComponent & {
    entityState: string,
    onEntityStateChanged: Signal.Signal
} & typeof(AIComponent)

function AIComponent.new(parent: Entity.Entity)
    local self = BaseComponent.new(parent)
    self.componentName = "AIComponent"
    self.entityState = Enums.EntityState.None
    self.onEntityStateChanged = Signal.new()
    
    return setmetatable(self, AIComponent)
end

-- 初始行為 (走到離自身最近的敵方皇家塔)
function AIComponent:initialBehavior(TargetComponent: TC.TargetComponent, MovementComponent: MC.MovementComponent)
    local nearestTower = TargetComponent:findNearestOpponentTower()
    local slot1 = nearestTower:FindFirstChild("Slots"):FindFirstChild("Slot1")
    local root = self.parent.model:FindFirstChild("HumanoidRootPart")

    local success = MovementComponent:coumputeAsync(root.Position, slot1.Position):catch(warn):await()
    if not success then return end
    MovementComponent:byPath()
end

function AIComponent:onStart()
    local _, DeployComponent: DC.DeployComponent = self.parent:waitComponent("DeployComponent"):await()
    local _, MovementComponent: MC.MovementComponent = self.parent:waitComponent("MovementComponent"):await()
    local _, TargetComponent: TC.TargetComponent = self.parent:waitComponent("TargetComponent"):await()
    local _, DetectionComponent: DETC.DetectionComponent = self.parent:waitComponent("DetectionComponent"):await()

    DeployComponent.onDeployEnded:Connect(function()
        if not DetectionComponent:hasUnitInRange() then
            self:initialBehavior(TargetComponent, MovementComponent)
        end
    end) 
end

function AIComponent:onUpdate(dt: number)
    
end

function AIComponent:onUnitPlaced(location: CFrame)
    local _, DeployComponent = self.parent:waitComponent("DeployComponent"):await()
    DeployComponent:deploy():andThenCall(print, "Deploy Success")
end

function AIComponent:onDestroy()
    self.onEntityStateChanged:DisconnectAll()
end

return AIComponent