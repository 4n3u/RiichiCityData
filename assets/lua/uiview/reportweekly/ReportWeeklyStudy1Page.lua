--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/11/25
    Comment     : 智雀学院，对战修行数据
]]
local ReportWeeklyPageBase = require "UIView/ReportWeekly/ReportWeeklyPageBase"
local NavCmp               = require "UIView/Club/NavCmp"
local PieChartCmp          = require "UIView/ReportWeekly/PieChartCmp"
local M                    = class(ReportWeeklyPageBase)

--按预制体图例顺序：牌效、练习场、对战、自主；颜色取自图例图片的底色。
local Mode_Configs = {
    {id = "effect",key = "weekly_report_zhique_title_5",count = "effectCompletedCnt",color = Color.New(241/255,189/255,64/255,1)},
    {id = "room",key = "weekly_report_zhique_title_3",count = "roomCompletedCnt",color = Color.New(140/255,216/255,67/255,1)},
    {id = "battle",key = "weekly_report_zhique_title_4",count = "battleCompletedCnt",color = Color.New(172/255,147/255,1,1)},
    {id = "solo",key = "weekly_report_zhique_title_2",count = "soloCompletedCnt",color = Color.New(57/255,191/255,235/255,1)},
}
local Battle_Modules = {0,2,3,6}
local Battle_Indices = {[0] = 1,[2] = 2,[3] = 3,[6] = 4}
local Rank_Icons = {"center_item_icon_first","center_item_icon_second","center_item_icon_third"}
local Praise_Keys = {"weekly_report_zhique_des_3","weekly_report_zhique_des_4","weekly_report_zhique_des_5","weekly_report_zhique_des_2"}
local Empty_Chart_Color = Color.New(218/255,230/255,237/255,1)

function M:Init()
    local ele = self.elemsBinder
    self.selected_module = 0
    self.item_eles,self.battle_eles = {},{}
    for idx,go in ipairs(ele.items1) do
        self.item_eles[idx] = CommonHelper.GetUIElemBinder(go)
    end
    for idx,go in ipairs(ele.items2) do
        self.battle_eles[idx] = CommonHelper.GetUIElemBinder(go)
    end
    self.modelNavCmp = NavCmp.new(ele.modelCmp,self.uiResLoaderCmptCache,self)
    self:RefreshNav()
    self.pieChartCmp = PieChartCmp.new(ele.pieChartGo,self)
    self:RegisterAnimatedChart(self.pieChartCmp)
    self.pie_bg = ele.pieChartGo:GetComponent("Image")
    self.pie_bg_color = self.pie_bg.color
    self:RefreshData()
end

function M:RefreshNav()
    local navs = {}
    for idx,module in ipairs(Battle_Modules) do
        navs[idx] = {name = i18NStr["weekly_report_zhique_data_" .. (12 + idx)],val = module}
    end
    self.modelNavCmp:SetNavs(navs,1,false)
    self.modelNavCmp:SetSelectByVal(self.selected_module,false)
    self.modelNavCmp:SetNavCallBack(self,self.OnNavModelCallBack)
    --NavCmp构造和SetNavs会注册点击；改由页面持有，统一限制预览页、关闭后的输入。
    UITools.RemoveSelfClickHandle(self.modelNavCmp)
    self:BindNavEvents()
end

function M:BindNavEvents()
    if not self.events_inited then
        return
    end
    UITools.AddSelfClickHandleSafe(self,self.elemsBinder.modelCmp,self.OnClickNav)
    for idx,go in ipairs(self.modelNavCmp.cache_gos) do
        UITools.AddSelfClickHandleSafe(self,go,self.OnClickNavItem,idx)
    end
end

function M:CanInteract()
    return not self.is_destroyed and self.has_data and self.is_selected and self.parent.is_show
end

function M:OnClickNav()
    if not self:CanInteract() then
        return
    end
    local nav = self.modelNavCmp
    if nav:IsExpand() then
        nav:Fold()
    else
        nav.isExpand = true
        nav.elemsBinder.expandBg:SetActive(true)
    end
end

function M:OnClickNavItem(go,idx)
    if not self:CanInteract() or not self.modelNavCmp:IsExpand() then
        return
    end
    self.modelNavCmp:OnClickNavItem(go,idx)
end

