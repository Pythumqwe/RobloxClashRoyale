---@diagnostic disable: undefined-type
local Iterator = require(script.Parent.Iterator)
local Iterable = {}

export type Iterable = typeof(Iterable) & {factory: () -> (), iterator: Iterator}
type Iterator = Iterator.Iterator

function Iterable.new(factory: () -> ()): Iterable
    local self = {}
    self.factory = factory
    
    return setmetatable(self, {__index = Iterable})
end

function Iterable.create(this: Iterable): Iterator
    this.iterator = Iterator.new(this.factory)
    return this.iterator
end

return Iterable