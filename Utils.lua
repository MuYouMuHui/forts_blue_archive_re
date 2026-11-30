-- Blue Archive 公共工具库
BA_DEBUG = BA_DEBUG or false -- 全局调试日志开关
sqrt = math.sqrt -- 平方根函数引用
function clamp(value, minimum, maximum) -- 将数值限制到指定区间
    return math.max(minimum, math.min(maximum, value))
end
function match(value, list) -- 检查列表中是否存在指定值
    for _, item in ipairs(list) do -- 循环变量用于按确定范围遍历当前数据
        if item == value then return true end
    end
    return false
end
function matchk(value, source) -- 返回表中与指定值匹配的键
    for key, item in pairs(source) do -- 循环变量用于按确定范围遍历当前数据
        if item == value then return key end
    end
    return false
end
function matchkplus(key, source) -- 检查表中是否存在指定键
    return source[key] ~= nil
end
function distance(posA, posB) -- 计算两个三维坐标之间的欧氏距离
    if not posA or not posB then return math.huge end
    local dx = posA.x - posB.x -- X轴距离差
    local dy = posA.y - posB.y -- Y轴距离差
    local dz = (posA.z or 0) - (posB.z or 0) -- Z轴距离差
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end
function split(text, separator) -- 按指定分隔符切分字符串
    local result = {} -- 保存切分后的字符串片段
    local startIndex = 1 -- 当前搜索起点
    while true do
        local position = string.find(text, separator, startIndex, true) -- 当前分隔符位置
        if not position then
            table.insert(result, string.sub(text, startIndex))
            break
        end
        table.insert(result, string.sub(text, startIndex, position - 1))
        startIndex = position + #separator
    end
    return result
end
function IsFinite(vector) -- 检查向量是否包含有效有限数值
    if not vector then return false end
    if type(vector.x) ~= "number" or type(vector.y) ~= "number" then return false end
    if vector.x ~= vector.x or vector.y ~= vector.y then return false end
    if math.abs(vector.x) == math.huge or math.abs(vector.y) == math.huge then return false end
    return true
end
function BA_Log(moduleName, message, isError) -- 输出统一格式的模组日志
    local prefix = isError and "Error [" or "[" -- 日志前缀
    Log(prefix .. tostring(moduleName) .. "] " .. tostring(message))
end
function BA_DebugLog(moduleName, message) -- 在调试模式启用时输出日志
    if BA_DEBUG then BA_Log(moduleName, message, false) end
end
function BA_GetSide(teamId) -- 从完整队伍ID中取得阵营ID
    if not teamId then return 0 end
    if MAX_SIDES and MAX_SIDES > 0 then return teamId % MAX_SIDES end
    return teamId % 100
end
function BA_TableHasEntries(source) -- 检查表中是否至少存在一个键值
    if not source then return false end
    return next(source) ~= nil
end
function BA_RemoveValueFromArray(source, value) -- 从数组中删除第一个匹配值
    for index = #source, 1, -1 do -- 循环变量用于按确定范围遍历当前数据
        if source[index] == value then
            table.remove(source, index)
            return true
        end
    end
    return false
end
function BA_SortedNumericKeys(source) -- 返回按数值升序排列的键数组
    local result = {} -- 保存排序后的数值键
    for key, _ in pairs(source or {}) do -- 循环变量用于按确定范围遍历当前数据
        if type(key) == "number" then table.insert(result, key) end
    end
    table.sort(result)
    return result
end
