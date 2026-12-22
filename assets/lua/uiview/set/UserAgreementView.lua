--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/12/17 19:31:55
    Comment: 用户协议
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
    self.IsDestoryOnClose = false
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

function M:UpdateLanguage()
    self.uiElemsBinder.contentTxt.text = i18NStr.SET_USER_AGREEMENT
    --由于组件bug，只能热更修复
    local cacheList = self.uiElemsBinder.contentTxt.cacheList
    local count = cacheList.Count
    local removeGo = cacheList[count - 1].gameObject
    cacheList:RemoveAt(count - 1)
    FunctionUtil.destroy(removeGo)
end

return M
