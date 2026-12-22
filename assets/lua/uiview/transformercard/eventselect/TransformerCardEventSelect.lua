local TransformerCardEventSelectedPage = require "UIView/TransformerCard/EventSelect/TransformerCardEventSelectedPage"
local TransformerCardSkillSelectPage = require "UIView/TransformerCard/EventSelect/TransformerCardSkillSelectPage"
local TransformerCardBuffSelectPage = require "UIView/TransformerCard/EventSelect/TransformerCardBuffSelectPage"
local TransformerCardEffectSelectPage = require "UIView/TransformerCard/EventSelect/TransformerCardEffectSelectPage"
local TransformerCardActionSelectPage = require "UIView/TransformerCard/EventSelect/TransformerCardActionSelectPage"
local TransformerCardForgeSelectPage = require "UIView/TransformerCard/EventSelect/TransformerCardForgeSelectPage"

InternalEvt.ON_TRANSFORMER_CARD_ACTION_EVENT_CLICK = "ON_TRANSFORMER_CARD_ACTION_EVENT_CLICK"

local ViewEventType = {
    None = 0,
    Event = 1,
    Skill = 2,
    Effect = 3,
    Buff = 4,
    Forge = 5,
}

---@class TransformerCardEventSelect
local M = class()

---@param mainView TransformerCardMainView
function M:ctor(go, uiResLoaderCmptCache,mainView)
    self.itemGo = go
    self.transform = go.transform
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.mainView = mainView

    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)

    local uiElemsBinder = CommonHelper.GetUIElemBinder(go)
    self.uiElemsBinder = uiElemsBinder

    self.eventTypeSelectPage = TransformerCardEventSelectedPage.new(uiElemsBinder.eventTypeSelectPage, uiResLoaderCmptCache, self.mainView)
    self.skillSelectPage = TransformerCardSkillSelectPage.new(uiElemsBinder.skillSelectPage, uiResLoaderCmptCache, self.mainView)
    self.buffSelectPage = TransformerCardBuffSelectPage.new(uiElemsBinder.buffSelectPage, uiResLoaderCmptCache, self.mainView)
    self.effectSelectPage = TransformerCardEffectSelectPage.new(uiElemsBinder.effectSelectPage, uiResLoaderCmptCache, self.mainView)
    self.actionSelectPage = TransformerCardActionSelectPage.new(uiElemsBinder.actionSelectPage, uiResLoaderCmptCache, self.mainView)
    self.forgeSelectPage = TransformerCardForgeSelectPage.new(uiElemsBinder.forgeSelectPage, uiResLoaderCmptCache, self.mainView)
end

function M:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.ON_TRANSFORMER_CARD_ACTION_EVENT_CLICK, self.OnActionEventClick)

    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.jumpButton, self.OnJumpButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.resetButton, self.OnResetButtonClick)
    Event.AddSelfListener(self, NetEvt.transformerHandleMapEvent, self.OnTransformerHandleMapEvent)

    self.eventTypeSelectPage:OnInitEvent()
    self.skillSelectPage:OnInitEvent()
    self.buffSelectPage:OnInitEvent()
    self.effectSelectPage:OnInitEvent()
    self.actionSelectPage:OnInitEvent()
    self.forgeSelectPage:OnInitEvent()
end

function M:OnJumpButtonClick()
    if self.viewEventType == ViewEventType.Skill then
        local eventType =  EnumDefine.TransformerAwardEventType.Skill
        self.transformerCardModel:transformerHandleMapEvent(eventType, nil, -1, nil, nil, nil)
    elseif self.viewEventType == ViewEventType.Effect then
        local effectData = self.nodeInfo.effectList[1]
        local eventType = effectData.category == 1 and EnumDefine.TransformerAwardEventType.EffectA or EnumDefine.TransformerAwardEventType.EffectB
        self.transformerCardModel:transformerHandleMapEvent(eventType, nil, nil, nil, -1, nil)
    elseif self.viewEventType == ViewEventType.Buff then
        local eventType =  EnumDefine.TransformerAwardEventType.Buff
        self.transformerCardModel:transformerHandleMapEvent(eventType, nil, nil, nil, nil, nil)
    elseif self.viewEventType == ViewEventType.Forge then
        local eventType =  EnumDefine.TransformerAwardEventType.Upgrade
        self.transformerCardModel:transformerHandleMapEvent(eventType, nil, nil, nil, nil, nil)
    end
