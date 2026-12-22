local dlist = require "Common/dlist"

---@class ObjectPool
local M = class()

function M:ctor(handler, onCreate, onGet, onCache, onDispose)
    self.pool = dlist.new()

    self.onCreate = onCreate
    self.onGet = onGet
    self.onCache = onCache
    self.onDispose = onDispose
    self.handler = handler
end

function M:Get()
    local obj = nil

    if #self.pool > 0 then
        obj = self.pool.popFront()
    elseif self.onCreate ~= nil then
        obj = self.onCreate(self.handler)
    end

    if obj == nil then
        logError("对象池无法取出")
    elseif self.onGet ~= nil then
        self.onGet(self.handler, obj)
    end

    return obj
end

function M:Cache(obj)
    if self.onCache ~= nil then
        self.onCache(self.handler, obj)
    end
    self.pool.pushFront(obj)
end

function M:Dispose()
    if self.onDispose ~= nil then
        for k, obj in pairs(self.pool) do
            self.onDispose(self.handler, obj)
        end
    end
    self.pool.clear()
end

return M