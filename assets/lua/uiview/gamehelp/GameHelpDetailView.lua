--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/3/8 10:19:05
    Comment: 
]]

local tab_clolors = {
    Color.New(88 / 255, 140 / 255, 191 / 255, 1),
    Color.New(1, 1, 1, 1),
}

local FanTypeNames           = {i18NStr.SET_YI_TAB_NAME_1,i18NStr.SET_YI_TAB_NAME_2,i18NStr.SET_YI_TAB_NAME_3,i18NStr.SET_YI_TAB_NAME_4,i18NStr.SET_YI_TAB_NAME_5,i18NStr.SET_YI_TAB_NAME_6,i18NStr.SET_YI_TAB_NAME_7,i18NStr.SET_YI_TAB_NAME_8}
local DropMjGameFanTypeNames = {i18NStr.SET_YI_TAB_NAME_1,i18NStr.SET_YI_TAB_NAME_2,i18NStr.SET_YI_TAB_NAME_3,i18NStr.SET_YI_TAB_NAME_4,i18NStr.SET_YI_TAB_NAME_5,i18NStr.SET_YI_TAB_NAME_6}
local SegmentNames           = {i18NStr.HELP_RANKEDMATCH_TAB_DANPOINTS,i18NStr.HELP_RANKEDMATCH_TAB_RULES,i18NStr.HELP_RANKEDMATCH_TAB_REQUIREMENTS}
local MeetingNames           = {i18NStr.HELP_TOURNAMENT_TAB2,i18NStr.HELP_TOURNAMENT_TAB1}
local MeetingNames_selfbuild = {i18NStr.HELP_TOURNAMENT_TAB3}
local RoleChargingNames      = {i18NStr.CHARACTER_BOND_RULES_TAB1,i18NStr.CHARACTER_BOND_RULES_TAB2,i18NStr.CHARACTER_BOND_RULES_TAB3,i18NStr.CHARACTER_BOND_RULES_TAB4,i18NStr.CHARACTER_BOND_RULES_TAB5}
local OneFightNames          = {i18NStr.ONE_ROUND_CHALLENGE_DES,i18NStr.ONE_ROUND_RULE_TITLE}
local FriendNames            = {i18NStr.FRIEND_ROOM_RULE_TITLE_1,i18NStr.FRIEND_ROOM_RULE_TITLE_2,i18NStr.ai_study_ctounament_discription_tab}
local LeisureRankNames       = {i18NStr.Casual_Game_Rule_Sub_Title_1,i18NStr.Casual_Game_Rule_Sub_Title_2,i18NStr.Casual_Game_Rule_Sub_Title_3,i18NStr.Casual_Game_Rule_Sub_Title_4}
local DiscordBindNames       = {i18NStr.disord_checkin_rule_tab1,i18NStr.disord_checkin_rule_tab2}
local MultiToggleComp        = require "UIView.Common.MultiToggleComp"
local UIViewBase             = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)

    self.show_idx = 1
end

function M:OnShow(panelType,typeIndex,SegmentType,tabIndex,is_tw)
    if panelType == nil then
        panelType = EnumDefine.GameHelpType.FanType
    end
    self.panelType = panelType
    self.segmentType = SegmentType and SegmentType or 4
    
    self.typeIndex = typeIndex and typeIndex or 1
    if is_tw then
        self.show_idx = 3
    end

    if self.segmentType == 3 then
        self.show_idx = 2
    end

    self:OnInitPanel(panelType)
    self:UpdateLanguage()
    self:OnTabChange(self.typeIndex)
    local guideModel =  GameModules.ModelMgr:GetModel(EModelType.Guide)
    if guideModel:GetIsGuide() then

    else
        if panelType == EnumDefine.GameHelpType.FanType then
            GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskActionServer.ViewFangPage)
        elseif panelType ==EnumDefine.GameHelpType.PointCalculate then
            CommonHelper.SetTaskViewAction(EnumDefine.TaskAction.ViewScoring)
        end
    end
end