end

function M:OnResetButtonClick()
    self.transformerCardModel:transformerResetMapEvent(self:GetEventType())
end

function M:OnActionEventClick(data)
    self.eventTypeSelectPage:SetActive(false)
    self.skillSelectPage:SetActive(false)
    self.effectSelectPage:SetActive(false)
    self.buffSelectPage:SetActive(false)
    self.forgeSelectPage:SetActive(false)

    self.actionSelectPage:SetActive(true)
    self.actionSelectPage:UpdateView(data)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)

    self.eventTypeSelectPage:OnUnInitEvent()
    self.skillSelectPage:OnUnInitEvent()
    self.buffSelectPage:OnUnInitEvent()
    self.effectSelectPage:OnUnInitEvent()
    self.actionSelectPage:OnUnInitEvent()
    self.forgeSelectPage:OnUnInitEvent()
end

function M:UpdateView(nodeInfo)
    self.nodeInfo = nodeInfo
    self.viewEventType = self:GetViewEventType()

    self.eventTypeSelectPage:SetActive(self.viewEventType == ViewEventType.Event)
    self.skillSelectPage:SetActive(self.viewEventType == ViewEventType.Skill)
    self.effectSelectPage:SetActive(self.viewEventType == ViewEventType.Effect)
    self.buffSelectPage:SetActive(self.viewEventType == ViewEventType.Buff)
    self.forgeSelectPage:SetActive(self.viewEventType == ViewEventType.Forge)
    self.uiElemsBinder.jumpButton:SetActive(self.viewEventType ~= ViewEventType.Event)

    self.actionSelectPage:SetActive(false) -- 初始为关闭状态，玩家点击对应事件后打开

    self.uiElemsBinder.resetButton:SetActive(self.viewEventType ~= ViewEventType.Event and self.viewEventType ~= ViewEventType.Forge and nodeInfo.eventResetTimes > 0)

    if self.viewEventType == ViewEventType.Event then
        self.eventTypeSelectPage:UpdateView(nodeInfo)
    elseif self.viewEventType == ViewEventType.Skill then
        self.skillSelectPage:UpdateView(nodeInfo)
    elseif self.viewEventType == ViewEventType.Effect then
        self.effectSelectPage:UpdateView(nodeInfo)
    elseif self.viewEventType == ViewEventType.Buff then
        self.buffSelectPage:UpdateView(nodeInfo)
    elseif self.viewEventType == ViewEventType.Forge then
        self.forgeSelectPage:UpdateView(nodeInfo)
    end
end

function M:GetViewEventType()
    local nodeInfo = self.nodeInfo
    if nodeInfo.upgradeTimes > 0 then
        return ViewEventType.Forge
    elseif nodeInfo.buffList and #nodeInfo.buffList > 0 then
        return ViewEventType.Buff
    elseif nodeInfo.skillList and #nodeInfo.skillList > 0 then
        return ViewEventType.Skill
    elseif nodeInfo.effectList and #nodeInfo.effectList > 0 and nodeInfo.effectOptCardList and #nodeInfo.effectOptCardList > 0 then
        return ViewEventType.Effect
    elseif nodeInfo.awardEvents and #nodeInfo.awardEvents > 0 then
        return ViewEventType.Event
    else
        return ViewEventType.None
    end
end

function M:GetEventType()
    local eventType = EnumDefine.TransformerAwardEventType.Empty
    if self.viewEventType == ViewEventType.Skill then
        eventType = EnumDefine.TransformerAwardEventType.Skill
    elseif self.viewEventType == ViewEventType.Effect then
        local effectData = self.nodeInfo.effectList[1]
        eventType = effectData.category == 1 and EnumDefine.TransformerAwardEventType.EffectA or EnumDefine.TransformerAwardEventType.EffectB
    elseif self.viewEventType == ViewEventType.Buff then
        eventType =  EnumDefine.TransformerAwardEventType.Buff
    elseif self.viewEventType == ViewEventType.Forge then
        eventType =  EnumDefine.TransformerAwardEventType.Upgrade
    end
    return eventType
end

function M:OnTransformerHandleMapEvent()
    self.uiElemsBinder.resetButton:SetActive(false)
    self.uiElemsBinder.jumpButton:SetActive(false)
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M