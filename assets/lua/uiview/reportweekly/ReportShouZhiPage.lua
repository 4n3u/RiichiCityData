-- 收支数据与点数波动分布。
local ReportMatchPageBase = require "UIView/ReportWeekly/ReportMatchPageBase"
local PieChartCmp = require "UIView/ReportWeekly/PieChartCmp"
local Config = require "UIView/ReportWeekly/ReportMatchDetailConfig"
local TaiConfig = require "UIView/ReportWeekly/ReportTaiDetailConfig"
local M                  = class(ReportMatchPageBase)

function M:Init()
    self.pieChartCmp = PieChartCmp.new(self.elemsBinder.pieChartGo,self)
    self:RegisterAnimatedChart(self.pieChartCmp)
    self.item_eles = self:InitItems(self.elemsBinder.dataItems)
    self.result_eles = self:InitItems(self.elemsBinder.items)
end

function M:RefreshData()
    local ele,data = self.elemsBinder,self:GetData()
    local income = data and data.income
    local is_tai = self.player_count == 16
    ele.infoTitle1.text = i18NStr[is_tai and TaiConfig.IncomeTitleKeys[1] or "weekly_report_rank_data_36"]
    ele.infoTitle2.text = i18NStr[is_tai and TaiConfig.IncomeTitleKeys[2] or "weekly_report_rank_data_43"]
    ele.totalTxt.text = i18NStr.weekly_report_rank_data_47
    ele.totalVal.text = income and string.format("%.0f",income.pointIncomePerRoom) or ""
    self:RefreshItems(self.item_eles,is_tai and TaiConfig.Income or Config.Income,income)
    local mode = self.reportWeeklyModel:GetRankModeData(self.player_count)
    local center = data and (i18NStr.weekly_report_rank_data_48 .. "\n" .. string.format("%.0f",mode.panel.roomCnt)) or ""
    self:RefreshPie(self.pieChartCmp,self.result_eles,Config.IncomeResults,income,center)
end

function M:GetTipContent(tip_key)
    if self.player_count == 16 then
        return i18NStr[TaiConfig.Tips.ShouZhi[tip_key]]
    end
    return self.super.GetTipContent(self,tip_key)
end

function M:OnDestroy()
    self.pieChartCmp:Destroy();
    self.pieChartCmp = nil
end

return M
