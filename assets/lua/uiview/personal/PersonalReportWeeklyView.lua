--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/2/17 14:31:59
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local AchievementItem = require "UIView/Achievement/AchievementItem"
local SummaryConfig = require "UIView/ReportWeekly/ReportWeeklySummaryConfig"
local KeywordStyle = require "UIView/ReportWeekly/ReportWeeklyKeywordStyle"
local CoverConfig = require "UIView/Personal/PersonalReportWeeklyConfig"
local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    self.reportWeeklyModel = GameModules.ModelMgr:GetModel(EModelType.ReportWeeklyModel)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID() 
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.user_id = nil
    self.canvas_list = {}
    self.default_head_sprite = self.uiElemsBinder.head.sprite
end

function M:OnShow(userID, is_popup, player_count)
    self.user_id = userID
    self:RefreshData()
    if self.user_id == self.my_user_id then
        self.reportWeeklyModel:weeklyReport()
    end
end

function M:OnRefresh(userID, is_popup, player_count,anonymous_name)
    self:OnShow(userID, is_popup, player_count)
end

function M:RefreshData()
    local is_me = self.user_id == self.my_user_id
    local report = is_me and self.reportWeeklyModel:GetWeeklyReportData()
    self.has_report = report and report.hasReport or false
    local ele = self.uiElemsBinder
    --本人周报数据就绪后显示内容，正常与兜底周报使用相同规则。
    ele.notEmpty:SetActive(self.has_report)
    ele.emptyNode:SetActive(not self.has_report)
    for _,go in ipairs(ele.dataNodes) do
        go:SetActive(is_me)
    end
    ele.viewBtn:SetActive(is_me and self.has_report)
    local lan = LocalizationUtil.GetLanguage()
    local font_size = lan == LanguageType.English and 62 or 72
    local keyword = report and report.hasReport and SummaryConfig.Keyword[report.keyword]
    
    if  keyword and i18NStr[keyword.titleKey] and lan == LanguageType.English then
        if utf8.len(i18NStr[keyword.titleKey]) >= 15 then
            font_size = 42
        end
    end

    ele.keyWord.text = keyword and i18NStr[keyword.titleKey] or ""
    ele.keyWord.fontSize = font_size
    KeywordStyle.Apply(ele.keyWord,ele.keywordGradient,keyword)
    local expression = keyword and CoverConfig.CategoryExpressions[keyword.category]
    ele.head.sprite = expression and self.uiResLoaderCmptCache:LoadAtlasSpr("ReportWeeklyEnter",expression) or self.default_head_sprite
    ele.time.text = ""
    --无周报时也展示服务端返回的统计周，内容和已读仍按hasReport处理。
    if report and report.weekStart > 0 then
        local first_month,last_month = self.reportWeeklyModel:GetWeekDateRange("%m",true)
        local first_day,last_day = self.reportWeeklyModel:GetWeekDateRange("%d",true)
        ele.time.text = string.format(i18NStr.weekly_report_front_time,first_month,first_day,last_month,last_day)
    end
    if self.has_report and self:CanInteract() then
        self.reportWeeklyModel:weeklyReportMarkRead()
    end
end

function M:CanInteract()
    return self.IsShow and self.user_id == self.my_user_id and self.uiElemsBinder.go.activeInHierarchy
end

function M:OnWeeklyReport()
    if self.IsShow then
        self:RefreshData()
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.viewBtn, self.OnClickView)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTip)
    Event.AddSelfListener(self, NetEvt.weeklyReport, self.OnWeeklyReport)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
    UITools.RemoveSelfClickHandle(self)
end


function M:OnClose()
end

--界面销毁
function M:OnDestroy()
    self.default_head_sprite = nil
end

function M:OnClickView(go)
    if not self:CanInteract() or not self.has_report then
        return
    end
    local main = UIHelper.FindView(UIViewDef.ReportWeeklyMain)
    if main and main:IsShowed() then
        main:SetPage(1,false)
    end
    UIHelper.ShowView(UIViewDef.ReportWeeklyMain,{page_idx = 1})
end

function M:OnClickTip(go)
    if not self:CanInteract() then
        return
    end
    UIHelper.ShowView(UIViewDef.CommonPopupRegular,i18NStr.weekly_report_title,i18NStr[CoverConfig.TipKey])
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.keyWordTitle.text = i18NStr.weekly_report_keyword_title
    uiElemsBinder.viewTxt.text      = i18NStr.weekly_report_chakan_btn
    uiElemsBinder.emptyTxt.text     = i18NStr.weekly_report_new_player_no_data_des

    self:RefreshData()
end

return M
