--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/3/30 16:16:09
    Comment: 投票结束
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
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    if CommonHelper.IsWatchingWindow() then
        self:SetUILayer(UILAYER.MIDLE)
    else
        self:SetUILayer(UIViewDef.GameResultVote.viewLayer)
    end
    Event.Brocast(InternalEvt.room_load_finish,viewGo)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    if self.close_timer ~= nil then
        self.close_timer:Stop()
    end
    self.close_timer = Timer.New(self.OnCloseTimer, 3, 1, false, self)
    self.close_timer:Start()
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
    if self.close_timer ~= nil then
        self.close_timer:Stop()
        self.close_timer = nil
    end

    Event.Brocast(InternalEvt.on_game_result_vote_close)
end

--界面销毁
function M:OnDestroy()
end

function M:OnCloseTimer()
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
end

return M
