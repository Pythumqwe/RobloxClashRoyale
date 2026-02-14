local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Obj = require(script.Parent.Obj)
local Signal = require(ReplicatedStorage.Packages.Signal)
local Promise = require(ReplicatedStorage.Packages.Promise)

local Entity = setmetatable({}, Obj)
Entity.__index = Entity

export type Entity = {
    placer: Player,
    model: Model,
    unitType: string,
    components: {},
    onComponentAppend: Signal.Signal,
    onComponentRemove: Signal.Signal
} & typeof(Entity)

function Entity.new(placer: Player)
    local self = Obj.new()
    self.placer = placer
    self.components = {}
    self.model = nil

    self.onComponentAppend = Signal.new()
    self.onComponentRemove = Signal.new()

    return setmetatable(self, Entity)
end


-- 檢查組件是否存在於該容器
function Entity:hasComponent(name: string)
    return self.components[name] ~= nil
end


-- 取得容器中的該組件
function Entity:getComponent(name: string)
    if not self:hasComponent(name) then error("組件不存在") end
    return self.components[name]
end


-- 等待直到組件被添加
function Entity:waitComponent(name: string)
    return Promise.new(function(resolve)
        if self:hasComponent(name) then
            resolve(self:getComponent(name))
            return
        end

        local connection
        connection = self.onComponentAppend:Connect(function(component)
            if component.componentName ~= name then return end
            connection:Disconnect()
            resolve(component)
        end)
    end)
end


-- 將組件添加到容器中
function Entity:appendComponent(component)
    local name = component.componentName
    self.components[name] = component
    self.onComponentAppend:Fire(component)
    
    task.spawn(function()
        component:onStart()
    end)
end


-- 將組件從該容器中移除
function Entity:removeComponent(name: string)
    if not self:hasComponent(name) then return end
    
    self.onComponentRemove:Fire(self.components[name])
    self.components[name]:onDestroy()
    self.components[name] = nil
end

-- 將所有組件設為指定狀態
function Entity:setActive(state: boolean)
    for k, component in self.components do
        if component.componentName == "DeployComponent" then continue end
        if state then
            component:enable()
        else
            component:disable()
        end
    end
end

function Entity:onUpdate(dt: number)
    for k, component in self.components do
        if not component.enabled then continue end
        component:onUpdate(dt)
    end
end


function Entity:onDestroy()
    for k, component in self.components do
        component:disable()
        component:onDestroy()
    end
end


-- 呼叫每個組件的 onUnitPlaced
function Entity:onUnitPlaced(location: CFrame)
    for k, component in self.components do
        if not component.enabled then continue end
        component:onUnitPlaced(location)
    end
end

return Entity
