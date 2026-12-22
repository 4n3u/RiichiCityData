--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/11/1 10:26:33
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)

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

local menu_config = {
    [1] = {
        type = 0,
        key = "ACHIEVE_BAT_010"
    },
    [2] = {
        type = EnumDefine.AchievementType.RankingRiser,
        key = "ACHIEVE_TITLE_10000"
    },
    [3] = {
        type = EnumDefine.AchievementType.MatchConqueror,
        key = "ACHIEVE_TITLE_20000"   
    },
    [4] = {
        type = EnumDefine.AchievementType.YakuCollector,
        key = "ACHIEVE_TITLE_30000"   
    },
    [5] = {
        type = EnumDefine.AchievementType.BusinessMogul,
        key = "ACHIEVE_TITLE_40000"   
    },
    [6] = {
        type = EnumDefine.AchievementType.TalesOfTheCity,
        key = "ACHIEVE_TITLE_50000"   
    },
    [7] = {
        type = EnumDefine.AchievementType.TeamMemories,
        key = "ACHIEVE_TITLE_60000"   
    },
}

local get_ach_config  = function(aim_type)

    if aim_type == 0 then
        return header_configs
    end
    for k,v in pairs(header_configs or {}) do
        if v.type == aim_type then
            return {v}
        end
    end
end

local MaxSelectNum = 40

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.achievementModel =  GameModules.ModelMgr:GetModel(EModelType.AchievementModel)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.menu_list_view = SimpleListView.new(uiElemsBinder.menuContent, uiElemsBinder.menuItem, self.OnInitMenuItem, self.OnUpdateMenuItem, self)
    self.classfly_list_view = SimpleListView.new(uiElemsBinder.achContent, uiElemsBinder.achFlyItem, self.OnInitClassFlyItem, self.OnUpdateClassFlyItem, self)
    self.call_back = nil
    self.select_menu_idx = 1
    self.cur_select_ids = {}
    self.filter_own_list = {}
    self.cur_show_class = {}
end

function M:OnShow(cur_list,call_back)
    self.cur_select_ids = cur_list or {}
    self.call_back = call_back
    --缺什么补什么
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
    self:RefreshSelectCountShow()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.homeBtn,self.OnClickHome)
    UITools.AddSelfClickHandle(self,uiElemsBinder.cleanBtn,self.OnClickClean)
    UITools.AddSelfClickHandle(self,uiElemsBinder.okBtn,self.OnClickOk)
    Event.AddSelfListener(self, InternalEvt.achieveProgressInfo, self.OnAchieveProgressInfo)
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

function M:OnClickHome()
    UIHelper.HideView(UIViewDef.AchievementMain)
    UIHelper.HideView(UIViewDef.AchievementEditor)
    self:Close()
end

function M:OnInitMenuItem(item_info)

    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickMenuItem, item_info)
end

function M:OnUpdateMenuItem(item_info, data, data_idx)
    local ele = item_info.elemsBinder
    ele.name_txt.text = i18NStr[data.key]
    ele.select:SetActive(data_idx == self.select_menu_idx)
end

function M:OnInitClassFlyItem(item_info)

end

function M:GetDoneAchList(ach_type)

    if self.filter_own_list[ach_type] then
        return self.filter_own_list[ach_type]
    end
    local ach_data = self.achievementModel:GetProgressDataByType(ach_type)
    if ach_data == nil then
        return {}
    end
    local list = {}
    for idx,data in pairs(ach_data.progressList) do
        if data.status == EnumDefine.TaskStatus.Finish or data.status == EnumDefine.TaskStatus.Received then
           table.insert(list,data)
        end
    end
    return list
end

function M:OnUpdateClassFlyItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local parent = elemsBinder.body.transform
    local done_list = self:GetDoneAchList(data.type)
    for i = 0,parent.childCount - 1 do
        local old = parent:GetChild(i)
        if i + 1 > #done_list then
            old.gameObject:SetActive(false)
        end
    end

    for idx,data in pairs(done_list) do
        local go = UIHelper.GetChildObj(elemsBinder.body, elemsBinder.achItem, idx)
        local ele = CommonHelper.GetUIElemBinder(go)
        go:SetActive(true)
        ele.icon.sprite = self.uiResLoaderCmptCache:LoadAchievementIcon(data.achieveId)
        ele.name.text = i18NStr["ACHIEVE_NAME_"..data.achieveId]
        local is_select = self.cur_select_ids[data.achieveId] ~= nil
        ele.select:SetActive(is_select)
        UITools.RemoveSelfClickHandle(self, ele.achItem)
        UITools.AddSelfClickHandle(self, ele.achItem, self.OnClickAchItem, data)
        UITools.AddSelfLongPressHandle(self, ele.achItem, self.OnLongAchItem, data)
    end
    elemsBinder.headerName.text = i18NStr[data.key]
    elemsBinder.hasNum.text = ""
end

function M:OnClickMenuItem(go,item_info)
    local menu_idx = item_info.data_idx
    self.select_menu_idx = menu_idx
    self.menu_list_view:ReloadDatas()
    local cfg = item_info.data
    if cfg.type == 0 then
        self.classfly_list_view:UpdateListData(self.cur_show_class)
    else
        local aim_list_data = get_ach_config(cfg.type)
        self.classfly_list_view:UpdateListData(aim_list_data)
    end
end

function M:OnClickAchItem(go,data)
    local cur_num = self:GetCurSelectCount()
    local id = data.achieveId
    if self.cur_select_ids[id] then
        self.cur_select_ids[id] = nil
    else
        if cur_num < MaxSelectNum then
            self.cur_select_ids[id] = {id = id,level = data.level,sort_idx = cur_num}
        else
            CommonHelper.ShowTips(i18NStr.ACHIEVE_TIP_UP)
        end
    end
    self.classfly_list_view:ReloadDatas()
    self:RefreshSelectCountShow()
end

function M:OnLongAchItem(go,data)
    UIHelper.ShowView(UIViewDef.AchievementInfo,data)
end

function M:OnClickClean()
    self.cur_select_ids = {}
    self.classfly_list_view:ReloadDatas()
    self:RefreshSelectCountShow()
end

function M:GetCurSelectCount()
    local count = 0
    for k,v in pairs(self.cur_select_ids or {}) do
        if v then
            count = count + 1
        end
    end
    return count
end

function M:GetCurSelectItems()
    local list = {}
    for k,v in pairs(self.cur_select_ids or {}) do
        if v then
            list[v.id] = v
        end
    end

    table.sort(list,function(a,b)
        local sort_a = a.sort_idx or 0 
        local sort_b = b.sort_idx or 0
        if sort_a > sort_b then
            return false
        elseif sort_b > sort_a then
            return true
        else
            return false
        end
    end)
    return list
end

function M:OnClickOk()
    self:Close()
    if self.call_back then
        local list = self:GetCurSelectItems()
        self.call_back(list)
    end
end

--总数，已拥有
function M:GetAchCountFromType(ach_type)
    local all_num = 100
    local has_num = 0
    return all_num,has_num
end

function M:RefreshSelectCountShow()
    local uiElemsBinder = self.uiElemsBinder
    local cur_count = self:GetCurSelectCount()
    uiElemsBinder.infoTxt.text =  string.format("%s: <color=#ffb238>%s</color>/%s",i18NStr.BAG_HAS_SELECT,cur_count,MaxSelectNum)
end

function M:OnAchieveProgressInfo(data,req_data)

    local show_menu_config = {}
    self.cur_show_class = {}
    self.filter_own_list = {}
    table.insert(show_menu_config,menu_config[1])
    for k,v in pairs(header_configs or {}) do
        local done_list = self:GetDoneAchList(v.type)
        if #done_list > 0 then
            table.insert(self.cur_show_class,v)
            table.insert(show_menu_config,v)
            self.filter_own_list[v.type] = done_list
        end
    end

    self.menu_list_view:UpdateListData(show_menu_config)
    self.classfly_list_view:UpdateListData(self.cur_show_class)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.cleanTxt.text = i18NStr.ACHIEVE_BAT_009
    uiElemsBinder.okTxt.text = i18NStr.ACHIEVE_BAT_011
    uiElemsBinder.title.text = i18NStr.ACHIEVE_BAT_006
end

return M
