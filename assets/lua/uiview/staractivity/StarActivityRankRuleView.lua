--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/7/31 12:06:17
    Comment: 
]]
local MultiToggleComp =  require "UIView.Common.MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local tab_clolors = {
    --Color.New(88 / 255, 140 / 255, 191 / 255, 1),
    Color.New(1, 1, 1, 1),
    Color.New(1, 1, 1, 1),
}

local tabNames = {i18NStr.FLKZ_RANKING_NAME_1,i18NStr.FLKZ_RANKING_NAME_2,i18NStr.FLKZ_RANKING_NAME_3,i18NStr.FLKZ_RANKING_NAME_4}

function M:ctor()
end

function M:OnInit(viewGo)
    self.selectIdx = 1
    local tabCount = #tabNames
    local tabList = {}
    for i=1,tabCount do
        if i == 1 then
            table.insert(tabList,self.uiElemsBinder.tab)
        else
            local tabGo = FunctionUtil.newObject(self.uiElemsBinder.tab, self.uiElemsBinder.tabList)
            table.insert(tabList,tabGo)
        end
    end
    self.rankRuleBinders = {}
    for index,panelGo in pairs(self.uiElemsBinder.panels) do
        self.rankRuleBinders[index] = CommonHelper.GetUIElemBinder(panelGo)
    end
    self.tab_comp = MultiToggleComp.new(tabList, self.selectIdx, tab_clolors, self.OnTabChange, self)
    self.tab_comp:UpdateName(tabNames,tabCount)
end

function M:OnShow(kind)
    self.selectIdx = 1
    if kind == EnumDefine.EXTeamRankKind.NewerPlayerPT then
        self.selectIdx = 1
    elseif kind == EnumDefine.EXTeamRankKind.OldPlayerPT then
        self.selectIdx = 2
    elseif kind == EnumDefine.EXTeamRankKind.MaxPoint then
        self.selectIdx = 3
    elseif kind == EnumDefine.EXTeamRankKind.IncrExp or kind == EnumDefine.EXTeamRankKind.MaxExp then
        self.selectIdx = 4
    end
    self.tab_comp:SetSelect(self.selectIdx)
    self:OnTabChange(self.selectIdx)
end


function M:OnTabChange(idx, pre_select_idx)
    if not self.uiElemsBinder then
        return
    end
    self.selectIdx = idx
    for i = 1,#self.uiElemsBinder.panels do
        if idx == i then
            self.uiElemsBinder.panels[i]:SetActive(true)
        else
            self.uiElemsBinder.panels[i]:SetActive(false)
        end
    end
    self:UpdateTitleName()
end

function M:UpdateTitleName(selectIdx)
    selectIdx = selectIdx or self.selectIdx
    if not self.selectIdx then
        return
    end
    self.uiElemsBinder.titleTxt.text = tabNames[selectIdx]
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfButtonClick(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)


end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
    if self.rankRuleBinders then
        for i,binder in pairs(self.rankRuleBinders) do
            LocalizationUtil.UpdateUILanguage(binder, self.uiResLoaderCmptCache)
            binder.contentTxt1.text = DateUtil.TransLocalTimeByStr(i18NStr["FLKZ_RANKING_RULE_TEXT_"..((i-1)*2+1)])
            binder.contentTxt2.text = DateUtil.TransLocalTimeByStr(i18NStr["FLKZ_RANKING_RULE_TEXT_"..((i-1)*2+2)])
        end
    end
    tabNames = {i18NStr.FLKZ_RANKING_NAME_1,i18NStr.FLKZ_RANKING_NAME_2,i18NStr.FLKZ_RANKING_NAME_3,i18NStr.FLKZ_RANKING_NAME_4}
    if self.tab_comp then
        self.tab_comp:UpdateName(tabNames,#tabNames)
        self:UpdateTitleName()
    end
end

--界面销毁
function M:OnDestroy()
end

return M
