--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/11/25
    Comment     : 休闲场数据
]]
local ReportWeeklyPageBase = require "UIView/ReportWeekly/ReportWeeklyPageBase"
local LineChartCmp = require "UIView/ReportWeekly/LineChartCmp"
local PieChartCmp = require "UIView/ReportWeekly/PieChartCmp"
local M = class(ReportWeeklyPageBase)


--按线上模式顺序展示；legendIndex对应预制体原始图例，重排节点时保留各模式底图和颜色。
local Modes = {
    {id = "bleeding",legendIndex = 3,key = "weekly_report_casual_data_1",count = "bleedingRoomCnt",color = Color.New(57/255,191/255,235/255,1)},
    {id = "oneGame",legendIndex = 4,key = "weekly_report_casual_data_3",count = "oneGameRoomCnt",color = Color.New(241/255,189/255,64/255,1)},
    {id = "seventeen",legendIndex = 1,key = "weekly_report_casual_data_4",count = "seventeenRoomCnt",color = Color.New(172/255,147/255,1,1)},
    {id = "sixteen",legendIndex = 2,key = "weekly_report_casual_data_2",count = "sixteenRoomCnt",color = Color.New(247/255,137/255,195/255,1)},
    {id = "match",legendIndex = 5,key = "weekly_report_casual_data_5",count = "matchRoomCnt",color = Color.New(245/255,132/255,123/255,1)},
    {id = "flush",legendIndex = 6,key = "weekly_report_casual_data_6",count = "flushRoomCnt",color = Color.New(140/255,216/255,67/255,1)},
}
local Empty_Chart_Color = Color.New(218/255,230/255,237/255,1)

local function GetScore(value)
    value = tonumber(value)
    if value == nil or value ~= value or math.abs(value) == math.huge or value < 0 then
        return nil
    end
    return value
end

local function GetRankLevel(value)
    value = tonumber(value)
    if value == nil or value < 1 or value > 10 or value % 1 ~= 0 then
        return nil
    end
    return value
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.chart_binder = CommonHelper.GetUIElemBinder(self.elemsBinder.lineChartGo)
    self.lineChartCmp = LineChartCmp.new(self.elemsBinder.lineChartGo,self)
    self:RegisterAnimatedChart(self.lineChartCmp)
    self.pieChartCmp = PieChartCmp.new(elemsBinder.pieChartGo,self)
    self:RegisterAnimatedChart(self.pieChartCmp)
    self.pie_bg = elemsBinder.pieChartGo:GetComponent("Image")
    self.pie_bg_color = self.pie_bg.color
    self.rank_bounds = {}
    self.item_eles = {}
    for idx,mode in ipairs(Modes) do
        local go = elemsBinder.items1[mode.legendIndex]
        go:GetComponent("RectTransform"):SetSiblingIndex(idx - 1)
        self.item_eles[idx] = CommonHelper.GetUIElemBinder(go)
    end
    self:RefreshData()
end

function M:RefreshData()
    if self.is_destroyed then
        return
    end
    local data = self.reportWeeklyModel:GetCasualReportData()
    local ele = self.elemsBinder
    self.has_data = self.reportWeeklyModel:HasCasualReportData()
    ele.contentRoot:SetActive(self.has_data)
    ele.empty:SetActive(not self.has_data)
    if not self.has_data then
        self.pieChartCmp:Clear()
        self:SetLineChartData(nil,"","")
        return
    end
    local lan = LocalizationUtil.GetLanguage()
    local stats,parts = data.stats,{}
    for idx,mode in ipairs(Modes) do
        local name = i18NStr[mode.key]
        local font_size = lan == LanguageType.English and 20 or 24
        self.item_eles[idx].name.text = name
        self.item_eles[idx].name.fontSize = font_size
        self.item_eles[idx].value.text = string.format(i18NStr.weekly_report_active_data_chang,math.floor(stats[mode.count] + 0.5))
        parts[idx] = {id = mode.id,name = name,value = stats[mode.count],color = mode.color}
    end
    self.pieChartCmp:SetData(parts)
    self.pie_bg.color = self.pieChartCmp:GetTotalValue() > 0 and self.pie_bg_color or Empty_Chart_Color
    self:RefreshIncome(stats)
    --协议按周一至周日返回日末快照，段位上下限从七天段位取，不依赖分数的极值位置。
    local values,bounds = {},{}

    log("the data.ptCurve is %s",TableUtil.ToString(data.ptCurve))
    for idx,day in ipairs(data.ptCurve) do
        values[idx] = {score = day.totalPt,rankLevel = day.totalLevel}
        bounds.lowLevel = bounds.lowLevel and math.min(bounds.lowLevel,day.totalLevel) or day.totalLevel
        bounds.topLevel = bounds.topLevel and math.max(bounds.topLevel,day.totalLevel) or day.totalLevel
    end
    local start_date,end_date = self.reportWeeklyModel:GetWeekDateRange()
    self:SetLineChartData(values,start_date,end_date,bounds)
