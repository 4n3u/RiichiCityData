--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/10/21 10:32:39
    Comment: 个人信息界面
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local MultiToggleComp = require "UIView/Common/MultiToggleComp"
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
---@class PersonalView:UIViewBase
local M = class(UIViewBase)

local tab_clolors = {
    [1] = Color.New(54 / 255, 92 / 255, 134 / 255),
    [2] = Color.New(1, 1, 1),
    [3] = Color.New(234 / 255, 234 / 255, 234 / 255, 51 / 255),
}
--[[local player_tab_colors = {
    [1] = Color.New(1, 1, 1),
    [2] = Color.New(1, 1, 1),
}]]

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
    self.panel_tab = MultiToggleComp.new(uiElemsBinder.panel_tab, 1, tab_clolors, self.OnTabChange, self)
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    --self.player_tab = MultiToggleComp.new(uiElemsBinder.player_tab, 1, player_tab_colors, self.OnPlayerTabChange, self)
end

--[[function M:InitPlayerTab(player_tab, colors)
    self.player_tab = MultiToggleComp.new(player_tab, 1, colors or player_tab_colors, self.OnPlayerTabChange, self)
end]]

function M:OnInitChildView()
    local uiElemsBinder = self.uiElemsBinder
    self.personalBaseView = self:CreateChildView(nil, UISubViewDef.PersonalBase, uiElemsBinder.panels[1])
    self.personalDataView = self:CreateChildView(nil, UISubViewDef.PersonalData, uiElemsBinder.panels[2])
    self.personalDetailDataView = self:CreateChildView(nil, UISubViewDef.PersonalDetailData, uiElemsBinder.panels[3])
    self.personalAchShowView = self:CreateChildView(nil, UISubViewDef.PersonalAchExhibit, uiElemsBinder.panels[4])
    self.personalReportWeekly = self:CreateChildView(nil, UISubViewDef.PersonalReportWeekly, uiElemsBinder.panels[5])
end

function M:OnRefresh(userID, is_popup, player_count,anonymous_name)
    self.player_count = player_count or 4
    self.userID = userID
    self.is_popup = is_popup
    self.anonymous_name = anonymous_name
    self:RefershPersonNumBtn()
    self:OnTabChange(self.curSelectTab)
end

function M:OnShow(userID, is_popup, player_count,anonymous_name,subView,jumpTabType)
    self.player_count = player_count or 4
    self.timerTable = TimerTable.new()
    self.userID = userID
    self.is_popup = is_popup
    self.anonymous_name = anonymous_name
    self.subView = subView
    local uiElemsBinder = self.uiElemsBinder
    --uiElemsBinder.bg:SetActive(not is_popup)
    --uiElemsBinder.bgPopup:SetActive(is_popup)
    -- local rect_mask_2d = uiElemsBinder.viewport:GetComponent("RectMask2D")
    -- if is_popup then
    --     rect_mask_2d.padding = Vector4.New(0, 80, 0, 0)
    -- else
    --     rect_mask_2d.padding = Vector4.New(0, 0, 0, 0)
    -- end
    -- if is_popup then
    --     uiElemsBinder.scrollView.sizeDelta = Vector2.New(822.4, 820)
    -- else
    --     uiElemsBinder.scrollView.sizeDelta = Vector2.New(822.4, 900)
    -- end
    
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)

    self:RefershPersonNumBtn()
    if jumpTabType and jumpTabType > 0 then
        self.curSelectTab = jumpTabType
        self.panel_tab:SetSelect(self.curSelectTab)
    else
        self.curSelectTab = 1
    end
    self:OnTabChange(self.curSelectTab)
    self:RegisterRed(RedEnumDefine.RedName.ReportWeeklyEnter,uiElemsBinder.reportWeeklyNewRed)


