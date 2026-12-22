--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/9/26 16:59:44
    Comment: 6位密码输入框
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(cb_fun, cancle_cb_fun)
    --self.timerTable = TimerTable.new()
    self.cb_fun = cb_fun
    self.cancle_cb_fun = cancle_cb_fun
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickOk()
    local password_str = self.uiElemsBinder.inputField.text
    if password_str == nil or password_str == "" or string.len(password_str) < 6 then
        CommonHelper.ShowTips(i18NStr.PASSWORD_INPUT_ERR)
        return
    end

    if self.cb_fun ~= nil then
        self.cb_fun(password_str)
    end
    self:OnClickClose()
end

function M:OnClickClose()
    local cancle_cb_fun = self.cancle_cb_fun
    if cancle_cb_fun ~= nil then
        cancle_cb_fun()
    end
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.confirm_txt.text = i18NStr.COMMON_NAME_QUEREN
    uiElemsBinder.title_txt.text = i18NStr.TOURNAMENT_LOBBY_CODE_TIP
    uiElemsBinder.winTitle.text = i18NStr.PASSWORD_INPUT_TITLE
    --
end

return M
