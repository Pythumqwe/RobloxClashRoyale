local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enumerable = {}

    local Iterable = require(script.Parent.Iterable)

export type Query = typeof(Enumerable) & {_iterable: Iterable, _trace: string}
export type Array<T> = {[number]: T}
export type Dict<A, B> = {[A]: B}
export type Source<T> = Array<T> | Query
export type Iterable = Iterable.Iterable
export type Predicate<TVal, TKey> = (v: TVal, k: TKey) -> boolean
export type Projection<TVal, TKey, TResult> = (v: TVal, k: TKey) -> TResult
export type KeySelector<TKey, TVal, TResult> = (v: TVal, k: TKey) -> TResult
export type Comparator<T> = (a: T, b: T) -> boolean
export type Executor<TVal, TKey> = (v: TVal, k: TKey) -> ()

local metatable = {
     __index = Enumerable,

    __call = function(this: Query)
        local iterator = this._iterable:create()
        return function()
            return iterator:next()
        end
    end
}

local function create(factory, trace): Query
    return setmetatable({
        _iterable = Iterable.new(factory),
        _trace = trace or "source"
    }, metatable)
end

-->>> DEBUG FUNCTION <<<--

-- DEBUG FUNCTION  
-- 輸出 query 是如何被串起的  
-- 註: DEBUG FUNCTION 不會被 log 所打印
function Enumerable.log(this: Query): Query
    print(`Enumerable({this._trace})`)
    
    return this
end

-- DEBUG FUNCTION  
-- 輸出 query 的執行結果 (不影響結果, 不影響串聯)  
-- limit -> 輸出多少個  
function Enumerable.preview(this: Query, limit: number?): Query
    local count = 1

    for k, v in this() do
        if v == nil then
            break
        end

        print(`\{[{k}]: {v}}`)
        count = count + 1

        if limit and count >= limit then
            break
        end
    end

    return this
end

-- DEBUG FUNCTION 
-- 取得上一個節點的返回值, 並執行 executor
-- executor -> 執行器函數
function Enumerable.peek(this: Query, executor: Executor<any, any>)
    local function factory()
        local iterator = this._iterable:create()

        iterator:foreach(function(k, v)
            executor(v, k)
            coroutine.yield(k, v)
        end)
    end

    return create(factory)
end

-->>> DEBUG FUNCTION<<<--

-- 將陣列轉換為可以被延遲執行的物件
function Enumerable.byArr<T>(array: Array<T>): Query
    if getmetatable(array) == metatable then
        return array
    end

    if getmetatable(array) then
        warn("The table cannot be converted to an Enumerable, possibly because another metatable exists!")
        return
    end

    local function factory()
        for i = 1, #array do
            coroutine.yield(i, array[i])
        end
    end

    return create(factory)
end

-- 將字典轉換為可以被延遲執行的物件
function Enumerable.byDict<TA, TB>(dict: Dict<TA, TB>): Query
    if getmetatable(dict) == metatable then
        return dict
    end

    if getmetatable(dict) then
        warn("The table cannot be converted to an Enumerable, possibly because another metatable exists!")
        return
    end

    local function factory()
        for k, v in pairs(dict) do
            coroutine.yield(k, v)
        end
    end

    return create(factory)
end


-- **使用後會出現索引漏洞 (可使用 Enumerable.compact 補齊)**  
-- 根據 predicate 對表內的元素進行過濾  
-- predicate -> 元素條件選擇函數
function Enumerable.filter(this: Query, predicate: Predicate<any, any>): Query
    local function factory()
        local iterator = this._iterable:create()

        iterator:foreach(function(k, v)
            if not predicate(v, k) then
                return
            end

            coroutine.yield(k, v)
        end)
    end

    return create(factory, this._trace .. " -> filter")
end

 
-- 將序列的每個元素投影成新的元素  
-- projection -> 每個元素的轉換函數  
function Enumerable.map(this: Query, projection: Projection<any, any, any>): Query
    local function factory()
        local iterator = this._iterable:create()

        iterator:foreach(function(k, v)
            coroutine.yield(k, projection(v, k))
        end)
    end

    return create(factory, this._trace .. "-> map")
end

-- **使用後會出現索引漏洞 (可使用 Enumerable.compact 補齊)**  
-- 將序列的每個元素唯一  
function Enumerable.unique(this: Query): Query
    local function factory()
        local iterator = this._iterable:create()

        local hash = {}

        iterator:foreach(function(k, v)
            if hash[v] then
                return
            end

            hash[v] = true
            coroutine.yield(k, v)
        end)
    end

    return create(factory, this._trace .. " -> unique")
end

-- **使用後會出現索引漏洞 (可使用 Enumerable.compact 補齊)**  
-- 將序列的每個元素唯一  
-- KeySelector -> 根據該參數返回值進行判斷  
function Enumerable.uniqueBy(this: Query, keySelector: KeySelector<any, any, any>): Query
    local function factory()
        local iterator = this._iterable:create()
        local hash = {}

        iterator:foreach(function(k, v)
            local key = keySelector(v, k)
            if hash[key] then
                return
            end

            hash[key] = true
            coroutine.yield(k, v)
        end)
    end

    return create(factory, this._trace .. " -> uniqueBy")
