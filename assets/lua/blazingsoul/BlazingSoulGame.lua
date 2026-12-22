--[[
    燃魂擂台活动
]]
local SimpleComponentEntity = require "Common/SimpleComponentEntity"
local M = class(SimpleComponentEntity)

function M:Init(heroRoot)
    UnitManager = require "BlazingSoul.UnitManager"
    UnitManager.Init(heroRoot)
    self:InitGameComponents()
end

function M:InitGameComponents()
end

function M:Release()
    Event.RemoveSelfListener(self)
    self:RemoveAllComponents()

    GameModules.EffectMgr:ClearAll()
    UnitManager = nil
end

function M:Update()
    if self.isStopUpdate then
        return
    end
    
    self:UpdateComponents()
end

function M:LateUpdate()
    if self.isStopUpdate then
        return
    end
    
    self:LateUpdateComponents()
end

--region Public
function M:CreateUnit(tagID, res_name, root_trans)
    return UnitManager.CreateUnit(tagID, res_name, root_trans)
end
--endregion

return M
