--[[
    Copyright(c) LanwuGame
    Creator     : zhuoyin
    Date        : 2020/12/31 14:28:25
    Comment: sdk用户名注册界面
]]
--local TimerTable = require "Common/TimerTable"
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
    --self.timerTable = TimerTable.new()
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.registBtn, self.OnClickRegist)
    UITools.AddSelfClickHandle(self, uiElemsBinder.phoneRegist, self.OnClicPhoneRegist)

    Event.AddSelfListener(self, InternalEvt.SDK_REGIST_RESULT, self.OnSdkRegistResult)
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

function M:OnClickClose()
    self:Close()
    UIHelper.ShowView(UIViewDef.SDKLogin)
end

function M:OnClickRegist()
    local uiElemsBinder = self.uiElemsBinder
    local nameStr = uiElemsBinder.userNameInput.text
    local passwordStr = uiElemsBinder.password.text
    local repasswordStr = uiElemsBinder.repassword.text
    if nameStr == nil or nameStr == "" then
        CommonHelper.ShowTips("用户名为空！")
        return
    end
    if passwordStr == nil or passwordStr == "" then
        CommonHelper.ShowTips("密码为空！")
        return
    end
    if repasswordStr == nil or repasswordStr == "" then
        CommonHelper.ShowTips("重复密码为空！")
        return
    end
    if passwordStr ~= repasswordStr then
        CommonHelper.ShowTips("两次输入的密码不一致")
        return
    end

    if string.len(passwordStr) < 6 then
        CommonHelper.ShowTips("密码长度至少6位！")
        return
    end

    --todo:做用户名、密码规则验证
    self.nameStr = nameStr
    self.passwordStr = passwordStr
    GameModules.ModelMgr:GetModel(EModelType.SDK):ReqRegist(nameStr, passwordStr)
end

function M:OnClicPhoneRegist()
    self:Close()
    UIHelper.ShowView(UIViewDef.SDKPhoneRegist)
end

function M:OnSdkRegistResult(data)
    --todo 注册成功直接登录?
    GameModules.ModelMgr:GetModel(EModelType.SDK):ReqLogin(self.nameStr, self.passwordStr)
end

return M
