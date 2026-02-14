local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseComponent = require(script.Parent.BaseComponent)
local Entity = require(script.Parent.Parent.Based.Entity)
local Signal = require(ReplicatedStorage.Packages.Signal)

local HealthComponent = setmetatable({}, BaseComponent)
HealthComponent.__index = HealthComponent

export type HealthComponent = BaseComponent.BaseComponent &  {
    maxHealth: number,
    currHealth: number,
    onHealthChanged: Signal.Signal,
} & typeof(HealthComponent)

function HealthComponent.new(parent: Entity.Entity, maxHealth: number)
    local self = BaseComponent.new(parent)
    self.maxHealth = maxHealth
    self.currHealth = maxHealth
    self.onHealthChanged = Signal.new()
    self.parent.model:SetAttribute("Health", maxHealth)
    
    return setmetatable(self, HealthComponent)
end

-- 造成對應傷害
function HealthComponent:applyDmg(dmg: number): ()
    if not self.enabled then return end
    local newHealth = math.max(self.currHealth - dmg, 0)
    self:set("currHealth", newHealth)
    self.parent.model:SetAttribute("Health", newHealth)
    self.onHealthChanged:Fire(newHealth)
end

function HealthComponent:onStart()
    
end

function HealthComponent:onUpdate(dt: number)
    
end

function HealthComponent:onUnitPlaced(location: CFrame)
    
end

function HealthComponent:onDestroy()
    
end

return HealthComponent