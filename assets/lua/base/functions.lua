--[[    
    Copyright(c) LanwuGame
    Creator     : 
    Date        : 5/23/2020 6:26:23 PM
    Comment: lua公用方法,与具体的业务逻辑无关
]]
local ipairs = ipairs
local maxn = table.maxn
local unpack = unpack
local format = string.format
local traceback = debug.traceback
local concat = table.concat
local tostring = tostring
local GameObject = UnityEngine.GameObject

--mac 下传可变参数bug.
xpcall_w = function(func, traceback, ...)
    if jit then
		return xpcall(func, traceback, ...)
	else
		local args = {...}
        local func_w = function() func(unpack(args, 1, maxn(args))) end
        return xpcall(func_w, traceback)
		
	end	
end

safe_call = function(func, ...)
    if jit then
		return xpcall(func, logError, ...)
	else
		local args = {...}
        local func_w = function() func(unpack(args, 1, maxn(args))) end
        return xpcall(func_w, logError)
		
	end
end

--[[
    Auto: yunfeng
    类模板
    self.super目前只能支持一层继承关系
]]
local _class = {}
function class(super_cls)
    local class_type = {}
    class_type.ctor = false
    class_type.super_cls = super_cls
    class_type.new = function(...)
        local obj = {}
        setmetatable(obj, {__index = _class[class_type]})
        obj.super = _class[super_cls]
        do
            local create
            create = function(c, ...)
                if c.super_cls then
                    create(c.super_cls, ...)
                end
                if c.ctor then
                    c.ctor(obj, ...)
                end
            end

            create(class_type, ...)
        end

        return obj
    end
    local vtbl = {}
    _class[class_type] = vtbl
    --为了在子类里面能够显式的调用父类的方法
    --class_type.super = _class[class_type]

    setmetatable(
            class_type,
            {
                __newindex = function(t, k, v)
                    vtbl[k] = v
                end
            }
    )

    if super_cls then
        setmetatable(
                vtbl,
                {
                    __index = function(t, k)
                        local ret = _class[super_cls][k]
                        vtbl[k] = ret
                        return ret
                    end
                }
        )
    end

    return class_type
end


function readOnly(t)
    local proxy = {}  --定义一个空表，访问任何索引都是不存在的，所以会调用__index 和__newindex
    local mt = {
    __index = t, ---__index 可以是函数，也可以是table，是table的话，调用直接返回table的索引值
    __newindex = function(t,k,v)
        logError("尝试给 readonly table."..k.." 赋值")
    end
    }
    setmetatable(proxy,mt)
    return proxy
end

-- 日志输出
function log(str, ...)
    LogUtil.log(str, ...)
end

-- 错误日志--
function logError(str, ...)
    LogUtil.logError(str, ...)
end

-- 警告日志--
function logWarn(str, ...)
    LogUtil.logWarn(str, ...)
end

-- 调试日志--
function logDebug(...)
    LogUtil.logDebug(...)
end

-- Table日志--
function PrintTable(tbl, level, filteDefault)
    LogUtil.PrintTable(tbl, level, filteDefault)
end