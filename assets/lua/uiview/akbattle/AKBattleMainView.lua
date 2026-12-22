local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

local BubbleConfig = {
    [EnumDefine.EastWestBattleTeam.East] = {
        roleId = 20010,
        soundId = 6001,
    },
    [EnumDefine.EastWestBattleTeam.West] = {
        roleId = 20011,
        soundId = 6001,
    },
}

local RoleImgColor = {
    Normal = Color.New(1,1,1,1),
    Gray = Color.New(0.5,0.5,0.5,1),
}

local REFRESH_TIME = 30

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type AKBattleModel
    self.akBattleModel = GameModules.ModelMgr:GetModel(EModelType.AKBattleModel)

    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)

    self.data = nil
    self.isOnSelectTeam = false
    self.curTeam = nil
end

function M:OnShow(data)
    csharp.PlayerPrefs.SetInt(PrefsKey.is_first_enter_akbattle, 0)

    self.akBattleModel:eastWestBattleInfo()
    self.data = self.akBattleModel:GetActivityInfo()
    if self.data then
        self:UpdateView()
    end
    self.updateTimer = Timer.New(function()
        self:RefreshProgress()
    end, REFRESH_TIME, -1)
    self.updateTimer:Start()
end

function M:RefreshProgress()
    if not self.data or self.data.team == EnumDefine.EastWestBattleTeam.None then
        return
    end

    self.akBattleModel:eastWestBattleInfo()
end

function M:UpdateView()
    local uiElemsBinder = self.uiElemsBinder
    local data = self.data

    local isHasTeam = data.team ~= EnumDefine.EastWestBattleTeam.None

    uiElemsBinder.selectButton:SetActive(not isHasTeam)
    uiElemsBinder.switchButtons:SetActive(false)
    uiElemsBinder.redJoinButton:SetActive(false)
    uiElemsBinder.blueJoinButton:SetActive(false)
    uiElemsBinder.pkBar:SetActive(isHasTeam)
    uiElemsBinder.shareButton:SetActive(isHasTeam)
    uiElemsBinder.rankingButton:SetActive(isHasTeam)
    uiElemsBinder.shareTips:SetActive(isHasTeam and not data.shareAwardsReceived)

    uiElemsBinder.redRole.color = RoleImgColor.Normal
    uiElemsBinder.blueRole.color = RoleImgColor.Normal

    if isHasTeam then
        local isEast = data.team == EnumDefine.EastWestBattleTeam.East

        uiElemsBinder.redSelected:SetActive(isEast)
        uiElemsBinder.blueSelected:SetActive(not isEast)

        self:UpdateProgress()
    end
end

function M:UpdateProgress()
    local uiElemsBinder = self.uiElemsBinder
    local data = self.data

    local eastScore = data.teamScoreInfo[tostring(EnumDefine.EastWestBattleTeam.East)]
    local westScore = data.teamScoreInfo[tostring(EnumDefine.EastWestBattleTeam.West)]
    local totalScore = eastScore + westScore
    local eastScoreRatio = totalScore > 0 and eastScore / totalScore or 0.5
    local westScoreRatio = 1 - eastScoreRatio

    uiElemsBinder.redSlider.value = eastScoreRatio
    uiElemsBinder.blueSlider.value = westScoreRatio

    local eastScorePercent = math.floor(eastScoreRatio * 100 + 0.5)
    local westScorePercent = 100 - eastScorePercent

    uiElemsBinder.redProgressText.text = eastScorePercent .. "%"
    uiElemsBinder.blueProgressText.text = westScorePercent .. "%"
end

function M:PlayBubble(team)
    local uiElemsBinder = self.uiElemsBinder

    local config = BubbleConfig[team]
    local bubbleRoot = team == EnumDefine.EastWestBattleTeam.East and uiElemsBinder.redBubbleRoot or uiElemsBinder.blueBubbleRoot

    self:StopBubble()

    uiElemsBinder.bubble:SetActive(true)
    uiElemsBinder.bubble.transform.position = bubbleRoot.position
    local key = CommonHelper.GetSoundContentName(config.roleId, 0, 0, config.soundId)
    uiElemsBinder.bubbleText.text = i18NStr[key]

    local len = SoundManager.PlayWithRole(config.roleId, 0, 0, config.soundId, SoundType.Voice)
    self.bubbleTimer = Timer.New(function()
        uiElemsBinder.bubble:SetActive(false)
    end, len, 1)
    self.bubbleTimer:Start()
