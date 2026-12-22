local UIViewBase = require "Modules/UIView/UIViewBase"

local ItemType = EnumDefine.ItemType
local VirtualItemID = EnumDefine.VirtualItemID

local GameTagConf = {
    [1] = {
        titleLan = "act_ak_2p_stats_1",
        dataKey = "maxWinTimes",
    },
    [2] = {
        titleLan = "act_ak_2p_stats_2",
        dataKey = "maxPoints",
    },
    [3] = {
        titleLan = "act_ak_2p_stats_3",
        dataKey = "maxGuessSuccessTimes",
    },
}

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type AK2PModel
    self.ak2pModel = GameModules.ModelMgr:GetModel(EModelType.AK2PModel)

    ---@type LobbyModel
    self.lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)

    self.progressItems = {}
    for i, v in ipairs(self.uiElemsBinder.progressItems) do
        self.progressItems[i] = CommonHelper.GetUIElemBinder(v)
    end

    self.userTotalInfo = nil
    self.curGameTag = nil
    self.data = nil
    self.curRewardTipsIndex = nil
end

function M:OnShow(data)
    self.ak2pModel:akGameConfig()
    self.ak2pModel:akGameProgress()
    self:SetGameTag(1)
    self:UpdateMatchBtnState()
end

function M:SetGameTag(gameTag)
    local conf = GameTagConf[gameTag]
    self.curGameTag = gameTag
    self.uiElemsBinder.highRecordTypeText.text = i18NStr[conf.titleLan]
    self.uiElemsBinder.highRecordValueText.text = self.gameConfig and self.gameConfig[conf.dataKey] or 0
end

function M:UpdateProgressItem(item, data)
    local status = data.status
    item.default:SetActive(status ~= EnumDefine.TaskStatus.Finish and status ~= EnumDefine.TaskStatus.Received)
    item.canGet:SetActive(status == EnumDefine.TaskStatus.Finish)
    item.got:SetActive(status == EnumDefine.TaskStatus.Received)
end

function M:ShowRewardTips(index)
    if not self.data then
        return
    end
    self.curRewardTipsIndex = index
    local uiElemsBinder = self.uiElemsBinder

    local data = self.data.progressList[index]
    local award = data.awardList[1]
    local itemId = award.itemId
    local cfg = Configuration.item_config[itemId]

    local iconComp = uiElemsBinder.rewardTipsItemIcon
    iconComp.sprite = UIHelper.LoadItemIcon(cfg, 0, self.uiResLoaderCmptCache)
    iconComp:SetNativeSize()

    local itemType = cfg.type
    local scale = 1
    if itemType == ItemType.Tablecloth then
        scale = 0.96
    elseif itemType == ItemType.SpecialEffect or itemType == ItemType.LiZhiEffect then
        scale = 0.96
    elseif itemType == ItemType.TableEdge then
        scale = 0.75
    elseif itemType == ItemType.SceneEffect or itemType == ItemType.HallBg then
        scale = 0.96
    else
        scale = 0.7
    end
    iconComp.transform.localScale = Vector3.one * scale

    local isCanEquip = CommonHelper.IsEquip(itemType)
    local count = award.count
    local numStr = (isCanEquip or count <= 0) and "" or count
    if itemId == VirtualItemID.Coin or itemId == VirtualItemID.Ticket or itemId == VirtualItemID.OutfitTokens then
        if numStr ~= "" then
            numStr = FormatUtil.FormatAmout7(numStr)
        end
    end
    uiElemsBinder.rewardTipsNumTxt.text = numStr

    uiElemsBinder.rewardTipsProgressText.text = index * 25 .. "%"
    uiElemsBinder.rewardTips:SetActive(true)

    uiElemsBinder.rewardTips.transform.position = uiElemsBinder.progressItems[index].transform.position
end

