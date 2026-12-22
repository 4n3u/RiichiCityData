--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/11/25
    Comment     : 段位战信息2
]]
local ReportWeeklyPageBase = require "UIView/ReportWeekly/ReportWeeklyPageBase"
local LineChartCmp = require "UIView/ReportWeekly/LineChartCmp"
local M = class(ReportWeeklyPageBase)

function M:Init()
    self.lineChartCmp = LineChartCmp.new(self.elemsBinder.lineChartGo,self)
    self:RegisterAnimatedChart(self.lineChartCmp)
    self.bubble_rtf = self.elemsBinder.bubbleNode:GetComponent("RectTransform")
    self.elemsBinder.bubbleNode:SetActive(false)
    self.mode = 4
    self.rank_sprites = {}
    self.lineChartCmp:SetHoverEnabled(not csharp.Application.isMobilePlatform)
    self:RefreshData()
end

function M:OnBeforeModeChange(mode)
    self.keep_chart_pose = self.is_selected and mode ~= self.mode
end

function M:SetMode(mode)
    if self.is_destroyed or (mode ~= 4 and mode ~= 3 and mode ~= 16) then
        return false
    end
    self.mode = mode
    self:RefreshData()
    self.keep_chart_pose = nil
    return true
end

function M:GetWeekDates(week_start)
    local dates = {}
    local year = math.floor(week_start / 10000)
    local month = math.floor(week_start / 100) % 100
    local day = week_start % 100
    for idx = 1,7 do
        local time = DateUtil.Time({year = year,month = month,day = day + idx - 1,hour = 12,min = 0,sec = 0})
        dates[idx] = DateUtil.Date("%m.%d",time)
    end
    return dates
end

function M:GetRankIcon(level)
    local key = self.mode .. ":" .. level
    local sprite = self.rank_sprites[key]
    if FunctionUtil.IsNil(sprite) then
        sprite = self.uiResLoaderCmptCache:LoadRankedIcon(level,self.mode == 3 and 3 or 4,self.mode == 16)
        self.rank_sprites[key] = sprite
    end
    return sprite
end

function M:RefreshData()
    if self.is_destroyed then
        return
    end
    local ele = self.elemsBinder
    local data = self.reportWeeklyModel:GetRankModeData(self.mode)
    self.has_data = data ~= nil and data.panel.roomCnt > 0
    ele.contentRoot:SetActive(self.has_data)
    ele.empty:SetActive(not self.has_data)
    local empty_key = self.mode == 4 and 4 or self.mode == 3 and 5 or 6
    ele.content1.text = i18NStr["weekly_report_rank_des_" .. empty_key]
    ele.content2.text = ""
    self.curve_values = nil
    self.lineChartCmp:SetInteractable(false)
    ele.bubbleNode:SetActive(false)
    if not self.has_data then
        self.lineChartCmp:Clear()
        return
    end
    self:RefreshHeadline(data)
    local dates = self:GetWeekDates(self.reportWeeklyModel:GetWeeklyReportData().weekStart)
    local values = {}
    local previous_level = data.panel.firstStageLevel or 0
    for idx = 1,7 do
        --协议按周一至周日返回，日期只从报告周生成。
        local day = data.curve[idx]
        local point = {date = dates[idx]}
        if day then
            point.matchCount = day.roomCnt
            point.ptChange = day.ptChange
            --直接使用当日变化，0pt与气泡数值统一落在0PT线上。
            point.pt = day.ptChange
            local level = day.lastStageLevel
            --天下一番只升降星时，段位变化次数可能为0，仍展示变化后的星级。
            local stars_changed = previous_level >= 21 and level >= 21 and level ~= previous_level
            if level > 0 and (day.stageChangeCnt > 0 or stars_changed) then
                point.rankIcon = self:GetRankIcon(level)
                if level >= 21 then
                    point.rankStars = level - 21
                end
            end
            if level > 0 then
                previous_level = level
            end
        end
        values[idx] = point
    end
    self.curve_values = values
    self.lineChartCmp:SetData(values,{startDate = dates[1],endDate = dates[7]})
    self.lineChartCmp:SetInteractable(self.is_selected and self.parent.is_show)
end

