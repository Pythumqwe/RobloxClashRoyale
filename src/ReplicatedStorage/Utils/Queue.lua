local Queue = {}

local mt = {__index = Queue}

export type Queue = typeof(Queue)

function Queue.new(t: {}?): Queue
    local this = {}
    this._queue = t or {}

    return setmetatable(this, mt)
end

function Queue.enqueue<T>(this: Queue, a: T): Queue
    table.insert(this._queue, a)
    return this
end

function Queue.dequeue<T>(this: Queue): T
    return table.remove(this._queue, 1)
end

function Queue.peek<T>(this: Queue): T
    return this._queue[1]
end

function Queue.size(this: Queue): number
    return #this._queue
end

return Queue