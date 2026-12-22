--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/9/28 16:25:47
    Comment: 通用的二次確認框
]]
local TimerTable = require "Common/TimerTable"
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

function M:OnShow(title, time)
    self.countDownTime = time;
    self.timerTable = TimerTable.new();
    self.timerTable:Append(self.OnMinuteTimer, 1, -1, self)
    self:OnMinuteTimer();
end

function M:OnMinuteTimer( ... )
    local msg = i18NStr.GRAND_PRIX_VIEW_TIPS_5..":\n\n".."<size=72><color=#29cfff>"..self.countDownTime.."</color></size>s"
    self.uiElemsBinder.contentTxt.text = msg;
    self.countDownTime = self.countDownTime - 1;
    if self.countDownTime <= -1 then
        self:Close();
    end
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    local uiElemsBinder = self.uiElemsBinder

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear();
    end
end

--界面销毁
function M:OnDestroy()
    if self.timerTable ~= nil then
        self.timerTable:Clear();
        self.timerTable = nil;
    end
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M

