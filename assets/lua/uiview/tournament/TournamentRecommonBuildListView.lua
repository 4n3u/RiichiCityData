--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/9/24 10:37:07
    Comment: 自建赛列表
]]
local UIListView = require "UIView/Common/UIListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"

local match_status_color = {
    [1] = Color.New(238 / 255, 91 / 255, 101 / 255),
    [2] = Color.New(91 / 255, 154 / 255, 60 / 255),
    [3] = Color.New(118/ 255, 133 / 255, 160 / 255),
    [4] = Color.New(235/ 255, 93 / 255, 101 / 255),
}

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.build_list_view = UIListView.new(uiElemsBinder.listView, self.OnInitBuildItem, self.OnUpdateBuildItem, self)
    self.build_list_view:AddDragLoad(self.OnDragLoad, nil, self.OnDragToEnd)
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    ---@type MatchModel
    self.matchModel = matchModel
    matchModel:readSelfList(EnumDefine.MatchTagType.Recommend, nil, 0, 20)
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self:UpdateBuildData()
end

function M:OnRefresh()
    self.matchModel:readSelfList(EnumDefine.MatchTagType.Recommend, nil, 0, 20)
end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.readSelfList, self.OnReadSelfList)
    Event.AddSelfListener(self, NetEvt.enterSelfBuild, self.OnEnterSelfBuild)

    Event.AddSelfListener(self, NetEvt.createSelfBuild, self.OnCreateSelfBuild)

    Event.AddSelfListener(self, InternalEvt.on_self_build_search, self.OnSelfBuildSearch)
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

function M:OnInitBuildItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.infoBtn, self.OnClickItemInfo, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.enterBtn, self.OnClickItemEnter, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.passwordBtn, self.OnClickPassword, item_info)

    return item_info
end

function M:OnUpdateBuildItem(item_info, data, data_idx)
    item_info.data = data
    item_info.data_idx = data_idx
    local elemsBinder = item_info.elemsBinder
    elemsBinder.title_txt.text = data.name
    elemsBinder.id_txt.text = string.format("ID: %s", data.id)
    local status = data.status
    if data.status == 1 then
        local curTime = CommonHelper.GetCurrSrvTime()
        local time1 = data.startTime - curTime
        local time2 = 24*60*60
        if time1 <= time2 then
            status = 4
        end
    end
    elemsBinder.status_txt.text = i18NStr["TOURNAMENT_VIEW_MATCH_STATUS_" .. status]
    elemsBinder.status_txt.color = match_status_color[status]
    if data.isOfficial then
        elemsBinder.myFlag:SetActive(false)
        elemsBinder.officeFlag:SetActive(true)
        elemsBinder.hotFlag:SetActive(false)
    else
        --热门
        if data.isHot then
            elemsBinder.hotFlag:SetActive(true)
            elemsBinder.myFlag:SetActive(false)
            elemsBinder.officeFlag:SetActive(false)
        else
            elemsBinder.hotFlag:SetActive(false)
            if data.ownerID == nil or data.ownerID ~= self.my_user_id then
                elemsBinder.myFlag:SetActive(false)
                elemsBinder.officeFlag:SetActive(false)
            else
                elemsBinder.myFlag:SetActive(true)
                elemsBinder.officeFlag:SetActive(false)
            end
        end
    end



    elemsBinder.time_start_txt.text = DateUtil.FormatServerTime2(data.startTime)
    elemsBinder.time_end_txt.text = DateUtil.FormatServerTime2(data.endTime)
    if data.enterRulesType == EnumDefine.MatchEnterRulesType.Password then
        elemsBinder.enterBtn:SetActive(false)
        elemsBinder.passwordBtn:SetActive(true)
    else
        elemsBinder.enterBtn:SetActive(true)
        elemsBinder.passwordBtn:SetActive(false)
    end
    LocalizationUtil.UpdateUILanguage(elemsBinder)
    elemsBinder.enter_txt.text = i18NStr.TOURNAMENT_VIEW_ENTER
    elemsBinder.password_txt.text = i18NStr.TOURNAMENT_VIEW_PASSWORD

    if data.briefIntroduction and data.briefIntroduction ~= "" then
        elemsBinder.descText.text = data.briefIntroduction
    else
        elemsBinder.descText.text = i18NStr.TOURNAMENT_BUILD_INTRODUCTION_EMPTY
    end

    if data.fightType and data.fightType == 2 then
        elemsBinder.itemTypeImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentBuildDaTing", "center_piyolist_bar1_pic")
        elemsBinder.itemTypeName.text = i18NStr.TOURNAMENT_LOBBY_COVER_2
    else
        elemsBinder.itemTypeImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentBuildDaTing", "center_piyolist_bar2_pic")
        elemsBinder.itemTypeName.text = i18NStr.TOURNAMENT_LOBBY_COVER_1
    end
