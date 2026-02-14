local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Packages.Signal)
local Obj = require(ReplicatedStorage.Classess.Based.Obj)
local Entity = require(script.Parent.Parent.Based.Entity)

local BaseComponent = setmetatable({}, Obj)
BaseComponent.__index = BaseComponent

export type BaseComponent = {
    componentName: string,
    enabled: boolean,
    parent: Entity.Entity,
    onStatusChanged: Signal.Signal
} & typeof(BaseComponent)

function BaseComponent.new(parent: Entity.Entity)
    local self = Obj.new()
    self.componentName = "BaseComponent"
    self.enabled = true
    self.parent = parent
    self.onStatusChanged = Signal.new()
    
    return setmetatable(self, BaseComponent)
end

-- 關閉該組件
function BaseComponent:enable(): ()
    if self.enabled then return end

    self:set("enabled", true)
    self.onStatusChanged:Fire()
    
    if self.onEnabled then self:onEnabled() end
end

-- 開啟該組件
function BaseComponent:disable(): ()
    if not self.enabled then return end

    self:set("enabled", false)
    self.onStatusChanged:Fire()
    
    if self.onDisabled then self:onDisabled() end
end

return BaseComponent
