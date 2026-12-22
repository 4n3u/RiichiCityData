--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/11/1 10:26:33
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local M = class(UIViewBase)

local ModelDefine = {
    Common = 1,
    Select = 2,
}

local header_configs = {

    [1] = {
        type = EnumDefine.AchievementType.RankingRiser,
        key = "ACHIEVE_TITLE_10000"
    },
    [2] = {
        type = EnumDefine.AchievementType.MatchConqueror,
        key = "ACHIEVE_TITLE_20000"
    },
    [3] = {
        type = EnumDefine.AchievementType.YakuCollector,
        key = "ACHIEVE_TITLE_30000"
    },
    [4] = {
        type = EnumDefine.AchievementType.BusinessMogul,
        key = "ACHIEVE_TITLE_40000"
    },
    [5] = {
        type = EnumDefine.AchievementType.TalesOfTheCity,
        key = "ACHIEVE_TITLE_50000"
    },
    [6] = {
        type = EnumDefine.AchievementType.TeamMemories,
        key = "ACHIEVE_TITLE_60000"
    },
}

local tab_clolors = {
    [1] = Color.New(1, 1, 1),
    [2] = Color.New(28 / 255, 110 / 255, 157 / 255),
}

local ShowType = {
    All = 1,
    Have = 2,
    NotHave = 3
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.achievementModel =  GameModules.ModelMgr:GetModel(EModelType.AchievementModel)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.show_tab = MultiToggleComp.new(uiElemsBinder.tabs, 1, tab_clolors, self.OnChangeTab, self)
    self.classfly_list_view = SimpleListView.new(uiElemsBinder.achContent, uiElemsBinder.achFlyItem, self.OnInitClassFlyItem, self.OnUpdateClassFlyItem, self)
    self.all_ach_num = 0
    self.done_ach_num = 0
    self.cur_show_type = 1
    self.filter_list_data = {}
    self.is_expand = true
    self.filter_header_list_data = {}
end

function M:OnShow()
    --缺什么类型，请求什么类型
    local req_type = {}
    for k,v in pairs(header_configs) do
        local ach_data = self.achievementModel:GetProgressDataByType(v.type)
        if ach_data == nil or self.achievementModel:GetReqState(self.ach_type) then
            table.insert(req_type,v.type)
        end
    end
    if #req_type > 0 then
        self.achievementModel:achieveProgressInfo(req_type)
    else
        self:OnAchieveProgressInfo()
    end
    self:OnAchieveMainPageInfo()
    CommonHelper.SetTaskViewAction(EnumDefine.TaskAction.ViewBadge)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.homeBtn,self.OnClickHome)
    Event.AddSelfListener(self, InternalEvt.achieveProgressInfo, self.OnAchieveProgressInfo)
    Event.AddSelfListener(self, InternalEvt.achieveReceiveAward, self.OnAchieveReceiveAward)
    Event.AddSelfListener(self, InternalEvt.achieveMainPageInfo, self.OnAchieveMainPageInfo)

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self:Close()
end

function M:OnChangeTab(idx,pre_idx)
    if self.cur_show_type ~= idx then
        self.cur_show_type = idx
        self:OnAchieveProgressInfo()
    end
end

function M:OnClickHome()
    self:Close()
    UIHelper.HideView(UIViewDef.AchievementMain)
end

function M:OnAchieveMainPageInfo()
    local uiElemsBinder = self.uiElemsBinder
    local main_data = self.achievementModel:GetMainPageData()
    if main_data == nil then
        return 
    end
    local uiElemsBinder = self.uiElemsBinder
    local all_done_count = 0
    local all_count = 0
    for _,item in pairs(main_data.infoList or {}) do
        all_done_count = all_done_count + item.finishCnt
        all_count = all_count + item.totalCnt
    end
    uiElemsBinder.infoTxt.text = string.format("%s <color=#ffb238>%s</color>/%s",i18NStr.ACHIEVE_NUMBER_1,all_done_count,all_count)
end

function M:OnInitClassFlyItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.header, self.OnClickHeader, item_info)
end

function M:OnUpdateClassFlyItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local show_list = self:GetFilterListData(data.type)
    local parent = elemsBinder.body.transform
    local done_num = 0
    local all_num = #show_list
    for i = 0,parent.childCount - 1 do
        local old = parent:GetChild(i)
        if i + 1 > all_num then
            old.gameObject:SetActive(false)
        end
    end 
    local aim_list = show_list
    for idx,data in pairs(aim_list) do
        local go = UIHelper.GetChildObj(elemsBinder.body, elemsBinder.achItem, idx)
        local ele = CommonHelper.GetUIElemBinder(go)
        local is_done = data.status == EnumDefine.TaskStatus.Finish or data.status == EnumDefine.TaskStatus.Received
        local spr_name = is_done and "Act_badge_frame_bg_Small" or "Act_badge_frame_bg_Small_0"
        local color_format = is_done and "%s" or "<color=#5a82a5>%s</color>"
        ele.icon.sprite = self.uiResLoaderCmptCache:LoadAchievementIcon(data.achieveId)
        ele.name.text = string.format(color_format,i18NStr["ACHIEVE_NAME_"..data.achieveId]) 
        ele.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Achievement",spr_name)
        UITools.RemoveSelfClickHandle(self, ele.achItem)
        UITools.AddSelfClickHandle(self, ele.achItem, self.OnClickAchItem, data)
        if is_done then
            done_num = done_num + 1
        end
    end

    if self.is_expand then
        elemsBinder.body.gameObject:SetActive(true)
    end
    elemsBinder.arrowOn:SetActive( self.is_expand)
    elemsBinder.arrowOff:SetActive( not self.is_expand)
    elemsBinder.headerName.text = i18NStr[data.key]
    elemsBinder.hasNum.text = string.format("<color=#ffed2a>%s</color>/%s",done_num,all_num)
end

function M:OnClickHeader(go,item_info)

    local elemsBinder = item_info.elemsBinder
    local is_show = elemsBinder.body.gameObject.activeSelf
    elemsBinder.body.gameObject:SetActive(not is_show)
    elemsBinder.arrowOff:SetActive(is_show)
    elemsBinder.arrowOn:SetActive(not is_show)
end

function M:GetAndFlyAimList(aim_list)
    local show_list = {}
    if self.cur_show_type == ShowType.All then
        show_list = aim_list
    else
        for k,v in pairs(aim_list or {}) do
            if self.cur_show_type == ShowType.Have then
                if v.status == EnumDefine.TaskStatus.Finish or v.status == EnumDefine.TaskStatus.Received then
                    table.insert(show_list,v)
                end
            else
                if  v.status ~= EnumDefine.TaskStatus.Finish and v.status ~= EnumDefine.TaskStatus.Received then
                    table.insert(show_list,v)
                end
            end
        end
    end

    table.sort(aim_list,function(a,b)
        local state_a = a.status == EnumDefine.TaskStatus.Finish or a.status == EnumDefine.TaskStatus.Received
        local state_b = b.status == EnumDefine.TaskStatus.Finish or b.status == EnumDefine.TaskStatus.Received
        if state_a == true and state_b == false then
            return true
        elseif  state_a == false and state_b == true then
            return false
        else
            return a.achieveId < b.achieveId
        end
    end)
    return show_list
end

function M:GetFilterListData(ach_type)
    return self.filter_list_data[self.cur_show_type][ach_type]
end

function M:OnClickAchItem(go,data)
    UIHelper.ShowView(UIViewDef.AchievementInfo,data)
end

function M:OnAchieveProgressInfo(data,req_data)
    --補充完
   
    local show_type = self.cur_show_type
    if self.filter_header_list_data[show_type] == nil then
        for k,data in pairs(header_configs or {}) do
            local ach_type = data.type
            local ach_data = self.achievementModel:GetProgressDataByType(ach_type)
            local filter_list = self:GetAndFlyAimList(ach_data.progressList)
            if #filter_list > 0 then
                if self.filter_header_list_data[show_type] == nil then
                    self.filter_header_list_data[show_type] = {}
                end
                table.insert(self.filter_header_list_data[show_type],data)
                if self.filter_list_data[show_type] == nil then
                    self.filter_list_data[show_type] = {}
                end
                self.filter_list_data[show_type][ach_type] = filter_list
            end
        end
    end

    local uiElemsBinder = self.uiElemsBinder
    self.is_expand = true
    local show_list = self.filter_header_list_data[show_type] or {}
    self.classfly_list_view:UpdateListData(show_list)
    uiElemsBinder.emptyNode:SetActive(#show_list <= 0)
    uiElemsBinder.icon:SetActive(#show_list <= 0 and show_type ~= ShowType.NotHave)
    uiElemsBinder.icon2:SetActive(#show_list <= 0 and show_type == ShowType.NotHave)
    uiElemsBinder.emptyTxt.text = (#show_list <= 0 and show_type == ShowType.NotHave) and i18NStr.ACHIEVE_TITLE_HELP2 or i18NStr.ACHIEVE_TITLE_HELP
    self.is_expand = false
end

function M:OnAchieveReceiveAward()
   self.classfly_list_view:ReloadDatas()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.ACHIEVE_BAT_002
    self.show_tab:UpdateName({i18NStr.ACHIEVE_TAB_001,i18NStr.ACHIEVE_TAB_002,i18NStr.ACHIEVE_TAB_003})
  
end

return M