end

function M:RefreshIncome(stats)
    local ele = self.elemsBinder
    local has_income = stats.couponIncome > 0 or stats.coinIncome > 0
    ele.incomeRoot:SetActive(has_income)
    ele.emptyTxt2.gameObject:SetActive(not has_income)
    --只要一项为正，两项均展示真实结算值，包括0和负数。
    ele.currency1.text = string.format(i18NStr.weekly_report_casual_data_7,math.floor(stats.couponIncome + 0.5))
    ele.currency2.text = string.format(i18NStr.weekly_report_casual_data_8,math.floor(stats.coinIncome + 0.5))
    local name = has_income and "center_item2_image_data" or "center_item2_image_nodata"
    if self.income_icon_name ~= name or FunctionUtil.IsNil(ele.dirIcon.sprite) then
        local sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ReportWeeklyXiuXian",name)
        ele.dirIcon.sprite = sprite
        self.income_icon_name = not FunctionUtil.IsNil(sprite) and name or nil
    end
end

--datas按周一到周日排列：{score = 当日休闲场段位分,rankLevel = 当日休闲场段位(1~10)}。
--start_date/end_date为已格式化的显示文本，不推算日期，也不使用客户端当前时间。
function M:SetLineChartData(datas,start_date,end_date,rank_bounds)
    if self.is_destroyed or (datas ~= nil and type(datas) ~= "table") then
        return false
    end
    if start_date ~= nil and type(start_date) ~= "string" then
        return false
    end
    if end_date ~= nil and type(end_date) ~= "string" then
        return false
    end
    local values,bounds = {},{}
    if datas ~= nil and next(datas) ~= nil then
        for idx = 1,7 do
            local data = datas[idx]
            if data ~= nil and type(data) ~= "table" then
                return false
            end
            data = data or {}
            local score,level = GetScore(data.score),GetRankLevel(data.rankLevel)
            values[idx] = {pt = score}
            if score ~= nil then
                if bounds.minScore == nil or score < bounds.minScore then
                    bounds.minScore,bounds.lowLevel = score,level
                end
                if bounds.maxScore == nil or score > bounds.maxScore then
                    bounds.maxScore,bounds.topLevel = score,level
                end
            end
        end
    end
    if rank_bounds and bounds.minScore ~= nil then
        bounds.lowLevel = GetRankLevel(rank_bounds.lowLevel)
        bounds.topLevel = GetRankLevel(rank_bounds.topLevel)
    end
    start_date = start_date or self.start_date or ""
    end_date = end_date or self.end_date or ""
    if not self.lineChartCmp:SetData(values,{startDate = start_date,endDate = end_date,
        minValue = bounds.minScore or 0,maxValue = bounds.maxScore or 0}) then
        return false
    end
    self.start_date,self.end_date = start_date,end_date
    self.rank_bounds = bounds
    self:RefreshRankBounds()
    return true
end

function M:UpdateRankBound(txt,img,level,cache_key)
    txt.gameObject:SetActive(level ~= nil)
    img.gameObject:SetActive(level ~= nil)
    txt.text = level and i18NStr["weekly_report_casual_rank_" .. level] or ""
    img.raycastTarget = false
    if self[cache_key] ~= level or (level and FunctionUtil.IsNil(img.sprite)) then
        img.sprite = level and self.uiResLoaderCmptCache:LoadSprite("Icon/LeisureRankedIcon","ranked_" .. level) or nil
        self[cache_key] = level
    end
end

function M:RefreshRankBounds()
    local ele = self.chart_binder
    self:UpdateRankBound(ele.lowY,ele.lowIcon,self.rank_bounds.lowLevel,"low_rank_level")
    self:UpdateRankBound(ele.topY,ele.topIcon,self.rank_bounds.topLevel,"top_rank_level")
end

function M:OnClickTipBtn(go,tip_key)
    if not self.has_data then
        return
    end
    self.super.OnClickTipBtn(self,go,tip_key)
end

function M:GetTipContent(tip_key)
    return i18NStr.weekly_report_qipao_rule_des_15
end

function M:OnShow()
    self:RefreshData()
end

function M:OnHide()
end

function M:OnClose()
    self.low_rank_level = nil
    self.top_rank_level = nil
    self.income_icon_name = nil
end

function M:OnDestroy()
    self.lineChartCmp:Destroy()
    self.pieChartCmp:Destroy()
    self.lineChartCmp = nil
    self.chart_binder = nil
    self.rank_bounds = nil
    self.pieChartCmp = nil
    self.pie_bg = nil
    self.pie_bg_color = nil
    self.item_eles = nil
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    elemsBinder.title2.text = i18NStr.weekly_report_casual_des_2
    elemsBinder.emptyTxt2.text = i18NStr.weekly_report_casual_des_3
    self.pieChartCmp:SetEmptyTips(i18NStr.weekly_report_active_no_data)
    self:RefreshData()
end

return M
