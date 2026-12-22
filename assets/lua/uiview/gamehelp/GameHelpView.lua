--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/3/7 18:07:38
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(fromType,hideGamePlay,hideStudy,hideJpGame)
    self.fromType = fromType or EnumDefine.HelpFromType.Other
    CommonHelper.GameFlowLog("help_click",self.fromType)
    --self.timerTable = TimerTable.new()
    --非大厅流程，隐藏新手入口
    if GameModules.ProceMgr:GetCurrProceType() ~= EProceStateType.Hall and GameModules.ProceMgr:GetCurrProceType() ~= EProceStateType.Guide or hideStudy  then
        self.uiElemsBinder.stuCompBtn:SetActive(false)
    end
    local value = csharp.PlayerPrefs.GetInt("MahjongGlossary_Red", 1)
    local isShow = value == 0
    if hideGamePlay then
        self.uiElemsBinder.titleTxt3:SetActive(false)
        self.uiElemsBinder.btnLayout3:SetActive(false)
    end

    if hideJpGame then
        self.uiElemsBinder.titleTxt2.gameObject:SetActive(false)
        self.uiElemsBinder.btnLayout2:SetActive(false)
    end
    self.uiElemsBinder.mahjongGlossaryRed:SetActive(isShow)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.fanTypeBtn,self.OnClickFanTypeBtn)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.pointCompBtn,self.OnClickPointCompBtn)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.farmShowBtn,self.OnClickFrmShowBtn)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.daHuiShowBtn,self.OnClickDaHuiShowBtn)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.friendShowBtn,self.OnClickFriendShowBtn)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.stuCompBtn,self.OnClickStuBtn)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.mahjongGlossaryBtn,self.OnClickMahjongGlossaryBtn)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.oneRoundShowBtn,self.OnClickOneRoundShowBtn)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.twShowBtn,self.OnClickTwShowBtn)

    UITools.AddSelfClickHandle(self,self.uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfButtonClick(self,self.uiElemsBinder.closeBtn,self.OnClickClose)

    Event.AddSelfListener(self, InternalEvt.on_guide_click_event, self.OnGuideClickEvent)
end

function M:OnGuideClickEvent(event_type)
    if event_type == EnumDefine.GuideEvent.OpenFanType then
        self:OnNewPlayerClickFanTypeBtn()
    end
end

function M:OnNewPlayerClickFanTypeBtn()
    UIHelper.ShowView(UIViewDef.GameHelpDetail,EnumDefine.GameHelpType.FanType)
    --self:Close()
end

function M:OnClickFanTypeBtn()
    UIHelper.ShowView(UIViewDef.GameHelpDetail,EnumDefine.GameHelpType.FanType)
    CommonHelper.GameFlowLog("homepage3_help_yaku_click")
    CommonHelper.GameFlowLog("help_yaku",self.fromType)
end

function M:OnClickPointCompBtn()
    UIHelper.ShowView(UIViewDef.GameHelpDetail,EnumDefine.GameHelpType.PointCalculate)
    CommonHelper.GameFlowLog("homepage3_help_scoring_click")
    CommonHelper.GameFlowLog("help_scoring",self.fromType)
end

function M:OnClickFrmShowBtn()
    UIHelper.ShowView(UIViewDef.GameHelpDetail,EnumDefine.GameHelpType.Segment)
    CommonHelper.GameFlowLog("homepage3_help_rank_click") 
    CommonHelper.GameFlowLog("help_match",self.fromType)
end

function M:OnClickDaHuiShowBtn()
    UIHelper.ShowView(UIViewDef.GameHelpDetail,EnumDefine.GameHelpType.Meeting)
    CommonHelper.GameFlowLog("homepage3_help_tournament_click")
    CommonHelper.GameFlowLog("help_tournament",self.fromType)
end

function M:OnClickFriendShowBtn()
    UIHelper.ShowView(UIViewDef.GameHelpDetail,EnumDefine.GameHelpType.Friend)
    CommonHelper.GameFlowLog("homepage3_help_friend_click")
    CommonHelper.GameFlowLog("help_friendlymatch",self.fromType)
end

function M:OnClickStuBtn()
    UIHelper.ShowView(UIViewDef.GuideReview)
    CommonHelper.GameFlowLog("homepage3_help_tutorial_click")
    CommonHelper.GameFlowLog("help_tutorial",self.fromType)
end

function M:OnClickMahjongGlossaryBtn()
    CommonHelper.GameFlowLog("homepage3_help_lexicon_entry_click",self.fromType)
    csharp.PlayerPrefs.SetInt("MahjongGlossary_Red", 1)
    self.uiElemsBinder.mahjongGlossaryRed:SetActive(false)
    UIHelper.ShowView(UIViewDef.MahjongGlossary)
    Event.Brocast(InternalEvt.nurturanceRedUpdate)
end

function M:OnClickOneRoundShowBtn()
    UIHelper.ShowView(UIViewDef.GameHelpDetail,EnumDefine.GameHelpType.OneRoundFight)
end

function M:OnClickTwShowBtn()
    UIHelper.ShowView(UIViewDef.TaiwanMahjongRule)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(0.5)
    CommonHelper.GameFlowLog("homepage3_help_close_click")
end

function M:OnClose()
    Event.Brocast(InternalEvt.on_guide_notice_event,EnumDefine.NoticeGuideEvent.SettingClose)
end

--界面销毁GameHelpRulePanel
function M:OnDestroy()
end

function M:UpdateLanguage()
    self.uiElemsBinder.lan_Text[1].text = i18NStr.HELP_TITLE
    self.uiElemsBinder.lan_Text[2].text = i18NStr.HELP_MAHJONGRULES
    self.uiElemsBinder.lan_Text[3].text = i18NStr.HELP_FOMATSMODES
    self.uiElemsBinder.lan_Text[4].text = i18NStr.HELP_MAHJONGRULES_YAKUHAN
    self.uiElemsBinder.lan_Text[5].text = i18NStr.HELP_MAHJONGRULES_SCORING
    self.uiElemsBinder.lan_Text[6].text = i18NStr.PERSONAL_TAB_DUANWEI
    self.uiElemsBinder.lan_Text[7].text = i18NStr.PERSONAL_TAB_MATCH
    self.uiElemsBinder.lan_Text[8].text = i18NStr.PERSONAL_TAB_FRIEND
    self.uiElemsBinder.lan_Text[9].text = i18NStr.SETTINGS_TUTORIAL
    self.uiElemsBinder.lan_Text[10].text = i18NStr.study_lexicon
    self.uiElemsBinder.lan_Text[11].text = i18NStr.ONE_ROUND_ENTRANCE
    self.uiElemsBinder.lan_Text[12].text = i18NStr.TAI_MAHJONG_RANK_3
end

return M
