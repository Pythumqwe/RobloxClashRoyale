local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Packages.Signal)
local ObjId = 0

local Obj = {}
Obj.__index = Obj

export type Obj = {
    uid: number,
    onPropertyChanged: Signal.Signal
} & typeof(Obj)

local function nextId()
    local a = ObjId
    ObjId = ObjId + 1
    return a
end

function Obj.new()
    local self = {}
    self.uid = nextId()
    self.onPropertyChanged = Signal.new()
    self.propertyChangedSignals = {}
    
    return setmetatable(self, Obj)
end

function Obj:set(property: string, value: any)
    if rawequal(self[property], value) then return self end

    rawset(self, property, value)
    self.onPropertyChanged:Fire(property, value)
    return self
end

function Obj:listen(property: string): Signal.Signal
    if self.propertyChangedSignals[property] then return self.propertyChangedSignals[property] end

    local listener = Signal.new()
    self.propertyChangedSignals[property] = listener

    self.onPropertyChanged:Connect(function(k, v)
        if k ~= property then return end
        listener:Fire()
    end)

    return listener
end

return Obj
