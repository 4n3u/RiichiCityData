--[[
    Copyright(c) LanwuGame
    Creator     : bgl
    Date        : 2020/11/5 20:36:18
    Comment: 破产
]]

local BankruptComponent = class()

function BankruptComponent:Init()
    local tmpSelfInfo = GameModules.ModelMgr:GetModel(EModelType.GameTable):GetSelfInfo()

    if tmpSelfInfo.is_bankruptcy then
        GameModules.ModelMgr:GetModel(EModelType.Bankrupt):request_bankrupt(2)
    end
end

function BankruptComponent:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.s2c_sync_bankruptcy, self.OnNetEvt_s2c_sync_bankruptcy)
    Event.AddSelfListener(self, NetEvt.c2s_request_bankrupt, self.OnNetEvt_c2s_request_bankrupt)
end

function BankruptComponent:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function BankruptComponent:Release()

end


function BankruptComponent:OnNetEvt_s2c_sync_bankruptcy(data)
    local tmpPlayerModel = GameModules.ModelMgr:GetModel(EModelType.Player)

    if tmpPlayerModel:GetUserID() ~= data.uid then
        return
    end

    -- 破产了 发消息去看能不能领
    if data.bankruptcy then
        GameModules.ModelMgr:GetModel(EModelType.Bankrupt):request_bankrupt(2)
    else -- 脱离破产状态 没得领救济金了
        UIHelper.HideView(UIViewDef.Bankrupt)
    end
end

function BankruptComponent:OnNetEvt_c2s_request_bankrupt(data)
    if GameModules.CheckIsErrorCode(data.error_code, "wait_for_fund") then -- 等待
        UIHelper.ShowView(UIViewDef.Bankrupt, data.timeout)
    elseif GameModules.CheckIsErrorCode(data.error_code, "fund_ready") then -- 可以领取
        UIHelper.ShowView(UIViewDef.Bankrupt, 0)
    end
end

return BankruptComponent