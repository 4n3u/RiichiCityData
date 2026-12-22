--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/11/25
    Comment     : 智雀学院，牌效练习数据
]]
local ReportWeeklyPageBase = require "UIView/ReportWeekly/ReportWeeklyPageBase"
local PieChartCmp          = require "UIView/ReportWeekly/PieChartCmp"
local M                    = class(ReportWeeklyPageBase)

--图例沿用当前顺序：牌效、练习场、对战、自主。
local Mode_Configs = {
    {id = "effect",key = "weekly_report_zhique_title_5",count = "effectCompletedCnt",color = Color.New(241/255,189/255,64/255,1)},
    {id = "room",key = "weekly_report_zhique_title_3",count = "roomCompletedCnt",color = Color.New(140/255,216/255,67/255,1)},
    {id = "battle",key = "weekly_report_zhique_title_4",count = "battleCompletedCnt",color = Color.New(172/255,147/255,1,1)},
    {id = "solo",key = "weekly_report_zhique_title_2",count = "soloCompletedCnt",color = Color.New(57/255,191/255,235/255,1)},
}
local Praise_Keys = {"weekly_report_zhique_des_3","weekly_report_zhique_des_4","weekly_report_zhique_des_5","weekly_report_zhique_des_2"}
local Empty_Chart_Color = Color.New(218/255,230/255,237/255,1)

function M:Init()
    local ele = self.elemsBinder
    self.item_eles,self.effect_eles = {},{}
    for idx,go in ipairs(ele.items1) do
        self.item_eles[idx] = CommonHelper.GetUIElemBinder(go)
    end
    for idx,go in ipairs(ele.items2) do
        self.effect_eles[idx] = CommonHelper.GetUIElemBinder(go)
    end
    self.pieChartCmp = PieChartCmp.new(ele.pieChartGo,self)
    self:RegisterAnimatedChart(self.pieChartCmp)
    self.pie_bg = ele.pieChartGo:GetComponent("Image")
    self.pie_bg_color = self.pie_bg.color
    self:RefreshData()
end

function M:RefreshData()
    if self.is_destroyed then
        return
    end
    local data = self.reportWeeklyModel:GetAcademyReportData()
    local ele = self.elemsBinder
    self.has_data = data ~= nil and data.signDays > 0
    ele.contentRoot:SetActive(self.has_data)
    if not self.has_data then
        ele.contentTitle.text = i18NStr.weekly_report_active_no_data
        self.pieChartCmp:Clear()
        return
    end
    local lan = LocalizationUtil.GetLanguage()
    local stats,parts = data.stats,{}
    local praise = Praise_Keys[self.reportWeeklyModel:GetAcademyMostPlayedMode()]
    ele.contentTitle.text = string.format(i18NStr.weekly_report_zhique_des_1,data.signDays,data.totalSignDays)
        .. (praise and ("\n" .. i18NStr[praise]) or "")
    for idx,config in ipairs(Mode_Configs) do
        local name = i18NStr[config.key]
        local font_size = lan == LanguageType.English and 22 or 28
        self.item_eles[idx].name.text = name
        self.item_eles[idx].name.fontSize = font_size
        self.item_eles[idx].value.text = string.format(i18NStr.weekly_report_active_data_chang,stats[config.count])
        parts[idx] = {id = config.id,name = name,value = stats[config.count],color = config.color}
    end
    self.pieChartCmp:SetData(parts)
    self.pie_bg.color = self.pieChartCmp:GetTotalValue() > 0 and self.pie_bg_color or Empty_Chart_Color
    --使用报告周的汇总值；练习次数包含每日挑战和自由练习，不取其他模式或实时排行榜。
    self.effect_eles[1].value.text = data.effectBestRank > 0 and tostring(data.effectBestRank) or i18NStr.RANK_UNRANKING
    self.effect_eles[2].value.text = tostring(data.effectTop100Cnt)
    self.effect_eles[3].value.text = tostring(stats.effectCompletedCnt)
end

function M:OnClickTipBtn(go,tip_key)
    if not self.has_data then
        return
    end
    self.super.OnClickTipBtn(self,go,tip_key)
end

function M:GetTipContent(tip_key)
    return i18NStr.weekly_report_qipao_rule_des_16
end

function M:OnShow()
    self:RefreshData()
end

function M:OnDestroy()
    self.pieChartCmp:Destroy()
    self.pieChartCmp = nil
    self.pie_bg,self.pie_bg_color = nil,nil
    self.item_eles,self.effect_eles = nil,nil
end

function M:UpdateLanguage()
    self.elemsBinder.title2.text = i18NStr.weekly_report_zhique_title_5
    for idx,item in ipairs(self.effect_eles) do
        item.name.text = i18NStr["weekly_report_zhique_data_" .. (19 + idx)]
    end
    self.pieChartCmp:SetEmptyTips(i18NStr.weekly_report_active_no_data)
    self:RefreshData()
end

return M
