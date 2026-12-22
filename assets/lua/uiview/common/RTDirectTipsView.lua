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
local width = 564 - 140
function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

function M:OnShow(content, pos, aimBgStr,aimColor)
    --self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.contentTxt.text = content
    uiElemsBinder.center.position = pos

    local origin_pos = uiElemsBinder.center.anchoredPosition
    local total_width = uiElemsBinder.eventMaskRtf.rect.width / 2
    local bgStr
    if aimBgStr then
        bgStr = aimBgStr or "common_frame_dialogue_2"
        uiElemsBinder.msgBg.sprite =  self.uiResLoaderCmptCache:LoadAtlasSpr("CommonPopup",bgStr)
        if aimColor then
            uiElemsBinder.contentTxt.color = aimColor
        end
    end

    if origin_pos.x + width > total_width then
        if bgStr then
            uiElemsBinder.msgBg.sprite =  self.uiResLoaderCmptCache:LoadAtlasSpr("CommonPopup",bgStr)
        else
            uiElemsBinder.msgBg.sprite =  self.uiResLoaderCmptCache:LoadAtlasSpr("CommonPopup","common_frame_dialogue_2")
        end
        origin_pos.x = origin_pos.x - 280
        uiElemsBinder.center.anchoredPosition = origin_pos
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