end

function M:OnDragLoad()
    if not self.matchModel:IsBuildListDataEnd() and (not self.ParentView.is_search) then
        self.matchModel:readSelfListContinue(EnumDefine.MatchTagType.Recommend)
    end
    self.uiElemsBinder.dropRefresh:SetActive(false)
end

function M:OnDragToEnd()
    if not self.matchModel:IsBuildListDataEnd() then
        self.uiElemsBinder.dropRefresh:SetActive(true)
    end
end

function M:OnClickItemInfo(go, item_info)
    --UIHelper.ShowView(UIViewDef.LeftDirectTips, item_info.data.briefIntroduction, go.transform.position)
    UIHelper.ShowView(UIViewDef.CommonPopupRegular, i18NStr.TOURNAMENT_BUILD_INTRODUCTION, item_info.data.briefIntroduction, i18NStr.TOURNAMENT_BUILD_INTRODUCTION_EMPTY)
end

function M:OnClickItemEnter(_, item_info)
    self:ReqEnterMatch(item_info.data.id)
end

function M:OnClickPassword(_, item_info)
    if (item_info.data.ownerID ~= nil and item_info.data.ownerID == self.my_user_id) or item_info.data.isCachePassword == true then
        self:ReqEnterMatch(item_info.data.id)
        return
    end

    --弹出密码输入框
    UIHelper.ShowView(UIViewDef.PasswordInput,
            function(password_str)
                self.enterPassWord = password_str
                self:ReqEnterMatch(item_info.data.id, password_str)
            end,
            function()
                self.enterPassWord = nil
            end)
end

function M:ReqEnterMatch(id, password)
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    matchModel:enterSelfBuild(id, password)
end

function M:UpdateBuildData()
    local build_list_data = self.matchModel:GetRecommonBuildListData()
    if build_list_data ~= nil then
        self.build_list_view:UpdateListData(build_list_data)
        self.uiElemsBinder.empty_node:SetActive(#build_list_data <= 0)
    end
end

function M:OnSelfBuildSearch(search_str,tab_idx)
    local search_empty_node = self.uiElemsBinder.search_empty_node
    if search_empty_node ~= nil then
        search_empty_node:SetActive(false)
    end
    if search_str ~= nil and search_str ~= "" and tab_idx == 1 then
        local id = tonumber(search_str)
        local name
        if id == nil then
            name = search_str
        end
        self.matchModel:readSelfList(EnumDefine.MatchTagType.Recommend, id, 0, 0, name,true)
    else
        self:UpdateBuildData()
    end
end

function M:OnReadSelfList(tag, data, req_data)
    if tag == EnumDefine.MatchTagType.Recommend  then
        if (req_data.id and req_data.id ~= "") or (req_data.name and req_data.name ~= "") then
            --是搜索
            self.uiElemsBinder.empty_node:SetActive(false)
            local search_list = data or {}
            self.build_list_view:UpdateListData(search_list)
            local search_empty_node = self.uiElemsBinder.search_empty_node
            if search_empty_node ~= nil then
                search_empty_node:SetActive(#search_list <= 0 )
            end
        else
            self.uiElemsBinder.search_empty_node:SetActive(false)
            self:UpdateBuildData()
        end
    elseif tag == EnumDefine.MatchTagType.Find then
        local search_empty_node = self.uiElemsBinder.search_empty_node
        local search_list = data or {}
        self.build_list_view:UpdateListData(search_list)
        if search_empty_node ~= nil then
            search_empty_node:SetActive(#search_list <= 0 )
        end
    end
end

function M:OnEnterSelfBuild()
    UIHelper.HideView(UIViewDef.PasswordInput)
    UIHelper.HideView(UIViewDef.TournamentBuildHall)
    UIHelper.ShowView(UIViewDef.TournamentBuild)
end

function M:OnCreateSelfBuild()
    --刷新下列表
    local select =self.matchModel:GetCurSelectIdx()
    log("the select is %s",select)
    if select == 1 then
        self.matchModel:readSelfList(EnumDefine.MatchTagType.Recommend, nil, 0, 0)
    end

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    if self.IsShow then
        self.build_list_view:ReloadDatas()
    end

    local itemElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.item)
    itemElemsBinder.enter_txt.text = i18NStr.TOURNAMENT_VIEW_BTN_ENTER
    itemElemsBinder.password_txt.text = i18NStr.TOURNAMENT_VIEW_BTN_PASSWORD
    uiElemsBinder.empty_txt.text = i18NStr.TOURNAMENT_VIEW_LIST_COMMON_EMPTY
    if uiElemsBinder.search_empty_txt ~= nil then
        uiElemsBinder.search_empty_txt.text = i18NStr.TOURNAMENT_VIEW_BUILD_SEARCH_EMPTY
    end
end

return M
