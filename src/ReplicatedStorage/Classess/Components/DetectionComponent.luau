local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseComponent = require(script.Parent.BaseComponent)
local Entity = require(script.Parent.Parent.Based.Entity)
local ZonePlus = require(ReplicatedStorage.Packages.ZonePlus)
local Enums = require(ReplicatedStorage.Enums)
local Signal = require(ReplicatedStorage.Packages.Signal)
local Enumerable = require(ReplicatedStorage.Utils.Enumerable.Enumerable)
local Helper = require(ReplicatedStorage.Utils.Helper)

local len = function(t) return Enumerable.byDict(t):count() end

local arena = workspace:WaitForChild("Arena")

local DetectionComponent = setmetatable({components = {}}, BaseComponent)
DetectionComponent.__index = DetectionComponent

export type DetectionComponent = BaseComponent.BaseComponent & {
    radius: number,
    inRange: {},
    onEnemyDetected: Signal.Signal,
    onEnemyExited: Signal.Signal,
    onTowerDetected: Signal.Signal,
    onTowerOutOfRange: Signal.Signal
} & typeof(DetectionComponent)

for _, team in {Enums.TeamType.Blue, Enums.TeamType.Red} do
    arena:WaitForChild("Units"):WaitForChild(team).ChildAdded:Connect(function(child)
        for _, component in DetectionComponent.components do
            if Helper.opponentTeam(component.parent.placer) == team then continue end
            component.detectZone:trackItem(child)
        end
    end)
end
 
function DetectionComponent.new(parent: Entity.Entity, radius: number)
    local self = BaseComponent.new(parent)
    self.componentName = "DetectionComponent"
    self.radius = radius
    self.onEnemyDetected = Signal.new()
    self.onEnemyExited = Signal.new()
    self.onTowerDetected = Signal.new()
    self.onTowerOutOfRange = Signal.new()
    self.connections = {}
    self.inRange = {
        units = {},
        towers = {}
    }

    return setmetatable(self, DetectionComponent)
end

-- 創建一個檢測的 Part
function DetectionComponent:createBlock()
    local npc: Model = self.parent.model
    local root = npc:FindFirstChild("HumanoidRootPart")

    local detectPart = Instance.new("Part")
    detectPart.Anchored = false
    detectPart.CanCollide = false
    detectPart.CanQuery = true
    detectPart.CanTouch = false
    detectPart.Position = root.Position
    detectPart.Size = Vector3.new(2 * self.radius * Enums.GridSize, Enums.GridSize * 10, 2 * self.radius * Enums.GridSize)
    detectPart.Transparency = 1
    detectPart.Color = Color3.fromRGB(255, 0, 0)
    detectPart:AddTag("DetectPart")
    
    return detectPart
end

-- 將人物與檢測Part焊接再一起
function DetectionComponent:weldDetectPart()
    if not self.detectZone then return end
    local npc: Model = self.parent.model
    local root = npc:FindFirstChild("HumanoidRootPart")
    local detectPart = self.detectZone.container

    local weld = Instance.new("WeldConstraint")
    weld.Part0 = root
    weld.Part1 = detectPart
    weld.Parent = detectPart
end

-- 檢查是不是檢測到自己
function DetectionComponent:isSelf(model: Model): boolean
    return self.parent.model == model
end

-- 初始化 ZonePlus
function DetectionComponent:initZonePlus()
    local part = self:createBlock()
    local placerTeam = self.parent.placer:GetAttribute("Team")
    local otherTeam = placerTeam == Enums.TeamType.Blue and Enums.TeamType.Red or Enums.TeamType.Blue
    local otherSide = otherTeam .. "Side"
    
    self.detectZone = ZonePlus.new(part)
    self.detectZone:trackItem(arena[otherSide]["KingTower"]["Center"])
    self.detectZone:trackItem(arena[otherSide]["PrincessTowerL"]["Center"])
    self.detectZone:trackItem(arena[otherSide]["PrincessTowerR"]["Center"])
    
    local existEnemyUnits = arena.Units[otherTeam]:GetChildren()
    for k, unit: Model in ipairs(existEnemyUnits) do
        self.detectZone:trackItem(unit)
    end

    table.insert(DetectionComponent.components, self)

    local function isOpponentUnit(hit: Part | Model): boolean
        return hit:IsA("Model") and 
        hit:HasTag("Unit") and
        hit:GetAttribute("Team") ~= placerTeam
    end

    local function isOpponentTower(hit: Part | Model): boolean
        if not hit:IsA("BasePart") then return false end
        local model = hit:FindFirstAncestorOfClass("Model")

        if not model then return false end
        if not model:HasTag("Tower") then return false end
        if model:GetAttribute("Team") == placerTeam then return false end

        return true
    end
    
    self.detectZone.itemEntered:Connect(function(hit: Part | Model)
        if not self.enabled then return end
        if self:isSelf(hit) then return end

        if isOpponentUnit(hit) then
            self.onEnemyDetected:Fire(hit)
            return
        end

        if isOpponentTower(hit) then
            local model = hit.Parent
            self.onTowerDetected:Fire(model)
        end
    end)

    self.detectZone.itemExited:Connect(function(hit: Part | Model)
        local self = self
        if not self.enabled then return end
        if self:isSelf(hit) then return end

        if isOpponentUnit(hit) then
            self.onEnemyExited:Fire(hit)
        end      

        if isOpponentTower(hit) then
            self.onTowerOutOfRange:Fire(hit:FindFirstAncestorOfClass("Model"))
        end
    end)
end

function DetectionComponent:units(): {Model}
    return self.inRange.units
end

-- 檢查範圍內有沒有敵人
function DetectionComponent:hasUnitInRange(): boolean
    return len(self.inRange.units) > 0 
end

-- 檢查範圍內有沒有敵方塔
function DetectionComponent:hasTowerInRange(): boolean
    return len(self.inRange.towers) > 0
end

function DetectionComponent:onStart()
    self:initZonePlus()

    table.insert(self.connections, self.onTowerDetected:Connect(function(tower: Model)
        self.inRange.towers[tower] = tower
    end))

    table.insert(self.connections, self.onTowerOutOfRange:Connect(function(tower: Model)
        self.inRange.towers[tower] = nil
    end))

    table.insert(self.connections, self.onEnemyDetected:Connect(function(unit: Model)
        self.inRange.units[unit] = unit
    end))

    table.insert(self.connections, self.onEnemyExited:Connect(function(unit: Model)
        self.inRange.units[unit] = nil
    end))
end

function DetectionComponent:onUpdate(dt: number)
    
end

function DetectionComponent:onUnitPlaced(location: CFrame)
    self.detectZone.CanCollide = false
    self.detectZone.container.Parent = self.parent.model
    self.detectZone.container.Position = self.parent.model:FindFirstChild("HumanoidRootPart").Position
    self:weldDetectPart()
end

function DetectionComponent:onDestroy()
    self.onEnemyDetected:DisconnectAll()
    self.onEnemyExited:DisconnectAll()
    self.onTowerDetected:DisconnectAll()
    self.onTowerOutOfRange:DisconnectAll()
end

return DetectionComponent