end
 
-- 將序列進行排序 (Quick sort) 
-- comparator -> 根據參數返回值判斷是否排序  
function Enumerable.qsort(this: Query, comparator: Comparator<any>): Query
    local function factory()
        local iterator = this._iterable:create()
        local buffer = {}

        iterator:foreach(function(k, v)
            table.insert(buffer, {k = k, v = v})
        end)

        table.sort(buffer, function(a, b)
            return comparator(a.v, b.v)
        end)

        for i, item in ipairs(buffer) do
            coroutine.yield(i, item.v)
        end
    end

    return create(factory, this._trace .. " -> qsort")
end

-- 將序列進行排序 (Insertion sort) 
-- comparator -> 根據參數返回值判斷是否排序
function Enumerable.isort(this: Query, comparator: Comparator<any>)
    local function factory()
        local iterator = this._iterable:create()
        local buffer = {}

        iterator:foreach(function(k, v)
            table.insert(buffer, v)
        end)

        for i = 1, #buffer do
            if i == 1 then
                continue
            end

            for j = i, 2, -1 do
                if not comparator(buffer[j - 1], buffer[j]) then
                    continue
                end

                buffer[j], buffer[j - 1] = buffer[j - 1], buffer[j]
            end
        end

        for i, v in ipairs(buffer) do
            coroutine.yield(i, v)
        end
    end

    return create(factory, this._trace .. " -> isort")
end

-- 打亂序列的順序
function Enumerable.random(this: Query): Query
    local function factory()
        local iterator = this._iterable:create()
        local buffer = {}

        iterator:foreach(function(k, v)
            table.insert(buffer, v)
        end)

        for i = #buffer, 1, -1 do
            local rand = math.random(1, i)
            buffer[i], buffer[rand] = buffer[rand], buffer[i]
        end
    end

    return create(factory)
end
  
-- 將 n 個序列串接再一起  
function Enumerable.concat(this: Query, ...: Array<any> | Dict<any, any> | Query): Query
    local others = Enumerable.byArr({...}):map(function(t)
        return Enumerable.byDict(t)
    end):toArr()

    local function factory()
        local function iter(a)
            a._iterable:create():foreach(function(k, v)
                coroutine.yield(k, v)
            end)
        end

        iter(this)

        for _, e in ipairs(others) do
            iter(e)
        end
    end

    return create(factory, this._trace .. " -> concat")
end
 
-- **僅適用於陣列**  
-- **使用後會出現索引漏洞 (可使用 Enumerable.compact 補齊)**  
-- 取得該序列的子陣列  
-- i -> 起始索引  
-- j? -> 由 i 向後取多少元素(包含第一個索引)  
function Enumerable.sub(this: Query, i: number, j: number?): Query
    if i <= 0 then
        error("[i] must be positive and greater then zero")
    end

    local function factory()
        local count = 0
        for index, val in this() do
            if index < i then
                continue
            end

            if not j then
                coroutine.yield(index, val)
                continue
            end

            if count >= j then
                break
            end

            coroutine.yield(index, val)
            count = count + 1
        end
    end

    return create(factory, this._trace .. " -> sub")
end

-- **僅適用於陣列** 
-- 將序列的索引重組
function Enumerable.compact(this: Query): Query
    local function factory()
        local index = 1
        for k, v in this() do
            coroutine.yield(index, v)
            index = index + 1
        end
    end

    return create(factory, this._trace .. " -> compact")
end

-- **僅適用於陣列** 
-- 在序列的最前端添加一個元素
function Enumerable.prepend(this: Query, element: any): Query
    local function factory()
        coroutine.yield(1, element)
        for i, v in this() do
            coroutine.yield(i + 1, v)
        end
    end

    return create(factory, this._trace .. " -> prepend")
end

-- **僅適用於陣列** 
-- 在序列的最後端添加一個元素
function Enumerable.append(this: Query, element: any): Query
    local function factory()
        local lastIndex = 1     
        for i, v in this() do
            coroutine.yield(i, v)
            lastIndex = i
        end

        coroutine.yield(lastIndex + 1, element)
    end

    return create(factory, this._trace .. " -> append")
end

-- **僅適用於陣列** 
-- 將序列反轉
function Enumerable.reverse(this: Query): Query
    local function factory()
        local buffer = this:toArr()
        local len = #buffer

        for i = 1, math.floor(len / 2) do
            buffer[i], buffer[len + 1 - i] = buffer[len + 1 - i], buffer[i]
        end

        for i = 1, #buffer do
            coroutine.yield(i, buffer[i])
        end
    end

    return create(factory, " -> reverse")
end

