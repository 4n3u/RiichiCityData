--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/9/28 20:05:01
    Comment: 比賽我的列表
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local TournamentBuildListView = require "UIView.Tournament.TournamentBuildListView"
--繼承自TournamentBuildListView
local M = class(TournamentBuildListView)

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.super.OnInit(self, viewGo)

    self.build_list_view:AddDragLoad(nil, nil, nil)
end

function M:OnShow()
    --self.super.OnShow(self)
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    ---@type MatchModel
    self.matchModel = matchModel
    matchModel:readSelfList(EnumDefine.MatchTagType.My, nil, 0, 0)
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self:UpdateBuildData()
    --self.timerTable = TimerTable.new()
end

function M:OnRefresh()
    self.matchModel:readSelfList(EnumDefine.MatchTagType.My, nil, 0, 0)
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

function M:OnEnterSelfBuild()
    UIHelper.HideView(UIViewDef.PasswordInput)
    UIHelper.HideView(UIViewDef.TournamentBuildHall)
    UIHelper.ShowView(UIViewDef.TournamentBuild)
end

function M:OnCreateSelfBuild()
    --刷新下列表
    local select =self.matchModel:GetCurSelectIdx()
    log("the select is %s",select)
    if select == 3 then
        self.matchModel:readSelfList(EnumDefine.MatchTagType.My, nil, 0, 0)
    end
end

function M:OnClose()
    self.super.OnClose(self)
end

--界面销毁
function M:OnDestroy()
    self.super.OnDestroy(self)
end

function M:UpdateBuildData()
    local build_list_data = self.matchModel:GetMyBuildListData()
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

    if search_str ~= nil and search_str ~= "" and tab_idx == 3 then
        local id = tonumber(search_str)
        local name
        if id == nil then
            name = search_str
        end
        self.matchModel:readSelfList(EnumDefine.MatchTagType.My, id, 0, 0, name,true)
    else
        self:UpdateBuildData()
    end
end

function M:OnReadSelfList(tag,data, req_data)
    if tag == EnumDefine.MatchTagType.My  then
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
    end
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    self.uiElemsBinder.empty_txt.text = i18NStr.TOURNAMENT_VIEW_LIST_COMMON_EMPTY
end

return M
