TableUtil = {}
local ilist = ilist

TableUtil.IsPrintTable = AppInfo.Environment ~= EnvType.PROD

--插入表，如果表中有此值则不会插入
function TableUtil.insertIfNotHave(_table, value)
    for i, item in pairs(_table) do
        if item == value then
            return
        end
    end
    table.insert(_table, value)
end

--判断表是否存在值
function TableUtil.hadValue(_table, value)
    for i, item in pairs(_table) do
        if item == value then
            return true
        end
    end
    return false
end

--从表里删除值
function TableUtil.removeValue(_table, value)
    for i, item in pairs(_table) do
        if item == value then
            table.remove(_table, i)
            return
        end
    end
end

--从表里删除值
function TableUtil.reomveValueByPos(_table, pos)
    local value = _table[pos]
    table.remove(_table, pos)
    return value
end

--从表里删除值
function TableUtil.pop(_table)
    local index = #_table
    if index > 0 then
        local value = _table[1]
        table.remove(_table, 1)
        return value
    end
    return nil
end

--从表查找值的索引
function TableUtil.IndexOf(_table, value)
    for i, item in pairs(_table) do
        if item == value then
            return i
        end
    end
    return -1
end

--清空表
function TableUtil.Clear(_table)
    for i = #_table, 1, -1 do
        table.remove(_table, i)
    end
end

-- 获取表长度
function TableUtil.GetLength(_table)
    local length = 0

    for i, item in pairs(_table) do
        length = length + 1
    end

    return length
end

-- 深度copy table
function TableUtil.DeepCopy(object)
    --local SearchTable = {}
    local function Func(object)
        if type(object) ~= "table" then
            return object
        end

        local NewTable = {}
        --SearchTable[object] = NewTable
        for k, v in pairs(object) do
            NewTable[Func(k)] = Func(v)
        end

        return setmetatable(NewTable, getmetatable(object))
    end
    return Func(object)
end

function TableUtil.CloneTable(object)
    --local SearchTable = {}
    local function Func(object)
        if type(object) ~= "table" then
            return object
        end

        local NewTable = {}
        --SearchTable[object] = NewTable
        for k, v in pairs(object) do
            NewTable[Func(k)] = Func(v)
        end

        return NewTable
    end
    return Func(object)
end

-- 删除table中符合condition方法的最后一个元素
function TableUtil.RemoveValueByCondition(tb, condition, all)
    if tb ~= nil and type(condition) == "function" then
        local count = #tb
        for i = count, 1, -1 do
            if condition(tb[i]) then
                table.remove(tb, i)

                if not all then
                    break
                end
            end
        end
    end
end

function TableUtil.RemoveValueFromListByCondition(tb, condition, all)
    if tb ~= nil and type(condition) == "function" then
        for i, data in ilist(tb) do
            if condition(data) then
                tb:remove(i)
                if not all then
                    break
                end
            end
        end
    end
end

-- 打印 table
function TableUtil.PrintTable(tbl, level, filteDefault)
    if tbl == nil then
        log("nil")
        return
    end
    local msg = ""
    filteDefault = filteDefault or true
    -- 默认过滤关键字（DeleteMe, _class_type）
    level = level or 1
    local indent_str = ""
    for i = 1, level do
        indent_str = indent_str .. "  "
    end

    log(indent_str .. "{")
    for k, v in pairs(tbl) do
        if filteDefault then
            if k ~= "_class_type" and k ~= "DeleteMe" then
                local item_str = string.format("%s%s = %s", indent_str .. " ", tostring(k), tostring(v))
                log(item_str)
                if type(v) == "table" then
                    PrintTable(v, level + 1)
                end
            end
        else
            local item_str = string.format("%s%s = %s", indent_str .. " ", tostring(k), tostring(v))
            log(item_str)
            if type(v) == "table" then
                PrintTable(v, level + 1)
            end
        end
    end
    log(indent_str .. "}")
end

-- table转换成字符串
function TableUtil.ToString(tbl, level, filteDefault)
    if not TableUtil.IsPrintTable then
        return ""
    end

    return TableUtil.ToStr(tbl, level, filteDefault)
end

--[[
    logError下使用
]]
function TableUtil.ToStr(tbl, level, filteDefault)
    if tbl == nil then
        return
    end

    local t = type(tbl)
    if t == "string" then
        return string.format("%q", tbl)
    end

    if t == "number" or t == "boolean" or t == "function" or t == "thread" or t == "userdata" then
        return tostring(tbl)
    end

    --else table

    local msg = ""
    local spaceStr = "      "
    filteDefault = filteDefault or true
    -- 默认过滤关键字（DeleteMe, _class_type）
    level = level or 1
    local indent_str = ""
    for i = 1, level do
        indent_str = indent_str .. spaceStr
    end

    msg = msg .. "\n" .. indent_str .. "{"
    for k, v in pairs(tbl) do
        if filteDefault then
            if k ~= "_class_type" and k ~= "DeleteMe" then
                local key_str
                if type(k) == "string" then
                    key_str = string.format("%q", k)
                else
                    key_str = tostring(k)
                end
                local v_type = type(v)
                if v_type == "table" then
                    local item_str = string.format("%s[%s] = ", indent_str .. spaceStr, key_str)
                    msg = msg .. "\n" .. item_str
                    msg = msg .. "\n" .. TableUtil.ToString(v, level + 1)
                else
                    local v_str
                    if v_type == "string" then
                        v_str = string.format("%q", v)
                    else
                        v_str = tostring(v)
                    end
                    local item_str = string.format("%s[%s] = %s", indent_str .. spaceStr, key_str, v_str)
                    msg = msg .. "\n" .. item_str
                end
            end
        else
            local key_str
            if type(k) == "string" then
                key_str = string.format("%q", k)
            else
                key_str = tostring(k)
            end
            local v_type = type(v)
            if v_type == "table" then
                local item_str = string.format("%s[%s] = ", indent_str .. spaceStr, key_str)
                msg = msg .. "\n" .. item_str
                msg = msg .. "\n" .. TableUtil.ToString(v, level + 1)
            else
                local v_str
                if v_type == "string" then
                    v_str = string.format("%q", v)
                else
                    v_str = tostring(v)
                end
                local item_str = string.format("%s[%s] = %s", indent_str .. spaceStr, key_str, v_str)
                msg = msg .. "\n" .. item_str
            end
        end
    end
    msg = msg .. "\n" .. indent_str .. "}"
    return msg
