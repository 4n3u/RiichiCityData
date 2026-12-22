--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/12/08
    Comment     : 16张段位战周报详情，固定展示收支和更多两个页签。
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local ReportShouZhiPage = require "UIView/ReportWeekly/ReportShouZhiPage"
local ReportTaiMorePage = require "UIView/ReportWeekly/ReportTaiMorePage"
local Config = require "UIView/ReportWeekly/ReportTaiDetailConfig"
local M = class(UIViewBase)
local WhiteColor = Color.New(1,1,1,1)
local BlueColor = Color.New(28 / 255,56 / 255,117 / 255,1)

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.reportWeeklyModel = GameModules.ModelMgr:GetModel(EModelType.ReportWeeklyModel)
    self.select_player = 16
    self.cur_select_tab = 0
    self.is_show,self.is_destroyed = false,false
    local ele = self.uiElemsBinder
    self.page_list = {
        ReportShouZhiPage.new(ele.shouZhi,self.uiResLoaderCmptCache,self),
        ReportTaiMorePage.new(ele.more,self.uiResLoaderCmptCache,self),
    }
    self.tab_eles = {}
    for idx,go in ipairs(ele.tabs) do
        self.tab_eles[idx] = CommonHelper.GetUIElemBinder(go)
        self.tab_eles[idx].select:SetActive(false)
    end
    self:RefreshData()
end

function M:OnShow()
    self.is_show = true
    self:RefreshData()
    self:SetTab(1)
    if not self.reportWeeklyModel:GetWeeklyReportData() then
        self.reportWeeklyModel:weeklyReport()
    end
end

function M:OnRefresh()
    self:OnShow()
end

function M:OnWeeklyReport()
    if self.is_show then
        self:RefreshData()
    end
end

function M:RefreshData()
    local model,ele = self.reportWeeklyModel,self.uiElemsBinder
    local report = model:GetWeeklyReportData()
    local mode = model:GetRankModeData(16)
    self.has_data = mode ~= nil and mode.panel.roomCnt > 0 and model:GetMatchDetailData(16) ~= nil
    ele.contentRoot:SetActive(self.has_data)
    ele.emptyNode:SetActive(not self.has_data)
    ele.emptyTxt.text = report and report.updating and model:GetUpdatingText() or
        (report and report.hasReport and i18NStr.weekly_report_rank_des_6 or "")
    for idx,page in ipairs(self.page_list) do
        page:RefreshData()
        page:SetActive(self.has_data and self.cur_select_tab == idx)
    end
end

function M:SetTab(idx)
    if not self.is_show or self.is_destroyed or not self.page_list[idx] then
        return false
    end
    if self.cur_select_tab == idx then
        return true
    end
    for page_idx,page in ipairs(self.page_list) do
        if page_idx ~= idx then
            page:SetActive(false)
        end
    end
    self.cur_select_tab = idx
    for tab_idx,ele in ipairs(self.tab_eles) do
        ele.select:SetActive(tab_idx == idx)
        ele.name_txt.color = tab_idx == idx and BlueColor or WhiteColor
    end
    self.page_list[idx]:SetActive(self.has_data)
    return true
end

function M:OnClickTab(go,idx)
    self:SetTab(idx)
end

function M:OnInitEvent()
    local ele = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,ele.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,ele.mask,self.OnClickClose)
    for idx,go in ipairs(ele.tabs) do
        UITools.AddSelfClickHandle(self,go,self.OnClickTab,idx)
    end
    for _,page in ipairs(self.page_list) do
        page:OnInitEvent()
    end
    Event.AddSelfListener(self,NetEvt.weeklyReport,self.OnWeeklyReport)
end

function M:OnUnInitEvent()
    UITools.RemoveSelfClickHandle(self)
    Event.RemoveSelfListener(self)
    for _,page in ipairs(self.page_list) do
        page:OnUnInitEvent()
    end
end

function M:OnClickClose()
    if not self.is_show or self.is_destroyed then
        return
    end
    self.is_show = false
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClose()
    self.is_show = false
    self.cur_select_tab = 0
    for _,page in ipairs(self.page_list) do
        page:Close()
    end
    for _,ele in ipairs(self.tab_eles) do
        ele.select:SetActive(false)
    end
end

function M:OnDestroy()
    self.is_destroyed = true
    self.is_show = false
    for _,page in ipairs(self.page_list) do
        page:Destroy()
    end
    self.page_list,self.tab_eles = nil,nil
    self.reportWeeklyModel = nil
end

function M:UpdateLanguage()
    if self.is_destroyed then
        return
    end
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.title.text = i18NStr[Config.TitleKey]
    for idx,ele in ipairs(self.tab_eles) do
        ele.name_txt.text = i18NStr[Config.TabKeys[idx]]
    end
    for _,page in ipairs(self.page_list) do
        page:UpdateLanguage()
    end
    self:RefreshData()
end

return M
