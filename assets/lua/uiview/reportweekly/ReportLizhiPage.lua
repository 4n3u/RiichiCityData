-- 立直时机、质量与结果。
local ReportMatchPageBase = require "UIView/ReportWeekly/ReportMatchPageBase"
local PieChartCmp = require "UIView/ReportWeekly/PieChartCmp"
local Config = require "UIView/ReportWeekly/ReportMatchDetailConfig"
local M                  = class(ReportMatchPageBase)

function M:Init()
    self.pieChartCmp = PieChartCmp.new(self.elemsBinder.pieChartGo,self)
    self:RegisterAnimatedChart(self.pieChartCmp)
    self.timing_eles = self:InitItems(self.elemsBinder.items)
    self.quality_eles = self:InitItems(self.elemsBinder.items2)
    self.result_eles = self:InitItems(self.elemsBinder.items3)
end

function M:RefreshData()
    local ele,data = self.elemsBinder,self:GetData()
    local riichi = data and data.riichi
    ele.infoTitle1.text = i18NStr.weekly_report_rank_data_49
    ele.infoTitle2.text = i18NStr.weekly_report_rank_data_54
    ele.infoTitle3.text = i18NStr.weekly_report_rank_data_57
    ele.totalTxt.text = i18NStr.weekly_report_rank_data_63
    ele.totalVal.text = riichi and string.format("%.0f",riichi.riichiCnt) or ""
    self:RefreshItems(self.timing_eles,Config.RiichiTiming,riichi)
    self:RefreshItems(self.quality_eles,Config.RiichiQuality,riichi)
    local center = riichi and (i18NStr.weekly_report_rank_data_58 .. "\n" .. string.format("%.2f%%",riichi.riichiPct)) or ""
    self:RefreshPie(self.pieChartCmp,self.result_eles,Config.RiichiResults,riichi,center)
end

function M:OnDestroy()
    self.pieChartCmp:Destroy();
    self.pieChartCmp = nil
end

return M
