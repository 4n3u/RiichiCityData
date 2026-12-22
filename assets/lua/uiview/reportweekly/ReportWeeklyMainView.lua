--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/11/25
    Comment     : 周报容器，管理周报请求、分组、翻页及子页面生命周期。
]]
local UIViewBase           = require "Modules/UIView/UIViewBase"
local ReportWeeklyPageBase = require "UIView/ReportWeekly/ReportWeeklyPageBase"
local PageViewCmp          = require "UIView/ReportWeekly/PageViewCmp"
local M                    = class(UIViewBase)
local Rank_Modes = {4,3,16}
local Academy_Pages = {
    [0] = "ReportWeeklyStudy1",
    [1] = "ReportWeeklyStudy2",
    [2] = "ReportWeeklyStudy1",
    [3] = "ReportWeeklyStudy3",
    [4] = "ReportWeeklyStudy4",
}

local function IsAcademyPage(page_id)
    return page_id == "ReportWeeklyStudy1" or page_id == "ReportWeeklyStudy2" or
        page_id == "ReportWeeklyStudy3" or page_id == "ReportWeeklyStudy4"
end

--按节点名挂载独立子页面脚本，空占位页使用通用基类。
local PageScripts = {
    ReportWeeklyActive       = "UIView/ReportWeekly/ReportWeeklyActivePage",
    ReportWeeklyMatch1       = "UIView/ReportWeekly/ReportWeeklyMatch1Page",
    ReportWeeklyMatch2       = "UIView/ReportWeekly/ReportWeeklyMatch2Page",
    ReportWeeklyRelaxed      = "UIView/ReportWeekly/ReportWeeklyRelaxedPage",
    ReportWeeklyStudy1       = "UIView/ReportWeekly/ReportWeeklyStudy1Page",
    ReportWeeklyStudy2       = "UIView/ReportWeekly/ReportWeeklyStudy2Page",
    ReportWeeklyStudy3       = "UIView/ReportWeekly/ReportWeeklyStudy3Page",
    ReportWeeklyStudy4       = "UIView/ReportWeekly/ReportWeeklyStudy4Page",
    ReportWeeklyHighLight    = "UIView/ReportWeekly/ReportWeeklyHighLightPage",
    ReportWeeklyMassacre     = "UIView/ReportWeekly/ReportWeeklyMassacrePage",
    ReportWeeklyCultivate1   = "UIView/ReportWeekly/ReportWeeklyCultivate1Page",
    ReportWeeklyCultivate2   = "UIView/ReportWeekly/ReportWeeklyCultivate2Page",
    ReportWeeklyFriendly     = "UIView/ReportWeekly/ReportWeeklyFriendlyPage",
    ReportWeeklyServer       = "UIView/ReportWeekly/ReportWeeklyServerPage",
    ReportWeeklyFunnyStory   = "UIView/ReportWeekly/ReportWeeklyFunnyStoryPage",
    ReportWeeklySummary      = "UIView/ReportWeekly/ReportWeeklySummaryPage",
}

