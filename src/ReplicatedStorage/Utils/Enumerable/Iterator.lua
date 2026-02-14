local Iterator = {}
export type Iterator = typeof(Iterator) & {func: () -> ()}

function Iterator.new(func: () -> ()): Iterator
    local mt = {__index = Iterator}
    local self = {}
    self.func = coroutine.wrap(func)
    
    return setmetatable(self, mt)
end

function Iterator.next(this: Iterator): ...any
    return this.func()
end

function Iterator.foreach(this: Iterator, callback: (x: any, y: any) -> ()): ()	
	while true do
        local k, v = this:next()
        if not v then
            break
        end

        callback(k, v)
    end
end

return Iterator