-- **該函數為觸發執行**  
-- 傳回序列中元素的數量  
-- predicate? -> 如果傳入則回傳值表示有多少個元素符合條件  
function Enumerable.count(this: Query, predicate: Predicate<any, any>?): number
    local count = 0
    local iterator = this._iterable:create()

    iterator:foreach(function(x, y)
        if not predicate then
            count = count + 1
            return
        end

        if predicate(y, x) then
            count = count + 1
        end
    end)

    return count
end

-- **該函數為觸發執行**  
-- 確定序列中的任何元素是否滿足條件
function Enumerable.any(this: Query, predicate: Predicate<any, any>): boolean
    local iterator = this._iterable:create()

    while true do
        local k, v = iterator:next()
        if v == nil then
            return false
        end

        if predicate(v, k) then
            return true
        end
    end

    return false
end

-- **該函數為觸發執行**  
-- 確定序列中的所有元素是否滿足條件  
function Enumerable.all(this: Query, predicate: Predicate<any, any>): boolean
    local iterator = this._iterable:create()

    while true do
        local k, v = iterator:next()
        if v == nil then
            break
        end

        if not predicate(v, k) then
            return false
        end
    end

    return true
end

-- **該函數為觸發執行**  
-- 返回該序列中最大的數字  
-- keySelector? -> 根據該參數返回值進行判斷  
function Enumerable.max(this: Query, keySelector: KeySelector<any, any, number>?): number
    local iterator = this._iterable:create()
    local max

    while true do
        local k, v = iterator:next()
        if v == nil then
            break
        end

        local num = keySelector and keySelector(v, k) or v

        max = max and math.max(max, num) or num
    end

    return max
end

-- **該函數為觸發執行**  
-- 返回該序列中 keySelector 選擇到最大的數字所對應的值
-- keySelector -> 根據該參數返回值進行判斷 
function Enumerable.maxBy(this: Query, keySelector: KeySelector<any, any, number>): any
    local iterator = this._iterable:create()
    local max
    local result

    while true do
        local k, v = iterator:next()
        if v == nil then
            break
        end

        local num = keySelector(v, k)
        if not max then
            max = num
            result = v
        end

        if num > max then
            max = num
            result = v
        end
    end

    return result
end

-- **該函數為觸發執行**  
-- 返回該序列中最小的數字  
-- keySelector? -> 根據該參數返回值進行判斷  
function Enumerable.min(this: Query, keySelector: KeySelector<any, any, number>?): number
    local iterator = this._iterable:create()
    local min

    while true do
        local k, v = iterator:next()
        if v == nil then
            break
        end

        local num = keySelector and keySelector(v, k) or v

        min = min and math.min(min, num) or num
    end

    return min
end

-- **該函數為觸發執行**  
-- 返回該序列中 keySelector 選擇到最小的數字所對應的值
-- keySelector -> 根據該參數返回值進行判斷
function Enumerable.minBy(this: Query, keySelector: KeySelector<any, any, number>)
    local iterator = this._iterable:create()
    local min
    local result

    while true do
        local k, v = iterator:next()
        if v == nil then
            break
        end

        local num = keySelector(v, k)
        
        if not min then
            min = num
            result = v
        end

        if num < min then
            min = num
            result = v
        end
    end

    return result
end

-- **該函數為觸發執行**  
-- 返回該序列的和  
-- keySelector? -> 根據該參數返回數字做運算  
function Enumerable.sum(this: Query, keySelector: KeySelector<any, any, number>?): number
    local sum = 0

    for k, v in this() do
        local n = keySelector and keySelector(v, k) or v
        sum = sum + n
    end

    return sum
end

-- **該函數為觸發執行**  
-- 返回該序列的總和平均值  
-- keySelector? -> 根據該參數返回數字做運算  
function Enumerable.mean(this: Query, keySelector: KeySelector<any, any, number>?): number
    local sum = 0
    local len = 0

    for k, v in this() do
        local n = keySelector and keySelector(v, k) or v
        sum = sum + n
        len = len + 1
    end

    return sum * (1 / len)
end

-- **該函數為觸發執行**  
-- 返回第一個符合條件的元素, 沒有符合回傳 nil  
-- predicate -> 根據參數返回值判斷  
function Enumerable.find(this: Query, predicate: Predicate<any, any>): any?
    for k, v in this() do
        if predicate(v, k) then
            return v
        end
    end

    return nil
end

-- **該函數為觸發執行**  
-- 搜尋某個數字的索引, 必須是陣列且已經排序, 不保證是陣列中的第一個符合  
-- target -> 目標數字  
function Enumerable.bsearch(this: Query, target: any): any?
    local t = this:toArr()
    local l, r = 1, #t 

    while l <= r do
        local mid = math.floor((l + r) / 2)

        if t[mid] == target then
            return mid
        end
        
        if t[mid] < target then
            l = mid + 1
        else
            r = mid - 1
        end
    end

    return nil
end

-- **該函數為觸發執行**  
-- 將序列轉換為普通陣列  
function Enumerable.toArr(this: Query): Array<any>
    local array = {}
    
    this._iterable:create():foreach(function(x, y)
        table.insert(array, y)
    end)

    return array
end

return Enumerable