function M:UpdateMatchBtnState()
    local uiElemsBinder = self.uiElemsBinder
    local statusData = self.lobbyModel:GetAK2PStatus()
    local isMatching = statusData ~= nil and statusData.is_matching
    uiElemsBinder.matchIcon:SetActive(not isMatching)
    uiElemsBinder.matchingIcon:SetActive(isMatching)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.backBtn, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.homeBtn, self.OnHomeBtnClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.ruleButton, self.OnRuleButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.helpButton, self.OnHelpButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.friendBtn, self.OnFriendBtnClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.matchBtn, self.OnMatchBtnClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.rankBtn, self.OnRankBtnClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.highRecordSwitchBtn, self.OnHighRecordSwitchBtnClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.rewardTipsItem, self.OnRewardTipsItemClick)

    for i, v in ipairs(self.progressItems) do
        UITools.AddSelfClickHandleSafe(self, v.icon, self.OnProgressItemClick, i)
    end

    uiElemsBinder.rayCastMask.onPointEvent = function()
        if uiElemsBinder.rewardTips.activeSelf  then
            uiElemsBinder.rewardTips:SetActive(false)
        end
    end

    Event.AddSelfListener(self, NetEvt.akGameConfig, self.OnAKGameConfig)
    Event.AddSelfListener(self, NetEvt.akGameSign, self.OnAKGameSign)
    Event.AddSelfListener(self, NetEvt.akGameCancel, self.OnAKGameCancel)
    Event.AddSelfListener(self, NetEvt.akGameProgress, self.OnAKGameProgress)
    Event.AddSelfListener(self, NetEvt.s2c_cmd_enter_room, self.OnS2CCMDEnterRoom)
    Event.AddSelfListener(self, NetEvt.akReceiveTaskAward, self.OnAkReceiveTaskAward)
end

function M:OnClickClose()
    self.ak2pModel:akInfo()

    if not UIHelper.IsViewShow(UIViewDef.AK2PActivityMain) then
        UIHelper.ShowView(UIViewDef.AK2PActivityMain)
    end

    self:Close()
end

function M:OnHomeBtnClick()
    self.ak2pModel:CloseAllPanel()
end

function M:OnRuleButtonClick()
    UIHelper.ShowView(UIViewDef.AK2PGameRule)
end

function M:OnHelpButtonClick()
    UIHelper.ShowView(UIViewDef.AK2PGameHelp)
end

function M:OnFriendBtnClick()
    UIHelper.ShowView(UIViewDef.AK2PFriendCreate)
end

function M:OnMatchBtnClick()
    if self.gameConfig == nil then
        return
    end

    local statusData = self.lobbyModel:GetAK2PStatus()
    if statusData and statusData.is_matching then
        self.ak2pModel:akGameCancel(statusData.matchID, statusData.configID)
    else
        self.ak2pModel:akGameSign(self.gameConfig.id)
        CommonHelper.GameFlowLog("activity_ak_2p_start")
    end
end

function M:OnRankBtnClick()
    UIHelper.ShowView(UIViewDef.AK2PRank)
end

function M:OnHighRecordSwitchBtnClick()
    local gameTag = self.curGameTag + 1
    if gameTag > #GameTagConf then
        gameTag = 1
    end
    self:SetGameTag(gameTag)
end

function M:OnRewardTipsItemClick(go)
    local data = self.data.progressList[self.curRewardTipsIndex]
    local award = data.awardList[1]
    CommonHelper.ShowItemTips(go, award.itemId, award.category)
end

function M:OnProgressItemClick(go, index)
    local data = self.data.progressList[index]
    if data.status == EnumDefine.TaskStatus.Finish then
        self.ak2pModel:akReceiveTaskAward(data.id, 2)
    else
        self:ShowRewardTips(index)
    end
end

function M:OnAKGameConfig(data)
    self.gameConfig = data
    self:SetGameTag(self.curGameTag or 1)
end

function M:OnAKGameSign()
    self:UpdateMatchBtnState()
end

function M:OnAKGameCancel()
    self:UpdateMatchBtnState()
end

function M:OnAKGameProgress(data)
    self.data = data

    local maxTimes = data.progressList[#data.progressList].awardTimes

    local progress = Mathf.Clamp(data.allTimes / maxTimes, 0, 1)
    self.uiElemsBinder.progressSlider.value = progress

    for i, v in ipairs(data.progressList) do
        local item = self.progressItems[i]
        self:UpdateProgressItem(item, v)
    end
end

function M:OnS2CCMDEnterRoom()
    self:UpdateMatchBtnState()
end

function M:OnAkReceiveTaskAward(data)
    self.ak2pModel:akGameProgress()
    CommonHelper.ShowReward(data)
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

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M