--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/11/25
    Comment     : 上周活跃数据
]]
local ReportWeeklyPageBase = require "UIView/ReportWeekly/ReportWeeklyPageBase"
local PieChartCmp          = require "UIView/ReportWeekly/PieChartCmp"
local M                    = class(ReportWeeklyPageBase)

--图例颜色在图片中，Image.color为白色；扇区使用对应图片的底色。
--展示顺序与协议字段顺序不同，友人战排在智雀学院前面。
local Mode_Configs = {
    {id = "rank",count = "rankCompletedCnt",color = Color.New(241 / 255,189 / 255,64 / 255,1)},
    {id = "casual",count = "casualCompletedCnt",color = Color.New(140 / 255,216 / 255,67 / 255,1)},
    {id = "friend",count = "friendCompletedCnt",color = Color.New(172 / 255,147 / 255,255 / 255,1)},
    {id = "academy",count = "academyCompletedCnt",color = Color.New(57 / 255,191 / 255,235 / 255,1)},
    {id = "custom",count = "customCompletedCnt",color = Color.New(137 / 255,194 / 255,215 / 255,1)},
}

local Week_Keys = {"mon","tue","wed","thu","fri","sat","sun"}
local Empty_Chart_Color = Color.New(218 / 255,230 / 255,237 / 255,1)

function M:Init()
    local elemsBinder = self.elemsBinder
    self.day_eles = {}
    self.mode_eles = {}
    for idx,go in ipairs(elemsBinder.items1) do
        self.day_eles[idx] = CommonHelper.GetUIElemBinder(go)
    end
    for idx,go in ipairs(elemsBinder.items2) do
        self.mode_eles[idx] = CommonHelper.GetUIElemBinder(go)
    end
    self.pie_bg = elemsBinder.pieChartGo:GetComponent("Image")
    self.pie_bg_color = self.pie_bg.color
    self.pieChartCmp = PieChartCmp.new(elemsBinder.pieChartGo,self)
    self:RegisterAnimatedChart(self.pieChartCmp)
    self:RefreshData()
end

--使用模型中的同一份周报；翻页返回只刷新显示，不重新请求。
function M:RefreshData()
    if self.is_destroyed then
        return
    end
    local data = self.reportWeeklyModel:GetWeeklyReportData()
    local elemsBinder = self.elemsBinder
    local has_report = data ~= nil and data.hasReport
    local show_content = has_report and not data.noLogin
    elemsBinder.contentRoot:SetActive(show_content)
    elemsBinder.emptyNode:SetActive(has_report and data.noLogin)
    if not show_content then
        self.pieChartCmp:Clear()
        return
    end
    local lan = LocalizationUtil.GetLanguage()
    local activity = data.activity
    elemsBinder.title1.text = string.format(i18NStr.weekly_report_active_data_des_1,activity.signDays)
    --title1/subTitle与现有合并文案不对应，待确认组件或多语言配置后再接入。
    self:RefreshSignDays(data.weekStart,activity.signedDays)
    local chart_data = {}
    for idx,config in ipairs(Mode_Configs) do
        local ele = self.mode_eles[idx]
        local name = i18NStr["weekly_report_active_data_time_" .. idx]
        local font_size = lan == LanguageType.English and 22 or 30
        ele.name.text = name
        ele.value.text = string.format(i18NStr.weekly_report_active_data_chang,math.floor(activity.stats[config.count] + 0.5))
        chart_data[idx] = {id = config.id,name = name,value = activity.stats[config.count],color = config.color}
        ele.name.fontSize = font_size
    end
    self.pieChartCmp:SetData(chart_data)
    self.pie_bg.color = self.pieChartCmp:GetTotalValue() > 0 and self.pie_bg_color or Empty_Chart_Color
end

function M:RefreshSignDays(week_start,signed_days)
    --weekStart是yyyymmdd，逐日进行日历换算，不当作时间戳或按86400秒累加。
    local year = math.floor(week_start / 10000)
    local month = math.floor(week_start / 100) % 100
    local day = week_start % 100
    for idx,ele in ipairs(self.day_eles) do
        local timestamp = DateUtil.Time({year = year,month = month,day = day + idx - 1,hour = 12,min = 0,sec = 0})
        local date = DateUtil.Date("%m.%d",timestamp)
        local name = i18NStr["weekly_report_active_data_" .. Week_Keys[idx]]
        ele.time1.text = date
        ele.time2.text = date
        ele.name1.text = name
        ele.name2.text = name
        ele.normal:SetActive(not signed_days[idx])
        ele.select:SetActive(signed_days[idx])
    end
end

function M:GetTipContent(tip_key)
    return i18NStr.weekly_report_qipao_rule_des_2
end

function M:OnShow()
    self:RefreshData()
end

function M:OnDestroy()
    self.pieChartCmp:Destroy()
    self.pieChartCmp = nil
    self.pie_bg = nil
    self.pie_bg_color = nil
    self.day_eles = nil
    self.mode_eles = nil
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    elemsBinder.title2.text = i18NStr.weekly_report_active_data_time_title
    elemsBinder.emptyTxt.text = i18NStr.weekly_report_active_data_time_6
    self.pieChartCmp:SetEmptyTips(i18NStr.weekly_report_active_no_data)
    self:RefreshData()
end

return M
