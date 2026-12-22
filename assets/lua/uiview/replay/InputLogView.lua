--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/8/19 12:26:35
    Comment: 输入其他牌譜界面
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    
end

function M:OnShow()

end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.confirmBtn, self.OnClickConfirmBtn)
    Event.AddSelfListener(self, InternalEvt.check_room_state, self.OnCheckRoomState)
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

function M:OnClickConfirmBtn()
    local paiPuUrl = self.uiElemsBinder.name_input.text
    if paiPuUrl == nil or paiPuUrl == "" then
        CommonHelper.ShowTips(i18NStr.INPUT_LOG_VIEW_TIPS_EMPTY_URL)
        return
    end
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    replayModel:getRoomData(false, paiPuUrl)
end

function M:OnClickClose()

    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnCheckRoomState(ret_data,req_data)
    if ret_data and ret_data.code == ErrorCode.OK then
        self:OnClickClose()
    end
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.confirm_txt.text = i18NStr.COMMON_NAME_QUEREN
    uiElemsBinder.title_txt.text = i18NStr.INPUT_LOG_VIEW_TITLE
    uiElemsBinder.winTitle.text = i18NStr.LOG_VIEW_OTHER_LOG_NAME
end

return M
