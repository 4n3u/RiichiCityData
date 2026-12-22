--[[
--  File Name: MutexViewSelector:lua
--  Description:  互斥UI选择器
--  Revisions:
--  ---------------------------------------
--    Date      Author    Description
--  ---------------------------------------
--  2020-11-11  lgb    Initial version
--
--
--]]
local MutexViewSelector = class()

function MutexViewSelector:ctor()
    self.viewDef2Weight = {}
    self.beShowViewDef2Params = {}
end

-- 设置视图权重
function MutexViewSelector:SetViewWeight(viewDef, weight)
    self.viewDef2Weight[viewDef] = weight
end

function MutexViewSelector:GetViewWeight(viewDef)
    local tmpWeight = self.viewDef2Weight[viewDef] or 0

    return tmpWeight
end

-- 
function MutexViewSelector:ShowView(viewDef, ...)
    local tmpCurrViewWeight = self:GetViewWeight(viewDef)
    local tmpMaxWeight = tmpCurrViewWeight

    for k, v in pairs(self.beShowViewDef2Params) do
        local tmpWeight = self:GetViewWeight(k)
        log("MutexViewSelector:ShowView tmpWeight-> %s tmpCurrViewWeight-> %s", tmpWeight, tmpCurrViewWeight)

        if tmpWeight <= tmpCurrViewWeight then
            UIHelper.HideView(k)
        end

        if tmpWeight > tmpMaxWeight then
            tmpMaxWeight = tmpWeight
        end
    end

    if tmpCurrViewWeight >= tmpMaxWeight then
        UIHelper.ShowView(viewDef, ...)
    end

    self.beShowViewDef2Params[viewDef] = { ... }
end

function MutexViewSelector:CloseView(viewDef)
    self.beShowViewDef2Params[viewDef] = nil
    UIHelper.HideView(viewDef)
    local tmpMaxWeight = -9999
    local tmpMaxWeightViewDef

    for k, v in pairs(self.beShowViewDef2Params) do
        local tmpWeight = self:GetViewWeight(k)

        if tmpWeight > tmpMaxWeight then
            tmpMaxWeight = tmpWeight
            tmpMaxWeightViewDef = k
        end
    end

    if tmpMaxWeightViewDef then
        local tmpParams = self.beShowViewDef2Params[tmpMaxWeightViewDef]
        
        if tmpParams ~= nil then
            local param_num = table.maxn(tmpParams)
            local param1, param2, param3, param4, param5, param6 = unpack(tmpParams, 1, param_num)
            UIHelper.ShowView(tmpMaxWeightViewDef, param1, param2, param3, param4, param5, param6)
        else
            UIHelper.ShowView(tmpMaxWeightViewDef)
        end
    end
end


return MutexViewSelector