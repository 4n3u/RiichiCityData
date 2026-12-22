--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/10/7 11:00:54
    Comment: 
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local MultiToggleComp = require "UIView/Common/MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local multi_toggle_colors = {
    [1] = Color.New(72 / 255, 32 / 255, 10 / 255),
    [2] = Color.New(220 / 255, 198 / 255, 99 / 255),
}

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
    self.tab_comp = MultiToggleComp.new(uiElemsBinder.tab_list, 1, multi_toggle_colors, self.OnTabChange, self)
    ---@type StarActivityModel
    self.starActivityModel = GameModules.ModelMgr:GetModel(EModelType.StarActivityModel)
end

function M:OnInitChildView()
    self.mainRankView = self:CreateChildView(
            self.ViewGo.transform,
            UISubViewDef.StarActivityMeetingRank,
            self.uiElemsBinder.page_roots[1]
    )
    self.watchView = self:CreateChildView(
            self.ViewGo.transform,
            UISubViewDef.StarActivityWatch,
            self.uiElemsBinder.page_roots[2]
    )
    self.logView = self:CreateChildView(
            self.ViewGo.transform,
            UISubViewDef.StarActivityLog,
            self.uiElemsBinder.page_roots[3]
    )

    self.child_views = {}
    self.child_views[1] = self.mainRankView
    self.child_views[2] = self.watchView
    self.child_views[3] = self.logView
end

function M:OnTabChange(idx, pre_idx)
    if self.select_tab_idx ~= nil then
        self.uiElemsBinder.page_roots[self.select_tab_idx]:SetActive(false)
    end
    self.select_tab_idx = idx
    self.uiElemsBinder.page_roots[idx]:SetActive(true)
    self.child_views[idx]:Show()
end

function M:OnShow(select_tab_idx)
    local uiElemsBinder = self.uiElemsBinder

    if select_tab_idx == nil then
        select_tab_idx = 1
    end
    self:OnTabChange(select_tab_idx)
    self.tab_comp:SetSelect(select_tab_idx)

    ---@type TeamMatchPageData
    local curTeamMatchPageData = self.starActivityModel:GetTeamMatchPage()
    if curTeamMatchPageData.stage == 0 then
        self.uiElemsBinder.titleText.text = i18NStr.FLKZ_DUEL_MATCH_FIRST
    elseif curTeamMatchPageData.stage == 1 then
        self.uiElemsBinder.titleText.text = i18NStr.FLKZ_DUEL_MATCH_FINAL
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleTipsBtn, self.OnClickRuleTipsBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.homeBtn, self.OnClickHomeBtn)


end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickRuleTipsBtn()
    UIHelper.ShowView(UIViewDef.StarActivityMeetingRule)
end

function M:OnClickHomeBtn()
    self.starActivityModel:teamMatchNotify()
    self:Close()
    self.starActivityModel:CloseAllFLHSPanel()
end

function M:OnClickClose()
    ---@type TeamMatchPageData
    local curTeamMatchPageData = self.starActivityModel:GetTeamMatchPage()
    if curTeamMatchPageData then
        self.starActivityModel:teamMatchPage(curTeamMatchPageData.stage,curTeamMatchPageData.month)
    end
    self:Close()
end

function M:OnClose()
    Event.Brocast(InternalEvt.starActivityMainMeetingPlayAnimator)
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    local names = {i18NStr.FLKZ_RANKING_FIRST_LABEL_1,i18NStr.TOURNAMENT_BUILD_TAB_2, i18NStr.TOURNAMENT_BUILD_TAB_3}
    self.tab_comp:UpdateName(names)
end

return M
