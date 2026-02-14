local TMethod = {}

function TMethod.once<T>(arr: {T}, executor: (element: T) -> ())
    for i, ele in ipairs(arr) do
        executor(ele)
        arr[i] = nil 
    end
end

function TMethod.foreach<T>(arr: {T}, executor: (element: T) -> ())
    for i, ele in ipairs(arr) do
        executor(ele)
    end
end

function TMethod.multiset<T>(arr: {T}, properties: {[string]: any})
    for _, element in ipairs(arr) do
        for property, val in pairs(properties) do
            if not element[property] then
                continue
            end

            element[property] = val
        end
    end
end

return TMethod