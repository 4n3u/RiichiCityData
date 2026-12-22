--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/5/9 16:32:08
    Comment: 删除账号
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

function M:OnShow()
    --self.timerTable = TimerTable.new()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfButtonClick(self, uiElemsBinder.cancleBtn, self.OnClickClose)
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

function M:OnClickClose()
    self:Close()
end

function M:OnClickOk()
    GameModules.ModelMgr:GetModel(EModelType.SDK):cancelAccount()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
