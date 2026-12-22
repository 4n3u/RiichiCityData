--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/9/5 17:49:14
    Comment: 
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
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
end

function M:OnShow()
    local uiElemsBinder = self.uiElemsBinder
    self.playerModel:userWelfareInfo()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeButton, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.goButton, self.OnClickGoButton)
    Event.AddSelfListener(self, NetEvt.userWelfareInfo, self.OnUserWelfareInfo)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

--[[
        "giveGiftTimes": 4,
        "nextUpgradePoints": 6,
        "rechargePoints": 0,
        "userRank": 1
]]
function M:OnUserWelfareInfo(data)
    self.isClickGoTo = false
    if data and data.nextUpgradePoints > data.rechargePoints then
        self.isClickGoTo = true
        self.uiElemsBinder.text2.text = string.format(i18NStr.CHARACTER_BONG_GIFT_NOTIMES_POPUP_TEXT2, data.nextUpgradePoints - data.rechargePoints, data.giveGiftTimes)
        self.uiElemsBinder.btnText.text = i18NStr.FR_BTN_JUMP
    else
        self.isClickGoTo = false
        self.uiElemsBinder.text2.text = ""
        self.uiElemsBinder.btnText.text = i18NStr.COMMON_NAME_OK
    end
end

function M:OnClickGoButton()
    if self.isClickGoTo then
        UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.welfare)
        self:Close()
    else
        self:Close()
    end
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