--页序以本表为准；go对应pages中节点的名称，name显示到公共WinTitle，icon为titleBg的图集名/图片名。
local PageContents = {
    [1] = {

        go = "ReportWeeklyActive",
        remark = "上周活跃数据",
        icon = "ReportWeeklyActive/center_plate_title_big_duanweizhan",
        name = "活跃数据",
        name_key = "weekly_report_active_data_title",
    },
    [2] = {

        go = "ReportWeeklyMatch1",
        remark = "段位战信息1",
        icon = "ReportWeeklyMain/center_plate_title_big_duanweizhan",
        name = "段位战",
        name_key = "weekly_report_rank_title_1",
    },
    [3] = {

        go = "ReportWeeklyMatch2",
        remark = "段位战信息2",
        icon = "ReportWeeklyMain/center_plate_title_big_duanweizhan",
        name = "段位战",
        name_key = "weekly_report_rank_title_1",
    },
    [4] = {

        go = "ReportWeeklyRelaxed",
        remark = "休闲场数据",
        icon = "ReportWeeklyXiuXian/center_plate_title_big_xiuxianchang",
        name = "休闲场",
        name_key = "weekly_report_casual_title_1",
    },
    [5] = {

        go = "ReportWeeklyStudy1",
        remark = "智雀学院1",
        icon = "ReportWeeklyStudyP1/center_plate_title_big_duanweizhan",
        name = "智雀学院",
        name_key = "weekly_report_zhique_title_1",
    },
    [6] = {

        go = "ReportWeeklyStudy2",
        remark = "智雀学院2",
        icon = "ReportWeeklyStudyP1/center_plate_title_big_duanweizhan",
        name = "智雀学院",
        name_key = "weekly_report_zhique_title_1",
    },
    [7] = {

        go = "ReportWeeklyStudy3",
        remark = "智雀学院3",
        icon = "ReportWeeklyStudyP1/center_plate_title_big_duanweizhan",
        name = "智雀学院",
        name_key = "weekly_report_zhique_title_1",
    },
    [8] = {

        go = "ReportWeeklyStudy4",
        remark = "智雀学院4",
        icon = "ReportWeeklyStudyP1/center_plate_title_big_duanweizhan",
        name = "智雀学院",
        name_key = "weekly_report_zhique_title_1",
    },
    [9] = {

        go = "ReportWeeklyHighLight",
        remark = "上周高光",
        icon = "ReportWeeklyHighLight/center_plate_title_big_gaoguang",
        name = "上周高光时刻",
        name_key = "weekly_report_highlight_title_1",
    },
    [10] = {

        go = "ReportWeeklyMassacre",
        remark = "上周惨案",
        icon = "ReportWeeklyMassacre/center_plate_title_big_shangzhoucanan",
        name = "上周惨案时刻",
        name_key = "weekly_report_canan_title_1",
    },
    [11] = {

        go = "ReportWeeklyCultivate1",
        remark = "雀士成长1",
        icon = "ReportWeeklyCultivateP1/center_plate_title_big_queshichengzhang",
        name = "雀士成长",
        name_key = "weekly_report_role_title_1",
    },
    [12] = {

        go = "ReportWeeklyCultivate2",
        remark = "雀士成长2",
        icon = "ReportWeeklyCultivateP1/center_plate_title_big_queshichengzhang",
        name = "雀士成长",
        name_key = "weekly_report_role_title_1",
    },
    [13] = {

        go = "ReportWeeklyFriendly",
        remark = "好友时光",
        icon = "ReportWeeklyFriendly/center_plate_title_big_haoyougaoguang",
        name = "好友时光",
        name_key = "weekly_report_friend_highlight_title_1",
    },
    [14] = {

        go = "ReportWeeklyServer",
        remark = "全服高光",
        icon = "ReportWeeklyServer/center_plate_title_big_quanfugaoguang",
        name = "全服高光",
        name_key = "weekly_report_all_highlight_title_1",
    },
    [15] = {

        go = "ReportWeeklyFunnyStory",
        remark = "一番趣事",
        icon = "ReportWeeklyServer/center_plate_title_big_quanfugaoguang",
        name = "一番趣事",
        name_key = "weekly_report_fun_title_1",
    },
    [16] = {

        go = "ReportWeeklySummary",
        remark = "周报小结",
        icon = "ReportWeeklySummary/center_plate_title_big_yunshi",
        name = "周报小结",
        name_key = "weekly_report_sum_title_1",
    },
}

