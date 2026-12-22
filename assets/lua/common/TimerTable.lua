-- 时间定时器表
---@class TimerTable
local TimerTable = class()
local Timer = Timer

function TimerTable:ctor()
    self.list = {}
end

-- 添加定时器
function TimerTable:Append(func, duration, times, params, scale, isImmediate)
    local t = nil
    scale = scale or false and true	
    local _times = times and times or 1
    local len = #self.list
    for idx = 1, len do
        local tempTimer = self.list[idx]
        if tempTimer ~= nil and not tempTimer.running then
            t = tempTimer
            break
        end
    end
    if t == nil then
        t = Timer.New(func, duration, _times, scale, params)
        self.list[len + 1] = t
    else
        t:Reset(func, duration, _times, scale, params)
    end

    t:Start()
    if isImmediate then
        if func ~= nil then
            func(params)
        end
    end

    return t
end

--停止指定定时器
function TimerTable:Stop(t)
    if t ~= nil then
        t:Stop()
    end
end

function TimerTable:StopAll()
    for i, v in ipairs(self.list) do
        if v then
            if v ~= nil then
                v:Stop()
            end
        end
    end
end

-- 删除定时器
function TimerTable:Clear()
    for i, v in ipairs(self.list) do
        if v then
            if v ~= nil then
                v:Stop()
            end
        end
    end
    self.list = {}
end

return TimerTable
