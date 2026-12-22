--[[
    批量管理协程
]]
local M = class()
local coroutine = coroutine

function M:ctor()
    self.list = {}
    self.is_auto_clear = true
end

function M:Append(co)
    table.insert(self.list, co)
end

function M:AppendFun(f, ...)
    --清理下
    if self.is_auto_clear then
        local len = #self.list
        for i = len, 1, -1 do
            local co = self.list[i]
            if coroutine.status(co) == "dead" then
                --logWarn("Clear co...")
                table.remove(self.list, i)
            end
        end
    end

    local co = coroutine.start(f, ...)
    table.insert(self.list, co)
    return co
end

function M:Remove(co)
    for _, v in ipairs(self.list) do
        if v == co then
            table.remove(self.list, _)
            return
        end
    end
end

function M:Destroy(co)
    self:Remove(co)
    coroutine.stop(co)
end

function M:Clear()
    for _, co in ipairs(self.list) do
        coroutine.stop(co)
    end

    self.list = nil
end

return M
