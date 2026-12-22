--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/11/25
    Comment     : 周报小结
]]
local ReportWeeklyPageBase = require "UIView/ReportWeekly/ReportWeeklyPageBase"
local SummaryConfig        = require "UIView/ReportWeekly/ReportWeeklySummaryConfig"
local KeywordStyle         = require "UIView/ReportWeekly/ReportWeeklyKeywordStyle"
local ScratchCardCmp       = require "UIView/ReportWeekly/ScratchCardCmp"
local M                    = class(ReportWeeklyPageBase)
local Wind_Keys = {[49] = 2,[65] = 3,[81] = 4,[97] = 5}
local Label_Keys = {1,6,7,8,9}

local function TimeText(idx)
    if not idx then
        return i18NStr.weekly_report_active_no_data
    end
    local start_hour = (23 + (idx - 1) * 2) % 24
    return string.format("%02d:00 - %02d:00",start_hour,(start_hour + 2) % 24)
end

function M:Init()
    self.fortune_eles,self.result_eles = {},{}
    for idx,go in ipairs(self.elemsBinder.items1) do
        self.fortune_eles[idx] = CommonHelper.GetUIElemBinder(go)
    end
    for idx,go in ipairs(self.elemsBinder.items3) do
        self.result_eles[idx] = CommonHelper.GetUIElemBinder(go)
    end
    self.explore_group = self.elemsBinder.exploreBtn:GetComponent("CanvasGroup")
    self.scratchCmp = ScratchCardCmp.new(self.elemsBinder.exploreBtn,self.elemsBinder.exploreText,self,self.OnScratchComplete)
    self:RefreshData()
end

function M:OnInitEvent()
    self.scratchCmp:BindEvents()
    UITools.AddSelfClickHandle(self,self.elemsBinder.shareBtn,self.OnClickShare)
    Event.AddSelfListener(self,NetEvt.weeklyReportShare,self.RefreshShareReward)
end

function M:OnUnInitEvent()
    self.scratchCmp:UnBindEvents()
    self.super.OnUnInitEvent(self)
end

function M:RefreshData()
    if self.is_destroyed then
        return
    end
    self:StopExploreTween()
    local ele = self.elemsBinder
    local data = self.reportWeeklyModel:GetSummaryReportData()
    self.summary_data = data
    local has_game = data ~= nil and data.hasGame
    ele.contentRoot:SetActive(has_game)
    ele.emptyNode:SetActive(not has_game)
    ele.emptyTxt.text = i18NStr.weekly_report_sum_data_10
    ele.title1.text = i18NStr.weekly_report_sum_title_2
    ele.title2.text = i18NStr.weekly_report_sum_title_3
    ele.title3.text = i18NStr.weekly_report_sum_title_4
    ele.exploreText.text = i18NStr.weekly_report_sum_bnt_4
    ele.shareText.text = i18NStr.weekly_report_sum_bnt_2
    ele.bubbleContent.text = i18NStr.weekly_report_sum_bnt_3
    for idx,item in ipairs(self.fortune_eles) do
        item.name.text = i18NStr["weekly_report_sum_data_" .. Label_Keys[idx]]
    end
    local no_data = i18NStr.weekly_report_active_no_data
    for _,item in ipairs(self.fortune_eles) do
        item.value.text = no_data
    end
    local card = self.fortune_eles[5].cardTmp
    card:SetActive(has_game and data.luckyTile ~= 0)
    if has_game then
        for idx,wind in ipairs({data.goodWind,data.badWind}) do
            self.fortune_eles[idx].value.text = wind ~= 0 and i18NStr["weekly_report_sum_data_" .. Wind_Keys[wind]] or no_data
        end
        local good,bad = self.reportWeeklyModel:GetSummaryTimePeriods()
        self.fortune_eles[3].value.text = TimeText(good)
        self.fortune_eles[4].value.text = TimeText(bad)
        if data.luckyTile ~= 0 then
            self.fortune_eles[5].value.text = ""
            UIHelper.ShowCardFlag(card,data.luckyTile,self.uiResLoaderCmptCache)
        end
    end
    local report = self.reportWeeklyModel:GetWeeklyReportData()
    local user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    local week = report and report.weekStart
    if self.scratch_week ~= week or self.scratch_user_id ~= user_id then
        self.scratchCmp:Reset()
        self.scratch_week,self.scratch_user_id = week,user_id
    end

    local lan = LocalizationUtil.GetLanguage()
    local font_size = lan == LanguageType.English and 60 or 70
    local keyword = data and SummaryConfig.Keyword[report.keyword]

    if  keyword and i18NStr[keyword.titleKey] and lan == LanguageType.English then
        if utf8.len(i18NStr[keyword.titleKey]) >= 15 then
            font_size = 46
        end
    end
    
    ele.contentTitle.text = keyword and i18NStr[keyword.titleKey] or ""
    ele.contentTitle.fontSize = font_size
    KeywordStyle.Apply(ele.contentTitle,ele.keywordGradient,keyword)
    ele.content.text = keyword and i18NStr[keyword.contentKey] or ""
    ele.dir:SetActive(keyword ~= nil)
    local advisable = data and SummaryConfig.Fortune[data.advisable]
    local avoid = data and SummaryConfig.Fortune[data.avoid]
    self.has_fortune = advisable ~= nil and avoid ~= nil
    self.result_eles[1].name.text = advisable and i18NStr[advisable.advisableKey] or no_data
    self.result_eles[2].name.text = avoid and i18NStr[avoid.avoidKey] or no_data
    for idx,item in ipairs(self.result_eles) do
        local icon = idx == 1 and "center_item3_open_list_1_icon_do" or "center_item3_open_list_2_icon_dont"
        item.icon.sprite = LocalizationUtil.GetLanSprite(icon,"ReportWeeklySummary",self.uiResLoaderCmptCache)
    end
    self:RefreshExploreState()