local function IsValidIndex(idx,count)
    return type(idx) == "number" and idx >= 1 and idx <= count and idx % 1 == 0
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.reportWeeklyModel = GameModules.ModelMgr:GetModel(EModelType.ReportWeeklyModel)
    self.page_list        = {}
    self.page_map         = {}
    self.page_contents    = {}
    self.default_page_ids = {}
    self.active_pages     = {}
    self.tab_eles         = {}
    self.page_indices     = {}
    self.cur_select_tab   = 0
    self.cur_page_idx     = 0
    self.tabs_visible     = false
    self.is_show          = false
    self.is_destroyed     = false
    self.pageViewCmp      = PageViewCmp.new(uiElemsBinder.pageView,self)
    self.pageViewCmp:AddListener(self,PageViewCmp.Event.PageChanged,self.OnPageChanged)
    self.pageViewCmp:AddListener(self,PageViewCmp.Event.Scroll,self.OnPageScroll)
    self.pageViewCmp:AddListener(self,PageViewCmp.Event.PageSettled,self.OnPageSettled)
    local page_gos = {}
    for _,go in ipairs(uiElemsBinder.pages) do
        go:SetActive(false)
        page_gos[go.name] = go
    end
    for _,content in ipairs(PageContents) do
        local go = assert(page_gos[content.go],"ReportWeeklyMainView: pages未绑定节点 " .. tostring(content.go))
        self.page_contents[content.go] = content
        self:InitPage(go)
        table.insert(self.default_page_ids,content.go)
    end
    local growth1 = self.page_map.ReportWeeklyCultivate1.elemsBinder
    local growth2 = self.page_map.ReportWeeklyCultivate2.elemsBinder
    self.growth_blocks = {growth1.usageRoot,growth1.newRolesRoot,growth2.newSkinsRoot,growth2.cultivationRoot}
    self.growth_positions = {growth1.usageRoot.transform.anchoredPosition,growth1.newRolesRoot.transform.anchoredPosition}
    self.empty_page_id = uiElemsBinder.emptyPage.name
    self:InitPage(uiElemsBinder.emptyPage)
    for idx,go in ipairs(uiElemsBinder.tabs) do
        local ele = CommonHelper.GetUIElemBinder(go)
        self.tab_eles[idx] = ele
        ele.normal:SetActive(true)
        ele.select:SetActive(false)
    end
    self:RefreshRankTabLanguage()
    --三个通用分组先使用相同的页面集合，业务接入后从外部传入分组。
    local groups = {}
    for idx = 1,#self.tab_eles do
        groups[idx] = self.default_page_ids
    end
    self:SetPageGroups(groups)
    uiElemsBinder.leftArrowBtn:SetActive(false)
    uiElemsBinder.rightArrowBtn:SetActive(false)
    self:RefreshWinTitle()
end

function M:InitPage(go)
    local page_class = ReportWeeklyPageBase
    if PageScripts[go.name] then
        page_class = require(PageScripts[go.name])
    end
    go:SetActive(false)
    local page = page_class.new(go,self.uiResLoaderCmptCache,self)
    page.rtf = go:GetComponent("RectTransform")
    page.rtf:SetParent(self.uiElemsBinder.pageView.content,false)
    self.page_map[go.name] = page
    table.insert(self.page_list,page)
end

function M:OnShow(tab_idx,page_idx,page_groups)
    --牌谱返回流程传入一张参数表；保留原来的三个位置参数入口。
    local return_params = type(tab_idx) == "table" and tab_idx or nil
    if return_params then
        tab_idx,page_idx,page_groups = return_params.tab_idx,return_params.page_idx,return_params.page_groups
    end
    self.is_show = true
    self.auto_select_rank_mode = tab_idx == nil
    self.pageViewCmp:SetEnabled(true)
    self.page_indices = {}
    if return_params and return_params.server_player_count then
        self.page_map.ReportWeeklyServer:SetPlayerCount(return_params.server_player_count)
    end
    self:RefreshReportData()
    if page_groups ~= nil then
        self:SetPageGroups(page_groups)
    end
    csharp.Util.ForceRebuildLayoutImmediate(self.uiElemsBinder.pageContainer)
    local default_tab = self:GetDefaultRankTab()
    if return_params and return_params.page_id then
        page_idx = self:GetGroupPageIndex(tab_idx or default_tab,return_params.page_id) or page_idx
    end
    if not self:SetTab(tab_idx or default_tab,page_idx or 1) then
        self:SetTab(1,1)
    end
    self.reportWeeklyModel:weeklyReport()
end

function M:OnWeeklyReport()
    if not self.is_show or self.is_destroyed then
        return
    end
    local target_page = self.page_indices[self.cur_select_tab] or self.cur_page_idx
    self:RefreshReportData()
    if self.auto_select_rank_mode then
        self.auto_select_rank_mode = false
        local tab = self:GetDefaultRankTab()
        if tab ~= self.cur_select_tab then
            self:SetTab(tab,target_page)
        end
    end
