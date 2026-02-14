local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Packages.Signal)
local Entity = require(script.Parent.Parent.Based.Entity)
local BaseComponent = require(script.Parent.BaseComponent)
local Promise = require(ReplicatedStorage.Packages.Promise)
local DetectionComponent = require(ReplicatedStorage.Classess.Components.DetectionComponent)
local MovementComponent = require(ReplicatedStorage.Classess.Components.MovementComponent)

local DeployComponent = setmetatable({}, BaseComponent)
DeployComponent.__index = DeployComponent

export type DeployComponent = BaseComponent.BaseComponent & {
    isDeploying: boolean,
    deployTime: number,
    onDeployBegan: Signal.Signal,
    onDeployEnded: Signal.Signal
} & typeof(DeployComponent)

function DeployComponent.new(parent: Entity.Entity, deployTime: number)
    local self = BaseComponent.new(parent)
    self.componentName = "DeployComponent"
    self.deployTime = deployTime
    self.isDeploying = false
    self.onDeployBegan = Signal.new()
    self.onDeployEnded = Signal.new()

    return setmetatable(self, DeployComponent)
end

-- 將單位佈署到地圖上
function DeployComponent:deploy()
    if self.isDeploying then
        return Promise.reject("已經於部署中")
    end

    self.parent:setActive(false)
    self:set("isDeploying", true)
    self.onDeployBegan:Fire(self.deployTime)

    return Promise.new(function(resolve, reject)
        task.wait(self.deployTime)

        if not self.isDeploying then reject("部屬失敗") return end
        self.parent:setActive(true)
        self:set("isDeploying", false)
        self.onDeployEnded:Fire()

        resolve()
    end)
end

function DeployComponent:onUpdate(dt: number): ()
    
end

function DeployComponent:onStart(): ()
    
end

function DeployComponent:onDestroy(): ()
    
end

function DeployComponent:onUnitPlaced(location: CFrame): ()
    
end

return DeployComponent