end

function M:StopBubble()
    SoundManager.StopAudioByType(SoundType.Voice)
    self.uiElemsBinder.bubble:SetActive(false)
    if self.bubbleTimer then
        self.bubbleTimer:Stop()
        self.bubbleTimer = nil
    end
end

function M:SwitchTeam(team)
    if not self.isOnSelectTeam or self.curTeam == team then
        return
    end

    self.curTeam = team
    local uiElemsBinder = self.uiElemsBinder

    local isEast = team == EnumDefine.EastWestBattleTeam.East
    uiElemsBinder.redJoinButton:SetActive(isEast)
    uiElemsBinder.blueJoinButton:SetActive(not isEast)

    uiElemsBinder.redSwitchMask:SetActive(isEast)
    uiElemsBinder.blueSwitchMask:SetActive(not isEast)

    uiElemsBinder.redRole.color = isEast and RoleImgColor.Normal or RoleImgColor.Gray
    uiElemsBinder.blueRole.color = isEast and RoleImgColor.Gray or RoleImgColor.Normal

    self:PlayBubble(team)
end

function M:StartSelectTeam()
    self.isOnSelectTeam = true
    self.curTeam = nil

    local uiElemsBinder = self.uiElemsBinder

    uiElemsBinder.selectButton:SetActive(false)
    uiElemsBinder.switchButtons:SetActive(true)
    self:SwitchTeam(EnumDefine.EastWestBattleTeam.East)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.backButton, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.ruleButton, self.OnRuleButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.shareButton, self.OnShareButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.awardButton, self.OnAwardButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.rankingButton, self.OnRankingButtonClick)

    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.redSwitchButton, self.OnSwitchTeamButtonClick, EnumDefine.EastWestBattleTeam.East)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.blueSwitchButton, self.OnSwitchTeamButtonClick, EnumDefine.EastWestBattleTeam.West)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.redRoleButton, self.OnSwitchTeamButtonClick, EnumDefine.EastWestBattleTeam.East)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.blueRoleButton, self.OnSwitchTeamButtonClick, EnumDefine.EastWestBattleTeam.West)

    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.redJoinButton, self.OnJoinButtonClick, EnumDefine.EastWestBattleTeam.East)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.blueJoinButton, self.OnJoinButtonClick, EnumDefine.EastWestBattleTeam.West)

    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.selectButton, self.OnSelectButtonClick)

    Event.AddSelfListener(self, NetEvt.eastWestBattleInfo, self.OnEastWestBattleInfo)
    Event.AddSelfListener(self, NetEvt.eastWestBattleChoose, self.OnEastWestBattleChoose)
end

function M:OnClickClose()
    self:Close()
end

function M:OnRuleButtonClick()
    UIHelper.ShowView(UIViewDef.AKBattleRule)
end

function M:OnShareButtonClick()
    self.uiElemsBinder.shareTips:SetActive(false)
    UIHelper.ShowView(UIViewDef.AKBattleShare)
end

function M:OnAwardButtonClick()
    UIHelper.ShowView(UIViewDef.AKBattleAward)
end

function M:OnRankingButtonClick()
    UIHelper.ShowView(UIViewDef.AKBattleRanking)
end

function M:OnSwitchTeamButtonClick(go, team)
    self:SwitchTeam(team)
end

function M:OnJoinButtonClick(go, team)
    local tips = i18NStr["ACTIVITY_AK_EW_JOIN_TIPS" .. team]
    CommonHelper.ShowConfirm(tips, function()
        self.isOnSelectTeam = false
        self.akBattleModel:eastWestBattleChoose(team)
    end)
end

function M:OnSelectButtonClick()
    self:StartSelectTeam()
end

function M:OnEastWestBattleInfo(data)
    self.data = data
    self:UpdateView()
end

function M:OnEastWestBattleChoose()
    self.akBattleModel:eastWestBattleInfo()
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.data = nil
    self:StopBubble()

    if self.updateTimer then
        self.updateTimer:Stop()
        self.updateTimer = nil
    end

    self.activityModel:activityList()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)

    self.uiElemsBinder.timeText.text = DateUtil.TransLocalTimeByStr(i18NStr.act_ak_main_time)
end

return M