end

-- 将table rhs附加到lhs, ipairs遍历的table
function TableUtil.Append(lhs, rhs)
    if lhs and rhs then
        for i, v in ipairs(rhs) do
            table.insert(lhs, v)
        end
    end
    return lhs
end

function TableUtil.Add(lhs, rhs)
    local result = {}
    if lhs ~= nil then
        for i, v in ipairs(lhs) do
            table.insert(result, v)
        end
    end
    if rhs ~= nil then
        for i, v in ipairs(rhs) do
            table.insert(result, v)
        end
    end
    return result
end

-- 添加key
function TableUtil.MakeKey(t, key, new)
    new = new or {}
    for _, v in ipairs(t) do
        new[v[key]] = v
    end
    return new
end
-- table是否为空值
function TableUtil.TableIsEmpty(t)
    if t == nil then
        return true
    end
    return next(t) == nil
end

-- table是否存在某个字符
function TableUtil.IsInTable(value, tab)
    for k, v in pairs(tab) do
        if v == value then
            return true
        end
    end
    return false
end

-- table长度
function TableUtil.TableLen(tab)
    if not tab or type(tab) ~= "table" then
        return 0
    end
    local count = 0
    for key,val in pairs(tab) do
        count = count + 1
    end
    return count
end

--表的深度复制
function TableUtil.TableDeepCopy(object)
    local lookup_table = {}
    local function _copy(object)
        if type(object) ~= "table" then
            return object
        elseif lookup_table[object] then
            return lookup_table[object]
        end
        local new_table = {}
        lookup_table[object] = new_table
        for index, value in pairs(object) do
            new_table[_copy(index)] = _copy(value)
        end
        return setmetatable(new_table, getmetatable(object))
    end
    return _copy(object)
end

--sort_table 被排序的表，rule_list排序规则表，比如 rule={key="type_id",revert=true},
--revert代表正序还是反序true从大到小，rule可以自定义多个key排序，rule表里面待排序的key前面的优先后面的。
--用法：local table = {{top=1,num=3},{top=5,num=4},{top=2,num=1}}
--CommonSort(table,{{key="top",revert=true},{key="num",revert=true}})   --则按照表的top从大到小排序,然后再以num排序
function TableUtil.CommonSort(sort_table, rule_list)
    local function sort_func(first_info, second_info)
        for index, v in ipairs(rule_list) do
            if first_info[v.key] < second_info[v.key] then
                if not v.revert then
                    return true
                else
                    return false
                end
            end

            if first_info[v.key] > second_info[v.key] then
                if not v.revert then
                    return false
                else
                    return true
                end
            end
        end

        return false
    end
    table.sort(sort_table, sort_func)
end

function TableUtil.GetLenTb(tb)
    if not(tb and type(tb) == "table") then
        return 0
    end

    local len = 0
    for _, v in pairs(tb) do
        len = len + 1
    end

    return len
end

function TableUtil.IsSameValue(tb1, tb2)
    if tb1 == tb2 then
        return true
    else
        if type(tb1) ~= "table" or type(tb2) ~= "table" then
            return false
        end
    end

    local len1 = TableUtil.GetLenTb(tb1)
    local len2 = TableUtil.GetLenTb(tb2)

    if len1 ~= len2 then
        return false
    end

    for k, v in pairs(tb1) do
        if not tb2[k] then
            return false
        end

        if type(tb1[k]) == "table" and type(tb2[k]) == "table" then
            if not TableUtil.IsSameValue(tb1[k], tb2[k]) then
                return false
            end
        else
            if tb1[k] ~= tb2[k] then
                return false
            end
        end
    end

    return true
end

--[[
    存纯数据的2个table 相加
]]
function TableUtil.NumTableAdd(t1, t2, except_t)
    for k, v in pairs(t2) do
        local t = type(v)
        if t == "table" then
            if t1[k] ~= nil then
                TableUtil.NumTableAdd(t1[k], v, except_t)
            else
                t1[k] = TableUtil.DeepCopy(v)
            end
        elseif t == "number" then
            if except_t == nil or except_t[k] == nil then
                if t1[k] ~= nil then
                    t1[k] = t1[k] + v
                else
                    t1[k] = v
                end
            end
        else
            logError("NumTableAdd unhandle type %s", t)
        end
        
    end
end
