-- 牌风页面，右侧统计页签：放铳时、放铳至。
local ReportMatchPageBase = require "UIView/ReportWeekly/ReportMatchPageBase"
local PieChartCmp = require "UIView/ReportWeekly/PieChartCmp"
local Config = require "UIView/ReportWeekly/ReportMatchDetailConfig"
local M                  = class(ReportMatchPageBase)

local TabKeys = {"weekly_report_rank_data_69","weekly_report_rank_data_70"}
local WhiteColor = Color.New(1,1,1,1)
local BlueColor = Color.New(79 / 255,147 / 255 ,194 / 255,1)
function M:Init()
    self.pieChartCmp1 = PieChartCmp.new(self.elemsBinder.pieChartGo1,self)
    self.pieChartCmp2 = PieChartCmp.new(self.elemsBinder.pieChartGo2,self)
    self:RegisterAnimatedChart(self.pieChartCmp1)
    self:RegisterAnimatedChart(self.pieChartCmp2)
    self.win_eles = self:InitItems(self.elemsBinder.items1)
    self.deal_eles = self:InitItems(self.elemsBinder.items2)
    self.tab_eles = {}
    self.cur_select_tab = 1
    for idx,go in ipairs(self.elemsBinder.tabs or {}) do
        self.tab_eles[idx] = CommonHelper.GetUIElemBinder(go)
    end
    self:RefreshTabs()
    self:UpdateLanguage()
end

function M:OnInitEvent()
    --保留基类的tipBtn事件，与页签一起在OnUnInitEvent中清理。
    self.super.OnInitEvent(self)
    for idx,go in ipairs(self.elemsBinder.tabs or {}) do
        UITools.AddSelfClickHandle(self,go,self.OnClickTab,idx)
    end
end

function M:OnClickTab(go,idx)
    self:SetTab(idx)
end

function M:SetTab(idx)
    if self.is_destroyed or not self.is_active or not self.parent.is_show or not self.tab_eles[idx] then
        return false
    end
    if self.cur_select_tab == idx then
        return true
    end
    local old_tab = self.cur_select_tab
    self.cur_select_tab = idx
    self:RefreshTabs()
    self:OnTabChanged(idx,old_tab)
    return true
end

function M:RefreshTabs()
    if self.is_destroyed then
        return
    end
    for idx,ele in ipairs(self.tab_eles) do
        ele.normal:SetActive(idx ~= self.cur_select_tab)
        ele.select:SetActive(idx == self.cur_select_tab)
        ele.name_txt.color = idx == self.cur_select_tab and WhiteColor or BlueColor
    end
end

function M:OnTabChanged(idx,old_tab)
    self:RefreshData()
end

function M:OnShow()
    self:RefreshTabs()
    self:RefreshData()
end

function M:RefreshData()
    local ele,data = self.elemsBinder,self:GetData()
    local style = data and data.style
    ele.infoTitle1.text = i18NStr.weekly_report_rank_data_64
    ele.infoTitle2.text = i18NStr.weekly_report_rank_data_68
    ele.totalTxt1.text = i18NStr.weekly_report_rank_data_73
    ele.totalTxt2.text = i18NStr.weekly_report_rank_data_74
    ele.totalVal1.text = data and string.format("%.0f",data.winCnt) or ""
    ele.totalVal2.text = data and string.format("%.0f",data.dealInCnt) or ""
    self:RefreshPie(self.pieChartCmp1,self.win_eles,Config.WinResults,style,"",Config.WinPercents,Config.StyleColors)
    local fields = self.cur_select_tab == 1 and Config.DealResults or Config.ReceiveResults
    local percents = self.cur_select_tab == 1 and Config.DealPercents or Config.ReceivePercents
    self:RefreshPie(self.pieChartCmp2,self.deal_eles,fields,style,"",percents,Config.StyleColors)
end

function M:OnClose()
    self.cur_select_tab = 1
    self:RefreshTabs()
end

function M:UpdateLanguage()
    for idx,ele in ipairs(self.tab_eles) do
        ele.name_txt.text = i18NStr[TabKeys[idx]]
    end
    self:RefreshData()
end

function M:OnDestroy()
    self.pieChartCmp1:Destroy();
    self.pieChartCmp2:Destroy()
    self.tab_eles = {}
end

return M
