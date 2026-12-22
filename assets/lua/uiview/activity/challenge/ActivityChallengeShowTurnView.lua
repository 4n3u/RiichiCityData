--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/9/9 21:35:18
    Comment: 显示当前回合界面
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
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(idx)
    --self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.myTurnNode:SetActive(idx == 1)
    uiElemsBinder.opponentTurnNode:SetActive(idx ~= 1)
    uiElemsBinder.animator_1:Play("MyTurn_Canvas")
    uiElemsBinder.animator_1:Update(0)
    uiElemsBinder.animator_2:Play("MyTurnNode")
    uiElemsBinder.animator_2:Update(0)
    uiElemsBinder.animator_3:Play("MyTurnNode")
    uiElemsBinder.animator_3:Update(0)

    self.close_timer = Timer.New(function()
        self.close_timer = nil
        self:Close()
    end, 4, 1, true)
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
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder, self.uiResLoaderCmptCache)
end

return M