end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfButtonClick(self, self.uiElemsBinder.personNumBtn, self.OnClickPersonNumBtn)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnTabChange(idx, pre_idx)
    --周报接口只返回本人的数据，访问其他玩家时不展示周报入口。
    local is_me = self.my_user_id == self.userID and (not self.is_popup)
    self.panel_tab:SetActive(5, is_me)

    if idx == 5 and not is_me then
        idx, pre_idx = 1, 5
    end
    self.panel_tab:SetSelect(idx)
    self.uiElemsBinder.panel_tab[idx].transform:SetAsLastSibling()
    local uiElemsBinder = self.uiElemsBinder
    if pre_idx ~= nil then
        uiElemsBinder.panels[pre_idx]:SetActive(false)
    end
    local isShow = idx ~= 1 and idx ~= 4 and idx ~= 5
    --[[if isShow == false then ---很奇葩，这里得先激活再隐藏，可能是材质冲突了，暂时这么处理
        uiElemsBinder.personNumBtn.gameObject:SetActive(true)
        self.timerTable:Append(function()
            uiElemsBinder.personNumBtn.gameObject:SetActive(false)
        end, 0.02, 1)
    else
        uiElemsBinder.personNumBtn.gameObject:SetActive(isShow)
    end]]
    uiElemsBinder.personNumBtn.gameObject:SetActive(isShow)

    uiElemsBinder.panels[idx]:SetActive(true)
    self.ChildViewList[idx]:Show(self.userID, self.is_popup, self.player_count, self.anonymous_name,self.subView)
    self.subView = nil;
    self.curSelectTab = idx
    Event.Brocast(InternalEvt.ON_CHANGE_PLAYERINFO,idx)

    if idx == 3 and self.my_user_id == self.userID then
        CommonHelper.SetTaskViewAction(EnumDefine.TaskAction.ViewStatsPage)
    end
end

function M:OnClickPersonNumBtn()
    if self.player_count == 3 then
        self.player_count = 4
    elseif self.player_count == 4 then
        self.player_count = 3
    end
    self:RefershPersonNumBtn()
    for _, childView in ipairs(self.ChildViewList) do
        if childView.UpdatePlayerCount ~= nil then
            childView:UpdatePlayerCount(self.player_count)
        end
    end
end

function M:RefershPersonNumBtn()
    if self.player_count == 4 then
        self.uiElemsBinder.threeImg:SetActive(false)
        self.uiElemsBinder.fourImg:SetActive(true)
        self.uiElemsBinder.personNumText.text = i18NStr.MATCHING_VIEW_PLYAER_4
    elseif self.player_count == 3 then
        self.uiElemsBinder.threeImg:SetActive(true)
        self.uiElemsBinder.fourImg:SetActive(false)
        self.uiElemsBinder.personNumText.text = i18NStr.MATCHING_VIEW_PLYAER_3
    end
end

function M:ChangePlayerBtnState()
    if self.player_count == 3 then
        self.uiElemsBinder.threeImg:SetActive(true)
        self.uiElemsBinder.fourImg:SetActive(false)
        self.uiElemsBinder.personNumText.text = i18NStr.MATCHING_VIEW_PLYAER_3
    elseif self.player_count == 4 then
        self.uiElemsBinder.threeImg:SetActive(false)
        self.uiElemsBinder.fourImg:SetActive(true)
        self.uiElemsBinder.personNumText.text = i18NStr.MATCHING_VIEW_PLYAER_4
    end



end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.panel_tab:UpdateName({i18NStr.PERSONAL_RENEWAL_TAB1, i18NStr.PERSONAL_RENEWAL_TAB2, i18NStr.PERSONAL_RENEWAL_TAB3,i18NStr.ACHIEVE_TITLE_ACHV,i18NStr.weekly_report_title_short_tab})
    --self.player_tab:UpdateName({i18NStr.MATCHING_VIEW_PLYAER_4, i18NStr.MATCHING_VIEW_PLYAER_3})
    if LocalizationUtil.GetLanguage() == LanguageType.English then
        self.panel_tab:UpdateTxtStyle(Vector3.New(0, 0, -90), Vector2.New(200, 40))
    else
        self.panel_tab:UpdateTxtStyle(Vector3.New(0, 0, 0), Vector2.New(40, 200))
    end
end

return M
