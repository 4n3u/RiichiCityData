--[[
    Copyright(c) HappyWoods
    Creator     : chase
    Date        : 2023/7/31 10:46:44
    Comment: 登录排队弹窗
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)

end

--[[
0 require string waitToken;// 等待的token
1 require int waitCnt;// 等待总人数
2 require int waitRank;// 等待排名
3 require int checkInterval; // 检查时间间隔秒数
]]
function M:OnShow(data,send_data)
    self.data = data;
    self.send_data = send_data;
    self.timerTable = TimerTable.new()
    self.uiElemsBinder.content1.text = i18NStr.LOGIN_LINE_UP_TEXT_1
    self.uiElemsBinder.content2.text = string.format(i18NStr.LOGIN_LINE_UP_TEXT_2,data.loginQueue[1].waitRank)
    self.uiElemsBinder.content3.text = string.format(i18NStr.LOGIN_LINE_UP_TEXT_3,data.loginQueue[1].waitCnt)
    self.timerTable:Append(self.OnUpdateTimer, data.loginQueue[1].checkInterval, -1, self, true)
    self.sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
end

function M:OnUpdateTimer( ... )
    self.sdkModel:CheckQueue(self.data.user.id,self.data.loginQueue[1].waitToken)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    --UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.confirmBtn, self.OnClickConfirmBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cancleBtn, self.OnClickCancleBtn)

    Event.AddSelfListener(self, NetEvt.quitLoginQueue, self.OnCancelQueue)
    Event.AddSelfListener(self, NetEvt.checkLoginQueue, self.OnCheckQueue)
end

function M:ConfirmExit( ... )
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
    self.sdkModel:CancelQueue(self.data.user.id,self.data.loginQueue[1].waitToken)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnCancelQueue()
    self:Close();
end

function M:OnCheckQueue( data )
    if data.canLogin == true then
        self.sdkModel:ReqTokenLogin(self.send_data.orinToken,self.send_data.tokenType,self.send_data.tokenSecret)
        self:OnClickConfirmBtn()
    end
    if data.loginQueue ~= nil and #data.loginQueue > 0 then
        self.uiElemsBinder.content2.text = string.format(i18NStr.LOGIN_LINE_UP_TEXT_2,data.loginQueue[1].waitRank)
        self.uiElemsBinder.content3.text = string.format(i18NStr.LOGIN_LINE_UP_TEXT_3,data.loginQueue[1].waitCnt)
    end
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickConfirmBtn()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickCancleBtn()
    UIHelper.ShowView(UIViewDef.CommonConfirm, i18NStr.LOGIN_LINE_UP_CANEL_CONFIRM, function ( ... )
        self:ConfirmExit()
    end)
end

function M:OnClickClose()
    self:OnClickCancleBtn()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder    
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    -- uiElemsBinder.confirm_txt.text = i18NStr.COMMON_NAME_YES
    -- uiElemsBinder.cancle_txt.text = i18NStr.COMMON_NAME_NO
    uiElemsBinder.title.text = i18NStr.PROMPT_TITLE
end

return M

