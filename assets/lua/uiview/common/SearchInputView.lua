--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/9/28 17:56:48
    Comment: 通用的輸入搜索框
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

function M:OnShow(title, cb_fun, cancle_cb_fun)
    --self.timerTable = TimerTable.new()
    self.cb_fun = cb_fun
    self.cancle_cb_fun = cancle_cb_fun

    self.uiElemsBinder.title_txt.text = title
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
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

function M:ReqEnterMatch(id, password)
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    matchModel:enterSelfBuild(id, password)
end

function M:OnClickOk()
    local password_str = self.uiElemsBinder.inputField.text
    if password_str == nil or password_str == "" then
        CommonHelper.ShowTips(i18NStr.SEARCH_INPUT_TIPS_ERR)
        return
    end

    if self.cb_fun ~= nil then
        self.cb_fun(password_str)
    end
    self:Close()
end

function M:OnClickClose()
    local cancle_cb_fun = self.cancle_cb_fun
    self:Close()
    if cancle_cb_fun ~= nil then
        cancle_cb_fun()
    end
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.ok_txt.text = i18NStr.COMMON_NAME_QUEREN
end

return M