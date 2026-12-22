--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/9/29 12:10:08
    Comment: 箭頭像左上的tips框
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
local weight = 282
function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

function M:OnShow(content, pos,layoutState)
    --self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.contentTxt.text = content
    local layoutState = layoutState or 0
    if layoutState == 0 then  --居中
        self.uiElemsBinder.msgBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Common, "comm_tips")
    elseif layoutState == 1 then --居左
        self.uiElemsBinder.msgBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Common, "comm_tips_left")
        pos.x = pos.x - 0.36
    elseif layoutState == 2 then --居右

    end

    uiElemsBinder.center.position = pos
    local origin_pos = uiElemsBinder.center.anchoredPosition
    local total_width = uiElemsBinder.eventMaskRtf.rect.width / 2
    if origin_pos.x + weight > total_width then  --暂时只处理左边超框
        self.uiElemsBinder.msgBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Common, "comm_tips_left")
        pos.x = pos.x - 0.36
        uiElemsBinder.center.position = pos
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.eventReaycastFilter.onPointEvent = function()
        self:Close()
    end
    UITools.AddSelfClickHandle(self, uiElemsBinder.eventMask, self.OnClickClose)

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

return M