function M:RefreshHeadline(data)
    local ele,panel = self.elemsBinder,data.panel
    local text
    if (data.headlineType == 1 or data.headlineType == 2) and panel.rankPeerState == 0 then
        local percent = string.format("%d%%",panel.surpassPct)
        if panel.firstStageLevel >= 21 and panel.lastStageLevel > panel.firstStageLevel then
            text = string.format(i18NStr.weekly_report_rank_2_des_1_1,panel.ptChange,
                panel.firstStageLevel - 21,panel.lastStageLevel - 21,percent)
        elseif data.headlineType == 1 then
            local first = i18NStr["STAGE_NAME_" .. math.min(panel.firstStageLevel,21)]
            local last = i18NStr["STAGE_NAME_" .. math.min(panel.lastStageLevel,21)]
            if first and last then
                text = string.format(i18NStr.weekly_report_rank_2_des_1,panel.ptChange,first,last,percent)
            end
        elseif data.headlineType == 2 then
            text = string.format(i18NStr.weekly_report_rank_2_des_2,panel.ptChange,percent)
        end
    elseif data.headlineType == 3 or data.headlineType == 5 then
        text = string.format(i18NStr.weekly_report_rank_2_des_3,panel.roomCnt,panel.ptChange)
    elseif data.headlineType == 4 then
        text = string.format(i18NStr.weekly_report_rank_2_des_4,panel.roomCnt)
    end
    --缺少升段名称或有效同段位比较组时，复用场数与PT文案。
    if not text and (data.headlineType == 1 or data.headlineType == 2) then
        text = string.format(i18NStr.weekly_report_rank_2_des_3,panel.roomCnt,panel.ptChange)
    end
    ele.contentTitle.text = text or ""
    ele.contentTitle.gameObject:SetActive(text ~= nil)
    local keys = {"weekly_report_rank_2_des_5","weekly_report_rank_2_des_6","weekly_report_rank_2_des_7"}
    local key = keys[data.motivation]
    ele.tag:SetActive(key ~= nil)
    ele.tagTitle.text = key and i18NStr[key] or ""
end

--保留调试入口：datas按周一到周日排列，pt为最终绘图值；正式展示由RefreshData读取报告周。
function M:SetLineChartData(datas,week_start_time)
    if self.is_destroyed or (datas ~= nil and type(datas) ~= "table") then
        return false
    end
    if week_start_time ~= nil and (type(week_start_time) ~= "number" or
        week_start_time ~= week_start_time or math.abs(week_start_time) == math.huge) then
        return false
    end
    local values = {}
    if datas ~= nil and next(datas) ~= nil then
        local date = DateUtil.Date("*t",week_start_time or CommonHelper.GetCurrSrvTime())
        local monday = date.day - (date.wday + 5) % 7 - (week_start_time == nil and 7 or 0)
        for idx = 1,7 do
            local data = datas[idx]
            if data ~= nil and type(data) ~= "table" then
                return false
            end
            data = data or {}
            local timestamp = DateUtil.Time({year = date.year,month = date.month,day = monday + idx - 1,hour = 12})
            values[idx] = {date = DateUtil.Date("%m.%d",timestamp),pt = data.pt,
                matchCount = data.matchCount,rankIcon = data.rankIcon}
        end
    end
    if not self.lineChartCmp:SetData(values) then
        return false
    end
    self.curve_values = nil
    self.elemsBinder.bubbleNode:SetActive(false)
    return true
end

function M:OnInitEvent()
    self.lineChartCmp:SetPointClickCallBack(self,self.OnClickLinePoint)
    self.elemsBinder.maskEv.onPointEvent = function()
        if not self.is_destroyed and self.is_selected then
            self.lineChartCmp:SetSelected(0,true)
        end
    end
end

function M:OnUnInitEvent()
    self.lineChartCmp:SetInteractable(false)
    self.lineChartCmp:SetPointClickCallBack(nil,nil)
    self.elemsBinder.maskEv.onPointEvent = nil
    self.super.OnUnInitEvent(self)
end

function M:OnClickLinePoint(idx,data,point_rtf)
    local ele = self.elemsBinder
    if self.is_destroyed then
        return
    end
    local visible = self.is_selected and self.parent.is_show and idx > 0 and data ~= nil and point_rtf ~= nil
    ele.bubbleNode:SetActive(visible)
    if not visible then
        return
    end
    ele.day.text = data.date
    local point = self.curve_values and self.curve_values[idx] or data
    local pt = point.ptChange or point.pt
    ele.ptAdd.text = pt > 0 and string.format("+%g PT",pt) or string.format("%g PT",pt)
    ele.times.text = point.matchCount and string.format(i18NStr.weekly_report_rank_2_des_8,point.matchCount) or ""
    self.bubble_rtf.position = point_rtf.position
    local pos = self.bubble_rtf.anchoredPosition
    self.bubble_rtf.anchoredPosition = Vector2.New(pos.x,pos.y - 12)
    self.bubble_rtf:SetAsLastSibling()
end

function M:OnShow()
    self:RefreshData()
end

function M:OnHide()
    self.lineChartCmp:SetInteractable(false)
    self.elemsBinder.bubbleNode:SetActive(false)
end

function M:OnClose()
    self:OnHide()
    self.keep_chart_pose = nil
    self.rank_sprites = {}
end

function M:OnDestroy()
    self.lineChartCmp:Destroy()
    self.lineChartCmp = nil
    self.bubble_rtf = nil
    self.rank_sprites = nil
    self.curve_values = nil
end

function M:UpdateLanguage()
    self:RefreshData()
end

return M
