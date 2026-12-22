--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/7/31 11:58:32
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
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

--ruleType = 1 : 段位规则  ruleType = 2 : 普通规则说明 ruleType = 3 : 队伍应援规则说明
function M:OnShow(ruleType)
    ruleType = ruleType or 1
    self:SetPanelsByType(ruleType)
end

function M:SetPanelsByType(ruleType)
    if ruleType == 1 then
        self.uiElemsBinder.panels[1]:SetActive(true)
        self.uiElemsBinder.panels[2]:SetActive(false)
        self.uiElemsBinder.panels[3]:SetActive(false)
        self.uiElemsBinder.titleTxt.text = i18NStr.FLKZ_LEVLE_RULE_DESC
    elseif ruleType == 2 then
        self.uiElemsBinder.panels[1]:SetActive(false)
        self.uiElemsBinder.panels[2]:SetActive(true)
        self.uiElemsBinder.panels[3]:SetActive(false)
        self.uiElemsBinder.titleTxt.text = i18NStr.FLKZ_RULE_DESC
    elseif ruleType == 3 then
        self.uiElemsBinder.panels[1]:SetActive(false)
        self.uiElemsBinder.panels[2]:SetActive(false)
        self.uiElemsBinder.panels[3]:SetActive(true)
        self.uiElemsBinder.titleTxt.text = i18NStr.FLKZ_RULE_TITLE_9
    end
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfButtonClick(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)

    UITools.AddSelfClickHandle(self, self.uiElemsBinder.titleIcon1.gameObject, self.OnClickTitleIcon1)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.titleIcon2.gameObject, self.OnClickTitleIcon2)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.titleIcon3.gameObject, self.OnClickTitleIcon3)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.paiIcon.gameObject, self.OnClickPaibei)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.frameIcon.gameObject, self.OnClickFrameIcon)
    for i = 0, self.uiElemsBinder.itemViewRect.childCount - 1 do
        local tmpTabTrans = self.uiElemsBinder.itemViewRect:GetChild(i)
        local binder = CommonHelper.GetUIElemBinder(tmpTabTrans.gameObject)
        UITools.AddSelfClickHandle(self, binder.exIcon1.gameObject, self.OnClickExIcon)
        UITools.AddSelfClickHandle(self, binder.exIcon2.gameObject, self.OnClickExIcon)
        UITools.AddSelfClickHandle(self, binder.ex2Icon.gameObject, self.OnClickExIcon2)
    end
end

function M:OnClickTitleIcon1(go)
    UIHelper.ShowView(UIViewDef.TitleTipsPanel, 13006, go.transform.position)
end

function M:OnClickTitleIcon2(go)
    UIHelper.ShowView(UIViewDef.TitleTipsPanel, 13007, go.transform.position)
end

function M:OnClickTitleIcon3(go)
    UIHelper.ShowView(UIViewDef.TitleTipsPanel, 13009, go.transform.position)
end

function M:OnClickPaibei(go)
    local postion = go.transform.position
    postion.y = postion.y - 0.07
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = 14098, num = 1}, postion)
end


function M:OnClickFrameIcon(go)
    local postion = go.transform.position
    postion.y = postion.y - 0.07
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = 30407, num = 1}, postion)
end

function M:OnClickExIcon(go)
    local postion = go.transform.position
    postion.y = postion.y - 0.09
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = 10040, num = 1}, postion)
end

function M:OnClickExIcon2(go)
    local postion = go.transform.position
    postion.y = postion.y - 0.09
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = 10502, num = 1}, postion)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClose()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
    self.uiElemsBinder.transText.text = DateUtil.TransLocalTimeByStr(i18NStr.FLKZ_RULE_TEXT_1)
    self.uiElemsBinder.transText2.text = DateUtil.TransLocalTimeByStr(i18NStr.FLKZ_RULE_TEXT_3)
    self.uiElemsBinder.transText3.text = DateUtil.TransLocalTimeByStr(i18NStr.FLKZ_SUPPORT_RULE_TEXT_5)
end

--界面销毁
function M:OnDestroy()
end

return M
