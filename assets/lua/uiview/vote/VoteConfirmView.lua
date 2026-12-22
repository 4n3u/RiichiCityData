--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/3/30 12:22:31
    Comment: 發起投票彈窗
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
end

function M:OnShow(player_count)
    local uiElemsBinder = self.uiElemsBinder
    if player_count == 2 then
        uiElemsBinder.tipsTxt.text = i18NStr.VOTE_COMFIRM_TIPS
    else
        uiElemsBinder.tipsTxt.text = i18NStr.VOTE_COMFIRM_TIPS_1
    end

end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.confirmBtn, self.OnClickConfirm)
    UITools.AddSelfButtonClick(self, uiElemsBinder.cancleBtn, self.OnClickCancle)
    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.rsp_termination_room, self.OnRSPTerminationRoom)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickConfirm()

    GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqTerminationRoom()
end

function M:OnClickCancle()
    self:OnClickClose()
end

function M:OnClickClose()

    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnRSPTerminationRoom(data)
    if data.Code ~= 0 then
        --發起失敗
        self:OnClickClose()
        if data.Code == ErrorCode.ErrTerminationFreeze then
            UIHelper.ShowView(UIViewDef.VoteFail, data)
        end
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end


return M