function M:OnNavModelCallBack(idx,module)
    if not self:CanInteract() then
        return
    end
    self.selected_module = module
    self:RefreshBattleData(self.reportWeeklyModel:GetAcademyReportData())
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
        ele.iconFire:SetActive(false)
        self.pieChartCmp:Clear()
        self.modelNavCmp:Fold()
        return
    end
    local lan = LocalizationUtil.GetLanguage()
    local stats,parts = data.stats,{}
    local praise = Praise_Keys[self.reportWeeklyModel:GetAcademyMostPlayedMode()]
    ele.contentTitle.text = string.format(i18NStr.weekly_report_zhique_des_1,data.signDays,data.totalSignDays)
        .. (praise and ("\n" .. i18NStr[praise]) or "")
    ele.iconFire:SetActive(praise ~= nil)
    for idx,config in ipairs(Mode_Configs) do
        local name = i18NStr[config.key]
        local font_size = lan == LanguageType.English and 18 or 28
        self.item_eles[idx].name.fontSize = font_size
        self.item_eles[idx].name.text = name
        self.item_eles[idx].value.text = string.format(i18NStr.weekly_report_active_data_chang,stats[config.count])
        parts[idx] = {id = config.id,name = name,value = stats[config.count],color = config.color}
    end
    self.pieChartCmp:SetData(parts)
    self.pie_bg.color = self.pieChartCmp:GetTotalValue() > 0 and self.pie_bg_color or Empty_Chart_Color
    self:RefreshRank(data)
    self:RefreshBattleData(data)
end

function M:RefreshRank(data)
    local ele,rank = self.elemsBinder,data.battleRank
    local icon = Rank_Icons[rank]
    ele.rankIcon.gameObject:SetActive(icon ~= nil)
    ele.rankNum.gameObject:SetActive(icon == nil)
    ele.rankNum.text = rank > 0 and (rank >= 1000 and "999+" or tostring(rank)) or i18NStr.RANK_UNRANKING
    --battleRank为0时，协议中的battlePoints没有意义，不展示为真实战力。
    ele.warVal.text = rank > 0 and tostring(data.battlePoints) or "--"
    if icon and (self.rank_icon_name ~= icon or FunctionUtil.IsNil(ele.rankIcon.sprite)) then
        local sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ReportWeeklyStudyP1",icon)
        ele.rankIcon.sprite = sprite
        self.rank_icon_name = not FunctionUtil.IsNil(sprite) and icon or nil
    end
end

function M:RefreshBattleData(data)
    --固定四行依次为全部、和牌、役种、点数；百分比已由服务端四舍五入。
    local item = data.battle[Battle_Indices[self.selected_module]]
    local battles = item and item.battleCnt or 0
    self.battle_eles[1].value.text = string.format("%d%%",item and item.winPct or 0)
    self.battle_eles[2].value.text = tostring(battles)
end

function M:OnInitEvent()
    self.events_inited = true
    self.modelNavCmp:SetNavCallBack(self,self.OnNavModelCallBack)
    self:BindNavEvents()
end

function M:OnUnInitEvent()
    self.events_inited = false
    self.modelNavCmp:StopDelayTimer()
    self.modelNavCmp:Fold()
    self.modelNavCmp:SetNavCallBack(nil,nil)
    self.super.OnUnInitEvent(self)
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

function M:OnHide()
    self.modelNavCmp:StopDelayTimer()
    self.modelNavCmp:Fold()
end

function M:OnClose()
    self.rank_icon_name = nil
    self.selected_module = 0
    self.modelNavCmp:SetSelectByVal(0,false)
end

function M:OnDestroy()
    UITools.RemoveSelfClickHandle(self.modelNavCmp)
    self.modelNavCmp:Destroy()
    for _,go in ipairs(self.modelNavCmp.cache_gos) do
        FunctionUtil.destroy(go)
    end
    self.modelNavCmp:SetNavCallBack(nil,nil)
    self.modelNavCmp = nil
    self.pieChartCmp:Destroy()
    self.pieChartCmp = nil
    self.pie_bg,self.pie_bg_color = nil,nil
    self.item_eles,self.battle_eles = nil,nil
end

function M:UpdateLanguage()
    local ele = self.elemsBinder
    ele.rankTxt.text = i18NStr.STAR_LIVE_RANK
    ele.warTxt.text = i18NStr.weekly_report_zhique_data_19
    ele.title2.text = i18NStr.weekly_report_zhique_title_4
    self.battle_eles[1].name.text = i18NStr.weekly_report_zhique_data_18
    self.battle_eles[2].name.text = i18NStr.weekly_report_zhique_data_17
    self.pieChartCmp:SetEmptyTips(i18NStr.weekly_report_active_no_data)
    self:RefreshNav()
    self:RefreshData()
end

return M
