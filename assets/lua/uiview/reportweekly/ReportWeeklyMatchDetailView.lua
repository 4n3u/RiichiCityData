--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/8/24 16:25:47
    Comment     : 
]]
local UIViewBase        = require "Modules/UIView/UIViewBase"
local ReportXueTongPage = require "UIView/ReportWeekly/ReportXueTongPage"
local ReportShouZhiPage = require "UIView/ReportWeekly/ReportShouZhiPage"
local ReportLizhiPage   = require "UIView/ReportWeekly/ReportLizhiPage"
local ReportWindPage    = require "UIView/ReportWeekly/ReportWindPage"
local M                 = class(UIViewBase)

local PageType = {XueTong = 1,ShouZhi = 2,Lizhi = 3,Wind = 4}
local WhiteColor = Color.New(1,1,1,1)
local BlueColor = Color.New(28 / 255,56 / 255 ,117 / 255,1)
function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.reportWeeklyModel = GameModules.ModelMgr:GetModel(EModelType.ReportWeeklyModel)
    self.tab_eles = {}
    self.cur_select_tab = 0
    self.is_show = false
    self.is_destroyed = false
    self.select_player = 4
    self.page_list = {
        ReportXueTongPage.new(uiElemsBinder.xueTong,self.uiResLoaderCmptCache,self),
        ReportShouZhiPage.new(uiElemsBinder.shouZhi,self.uiResLoaderCmptCache,self),
        ReportLizhiPage.new(uiElemsBinder.lizhi,self.uiResLoaderCmptCache,self),
        ReportWindPage.new(uiElemsBinder.wind,self.uiResLoaderCmptCache,self),
    }
    for idx,go in ipairs(uiElemsBinder.tabs) do
        local ele = CommonHelper.GetUIElemBinder(go)
        self.tab_eles[idx] = ele
        ele.select:SetActive(false)
    end
    self:SetPlayerCount(self.select_player)
end

function M:OnShow(player_count)
    self.is_show = true
    if player_count ~= 3 and player_count ~= 4 then
        local four = self.reportWeeklyModel:GetRankModeData(4)
        local three = self.reportWeeklyModel:GetRankModeData(3)
        player_count = four and four.panel.roomCnt > 0 and 4 or three and three.panel.roomCnt > 0 and 3 or 4
    end
    self:SetPlayerCount(player_count)
    self:SetTab(PageType.XueTong)
    if not self.reportWeeklyModel:GetWeeklyReportData() then
        self.reportWeeklyModel:weeklyReport()
    end
end

function M:OnRefresh(player_count)
    self:OnShow(player_count)
end

function M:OnWeeklyReport()
    if self.is_show then
        self:RefreshData()
    end
end

function M:RefreshData()
    local model,ele = self.reportWeeklyModel,self.uiElemsBinder
    local report = model:GetWeeklyReportData()
    local mode = model:GetRankModeData(self.select_player)
    self.has_data = mode ~= nil and mode.panel.roomCnt > 0 and model:GetMatchDetailData(self.select_player) ~= nil
    ele.contentRoot:SetActive(self.has_data)
    ele.emptyNode:SetActive(not self.has_data)
    --等待回包时不显示文字，实际没有对应模式对局时保留正式提示。
    ele.emptyTxt.text = report and report.updating and model:GetUpdatingText() or
        (report and report.hasReport and i18NStr[self.select_player == 3 and "weekly_report_rank_des_5" or "weekly_report_rank_des_4"] or "")
    for idx,page in ipairs(self.page_list) do
        page:RefreshData()
        page:SetActive(self.has_data and self.cur_select_tab == idx)
    end
end

--保留图表测试入口，图表及数据展示由XueTong页面独立管理。
function M:SetBarChartData(datas)
    local page = self.page_list[PageType.XueTong]
    if page then
        return page:SetBarChartData(datas)
    end
    return false
end

function M:SetTab(idx)
    if not self.is_show or self.is_destroyed or not self.page_list[idx] then
        return false
    end
    if self.cur_select_tab == idx then
        return true
    end
    --先隐藏旧页面，再显示新页面，避免显示回调执行时两个页面同时处于活动状态。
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

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.switchBtn, self.OnClickSwitch)
    for idx,go in ipairs(uiElemsBinder.tabs) do
        UITools.AddSelfClickHandle(self, go, self.OnClickTab,idx)
    end
    for _,page in ipairs(self.page_list) do
        page:OnInitEvent()
    end
    Event.AddSelfListener(self,NetEvt.weeklyReport,self.OnWeeklyReport)
end

--取消订阅时间
function M:OnUnInitEvent()
    UITools.RemoveSelfClickHandle(self)
    Event.RemoveSelfListener(self)
    for _,page in ipairs(self.page_list) do
        page:OnUnInitEvent()
    end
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

--界面销毁
function M:OnDestroy()
    self.is_destroyed = true
    self.is_show = false
    self.cur_select_tab = 0
    for _,page in ipairs(self.page_list) do
        page:Destroy()
    end
    self.page_list = {}
    self.tab_eles = {}
    self.reportWeeklyModel = nil
end

function M:OnClickClose()
    if not self.is_show or self.is_destroyed then
        return
    end
    self.is_show = false
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickSwitch()
    if not self.is_show or self.is_destroyed then
        return false
    end
    return self:SetPlayerCount(self.select_player == 4 and 3 or 4)
end

--切换人数时保留当前Tab，隐藏页面也同步状态，后续切入时即可使用最新人数。
function M:SetPlayerCount(player_count)
    if self.is_destroyed or (player_count ~= 3 and player_count ~= 4) then
        return false
    end
    self.select_player = player_count
    self:RefreshSwitchText()
    for _,page in ipairs(self.page_list) do
        page:SetPlayerCount(player_count)
    end
    self:RefreshData()
    return true
end

--按钮展示当前数据人数，点击后切换到另一种人数。
function M:RefreshSwitchText()
    if self.is_destroyed then
        return
    end

    local spr_name =  self.select_player == 4 and "center_item_fourbutton_icon" or "center_item_threebutton_icon"
    self.uiElemsBinder.icon_change.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ReportWeeklyStudyP3",spr_name)
    self.uiElemsBinder.switchTxt.text = self.select_player == 4
        and i18NStr.RANK_4Players2 or i18NStr.RANK_3Players2

end

function M:UpdateLanguage()
    if self.is_destroyed then
        return
    end
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.title.text = i18NStr.weekly_report_rank_data_16
    for idx,ele in ipairs(self.tab_eles) do
        ele.name_txt.text = i18NStr["weekly_report_rank_tab_" .. (idx + 3)]
    end
    self:RefreshSwitchText()
    for _,page in ipairs(self.page_list) do
        page:UpdateLanguage()
    end
    self:RefreshData()
end

return M

