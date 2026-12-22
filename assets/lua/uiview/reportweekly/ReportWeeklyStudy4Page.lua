--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/11/25
    Comment     : 智雀学院，自主修行数据
]]
local ReportWeeklyPageBase = require "UIView/ReportWeekly/ReportWeeklyPageBase"
local PieChartCmp          = require "UIView/ReportWeekly/PieChartCmp"
local M                    = class(ReportWeeklyPageBase)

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
    self.item_eles,self.solo_eles = {},{}
    for idx,go in ipairs(ele.items1) do
        self.item_eles[idx] = CommonHelper.GetUIElemBinder(go)
    end
    for idx,go in ipairs(ele.items2) do
        self.solo_eles[idx] = CommonHelper.GetUIElemBinder(go)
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
    self:RefreshSoloData(data.soloTop)
end

function M:RefreshSoloData(datas)
    --服务端已按新增熟练度排序；缺少账户快照的条目也保留名称和新增值。
    for idx,ele in ipairs(self.solo_eles) do
        local data = datas[idx]
        ele.go:SetActive(data ~= nil)
        if data then
            local points = math.max(0,math.min(data.points,data.maxPoints))
            ele.name.text = i18NStr["weekly_report_zhique_data_" .. data.moduleId]
            ele.fill.fillAmount = data.maxPoints > 0 and points / data.maxPoints or 0
            ele.pgValue.text = data.maxPoints > 0 and string.format(i18NStr.ai_study_academy_exercise_progress,points,data.maxPoints) or "--"
            --满级只限制当前进度，不截断统计周内实际获得的新增熟练度。
            ele.upValue.text = string.format("+%d",data.rewardPoints)
            ele.upTag.gameObject:SetActive(data.rewardPoints > 0)
        end
    end
    self.elemsBinder.soloEmptyTxt.text = i18NStr.weekly_report_active_no_data
    self.elemsBinder.soloEmptyTxt.gameObject:SetActive(#datas == 0)
    --预制体的垂直布局以中心对齐，数量变化后立即重排，单条时也居中。
    csharp.Util.ForceRebuildLayoutImmediate(self.elemsBinder.soloRoot)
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
    self.item_eles,self.solo_eles = nil,nil
end

function M:UpdateLanguage()
    self.elemsBinder.title2.text = i18NStr.weekly_report_zhique_title_2
    self.pieChartCmp:SetEmptyTips(i18NStr.weekly_report_active_no_data)
    self:RefreshData()
end

return M
