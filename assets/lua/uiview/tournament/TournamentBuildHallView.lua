--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/10/25 17:00:25
    Comment: 自建赛入口界面
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local MultiToggleComp = require "UIView/Common/MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local multi_toggle_colors = {
    [1] = Color.New(1, 1, 1),
    [2] = Color.New(209 / 255, 225 / 255, 246 / 255),
}

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.tab_list_comp = MultiToggleComp.new(uiElemsBinder.tab_list, 2, multi_toggle_colors, self.OnTabChange, self)

    ---@type MatchModel
    self.matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    self.is_search = false
end

function M:OnInitChildView()
    self.child_views = {}
    self.buildRecommonListView = self:CreateChildView(
            self.ViewGo.transform,
            UISubViewDef.TournamentRecommonBuildList,
            self.uiElemsBinder.tab_roots[1]
    )
    self.buildListView = self:CreateChildView(
        self.ViewGo.transform,
        UISubViewDef.TournamentBuildList,
        self.uiElemsBinder.tab_roots[2]
    )
    self.myBuildListView = self:CreateChildView(
        self.ViewGo.transform,
        UISubViewDef.TournamentMyList,
        self.uiElemsBinder.tab_roots[3]
    )
    self.child_views[1] = self.buildRecommonListView
    self.child_views[2] = self.buildListView
    self.child_views[3] = self.myBuildListView

    self.topcurrencyView = self:CreateChildView(nil, UISubViewDef.TopCurrency, self.uiElemsBinder.rTPanel)
end

function M:OnShow(tab_idx,showTournamentOffice)
    self.timerTable = TimerTable.new()
    self.topcurrencyView:Show()
    if tab_idx == nil then
        tab_idx = self.matchModel:GetCurMatchTabType()
    end
    self.isShowTournamentOfficeForClose = showTournamentOffice;
    self.matchModel:SetCurSelectIdx(tab_idx)
    self:OnTabChange(tab_idx)
    self.tab_list_comp:SetSelect(tab_idx)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.createBtn, self.OnClickCreate)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleTipsBtn, self.OnClickRuleTipsBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.search_btn, self.OnClickSearch)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cleanBtn, self.OnClickClean)
    UITools.AddSelfClickHandle(self, uiElemsBinder.btn_lobby,self.OnBackLobby)

    UITools.AddInputValueChange(uiElemsBinder.inputField.gameObject,function(value)
        self:OnInputChange(uiElemsBinder.inputField, uiElemsBinder.cleanBtn)
    end)
    Event.AddSelfListener(self, NetEvt.createSelfBuild, self.OnCreateSelfBuild)
end

function M:OnBackLobby()
    self:Close();
    UIHelper.HideView(UIViewDef.SelfBuildMain);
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
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:Close()
    if self.isShowTournamentOfficeForClose ~= false then
        UIHelper.ShowView(UIViewDef.SelfBuildMain)
    end
end

function M:OnClickCreate()
    UIHelper.ShowView(UIViewDef.TournamentCreate, function(match_info)
        GameModules.ModelMgr:GetModel(EModelType.Match):createSelfBuild(match_info)
    end)
end

function M:OnClickRuleTipsBtn()
    local datas = self.matchModel:GetRuleInfo()
    UIHelper.ShowView(UIViewDef.CommonDisplayRule,datas)
end

function M:OnClickSearch()
    local seatch_str = self.uiElemsBinder.inputField.text
    if seatch_str == nil or seatch_str == "" then
        CommonHelper.ShowTips(i18NStr.SEARCH_INPUT_TIPS_ERR)
        return
    end
    local id = tonumber(seatch_str)
    local name
    if id == nil then
        name = seatch_str
    end
    self.matchModel:readSelfList(EnumDefine.MatchTagType.Find, id, 0, 0, name)
end

function M:OnClickClean()
    self.uiElemsBinder.inputField.text = ""
    self.is_search = false
    Event.Brocast(InternalEvt.on_self_build_search)
end

function M:OnInputChange(input, cleanBtn)
    local text = input.text
    cleanBtn:SetActive(text ~= "")
    if self.search_delay_timer ~= nil then
        self.search_delay_timer:Stop()
        self.search_delay_timer = nil
    end

    self.search_delay_timer = self.timerTable:Append(function()
        self.search_delay_timer = nil
        if text ~= "" then
            self.is_search = true
        end
        Event.Brocast(InternalEvt.on_self_build_search, text,self.select_tab_idx)
    end,0.8,1)
end

function M:OnTabChange(idx, pre_idx)
    local uiElemsBinder = self.uiElemsBinder
    local totalCount = #self.uiElemsBinder.tab_list
    for k,tag in pairs(self.uiElemsBinder.tab_list) do
        local rect = tag.transform;
        if idx == k then
            rect:SetSiblingIndex(totalCount)
        else
            rect:SetSiblingIndex(totalCount-k);
        end
    end
    if self.select_tab_idx ~= nil then
        uiElemsBinder.tab_roots[self.select_tab_idx]:SetActive(false)
    end

    self.select_tab_idx = idx
    self.matchModel:SetCurSelectIdx(idx)
    uiElemsBinder.tab_roots[idx]:SetActive(true)
    self.child_views[idx]:Show()
    uiElemsBinder.inputField.text = ""
    self.matchModel:SetCurMatchTabType(idx)
end

function M:OnReadSelfList(tag, data_list)
    if tag == EnumDefine.MatchTagType.Find then
        --self:ShowResult(true)
        --self.uiElemsBinder.bg.sizeDelta = Vector2.New(940, 675)
    end
    
end

function M:OnCreateSelfBuild(ret_data)
   if GameModules.CheckHttpCode(ret_data,false) then
      self.matchModel:enterSelfBuild(ret_data.data)
   end
end



function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    --uiElemsBinder.inputField.placeholder.text = i18NStr.TOURNAMENT_BUILD_HALL_SEARCH
    uiElemsBinder.createBuildTxt.text = i18NStr.TOURNAMENT_BUILD_HALL_CREATE
    self.tab_list_comp:UpdateName({i18NStr.TOURNAMENT_VIEW_TAB_NAME_4,i18NStr.TOURNAMENT_VIEW_TAB_NAME_2, i18NStr.TOURNAMENT_VIEW_TAB_NAME_3})
    self.uiElemsBinder.inputField.placeholder.text = i18NStr.TOURNAMENT_HALL_INPUT_PLACEHOLDER
    uiElemsBinder.title.text = i18NStr.TOURNAMENT_NAME_1

end

return M
