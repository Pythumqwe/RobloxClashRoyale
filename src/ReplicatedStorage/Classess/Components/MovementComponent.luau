local PathfindingService = game:GetService("PathfindingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseComponent = require(ReplicatedStorage.Classess.Components.BaseComponent)
local Entity = require(ReplicatedStorage.Classess.Based.Entity)
local Promise = require(ReplicatedStorage.Packages.Promise)
local Signal = require(ReplicatedStorage.Packages.Signal)
local Enums = require(ReplicatedStorage.Enums)

local MovementComponent = setmetatable({}, BaseComponent)
MovementComponent.__index = MovementComponent

export type MovementComponent = BaseComponent.BaseComponent & {
    speed: number,
    moveType: string,
    path: Path?,
    _agentRadius: number,
    _agentHeight: number,
    onMoveFinished: Signal.Signal,
    onMove: Signal.Signal
} & typeof(MovementComponent)

function MovementComponent.new(parent: Entity.Entity, speed: number, moveType: string)
    local self = BaseComponent.new(parent)
    self.componentName = "MovementComponent"
    self.speed = speed
    self.moveType = moveType
    self.path = nil

    self._agentRadius = self.parent.model:GetExtentsSize().X / 2
    self._agentHeight = self.parent.model:GetExtentsSize().Y / 2
    
    self.onMoveFinished = Signal.new()
    self.onMove = Signal.new()
    
    return setmetatable(self, MovementComponent)
end

-- 更新人物速度
function MovementComponent:updateSpeed(newSpeed: number)
    local humanoid = self.parent.model:FindFirstChild("Humanoid")
    humanoid.WalkSpeed = newSpeed
    self:set("speed", newSpeed)
end

-- 檢查人物有沒有在移動
function MovementComponent:isMoving(): boolean
    if self.pathToPromise:getStatus() == "Started" then
        return true
    end

    return false
end

-- 創建一個 Path, 根據人物模型
function MovementComponent:newPath()
    self.path = PathfindingService:CreatePath({
        WaypointSpacing = 4,
        AgentCanJump = true,
        AgentCanClimb = true,
        AgentRadius = self._agentRadius,
        Costs = {
            Road = 0.8,
        }
    })

    return self.path
end

-- 非同步計算路徑
function MovementComponent:coumputeAsync(a: Vector3, b: Vector3)
    return Promise.new(function(resolve, reject)
        if not self.path then error("Path wasn't created") end

        local success, result = pcall(function()
            self.path:ComputeAsync(a, b)
        end)
        
        if not success then reject(result) return end
        if self.path.Status == Enum.PathStatus.NoPath then reject("No Path") return end
        resolve()
    end)
end

-- 根據 self.path 進行移動
function MovementComponent:byPath()
    if not self.path then error("Path wasn't created") end

    local humanoid: Humanoid = self.parent.model:FindFirstChildOfClass("Humanoid")
    local root = self.parent.model:FindFirstChild("HumanoidRootPart")

    root:SetNetworkOwner(nil)
    self.onMove:Fire()
    
    local promise = Promise.new(function(resolve, reject, onCancel)
        local moveTask = task.spawn(function()
            for _, waypoint in self.path:GetWaypoints() do
                humanoid:MoveTo(waypoint.Position)
                humanoid.MoveToFinished:Wait()
            end

            resolve()
            self.onMoveFinished:Fire(Enums.MoveToResult.Reached)
        end)

        onCancel(function()
            task.cancel(moveTask)
            humanoid:MoveTo(root.Position)
            self.onMoveFinished:Fire(Enums.MoveToResult.Cancelled)
        end)
    end)

    self.promise = promise
    return promise
end

function MovementComponent:onUpdate(dt: number): ()
    
end

function MovementComponent:onDestroy(): ()
    
end

function MovementComponent:onStart(): ()
    self:newPath()
    self:updateSpeed(self.speed)
end

function MovementComponent:onUnitPlaced(): ()
    
end

return MovementComponent