end

function M:GetDefaultRankTab()
    local mode = self.reportWeeklyModel:GetDefaultRankMode()
    for idx,value in ipairs(Rank_Modes) do
        if value == mode and idx <= #self.page_groups then
            return idx
        end
    end
    return 1
end

--未加载与服务端暂无周报使用公共空页，不覆盖原来的分组和目标页。
function M:RefreshReportData()
    if self.is_destroyed then
        return
    end
    local selected_page = self.active_pages[self.cur_page_idx]
    local data = self.reportWeeklyModel:GetWeeklyReportData()
    local state = not data and "loading" or (data.hasReport and "ready" or "empty")
    local previous = self.report_state
    if previous == "ready" and state ~= previous and self.cur_select_tab > 0 then
        self.page_indices[self.cur_select_tab] = self.cur_page_idx
    end
    self.report_state = state
    local has_rank = self.reportWeeklyModel:HasRankReportData()
    local has_casual = self.reportWeeklyModel:HasCasualReportData()
    local has_highlight = self.reportWeeklyModel:HasHighlightReportData()
    local has_friend = self.reportWeeklyModel:HasFriendReportData()
    local previous_academy_page = self.academy_page_id
    local academy = self.reportWeeklyModel:GetAcademyReportData()
    --学院只占一页，按完成次数最多的模式选布局；只有打卡且无完成次数时沿用Study1。
    self.academy_page_id = academy and academy.signDays > 0 and Academy_Pages[self.reportWeeklyModel:GetAcademyMostPlayedMode()] or nil
    local previous_growth_page = self.growth_page_id
    self:RefreshGrowthBlocks()
    local visibility_changed = self.has_rank_report_data ~= has_rank or self.has_casual_report_data ~= has_casual or
        self.has_highlight_report_data ~= has_highlight or self.has_friend_report_data ~= has_friend or
        previous_growth_page ~= self.growth_page_id or previous_academy_page ~= self.academy_page_id
    self.has_rank_report_data = has_rank
    self.has_casual_report_data = has_casual
    self.has_highlight_report_data = has_highlight
    self.has_friend_report_data = has_friend
    local empty = self.page_map[self.empty_page_id].elemsBinder
    --等待回包及服务端暂无周报时，公共空页保持无提示文字。
    empty.content1.text = ""
    empty.content2.text = ""
    self.page_map.ReportWeeklyActive:RefreshData()
    self.page_map.ReportWeeklyMatch1:SetMode(Rank_Modes[self.cur_select_tab] or 4)
    self.page_map.ReportWeeklyMatch2:SetMode(Rank_Modes[self.cur_select_tab] or 4)
    self.page_map.ReportWeeklyRelaxed:RefreshData()
    self.page_map.ReportWeeklyStudy1:RefreshData()
    self.page_map.ReportWeeklyStudy2:RefreshData()
    self.page_map.ReportWeeklyStudy3:RefreshData()
    self.page_map.ReportWeeklyStudy4:RefreshData()
    self.page_map.ReportWeeklyHighLight:RefreshData()
    self.page_map.ReportWeeklyMassacre:RefreshData()
    self.page_map.ReportWeeklyCultivate1:RefreshData()
    self.page_map.ReportWeeklyCultivate2:RefreshData()
    self.page_map.ReportWeeklyFriendly:RefreshData()
    self.page_map.ReportWeeklyServer:RefreshData()
    self.page_map.ReportWeeklyFunnyStory:RefreshData()
    self.page_map.ReportWeeklySummary:RefreshData()
    if self.is_show and self.cur_select_tab > 0 and (previous ~= state or visibility_changed) then
        local target = self.page_indices[self.cur_select_tab] or 1
        if previous == "ready" and state == "ready" and selected_page then
            target = self:GetGroupPageIndex(self.cur_select_tab,selected_page.page_id) or target
        end
        self:SetTab(self.cur_select_tab,target)
    end
end

