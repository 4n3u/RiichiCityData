--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/10/7 11:08:59
    Comment: 
]]
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local tabNames = {i18NStr.FLKZ_DUEL_MATCH_FIRST,i18NStr.FLKZ_DUEL_MATCH_FINAL}

local tab_clolors = {
    Color.New(1, 1, 1, 1),
    Color.New(1, 1, 1, 1),
}
function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.selectIdx = 1
    self.tab_comp = MultiToggleComp.new(self.uiElemsBinder.tabList, self.selectIdx, tab_clolors, self.OnTabChange, self)
    self.tab_comp:UpdateName(tabNames)
    self.rankRuleBinders = {}
    for index,panelGo in pairs(self.uiElemsBinder.panels) do
        self.rankRuleBinders[index] = CommonHelper.GetUIElemBinder(panelGo)
    end
    ---@type StarActivityModel
    self.starActivityModel = GameModules.ModelMgr:GetModel(EModelType.StarActivityModel)
end

--ruleType = 1 : 预赛规则  ruleType = 2 : 正赛规则说明
function M:OnShow()
    ---@type TeamMatchPageData
    self.curTeamMatchPageData = self.starActivityModel:GetTeamMatchPage()
    if self.curTeamMatchPageData then
        if self.curTeamMatchPageData.stage == 0 then
            self.selectIdx = 1
        elseif self.curTeamMatchPageData.stage == 1 then
            self.selectIdx = 2
        else
            self.selectIdx = 1
        end
    else
        self.selectIdx = 1
    end
    self.tab_comp:SetSelect(self.selectIdx)
    self:OnTabChange(self.selectIdx)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end


function M:OnTabChange(idx, pre_select_idx)
    if not self.uiElemsBinder then
        return
    end
    self.selectIdx = idx
    for i = 1,#self.uiElemsBinder.panels do
        if idx == i then
            self.uiElemsBinder.panels[i]:SetActive(true)
        else
            self.uiElemsBinder.panels[i]:SetActive(false)
        end
    end
    self:UpdateTitleName()
end

function M:UpdateTitleName(selectIdx)
    selectIdx = selectIdx or self.selectIdx
    if not self.selectIdx then
        return
    end
    self.uiElemsBinder.titleTxt.text = tabNames[selectIdx]
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
    if self.rankRuleBinders then
        for i,binder in pairs(self.rankRuleBinders) do
            LocalizationUtil.UpdateUILanguage(binder, self.uiResLoaderCmptCache)
        end
    end
    tabNames = {i18NStr.FLKZ_DUEL_MATCH_FIRST,i18NStr.FLKZ_DUEL_MATCH_FINAL}
    if self.tab_comp then
        self.tab_comp:UpdateName(tabNames,#tabNames)
        self:UpdateTitleName()
    end
    uiElemsBinder.contentTxt1.text = DateUtil.TransLocalTimeByStr(i18NStr.FLKZ_DUEL_RULE_FIRST_TEXT_3)
    uiElemsBinder.contentTxt2.text = DateUtil.TransLocalTimeByStr(i18NStr.FLKZ_DUEL_RULE_FIRST_TEXT_6)
    uiElemsBinder.contentTxt3.text = DateUtil.TransLocalTimeByStr(i18NStr.FLKZ_DUEL_RULE_FINAL_TEXT_3)
end

return M