end

function M:RefreshExploreState()
    local explored = self.has_fortune and self.reportWeeklyModel:HasExploredSummaryFortune()
    for _,item in ipairs(self.result_eles) do
        item.go:SetActive(self.has_fortune)
    end
    self.elemsBinder.exploreBtn:SetActive(self.has_fortune and (not explored or self.is_exploring))
    self.elemsBinder.shareBtn:SetActive(explored and not self.is_exploring)
    self.scratchCmp:SetEnabled(self.is_selected and self.has_fortune and not explored and not self.is_exploring)
    self:RefreshShareReward()
    if not self.is_exploring then
        FunctionUtil.SetCanvasGroupAlpha(self.explore_group,1)
    end
end

function M:RefreshShareReward()
    if self.is_destroyed then
        return
    end
    local ele = self.elemsBinder
    local report = self.reportWeeklyModel:GetWeeklyReportData()

    

    local visible = ele.shareBtn.activeSelf and report ~= nil and report.hasReport and
        not report.shareAwarded and report.shareAwards and #report.shareAwards > 0
    ele.bubble:SetActive(visible)
    if visible then
        local award = report.shareAwards[1]
        ele.icon.sprite = UIHelper.LoadItemIcon(Configuration.item_config[award.itemId],award.count,self.uiResLoaderCmptCache)
        ele.count.text = string.format("x%d",award.count)
    end
end

function M:OnScratchComplete()
    if self.is_destroyed or not self.is_selected or not self.parent.is_show or not self.has_fortune or
        self.is_exploring or self.reportWeeklyModel:HasExploredSummaryFortune() then
        return
    end
    self.reportWeeklyModel:ExploreSummaryFortune()
    self.is_exploring = true
    self:RefreshExploreState()
    self.explore_tween = csharp.Util.DOTweenFloatTo(function(alpha)
        FunctionUtil.SetCanvasGroupAlpha(self.explore_group,alpha)
    end,1,0,0.4):SetEase(csharp.Ease.OutCubic):SetUpdate(true):OnComplete(function()
        self.explore_tween = nil
        self.is_exploring = false
        self:RefreshExploreState()
    end)
end

function M:OnClickShare()
    if self.is_destroyed or not self.is_selected or not self.parent.is_show or not self.has_fortune or
        self.is_exploring or not self.reportWeeklyModel:HasExploredSummaryFortune() then
        return
    end
    UIHelper.ShowView(UIViewDef.ReportWeeklyShare)
end

function M:StopExploreTween()
    if self.explore_tween then
        self.explore_tween:Kill();
        self.explore_tween = nil
    end
    self.is_exploring = false
end

function M:OnShow()
    self:RefreshData()
end

function M:OnHide()
    self:StopExploreTween()
    self:RefreshExploreState()
end

function M:OnDestroy()
    self:StopExploreTween()
    self.scratchCmp:Destroy()
    self.scratchCmp = nil
    self.fortune_eles,self.result_eles,self.summary_data,self.explore_group = nil,nil,nil,nil
end

function M:UpdateLanguage()
    self:RefreshData()
end

return M
