local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

local BubbleConfig = {
    [20008] = {
        5001,
        5002,
    },
    [20009] = {
        5001,
        4007,
    },
    [20010] = {
        4007,
        5002,
    },
    [20011] = {
        5003,
        5005,
    },
}
local RoleConfig = {
    20008,
    20009,
    20010,
    20011,
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type AK2PModel
    self.ak2pModel = GameModules.ModelMgr:GetModel(EModelType.AK2PModel)

    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)

    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)

    self.curRoleId = nil
    self.curBubbleIndex = nil
    self.akInfoData = nil
    self.roleGo = nil
    self.bubbleTimer = nil
end

function M:OnShow(data)
    self.akInfoData = self.ak2pModel:GetAKInfoData()
    if self.akInfoData then
        self:ChangeRole(self.akInfoData.roleId)
    end

    self.ak2pModel:akInfo()
    self:OnCurrencyChange()
    self.ak2pModel:PlayActivityBgMusic()
end

function M:ChangeRole(roleId)
    if not roleId or roleId == 0 then
        roleId = RoleConfig[1]
    end

    if self.akInfoData and self.akInfoData.roleId ~= roleId then
        self.ak2pModel:akChangeRole(roleId)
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
    uiElemsBinder.bubbleText.text = i18NStr[key]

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
end

function M:UnloadRole()
    if not self.roleGo then
        return
    end

    FunctionUtil.destroy(self.roleGo)
    self.roleGo = nil
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.ruleButton, self.OnRuleButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.helpButton, self.OnHelpButtonClick)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.fragmentButton, self.OnCurrencyClick, EnumDefine.ItemID.AKFragment)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.fragmentAddBtn, self.OnFragmentAddButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.stakesButton, self.OnCurrencyClick, EnumDefine.ItemID.AKStakes)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.storyButton, self.OnStoryButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.taskButton, self.OnTaskButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.shopButton, self.OnShopButtonClick)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.enterButton, self.OnEnterButtonClick)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.switchRoleButton, self.OnSwitchRoleButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.roleRoot.gameObject, self.OnRoleClick)

    Event.AddSelfListener(self, NetEvt.akInfo, self.OnAkInfo)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCurrencyChange)
end

function M:OnClickClose()
    self:Close()
    CommonHelper.GameFlowLog("activity_ak_home_back_click")
end

function M:OnRuleButtonClick()
    UIHelper.ShowView(UIViewDef.AK2PRule)
    CommonHelper.GameFlowLog("activity_ak_home_rule_click")
end

function M:OnHelpButtonClick()
    UIHelper.ShowView(UIViewDef.AK2PHelp)
    CommonHelper.GameFlowLog("activity_ak_home_info_click")
end

function M:OnCurrencyClick(go, itemId)
    self.ak2pModel:OpenCurrencyTips(go, itemId)
end

function M:OnFragmentAddButtonClick()
    UIHelper.ShowView(UIViewDef.AK2PTask)
end

function M:OnStoryButtonClick()
    UIHelper.ShowView(UIViewDef.AK2PStory)
    CommonHelper.GameFlowLog("activity_ak_home_story_click")
end

function M:OnTaskButtonClick()
    UIHelper.ShowView(UIViewDef.AK2PTask)
    CommonHelper.GameFlowLog("activity_ak_home_mission_click")
end

function M:OnShopButtonClick()
    UIHelper.ShowView(UIViewDef.AK2PShop)
    CommonHelper.GameFlowLog("activity_ak_home_store_click")
end

function M:OnEnterButtonClick()
    UIHelper.ShowView(UIViewDef.AK2PMain)
    CommonHelper.GameFlowLog("activity_ak_home_game_click")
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
    CommonHelper.GameFlowLog("activity_ak_home_change_click")
end

function M:OnRoleClick()
    self:PlayBubble()
end

function M:OnAkInfo(data)
    self.akInfoData = data

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.gameRedDot:SetActive(data.redPointGame)
    uiElemsBinder.storyRedDot:SetActive(data.redPointStory)
    uiElemsBinder.taskRedDot:SetActive(data.redPointTask)
    uiElemsBinder.shopRedDot:SetActive(data.redPointShop)

    if not self.curRoleId then
        self:ChangeRole(data.roleId)
    end

    if data.isFirst then
        self.ak2pModel:PlayStory(false, 1, true)
    end
end

function M:OnCurrencyChange()
    local uiElemsBinder = self.uiElemsBinder

    local fragmentCnt = self.bagpackModel:GetItemNum(EnumDefine.ItemID.AKFragment)
    uiElemsBinder.fragmentText.text = FormatUtil.FormatAmout7(fragmentCnt)

    local stakesCnt = self.bagpackModel:GetItemNum(EnumDefine.ItemID.AKStakes)
    uiElemsBinder.stakesText.text = FormatUtil.FormatAmout7(stakesCnt)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self:StopBubble()
    self:UnloadRole()
    GameHelper.PlayDefaultBGM()
    self.activityModel:activityList()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)

    self.uiElemsBinder.timeText.text = DateUtil.TransLocalTimeByStr(i18NStr.act_ak_main_time_color)
end

return M