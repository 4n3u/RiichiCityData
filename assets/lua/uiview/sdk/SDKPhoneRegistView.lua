--[[
    Copyright(c) GuangZhouQianyu
    Creator     : unknown
    Date        : 2021/1/5 14:12:04
    Comment: 手机号注册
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
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.codeBtn, self.OnClickCode)
    UITools.AddSelfClickHandle(self, uiElemsBinder.registBtn, self.OnClickRegist)
    UITools.AddSelfClickHandle(self, uiElemsBinder.nameRegist, self.OnClickNameRegist)

    Event.AddSelfListener(self, InternalEvt.SDK_SMS_CODE, self.OnSDKSmsCode)
    Event.AddSelfListener(self, InternalEvt.SDK_SMS_REGIST, self.OnSDKSmsRegist)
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

function M:OnClickClose()
    self:Close()
    UIHelper.ShowView(UIViewDef.SDKLogin)
end

function M:OnClickCode()
    local phoneNumStr = self.uiElemsBinder.phoneNum.text
    if phoneNumStr == nil or Trim(phoneNumStr) == "" then
        CommonHelper.ShowTips(i18NStr.BINDPHONE_PHONE_NUMBER_NOT_NULL)
        return
    end

    if string.match(phoneNumStr, "[1][3,4,5,6,7,8,9]%d%d%d%d%d%d%d%d%d") ~= phoneNumStr then
        CommonHelper.ShowTips(i18NStr.BINDPHONE_PHONE_NUMBER_PATTERN_ERROR)
        return
    end

    self.phoneNumStr = phoneNumStr

    GameModules.ModelMgr:GetModel(EModelType.SDK):ReqSMSCode(phoneNumStr)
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

function M:OnClickRegist()
    local codeStr = self.uiElemsBinder.phoneCode.text
    if codeStr == nil or Trim(codeStr) == "" then
        CommonHelper.ShowTips(i18NStr.BINDPHONE_CODE_NOT_NULL)
        return
    end

    local passwordStr = self.uiElemsBinder.password.text
    if passwordStr == nil or Trim(passwordStr) == "" then
        CommonHelper.ShowTips("密码不能为空!")
        return
    end

    if self.phoneNumStr == nil then
        CommonHelper.ShowTips("请先获取验证码！")
        return
    end

    if string.len(passwordStr) < 6 then
        CommonHelper.ShowTips("密码长度至少6位！")
        return
    end

    self.passwordStr = passwordStr

    GameModules.ModelMgr:GetModel(EModelType.SDK):ReqPhoneRegist(self.phoneNumStr, codeStr, passwordStr)
end

function M:OnClickNameRegist()
    self:Close()
    UIHelper.ShowView(UIViewDef.SDKNameRegist)
end

function M:OnSDKSmsRegist()
    --todo 注册成功直接登录?
    GameModules.ModelMgr:GetModel(EModelType.SDK):ReqLogin(self.phoneNumStr, self.passwordStr)
end

return M
