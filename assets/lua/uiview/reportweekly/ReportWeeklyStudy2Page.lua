--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/11/25
    Comment     : 智雀学院，练习场数据
]]
local ReportWeeklyPageBase = require "UIView/ReportWeekly/ReportWeeklyPageBase"
local PieChartCmp          = require "UIView/ReportWeekly/PieChartCmp"
local M                    = class(ReportWeeklyPageBase)

--与当前图例顺序一致：牌效、练习场、对战、自主。
local Mode_Configs = {
    {id = "effect",key = "weekly_report_zhique_title_5",count = "effectCompletedCnt",color = Color.New(241/255,189/255,64/255,1)},
    {id = "room",key = "weekly_report_zhique_title_3",count = "roomCompletedCnt",color = Color.New(140/255,216/255,67/255,1)},
    {id = "battle",key = "weekly_report_zhique_title_4",count = "battleCompletedCnt",color = Color.New(172/255,147/255,1,1)},
    {id = "solo",key = "weekly_report_zhique_title_2",count = "soloCompletedCnt",color = Color.New(57/255,191/255,235/255,1)},
}
local Praise_Keys = {"weekly_report_zhique_des_3","weekly_report_zhique_des_4","weekly_report_zhique_des_5","weekly_report_zhique_des_2"}
local Difficulty_Masks = {1,2,4}
local Empty_Chart_Color = Color.New(218/255,230/255,237/255,1)

local function IsDifficultySelected(mask,value)
    return math.floor(mask / value) % 2 == 1
end

function M:Init()
    local ele = self.elemsBinder
    self.player_count,self.stage_mask = 4,7
    self.player_filter_changed = false
    self.item_eles,self.practice_eles,self.difficulty_eles = {},{},{}
    for idx,go in ipairs(ele.items1) do
        self.item_eles[idx] = CommonHelper.GetUIElemBinder(go)
    end
    for idx,go in ipairs(ele.items2) do
        self.practice_eles[idx] = CommonHelper.GetUIElemBinder(go)
    end
    for idx,go in ipairs(ele.difficultyTabs) do
        self.difficulty_eles[idx] = CommonHelper.GetUIElemBinder(go)
    end
    self.pieChartCmp = PieChartCmp.new(ele.pieChartGo,self)
    self:RegisterAnimatedChart(self.pieChartCmp)
    self.pie_bg = ele.pieChartGo:GetComponent("Image")
    self.pie_bg_color = self.pie_bg.color
    self:RefreshData()
end

function M:GetDefaultPlayerCount(practice)
    for _,player_count in ipairs({4,3}) do
        for _,item in ipairs(practice) do
            if item.playerCount == player_count and item.roomCnt > 0 then
                return player_count
            end
        end
    end
    return 4
end

function M:RefreshData()
    if self.is_destroyed then
        return
    end
    local data = self.reportWeeklyModel:GetAcademyReportData()
    local ele = self.elemsBinder
    self.has_data = data ~= nil and data.signDays > 0
    if self.has_data and not self.player_filter_changed then
        self.player_count = self:GetDefaultPlayerCount(data.practice)
    end
    self:RefreshFilterState()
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
    self:RefreshPracticeData(data)
end

function M:RefreshPracticeData(data)
    local count,average,win_pct = 0,0,0
    for _,item in ipairs(data.practice) do
        --七种组合均已由服务端聚合，精确取一行，不累加重叠组合或平均各难度的比率。
        if item.playerCount == self.player_count and item.stageMask == self.stage_mask then
            count,average,win_pct = item.roomCnt,item.avgRank,item.winPct
            break
        end
    end
    self.practice_eles[1].value.text = tostring(count)
    self.practice_eles[2].value.text = string.format("%.2f",average)
    self.practice_eles[3].value.text = string.format("%.2f%%",win_pct)
end

function M:RefreshFilterState()
    local ele = self.elemsBinder
    --按钮沿用切换目标的绑定，文字显示当前数据人数。
    ele.switch3Btn:SetActive(self.player_count == 4)
    ele.switch4Btn:SetActive(self.player_count == 3)
    ele.switch3Txt.text = i18NStr.RANK_4Players2
    ele.switch4Txt.text = i18NStr.RANK_3Players2
    for idx,item in ipairs(self.difficulty_eles) do
        item.select:SetActive(IsDifficultySelected(self.stage_mask,Difficulty_Masks[idx]))
    end
end

function M:CanInteract()
    return not self.is_destroyed and self.has_data and self.is_selected and self.parent.is_show
end

function M:OnClickSwitch(go,player_count)
    if not self:CanInteract() then
        return
    end
    self.player_filter_changed = true
    self.player_count = player_count
    self:RefreshFilterState()
    self:RefreshPracticeData(self.reportWeeklyModel:GetAcademyReportData())
end

function M:OnClickDifficulty(go,idx)
    if not self:CanInteract() then
        return
    end
    local value = Difficulty_Masks[idx]
    local selected = IsDifficultySelected(self.stage_mask,value)
    if selected and self.stage_mask == value then
        return
    end --至少保留一种难度。
    self.stage_mask = self.stage_mask + (selected and -value or value)
    self:RefreshFilterState()
    self:RefreshPracticeData(self.reportWeeklyModel:GetAcademyReportData())
end

function M:OnInitEvent()
    local ele = self.elemsBinder
    UITools.AddSelfClickHandle(self,ele.switch3Btn,self.OnClickSwitch,3)
    UITools.AddSelfClickHandle(self,ele.switch4Btn,self.OnClickSwitch,4)
    for idx,go in ipairs(ele.difficultyTabs) do
        UITools.AddSelfClickHandle(self,go,self.OnClickDifficulty,idx)
    end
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

function M:OnClose()
    self.player_count,self.stage_mask = 4,7
    self.player_filter_changed = false
    self:RefreshFilterState()
end

function M:OnDestroy()
    self.pieChartCmp:Destroy()
    self.pieChartCmp = nil
    self.pie_bg,self.pie_bg_color = nil,nil
    self.item_eles,self.practice_eles,self.difficulty_eles = nil,nil,nil
end

function M:UpdateLanguage()
    local ele = self.elemsBinder
    ele.title2.text = i18NStr.weekly_report_zhique_title_3
    for idx,item in ipairs(self.difficulty_eles) do
        item.name_txt.text = i18NStr["weekly_report_zhique_data_" .. (6 + idx)]
    end
    for idx,item in ipairs(self.practice_eles) do
        item.name.text = i18NStr["weekly_report_zhique_data_" .. (9 + idx)]
    end
    self.pieChartCmp:SetEmptyTips(i18NStr.weekly_report_active_no_data)
    self:RefreshData()
end

return M
