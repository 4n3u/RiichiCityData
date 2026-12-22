--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/3/30 15:33:28
    Comment: 發起投票失敗彈框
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

function M:OnShow(data)
    self.count_down = data.LeftTime
    if self.count_down_timer ~= nil then
        self.count_down_timer:Stop()
    end
    self.count_down_timer = Timer.New(self.OnCountDownTimer, 1, self.count_down, false, self)
    self.count_down_timer:Start()
    self:UpdateCountDown()
    --self.timerTable = TimerTable.new()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfButtonClick(self, uiElemsBinder.confirmBtn, self.OnClickConfirm)
    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.count_down_timer ~= nil then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickConfirm()
    self:OnClickClose()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnCountDownTimer()
    self.count_down = self.count_down - 1
    if self.count_down < 0 then
        self.count_down = 0
    end
    self:UpdateCountDown()
end

function M:UpdateCountDown()
    self.uiElemsBinder.countDown.text = DateUtil.FormatTime2MSBySec(self.count_down)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end 

return M