function M:UpdateTitleName(panelType)
    panelType = panelType or self.panelType
    if not self.panelType then
        return
    end
    self.uiElemsBinder.changeBtn.gameObject:SetActive(false)
    if panelType == EnumDefine.GameHelpType.FanType then
        self.uiElemsBinder.titleTxt.text = i18NStr.HELP_MAHJONGRULES_YAKUHAN
    elseif panelType == EnumDefine.GameHelpType.DropMjGameFanType then
        self.uiElemsBinder.titleTxt.text = i18NStr.activity_2_5anniv_tip_019
    elseif panelType == EnumDefine.GameHelpType.Segment then
        self.uiElemsBinder.changeBtn.gameObject:SetActive(true)

        if self.show_idx == 1 then
            self.uiElemsBinder.titleTxt.text = i18NStr.HELP_RANKEDMATCH_4
        elseif self.show_idx == 2 then
            self.uiElemsBinder.titleTxt.text = i18NStr.HELP_RANKEDMATCH_3
        else
            self.uiElemsBinder.titleTxt.text = string.format("%s · <color=#38c1e9>%s</color>",i18NStr.LOG_VIEW_TAB_NAME_2,i18NStr.TAI_MAHJONG_RANK_3)  
        end
        
    elseif panelType == EnumDefine.GameHelpType.Friend then
        self.uiElemsBinder.titleTxt.text = i18NStr.PERSONAL_TAB_FRIEND
    elseif panelType == EnumDefine.GameHelpType.Meeting then
        self.uiElemsBinder.titleTxt.text = i18NStr.PERSONAL_TAB_MATCH
    elseif panelType == EnumDefine.GameHelpType.Meeting_selfbuild then
        self.uiElemsBinder.titleTxt.text = i18NStr.HELP_TOURNAMENT_TAB3
    elseif panelType == EnumDefine.GameHelpType.RoleCharging then
        self.uiElemsBinder.titleTxt.text = i18NStr.CHARACTER_BOND
    elseif panelType == EnumDefine.GameHelpType.OneRoundFight then
        self.uiElemsBinder.titleTxt.text = i18NStr.ONE_ROUND_RULE_POPUP_TITLE2
    elseif panelType == EnumDefine.GameHelpType.PointCalculate then
        self.uiElemsBinder.titleTxt.text = i18NStr.HELP_MAHJONGRULES_SCORING
    elseif panelType == EnumDefine.GameHelpType.LeisureRankRule then
        self.uiElemsBinder.titleTxt.text = i18NStr.Casual_Game_Rule_Title
    elseif panelType == EnumDefine.GameHelpType.DiscordBindRule then
        self.uiElemsBinder.titleTxt.text = i18NStr.disord_checkin_rule
    end
end