--两个预制布局共同提供四种板块，最终只占一张成长页，顺序以blocks为准。
function M:RefreshGrowthBlocks()
    local data = self.reportWeeklyModel:GetGrowthReportData()
    local blocks = data and data.blocks or {}
    local page1,page2 = self.page_map.ReportWeeklyCultivate1,self.page_map.ReportWeeklyCultivate2
    for _,go in ipairs(self.growth_blocks) do
        go:SetActive(false)
    end
    page1.elemsBinder.emptyBlock:SetActive(false)
    page2.elemsBinder.emptyBlock:SetActive(false)
    self.growth_page_id = nil
    if #blocks == 0 then
        return
    end
    local page = page2
    for _,id in ipairs(blocks) do
        if id == 1 or id == 2 then
            page = page1
        end
    end
    self.growth_page_id = page.page_id
    for idx,id in ipairs(blocks) do
        local go = self.growth_blocks[id]
        go.transform:SetParent(page.rtf,false)
        go.transform.anchoredPosition = self.growth_positions[idx]
        go:SetActive(true)
    end
    page.elemsBinder.emptyBlock:SetActive(#blocks == 1)
    page.elemsBinder.growthEmptyTxt.text = i18NStr.weekly_report_role_21
end

function M:IsReportPageVisible(page_id)
    if page_id == "ReportWeeklyMatch1" or page_id == "ReportWeeklyMatch2" then
        return self.has_rank_report_data
    end
    if page_id == "ReportWeeklyRelaxed" then
        return self.has_casual_report_data
    end
    if IsAcademyPage(page_id) then
        return self.academy_page_id ~= nil
    end
    --需求P6/P7共用单局高光的展示条件。
    if page_id == "ReportWeeklyHighLight" or page_id == "ReportWeeklyMassacre" then
        return self.has_highlight_report_data
    end
    if page_id == "ReportWeeklyCultivate1" or page_id == "ReportWeeklyCultivate2" then
        return self.growth_page_id ~= nil
    end
    if page_id == "ReportWeeklyFriendly" then
        return self.has_friend_report_data
    end
    return true
end

function M:GetReportPageId(page_id)
    if IsAcademyPage(page_id) then
        return self.academy_page_id
    end
    if page_id == "ReportWeeklyCultivate1" or page_id == "ReportWeeklyCultivate2" then
        return self.growth_page_id
    end
    return self:IsReportPageVisible(page_id) and page_id or nil
end

function M:GetGroupPageIndex(tab_idx,page_id)
    local index,seen = 0,{}
    page_id = self:GetReportPageId(page_id)
    for _,id in ipairs(self.page_groups[tab_idx]) do
        id = self:GetReportPageId(id)
        if id and not seen[id] then
            seen[id] = true
            index = index + 1
            if id == page_id then
                return index
            end
        end
    end
end

--每个分组是节点名数组，例如{{"ReportWeeklyActive","ReportWeeklyMatch1"},{},{}}。
--空分组展示emptyPage；非法配置不会替换当前分组。
function M:SetPageGroups(groups)
    if self.is_destroyed or type(groups) ~= "table" or #groups == 0 or #groups > #self.tab_eles then
        return false
    end
    local page_groups = {}
    for idx,ids in ipairs(groups) do
        if type(ids) ~= "table" then
            return false
        end
        local group,seen = {},{}
        for _,id in ipairs(ids) do
            if not self.page_map[id] or seen[id] then
                return false
            end
            seen[id] = true
            table.insert(group,id)
        end
        if #group == 0 then
            group[1] = self.empty_page_id
        end
        page_groups[idx] = group
    end
    self.page_groups = page_groups
    self.page_indices = {}
    self:RefreshTabsVisible()
    if self.is_show and self.cur_select_tab > 0 then
        local idx = math.min(self.cur_select_tab,#page_groups)
        self.cur_select_tab = 0
        self:SetTab(idx,1)
    end
    return true
end

function M:HideCurrentPage()
    local page = self.active_pages[self.cur_page_idx]
    if page then
        page:SetSelected(false)
    end
    self.cur_page_idx = 0
end

function M:SetTab(idx,page_idx)
    if not self.is_show or self.is_destroyed or not IsValidIndex(idx,#self.page_groups) then
        return false
    end
    if self.cur_select_tab == idx and page_idx == nil then
        return true
    end
    local viewport_rect = self.uiElemsBinder.pageView.viewport.rect
    if viewport_rect.width <= 0 or viewport_rect.height <= 0 then
        return false
    end
    self.pageViewCmp:Stop()
    if self.cur_select_tab > 0 and self.report_state == "ready" then
        self.page_indices[self.cur_select_tab] = self.cur_page_idx
    end
    self.page_map.ReportWeeklyMatch1:OnBeforeModeChange(Rank_Modes[idx])
    self.page_map.ReportWeeklyMatch2:OnBeforeModeChange(Rank_Modes[idx])
    self:HideCurrentPage()
    self.cur_select_tab = idx
    self.active_pages = {}
    local page_ids = self.report_state == "ready" and self.page_groups[idx] or {self.empty_page_id}
    local seen = {}
    for _,id in ipairs(page_ids) do
        id = self:GetReportPageId(id)
        if id and not seen[id] then
            seen[id] = true
            table.insert(self.active_pages,self.page_map[id])
        end
    end
    if #self.active_pages == 0 then
        self.active_pages[1] = self.page_map[self.empty_page_id]
    end
    self.page_map.ReportWeeklyMatch1:SetMode(Rank_Modes[idx])
    self.page_map.ReportWeeklyMatch2:SetMode(Rank_Modes[idx])
    for tab_idx,ele in ipairs(self.tab_eles) do
        ele.normal:SetActive(tab_idx ~= idx)
        ele.select:SetActive(tab_idx == idx)
    end
    local target_idx = page_idx or self.page_indices[idx] or 1
    if self.report_state ~= "ready" then
        self.page_indices[idx] = target_idx
        target_idx = 1
    end
    if not IsValidIndex(target_idx,#self.active_pages) then
        target_idx = 1
    end
    local pages = {}
    for _,page in ipairs(self.active_pages) do
        table.insert(pages,page.go)
    end
    return self.pageViewCmp:SetPages(pages,target_idx)
end

function M:RefreshLayout()
    return self.is_show and not self.is_destroyed and self.pageViewCmp:RefreshLayout() or false
end

function M:SetPage(idx,animate)
    if not self.is_show or self.is_destroyed or not IsValidIndex(idx,#self.active_pages) then
        return false
    end
    local result = self.pageViewCmp:SetPage(idx,animate)
    self:RefreshArrows()
    return result
end

--实际滑动越过半页后通知当前页变化，子页面选中状态跟随实际位置。
function M:OnPageChanged(idx,previous,go)
    if not self.is_show then
        return
    end
    self:HideCurrentPage()
    self.cur_page_idx = idx
    if self.report_state == "ready" then
        self.page_indices[self.cur_select_tab] = idx
    end
    self:RefreshTabsVisible()
    self:RefreshWinTitle()
    self.active_pages[idx]:SetSelected(true)
end

function M:OnPageScroll(idx,page_pos,progress)
    self:RefreshArrows()
end

function M:OnPageSettled(idx,go)
    if not self.is_show then
        return
    end
    if self.report_state == "ready" then
        self.page_indices[self.cur_select_tab] = idx
    end
    self:RefreshArrows()
end

function M:RefreshArrows()
    local idx = self.pageViewCmp:GetTargetPage()
    self.uiElemsBinder.leftArrowBtn:SetActive(idx > 1)
    self.uiElemsBinder.rightArrowBtn:SetActive(idx < #self.active_pages)
end

function M:RefreshTabsVisible()
    if self.is_destroyed then
        return
    end
    local page = self.active_pages[self.cur_page_idx]
    local visible = self.is_show and page ~= nil and
        (page.page_id == "ReportWeeklyMatch1" or page.page_id == "ReportWeeklyMatch2")
    for idx,go in ipairs(self.uiElemsBinder.tabs) do
        go:SetActive(visible and idx <= #self.page_groups)
    end
    local appearing = visible and not self.tabs_visible
    self.tabs_visible = visible
    if appearing then
        self.uiElemsBinder.tabsAnim:Play("MainPanel_Tabs",0,0)
    end
end

function M:RefreshRankTabLanguage()
    if self.is_destroyed then
        return
    end
    local keys = {"weekly_report_rank_tab_2","weekly_report_rank_tab_3","weekly_report_rank_bnt_1"}
    for idx,ele in ipairs(self.tab_eles) do
        ele.name1.text = i18NStr[keys[idx]]
        ele.name2.text = i18NStr[keys[idx]]
    end
end

function M:RefreshWinTitle()
    if self.is_destroyed then
        return
    end
    local page = self.active_pages[self.cur_page_idx]
    local content = page and self.page_contents[page.page_id]
    self.uiElemsBinder.winTitle.text = content and (content.name_key and i18NStr[content.name_key] or content.name) or ""
    local title_bg = self.uiElemsBinder.titleBg
    local icon = content and content.icon
    if icon and self.title_icon == icon then
        return
    end
    self.title_icon = nil
    title_bg.sprite = nil
    title_bg.enabled = false
    if not icon or icon == "" then
        return
    end
    local atlas_name,spr_name = string.match(icon,"^([^/]+)/([^/]+)$")
    if not atlas_name then
        return
    end
    local sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(atlas_name,spr_name)
    if not FunctionUtil.IsNil(sprite) then
        title_bg.sprite = sprite
        title_bg.enabled = true
        title_bg:SetNativeSize()
        self.title_icon = icon
    end
end

function M:OnClickTab(go,idx)
    self.auto_select_rank_mode = false
    local page = self.active_pages[self.cur_page_idx]
    if page and (page.page_id == "ReportWeeklyMatch1" or page.page_id == "ReportWeeklyMatch2") then
        self:SetTab(idx,self:GetGroupPageIndex(idx,page.page_id) or 1)
    else
        self:SetTab(idx)
    end
end

function M:OnClickLeft()
    self:SetPage(self.pageViewCmp:GetTargetPage() - 1)
end

function M:OnClickRight()
    self:SetPage(self.pageViewCmp:GetTargetPage() + 1)
end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    Event.AddSelfListener(self,NetEvt.weeklyReport,self.OnWeeklyReport)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.leftArrowBtn, self.OnClickLeft)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rightArrowBtn, self.OnClickRight)
    for idx,go in ipairs(uiElemsBinder.tabs) do
        UITools.AddSelfClickHandle(self, go, self.OnClickTab,idx)
    end
    self.pageViewCmp:SetEnabled(true)
    for _,page in ipairs(self.page_list) do
        page:InitTipEvents()
        page:OnInitEvent()
    end
end

function M:OnUnInitEvent()
    UITools.RemoveSelfClickHandle(self)
    Event.RemoveSelfListener(self)
    self.pageViewCmp:SetEnabled(false)
    for _,page in ipairs(self.page_list) do
        page:OnUnInitEvent()
    end
end

function M:OnClickClose()
    if not self.is_show or self.is_destroyed then
        return
    end
    self.is_show = false
    self.pageViewCmp:SetEnabled(false)
    self:Close()
end

function M:OnClose()
    self.is_show = false
    self.pageViewCmp:SetEnabled(false)
    self.pageViewCmp:SetPages({})
    self:HideCurrentPage()
    for _,page in ipairs(self.page_list) do
        page:Close()
        page.go:SetActive(false)
    end
    self.active_pages = {}
    self.cur_select_tab = 0
    self:RefreshTabsVisible()
    self:RefreshWinTitle()
end

function M:OnDestroy()
    if self.is_destroyed then
        return
    end
    self.is_show = false
    self.is_destroyed = true
    self:OnUnInitEvent()
    self.pageViewCmp:Destroy()
    for _,page in ipairs(self.page_list) do
        page:Destroy()
    end
    self.page_list = {}
    self.page_map = {}
    self.page_contents = {}
    self.active_pages = {}
    self.growth_blocks,self.growth_positions = nil,nil
    self.reportWeeklyModel = nil
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder,self.uiResLoaderCmptCache)
    for _,page in ipairs(self.page_list) do
        page:UpdateLanguage()
    end
    self:RefreshRankTabLanguage()
    self:RefreshReportData()
    self:RefreshWinTitle()
    uiElemsBinder.qRCodeTxt.text = i18NStr.weekly_report_check_report_des
end

return M
