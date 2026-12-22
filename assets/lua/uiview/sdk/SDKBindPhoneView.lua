--[[
    Copyright(c) LanwuGame
    Creator     : unknown
    Date        : 2021/1/5 15:06:40
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)\
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.Close)
    UITools.AddSelfClickHandle(self, uiElemsBinder.codeBtn, self.OnClickCode)
    UITools.AddSelfClickHandle(self, uiElemsBinder.bindGo, self.OnClickBind)

    Event.AddSelfListener(self, InternalEvt.SDK_SMS_CODE, self.OnSDKSmsCode)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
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

function M:OnClickCode()
    local inputStr = self.uiElemsBinder.phoneNum.text
    if inputStr == nil and Trim(inputStr) ~= "" then
        CommonHelper.ShowTips(i18NStr.BINDPHONE_PHONE_NUMBER_NOT_NULL)
        return
    end

    if string.match(inputStr, "[1][3,4,5,6,7,8,9]%d%d%d%d%d%d%d%d%d") ~= inputStr then
        CommonHelper.ShowTips(i18NStr.BINDPHONE_PHONE_NUMBER_PATTERN_ERROR)
        return
    end
    GameModules.ModelMgr:GetModel(EModelType.SDK):ReqSMSCode(inputStr)
end

function M:OnClickBind()
    local phoneNumber = self.uiElemsBinder.phoneNum.text
    if phoneNumber == nil or Trim(phoneNumber) == "" then
        CommonHelper.ShowTips(i18NStr.BINDPHONE_PHONE_NUMBER_NOT_NULL)
        return
    end
    local code = self.uiElemsBinder.phoneCode.text
    if code == nil or Trim(code) == "" then
        CommonHelper.ShowTips(i18NStr.BINDPHONE_CODE_NOT_NULL)
        return
    end

    --
    GameModules.ModelMgr:GetModel(EModelType.SDK):ReqBindPhone(phoneNumber, code)
end

function M:OnSDKSmsCode()
    --发送成功进行倒计时
    local uiElemsBinder = self.uiElemsBinder
    self.uiElemsBinder.countGo:SetActive(true)
    self.uiElemsBinder.codeBtn:SetActive(false)
    local count_down_time = 60
    uiElemsBinder.countTxt.text = count_down_time .. 'S'
    self.timerTable:Append(function()
        count_down_time = count_down_time - 1
        uiElemsBinder.countTxt.text = count_down_time .. 'S'
        if count_down_time <= 0 then
            self.uiElemsBinder.countGo:SetActive(false)
            self.uiElemsBinder.codeBtn:SetActive(true)
        end
    end, 1, 60)
end

return M