function M:OnInitPanel(panelType)
    self:UpdateTitleName()
    local tabList,tabNames
    if panelType == EnumDefine.GameHelpType.FanType then
        tabNames = FanTypeNames
        self:ShowChildView(self.uiElemsBinder.childTrans, UISubViewDef.FanYi)
    elseif panelType == EnumDefine.GameHelpType.DropMjGameFanType then
        tabNames = DropMjGameFanTypeNames
        self:ShowChildView(self.uiElemsBinder.childTrans, UISubViewDef.DropMjGameFanYi)
    elseif panelType == EnumDefine.GameHelpType.Segment then
        tabNames = SegmentNames
        self:ShowChildView(self.uiElemsBinder.childTrans, UISubViewDef.GameHelpRule)
    elseif panelType == EnumDefine.GameHelpType.Meeting then
        tabNames = MeetingNames
        self:ShowChildView(self.uiElemsBinder.childTrans, UISubViewDef.GameHelpRule)
    elseif panelType == EnumDefine.GameHelpType.Meeting_selfbuild then
        tabNames = MeetingNames_selfbuild
        self:ShowChildView(self.uiElemsBinder.childTrans, UISubViewDef.GameHelpRule)
    elseif panelType == EnumDefine.GameHelpType.RoleCharging then
        tabNames = RoleChargingNames
        self:ShowChildView(self.uiElemsBinder.childTrans, UISubViewDef.GameHelpRule)
    elseif panelType == EnumDefine.GameHelpType.OneRoundFight then
        tabNames = OneFightNames
        self:ShowChildView(self.uiElemsBinder.childTrans, UISubViewDef.GameHelpRule)
    elseif panelType == EnumDefine.GameHelpType.Friend then
        tabNames = FriendNames
        self:ShowChildView(self.uiElemsBinder.childTrans, UISubViewDef.GameHelpRule)
        self:ShowFriend()
    elseif panelType == EnumDefine.GameHelpType.PointCalculate then
        self.uiElemsBinder.tabShow.gameObject:SetActive(false)
        self:ShowChildView(self.uiElemsBinder.childTrans, UISubViewDef.GameHelpRule)
        CommonHelper.SetTaskViewAction(EnumDefine.TaskAction.ViewScoring)
        self:ShowPointCalculate()
        return
    elseif panelType == EnumDefine.GameHelpType.LeisureRankRule then
        tabNames = LeisureRankNames
        self:UpdateTitleName()
        self:ShowChildView(self.uiElemsBinder.childTrans, UISubViewDef.LeisureRankHelpRule)
    elseif panelType == EnumDefine.GameHelpType.DiscordBindRule then
        tabNames = DiscordBindNames
        self:UpdateTitleName()
        self:ShowChildView(self.uiElemsBinder.childTrans, UISubViewDef.DiscordBindRule)
    end
    self.uiElemsBinder.tabShow.gameObject:SetActive(true)
    local tabCount = #tabNames
    tabList = {}
    for i=1,tabCount do
        if i == 1 then
            table.insert(tabList,self.uiElemsBinder.tab)
        else
            local tabGo = FunctionUtil.newObject(self.uiElemsBinder.tab, self.uiElemsBinder.tabList)
            table.insert(tabList,tabGo)
        end
    end

    local tabHeight = self.uiElemsBinder.tab.transform.sizeDelta.y
    local viewportHeight = self.uiElemsBinder.tabShow.viewport.rect.height - 80

    self.uiElemsBinder.tabShow.vertical = tabHeight * tabCount > viewportHeight

    self.tab_comp = MultiToggleComp.new(tabList, self.typeIndex, tab_clolors, self.OnTabChange, self)
    self.tab_comp:UpdateName(tabNames,tabCount)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfButtonClick(self,self.uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfButtonClick(self,self.uiElemsBinder.changeBtn,self.OnClickChangeBtn)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.panelType = nil
    self.curSelectIndex = nil
    --self.ChildViewList = {}
end


function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(0.5)


    if self.panelType == EnumDefine.GameHelpType.Friend  then
        CommonHelper.GameFlowLog("homepage3_help_friend_close_click")
    end
    if self.panelType == EnumDefine.GameHelpType.Meeting  then
        CommonHelper.GameFlowLog("homepage3_help_tournament_close_click")
    end

    if self.panelType == EnumDefine.GameHelpType.Segment  then
        CommonHelper.GameFlowLog("homepage3_help_rank_close_click")
    end
    
    if self.panelType == EnumDefine.GameHelpType.PointCalculate  then
        CommonHelper.GameFlowLog("homepage3_help_scoring_close_click")
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickChangeBtn()


    self.show_idx = self.show_idx + 1

    if GameParam.IsOpenTaiWanMatch then
        if self.show_idx > 3 then
            self.show_idx = 1
        end
    
    else
        if self.show_idx > 2 then
            self.show_idx = 1
        end
    end
  
    if self.segmentType == 4 then
        self.segmentType = 3
    else
        self.segmentType = 4
    end
    --切换显示
    self:OnSegmentTabChange()
    self:UpdateTitleName()
    if self.show_idx == 3 then
        self:UpdateLanguage()
    end
    CommonHelper.GameFlowLog("homepage3_help_rank_switch_click")
end

function M:ShowPointCalculate()

end

function M:ShowFriend()

end

function M:OnTabChange(index,preSelectIdx)
    local panelType = self.panelType
    if panelType == EnumDefine.GameHelpType.FanType then
        self:OnFanTypeTabChange(index,preSelectIdx)
    elseif panelType == EnumDefine.GameHelpType.DropMjGameFanType then
        self:OnDropMjGameFanTypeTabChange(index,preSelectIdx)
    elseif panelType == EnumDefine.GameHelpType.Segment then
        self:OnSegmentTabChange(index)
    elseif panelType == EnumDefine.GameHelpType.Meeting then
        self:OnMeetingTabChange(index)
    elseif panelType == EnumDefine.GameHelpType.Meeting_selfbuild then
        self:OnMeetingSelfBuildTabChange(index)
    elseif panelType == EnumDefine.GameHelpType.RoleCharging then
        self:OnRoleChargingTabChange(index)
    elseif panelType == EnumDefine.GameHelpType.OneRoundFight then
        self:OnOneRoundFightTabChange(index)
    elseif panelType == EnumDefine.GameHelpType.Friend then
        self:OnFriendTabChange(index)
    elseif panelType == EnumDefine.GameHelpType.PointCalculate then
        self:OnSimpleTabChange(index,11)
        return
    elseif panelType == EnumDefine.GameHelpType.LeisureRankRule then
        self:OnLeisureRankChange(index)
    elseif panelType == EnumDefine.GameHelpType.DiscordBindRule then
        self:OnTabChangeView(index,UISubViewDef.DiscordBindRule.viewName)
    end
end

function M:OnFanTypeTabChange(index,preSelectIdx)
    index = index or self.curSelectIndex
    self.curSelectIndex = index
    local childView = self:GetChildView(UISubViewDef.FanYi.viewName)
    if childView and childView.OnTabChange ~= nil then
        childView:OnTabChange(index,preSelectIdx)
    end
end

function M:OnDropMjGameFanTypeTabChange(index,preSelectIdx)
    index = index or self.curSelectIndex
    self.curSelectIndex = index
    local childView = self:GetChildView(UISubViewDef.DropMjGameFanYi.viewName)
    if childView and childView.OnTabChange ~= nil then
        childView:OnTabChange(index,preSelectIdx)
    end
end

function M:OnSegmentTabChange(index)


    index = index or self.curSelectIndex
    self.curSelectIndex = index
    local childView = self:GetChildView(UISubViewDef.GameHelpRule.viewName)
    if childView and childView.OnTabChange ~= nil then
        if not index then index = 1 end
     
        if self.show_idx == 1 then
            childView:OnTabChange(index)
        end
     
        if self.show_idx == 2 then
            childView:OnTabChange(index+3)
        end
        
        if self.show_idx == 3 then
            childView:OnTabChange(index+22)
            log("the idx is %s",index)
        end
    end
end

function M:OnMeetingTabChange(index)
--[[    index = index or self.curSelectIndex
    self.curSelectIndex = index]]
    local childView = self:GetChildView(UISubViewDef.GameHelpRule.viewName)
    if childView and childView.OnTabChange ~= nil then
        if not index then index = 1 end
        childView:OnTabChange(index + 6)
    end
end

function M:OnMeetingSelfBuildTabChange(index)
    local childView = self:GetChildView(UISubViewDef.GameHelpRule.viewName)
    if childView and childView.OnTabChange ~= nil then

        if not index then index = 1 end
        childView:OnTabChange(index + 8)
    end
end

function M:OnRoleChargingTabChange( index )
    local childView = self:GetChildView(UISubViewDef.GameHelpRule.viewName)
    if childView and childView.OnTabChange ~= nil then
        if not index then index = 1 end
        childView:OnTabChange(index + 11)
    end
end

function M:OnOneRoundFightTabChange( index )
    local childView = self:GetChildView(UISubViewDef.GameHelpRule.viewName)
    if childView and childView.OnTabChange ~= nil then
        if not index then index = 1 end
        childView:OnTabChange(index + 16)
    end
end

function M:OnFriendTabChange( index )
    local childView = self:GetChildView(UISubViewDef.GameHelpRule.viewName)
    if childView and childView.OnTabChange ~= nil then
        if not index then index = 1 end
        if index == 1 then
            childView:OnTabChange(10)
        end
        if index == 2 then
            childView:OnTabChange(21)
        end
        if index == 3 then
            childView:OnTabChange(22)
        end
    end
end

function M:OnSimpleTabChange(index,tabIndex)
    index = index or self.curSelectIndex
    self.curSelectIndex = index
    local childView = self:GetChildView(UISubViewDef.GameHelpRule.viewName)
    if childView and childView.OnTabChange ~= nil then
        if not index then index = 1 end
        childView:OnTabChange(tabIndex)
    end
end

function M:OnTabChangeView( index,viewName )
    local childView = self:GetChildView(viewName)
    if childView and childView.OnTabChange ~= nil then
        if not index then index = 1 end
        childView:OnTabChange(index)
    end
end

function M:OnLeisureRankChange( index )
    local childView = self:GetChildView(UISubViewDef.LeisureRankHelpRule.viewName)
    if childView and childView.OnTabChange ~= nil then
        if not index then index = 1 end
        childView:OnTabChange(index)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
    self:UpdateTitleName()

    if not self.panelType then return end
    local FanTypeNames = {i18NStr.SET_YI_TAB_NAME_1,i18NStr.SET_YI_TAB_NAME_2,i18NStr.SET_YI_TAB_NAME_3,i18NStr.SET_YI_TAB_NAME_4,i18NStr.SET_YI_TAB_NAME_5,i18NStr.SET_YI_TAB_NAME_6,i18NStr.SET_YI_TAB_NAME_7,i18NStr.SET_YI_TAB_NAME_8}
    local DropMjGameFanTypeNames = {i18NStr.SET_YI_TAB_NAME_1,i18NStr.SET_YI_TAB_NAME_2,i18NStr.SET_YI_TAB_NAME_3,i18NStr.SET_YI_TAB_NAME_4,i18NStr.SET_YI_TAB_NAME_5,i18NStr.SET_YI_TAB_NAME_6}
    local SegmentNames = {i18NStr.HELP_RANKEDMATCH_TAB_DANPOINTS,i18NStr.HELP_RANKEDMATCH_TAB_RULES,i18NStr.HELP_RANKEDMATCH_TAB_REQUIREMENTS}
    local MeetingNames = {i18NStr.HELP_TOURNAMENT_TAB2,i18NStr.HELP_TOURNAMENT_TAB1,i18NStr.HELP_TOURNAMENT_TAB3}
    local MeetingNames_selfbuild = {i18NStr.HELP_TOURNAMENT_TAB3}
    local RoleChargingNames = {i18NStr.CHARACTER_BOND_RULES_TAB1,i18NStr.CHARACTER_BOND_RULES_TAB2,i18NStr.CHARACTER_BOND_RULES_TAB3,i18NStr.CHARACTER_BOND_RULES_TAB4,i18NStr.CHARACTER_BOND_RULES_TAB5}
    local OneFightNames = {i18NStr.ONE_ROUND_CHALLENGE_DES,i18NStr.ONE_ROUND_RULE_TITLE,i18NStr.ONE_ROUND_VOUCHER_AWARD_TITLE,i18NStr.ONE_ROUND_COIN_AWARD_TITLE}
    local FriendNames = {i18NStr.FRIEND_ROOM_RULE_TITLE_1,i18NStr.FRIEND_ROOM_RULE_TITLE_2,i18NStr.ai_study_ctounament_discription_tab}
    local LeisureRankNames = {i18NStr.Casual_Game_Rule_Sub_Title_1,i18NStr.Casual_Game_Rule_Sub_Title_2,i18NStr.Casual_Game_Rule_Sub_Title_3,i18NStr.Casual_Game_Rule_Sub_Title_4}
    local DiscordBindNames = {i18NStr.disord_checkin_rule_tab1,i18NStr.disord_checkin_rule_tab2}
   
    local SegmentNamesTw = {i18NStr.TAI_MAHJONG_RANK_HELP_TAB_1,i18NStr.TAI_MAHJONG_RANK_HELP_TAB_2,i18NStr.TAI_MAHJONG_RANK_HELP_TAB_3}

   
    local panelType = self.panelType
    local tabNames
    if panelType == EnumDefine.GameHelpType.FanType then
        tabNames = FanTypeNames
    elseif panelType == EnumDefine.GameHelpType.DropMjGameFanType then
        tabNames = DropMjGameFanTypeNames
    elseif panelType == EnumDefine.GameHelpType.Segment then
        tabNames = SegmentNames
        if self.show_idx == 3 then
            tabNames = SegmentNamesTw
        end
    elseif panelType == EnumDefine.GameHelpType.Meeting then
        tabNames = MeetingNames
    elseif panelType == EnumDefine.GameHelpType.Meeting_selfbuild then
        tabNames = MeetingNames_selfbuild
    elseif panelType == EnumDefine.GameHelpType.RoleCharging then
        tabNames = RoleChargingNames
    elseif panelType == EnumDefine.GameHelpType.OneRoundFight then
        tabNames = OneFightNames
    elseif panelType == EnumDefine.GameHelpType.Friend then
        tabNames = FriendNames
    elseif panelType == EnumDefine.GameHelpType.PointCalculate then

    elseif panelType == EnumDefine.GameHelpType.LeisureRankRule then
        tabNames = LeisureRankNames
    elseif panelType == EnumDefine.GameHelpType.DiscordBindRule then
        tabNames = DiscordBindNames
    end
    if tabNames then
        self.tab_comp:UpdateName(tabNames)
    end
end

return M
