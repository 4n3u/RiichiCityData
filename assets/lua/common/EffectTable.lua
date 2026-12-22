--[[
    批量管理特效id的列表
]]

local M = class()

function M:ctor()
    self.list = {}
end

function M:Append(id)
    table.insert(self.list, id)
end

function M:Remove(id)
    for _, v in ipairs(self.list) do
        if v == id then
            table.remove(self.list, _)
            return
        end
    end

end

function M:Destroy(id)
    self:Remove(id)
    GameModules.EffectMgr:DestroyEffect(id)
end

function M:Clear()
    local EffectMgr = GameModules.EffectMgr
    for _, id in ipairs(self.list) do
        EffectMgr:DestroyEffect(id)
    end

    self.list = nil
end

return M