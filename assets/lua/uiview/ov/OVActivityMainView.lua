local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

local BubbleConfig = {
    [20012] = {
        3001,
        4009,
    },
    [10045] = {
        5001,
        5002,
    },
    [10046] = {
        3002,
        5010,
    },
    [10047] = {
        3005,
        4010,
    },
}

local RoleConfig = {
    20012,
    10045,
    10046,
    10047,
}

local RoleOffsetConfig = {
    [20012] = {
        pos = {x = 33, y = -1112},
        scale = 0.55
    },
    [10045] = {
        pos = {x = 92, y = -1287},
        scale = 0.62
    },
    [10046] = {
        pos = {x = 50, y = -1141},
        scale = 0.55
    },
    [10047] = {
        pos = {x = 66, y = -1327},
        scale = 0.68
    },
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type OVModel
    self.ovModel = GameModules.ModelMgr:GetModel(EModelType.OVModel)

    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)

    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)

    self.curRoleId = nil
    self.curBubbleIndex = nil
    self.data = nil
    self.roleGo = nil
    self.bubbleTimer = nil
end

function M:OnShow(data)
    self.data = self.ovModel:GetActivityData()
    if self.data then
        self:ChangeRole(self.data.roleId)
    end

    self.ovModel:RefreshBGM()
    self.ovModel:ovActivityInfo()
    self:RefreshView()
    self:OnCurrencyChange()
end

function M:ChangeRole(roleId)
    if not roleId or roleId == 0 then
        roleId = RoleConfig[1]
    end

    if self.data and self.data.roleId ~= roleId then
        self.ovModel:ovChangeRole(roleId)
    end

    self.curRoleId = roleId
    local bubbleList = BubbleConfig[roleId]
    self.curBubbleIndex = math.random(1, #bubbleList)

    self:LoadRole(roleId)

    self:PlayBubble()
end

function M:PlayBubble()
    local uiElemsBinder = self.uiElemsBinder
    local bubbleList = BubbleConfig[self.curRoleId]
    self.curBubbleIndex = self.curBubbleIndex == 1 and 2 or 1
    local soundId = bubbleList[self.curBubbleIndex]

    self:StopBubble()

    uiElemsBinder.bubble:SetActive(true)
    local key = CommonHelper.GetSoundContentName(self.curRoleId, 0, 0,soundId)
    --uiElemsBinder.bubbleText.text = i18NStr[key]
    uiElemsBinder.bubbleText:OnTextValueChanged(i18NStr[key])

    local len = SoundManager.PlayWithRole(self.curRoleId, 0, 0, soundId, SoundType.Voice)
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

function M:LoadRole(roleId)
    self:UnloadRole()

    local resName = CommonHelper.GetSpineResName(roleId,0, 0)
    local rolePrefab = self.uiResLoaderCmptCache:LoadPrefab(EResType.Spine, resName)
    self.roleGo = FunctionUtil.newObject(rolePrefab, self.uiElemsBinder.roleRoot)

    local offsetConfig = RoleOffsetConfig[roleId]
    self.roleGo.transform.localPosition = Vector3.New(offsetConfig.pos.x, offsetConfig.pos.y, 0)
    self.roleGo.transform.localScale = Vector3.one * offsetConfig.scale
end

function M:UnloadRole()
    if not self.roleGo then
        return
    end

    FunctionUtil.destroy(self.roleGo)
    self.roleGo = nil
end

function M:RefreshView()
    if not self.data then
        return
    end

    local uiElemsBinder = self.uiElemsBinder

    uiElemsBinder.gameRedPoint:SetActive(self.data.redPointGame)
    uiElemsBinder.taskRedPoint:SetActive(self.data.redPointTask)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.closeButton, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.helpButton, self.OnHelpButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.ruleButton, self.OnRuleButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.storyButton, self.OnStoryButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.taskButton, self.OnTaskButtonClick)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.switchRoleButton, self.OnSwitchRoleButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.roleRoot.gameObject, self.OnRoleClick)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.battleButton, self.OnBattleButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.gameButton, self.OnGameButtonClick)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.currency, self.OnCurrencyClick)

    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCurrencyChange)
    Event.AddSelfListener(self, NetEvt.ovActivityInfo, self.OnOVActivityInfo)
end

function M:OnClickClose()
    self:Close()
    CommonHelper.GameFlowLog("activity_ov_home_btn_back_click")
end

function M:OnHelpButtonClick()
    UIHelper.ShowView(UIViewDef.OVHelp)
end

function M:OnRuleButtonClick()
    UIHelper.ShowView(UIViewDef.OVRule)
end

function M:OnStoryButtonClick()
    UIHelper.ShowView(UIViewDef.OVStory)
end

function M:OnTaskButtonClick()
    UIHelper.ShowView(UIViewDef.OVTask)
    CommonHelper.GameFlowLog("activity_ov_home_btn_task_click")
end

function M:OnSwitchRoleButtonClick()
    local curRoleIndex = TableUtil.IndexOf(RoleConfig, self.curRoleId)
    if curRoleIndex < 0 then
        curRoleIndex = 0
    end

    curRoleIndex = curRoleIndex + 1
    if curRoleIndex > #RoleConfig then
        curRoleIndex = 1
    end
    self:ChangeRole(RoleConfig[curRoleIndex])
end

function M:OnRoleClick()
    self:PlayBubble()
end

function M:OnBattleButtonClick()
    local data = self.ovModel:GetActivityData()
    UIHelper.ShowView(UIViewDef.OVBattleMap, data)
    CommonHelper.GameFlowLog("activity_ov_home_btn_challenge_click")
end

function M:OnGameButtonClick()
    UIHelper.ShowView(UIViewDef.OVFlappyBirdGame)
    CommonHelper.GameFlowLog("activity_ov_home_btn_game_click")
end

function M:OnCurrencyClick(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    pos.x = pos.x - 0.15

    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.item_des_10087, pos)
    CommonHelper.GameFlowLog("activity_ov_home_btn_token_info_click")
end

function M:OnCurrencyChange()
    local cnt = self.bagpackModel:GetItemNum(EnumDefine.ItemID.OVCoin)
    self.uiElemsBinder.currencyText.text = FormatUtil.FormatAmout7(cnt)
end

function M:OnOVActivityInfo(data)
    self.data = data

    self:RefreshView()

    if not self.curRoleId then
        self:ChangeRole(data.roleId)
    end

    if data.isFirstView then
        self.ovModel:PlayStory(1, true)
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self:StopBubble()
    self:UnloadRole()
    self.ovModel:RefreshBGM()
    self.activityModel:activityList()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)

    self.uiElemsBinder.timeText.text = DateUtil.TransLocalTimeByStr(i18NStr.act_ov_time)
end

return M