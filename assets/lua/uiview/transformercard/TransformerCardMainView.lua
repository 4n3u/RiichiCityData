local SimpleListView = require "UIView.Common.SimpleListView"
local TimerTable = require "Common/TimerTable"
local TransformerCardRenderer = require "UIView/TransformerCard/TransformerCardRenderer"
local TransformerCardMapSkillItemRoot = require "UIView/TransformerCard/TransformerCardMapSkillItemRoot"
local TransformerCardEventSelect = require "UIView/TransformerCard/EventSelect/TransformerCardEventSelect"
local TransformerScoreChangeRenderer = require "UIView/TransformerCard/TransformerScoreChangeRenderer"
local UIViewBase = require "Modules/UIView/UIViewBase"
local PrefabLoader = require "Modules/Resource/PrefabLoader"

InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_DOWN = "ON_TRANSFORMER_CARD_TIPS_CLICK_DOWN"
InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_UP = "ON_TRANSFORMER_CARD_TIPS_CLICK_UP"
InternalEvt.ON_TRANSFORMER_CARD_SKILL_ITEM_SHAKE = "ON_TRANSFORMER_CARD_SKILL_ITEM_SHAKE"
InternalEvt.ON_TRANSFORMER_CARD_SKILL_UPGRADE = "ON_TRANSFORMER_CARD_SKILL_UPGRADE"
InternalEvt.ON_TRANSFORMER_CARD_ADD_NEW_SKILL = "ON_TRANSFORMER_CARD_ADD_NEW_SKILL"

---@class TransformerCardMainView
local M = class(UIViewBase)

local Cmd_Step_Index = {
    [NetEvt.cmd_transformer_base_settle] = 1,
    [NetEvt.cmd_transformer_card_settle] = 2,
    [NetEvt.cmd_transformer_lucky_settle] = 3,
    [NetEvt.cmd_transformer_global_settle] = 4,
    [NetEvt.cmd_transformer_init_action] = 5,
}

local Cmd_Step_Sort = {
    NetEvt.cmd_transformer_base_settle,
    NetEvt.cmd_transformer_card_settle,
    NetEvt.cmd_transformer_lucky_settle,
    NetEvt.cmd_transformer_global_settle,
    NetEvt.cmd_transformer_init_action,
}

local Bgm_Config = {
    [EnumDefine.TransformerMapNodeType.NormalGame] = "bgm_transformer_card_battle_1",
    [EnumDefine.TransformerMapNodeType.EliteGame] = "bgm_transformer_card_battle_1",
    [EnumDefine.TransformerMapNodeType.BossGame] = "bgm_transformer_card_battle_2",
}

local Single_Effect_Config = {
    [EnumDefine.TransformerCardSingleEffectType.RedFengLa] = { isAddOrSub = true, value = "500" },
    [EnumDefine.TransformerCardSingleEffectType.GoldFengLa] = { isAddOrSub = true, value = "1000" },
    [EnumDefine.TransformerCardSingleEffectType.ZhaDan] = { isAddOrSub = false, value = "3" },
    [EnumDefine.TransformerCardSingleEffectType.LianJi] = { isAddOrSub = false, value = "1.1" },
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.prefabLoader = PrefabLoader.new()
    self.timerTable = TimerTable.new()
    self.tipsTimerTable = TimerTable.new()
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)

    local uiElemsBinder = self.uiElemsBinder

    self.matchCardListView = SimpleListView.new(uiElemsBinder.matchCardListView, uiElemsBinder.matchCardItem, self.OnInitMatchCardItem, self.OnUpdateMatchCardItem, self)
    self.tingCardListView = SimpleListView.new(uiElemsBinder.tingCardListView, uiElemsBinder.tingMjItem, self.OnInitTingMjItem, self.OnUpdateTingMjItem, self)
    self.luckyCardListView = SimpleListView.new(uiElemsBinder.luckyCardListView, uiElemsBinder.luckyMjItem, self.OnInitLuckyMjItem, self.OnUpdateLuckyMjItem, self)
    self.yiListView = SimpleListView.new(uiElemsBinder.yiListView, uiElemsBinder.yiItem, self.OnInitYiItem, self.OnUpdateYiItem, self)

    self.handCardItemList = {}
    for i, v in ipairs(uiElemsBinder.handCardItemList) do
        self.handCardItemList[i] = TransformerCardRenderer.new(v, self.uiResLoaderCmptCache)
        if self.transformerCardModel.isPcPlatform then
            UITools.AddSelfOnPointerEnterHandle(self, v, self.OnHandCardItemTipsOpen, i)
            UITools.AddSelfOnPointerExitHandle(self, v, self.OnTipsClickUp)
        else
            UITools.AddSelfClickHandle(self, v, self.OnHandCardItemTipsOpen, i)
        end
    end

    self.chosseCardItemList = {}
    for i, v in ipairs(uiElemsBinder.chosseCardItemList) do
        self.chosseCardItemList[i] = TransformerCardRenderer.new(v, self.uiResLoaderCmptCache)
    end

    self.rollCardItemList = {}
    for i, v in ipairs(uiElemsBinder.rollCardItemList) do
        self.rollCardItemList[i] = TransformerCardRenderer.new(v, self.uiResLoaderCmptCache)
    end

    self.mjScoreChangeItemList = {}
    for i, v in ipairs(uiElemsBinder.mjScoreChangeItemList) do
        self.mjScoreChangeItemList[i] = TransformerScoreChangeRenderer.new(v, self.uiResLoaderCmptCache)
    end
    self.bossScoreChangeItem = TransformerScoreChangeRenderer.new(uiElemsBinder.bossScoreChangeItem, self.uiResLoaderCmptCache)

    self.skillItemRoot = TransformerCardMapSkillItemRoot.new(uiElemsBinder.skillItemRoot, self.uiResLoaderCmptCache)
    self.transformerCardEventSelect = TransformerCardEventSelect.new(self.uiElemsBinder.transformerCardEventSelect, self.uiResLoaderCmptCache, self)
    self.matchCardsGroup = {}
    self.isPlayRandCard = false
    self.roundScore = 0
end

function M:OnHandCardItemTipsOpen(go, index)
    local cardInfo = self.handCardItemList[index].cardInfo

    if cardInfo.singleEffect > 0 or #cardInfo.multiEffect > 0 then
        local args = { cardInfo = cardInfo }
        local offset = Vector2(0, go.transform.rect.height * 0.5)
        Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_DOWN, go, EnumDefine.TransformerCardTipsType.Card, args, offset)
    else
        Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_UP)
    end
end

function M:OnInitYiItem(itemInfo, params, index)
    if self.transformerCardModel.isPcPlatform then
        UITools.AddSelfOnPointerEnterHandle(self, itemInfo.itemGo, self.OnYiItemTipsOpen, index)
        UITools.AddSelfOnPointerExitHandle(self, itemInfo.itemGo, self.OnTipsClickUp)
    else
        UITools.AddSelfClickHandle(self, itemInfo.itemGo, self.OnYiItemTipsOpen, index)
    end
end

function M:OnUpdateYiItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder

    elemsBinder.yiNameText.text = self.transformerCardModel:GetLanguage("t_winning_hand_" .. data.yiType)

    local alpha = data.isConfirm and 1 or 0.5
    local color = Color.New(1, 1, 1, alpha)
    elemsBinder.yiNameText.color = color
    elemsBinder.line.color = color
    elemsBinder.line.enabled = not data.isShowBg
    elemsBinder.yiBg.enabled = data.isShowBg
    elemsBinder.animator:Play("Common_Ball", 0, data.isShowBg and 0 or 1)
    elemsBinder.animator:Update(0)

    if data.isShowBg then
        elemsBinder.yiBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardMain", data.yiType < 200 and "yi_bg1" or "yi_bg2")
    end
end

function M:OnYiItemTipsOpen(go, index)
    local data = self.yiListView.list_data[index]

    local desc = self.transformerCardModel:GetLanguage("t_winning_hand_des_" .. data.yiType)
    local args = { level = data.level, score = data.point, desc = desc }
    local offset = Vector2(0, -go.transform.rect.height * 0.5)
    Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_DOWN, go, EnumDefine.TransformerCardTipsType.Yi, args, offset)
end

function M:OnInitLuckyMjItem(itemInfo, params, index)
    itemInfo.mjItem = TransformerCardRenderer.new(itemInfo.itemGo, self.uiResLoaderCmptCache)
end

function M:OnUpdateLuckyMjItem(itemInfo, data, index)
    itemInfo.mjItem:UpdateData(data, self.curLuckyIndex == index)
end

function M:OnInitTingMjItem(itemInfo, params, index)
    itemInfo.mjItem = TransformerCardRenderer.new(itemInfo.itemGo, self.uiResLoaderCmptCache)
end

function M:OnUpdateTingMjItem(itemInfo, data, index)
    itemInfo.mjItem:UpdateData(data)
end

function M:OnInitMatchCardItem(itemInfo, params, index)
    itemInfo.mjGroupListView = SimpleListView.new(itemInfo.elemsBinder.mjGroupListView, self.uiElemsBinder.matchMjItem, self.OnInitMjGroupItem, self.OnUpdateMjGroupItem, self, index)
end

function M:OnUpdateMatchCardItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder

    itemInfo.mjGroupListView:UpdateListData(data.cards)

    FunctionUtil.SetCanvasGroupAlpha(elemsBinder.rootCanvasGroup, 1)
    itemInfo.itemGo.transform.localScale = Vector3.one

    local isSelected = self.matchCardSelected[index] == true
    elemsBinder.selected:SetActive(isSelected)
    elemsBinder.selectedUp:SetActive(isSelected)
end

function M:OnInitMjGroupItem(itemInfo, groupIndex, index)
    itemInfo.mjItem = TransformerCardRenderer.new(itemInfo.elemsBinder.mjItem, self.uiResLoaderCmptCache)
    UITools.AddSelfClickHandleSafe(self, itemInfo.itemGo, self.OnMatchCardItemClick, index, groupIndex)
    if self.transformerCardModel.isPcPlatform then
        UITools.AddSelfOnPointerEnterHandle(self, itemInfo.itemGo, self.OnMjGroupItemTipsOpen, index, groupIndex)
        UITools.AddSelfOnPointerExitHandle(self, itemInfo.itemGo, self.OnTipsClickUp)
    end
end

function M:OnUpdateMjGroupItem(itemInfo, data, index, groupIndex)
    itemInfo.mjItem:UpdateData(data)
end

function M:OnMjGroupItemTipsOpen(go, index, groupIndex)
    local roomInfo = self.transformerCardModel:GetRoomInfo()

    if roomInfo then
        local data = self.matchCardListView.list_data[groupIndex]
        local cardInfo = data.cards[index]

        if cardInfo and cardInfo.singleEffect > 0 or (not FunctionUtil.IsLuaNil(cardInfo.multiEffect) and #cardInfo.multiEffect > 0) then
            local args = { cardInfo = cardInfo }
            local offset = Vector2(0, go.transform.rect.height * 0.5)
            Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_DOWN, go, EnumDefine.TransformerCardTipsType.Card, args, offset)
        else
            Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_UP)
        end
    else
        Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_UP)
    end
end

function M:OnMatchCardItemClick(go, index, groupIndex)
    if not self:IsCanChooseOrDiscard() then
        CommonHelper.ShowTips(self.transformerCardModel:GetLanguage("t_gameplay_tips_4"))
        return
    end

    if not self.matchCardSelected[groupIndex] then
        self.matchCardSelected[groupIndex] = true
    else
        self.matchCardSelected[groupIndex] = nil
    end
    self.matchCardListView:ReloadDatas()
    self:UpdateDiacardButtonState()
    self:UpdateChooseButtonState()
    if not self.transformerCardModel.isPcPlatform then
        self:OnMjGroupItemTipsOpen(go, index, groupIndex)
    end
end

function M:UpdateDiacardButtonState()
    local uiElemsBinder = self.uiElemsBinder

    local isShowBtn = true
    if not next(self.matchCardSelected) then
        isShowBtn = false
    else
        local roomInfo = self.transformerCardModel:GetRoomInfo()
        local time = roomInfo and roomInfo.remainChangeTimes or 0
        isShowBtn = time > 0
        uiElemsBinder.diacardCntText.text = time
    end

    uiElemsBinder.diacardButton:SetActive(isShowBtn)
end

function M:UpdateChooseButtonState()
    local uiElemsBinder = self.uiElemsBinder

    self.isCanChoose = false

    local selectedCnt = TableUtil.TableLen(self.matchCardSelected)
    if (selectedCnt > 0 and selectedCnt <= 2) then
        local roomInfo = self.transformerCardModel:GetRoomInfo()

        local cardCnt = 0
        for k, v in pairs(self.matchCardSelected) do
            cardCnt = cardCnt + #self.matchCardsGroup[k].cards
        end

        if (cardCnt == 4) then
            self.transformerCardModel:GetTingInfo(self:GetSelectedMatchCardIds())
        else
            uiElemsBinder.tingRoot:SetActive(false)
            uiElemsBinder.chooseButton:SetActive(true)
            uiElemsBinder.chooseTips:SetActive(true)
            uiElemsBinder.yiRoot:SetActive(false)

            uiElemsBinder.haveYiRoot:SetActive(false)
            uiElemsBinder.notHaveYiRoot:SetActive(false)

            FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.chooseButtonCanvasGroup, 0.5)
        end
    else
        uiElemsBinder.chooseButton:SetActive(false)
        uiElemsBinder.tingRoot:SetActive(false)
        uiElemsBinder.yiRoot:SetActive(false)
        uiElemsBinder.chooseTips:SetActive(false)
    end
end

function M:UpdateTingInfo(data)
    local uiElemsBinder = self.uiElemsBinder

    self.isCanChoose = data.isTing
    local hasTingInfo = #data.tingCards > 0
    uiElemsBinder.tingRoot:SetActive(hasTingInfo)
    uiElemsBinder.chooseButton:SetActive(true)
    uiElemsBinder.yiRoot:SetActive(hasTingInfo)
    uiElemsBinder.chooseTips:SetActive(not self.isCanChoose)

    uiElemsBinder.haveYiRoot:SetActive(true)
    uiElemsBinder.notHaveYiRoot:SetActive(false)

    FunctionUtil.SetCanvasGroupAlpha(uiElemsBinder.chooseButtonCanvasGroup, self.isCanChoose and 1 or 0.5)

    if hasTingInfo then
        self.tingCardListView:UpdateListData(data.tingCards)

        local yiInfos = {}
        for k, v in pairs(data.huInfo) do
            table.insert(yiInfos, {
                yiType = k,
                point = v.point,
                isConfirm = v.type == 1,
                isShowBg = false,
                level = v.level,
            })
        end
        self:SortYiInfoList(yiInfos)
        self.yiListView:UpdateListData(yiInfos)
        uiElemsBinder.roundScoreText.text = data.huMinPoint
        uiElemsBinder.minTips:SetActive(true)
    end
end

function M:IsCanChooseOrDiscard()
    return self.transformerCardModel:IsCanChooseOrDiscard() and not self.isPlayRandCard
end

function M:SortYiInfoList(yiInfos)
    table.sort(yiInfos, function(a, b)
        if a.isConfirm ~= b.isConfirm then
            return a.isConfirm
        else
            return a.yiType < b.yiType
        end
    end)
end

function M:OnShow()
    self:InitGame()
    self.transformerCardModel:transformerUserBasicInfo(true)
end

function M:OnRefresh()
    self:InitGame()
end

function M:InitGame()
    self:RefreshSpeed(1)
    self.isWaitNext = false
    self.isWaitBattle = false
    self.cmdStepDict = {}
    self.curStepIndex = 1
    self.isCanChoose = false
    self:OnSkillItemUpgrade(false)
    if self.transformerCardModel:IsOnGame() then
        self:LoadRole()
        self:RefreshView()
    else
        self:Close()
    end
end

function M:RefreshSpeed(speed)
    self.speed = speed
    self.speedFactor = 1 / self.speed
end

function M:ReinitGameData()
    self.isWaitNext = true
    self.transformerCardModel:ClearSettlementData()
    self.transformerCardModel:InitGameData()
end

function M:LoadRole()
    self:UnloadRole()

    local roleInfo = self.transformerCardModel:GetRoleInfo()

    local resName = CommonHelper.GetSpineResName(roleInfo.roleId, 0, nil)
    local role_prfab = self.prefabLoader:Load(EResType.Spine, resName)
    self.roleGo = FunctionUtil.newObject(role_prfab, self.uiElemsBinder.roleNode)
end

function M:UnloadRole()
    if self.roleGo ~= nil then
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
    end
end

function M:RefreshView()
    Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_UP)

    local isOnRoom = self.transformerCardModel:IsOnRoom()

    local uiElemsBinder = self.uiElemsBinder

    local curFlowAnim
    if isOnRoom and not uiElemsBinder.gameFlowRoot.activeSelf then
        curFlowAnim = uiElemsBinder.gameFlowRootAnim
    elseif not isOnRoom and not uiElemsBinder.mapFlowRoot.activeSelf then
        curFlowAnim = uiElemsBinder.mapFlowRootAnim
    end

    uiElemsBinder.gameFlowRoot:SetActive(isOnRoom)
    uiElemsBinder.mapFlowRoot:SetActive(not isOnRoom)

    if curFlowAnim then
        curFlowAnim:Update(0)
    end

    local nodeInfo = self.transformerCardModel:GetCurNodeInfo()
    local basicInfo = self.transformerCardModel:GetBasicInfo()

    uiElemsBinder.levelTitleText.text = self.transformerCardModel:GetCurLevelName()

    uiElemsBinder.bossNameText.text = self.transformerCardModel:GetEnemyName(nodeInfo.modeEffectId, nodeInfo.type, basicInfo.mode)
    uiElemsBinder.bossDescText.text = self.transformerCardModel:GetEnemyDesc(nodeInfo.modeEffectId, nodeInfo.type)

    local iconKey = (basicInfo.mode == EnumDefine.TransformerGameMode.Normal and "enemy_icon_" or "enemy_endless_icon_") .. nodeInfo.type
    uiElemsBinder.bossIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardEnemyIcon", iconKey)
    uiElemsBinder.deckCntText.text = self.transformerCardModel:GetBattleCardCnt()

    self:OnSkillListChange()

    if isOnRoom then
        self:GameFlow()
    else
        self:MapFlow()
    end
    self:SwitchBGM()
end

function M:SwitchBGM()
    local nodeInfo = self.transformerCardModel:GetCurNodeInfo()
    local bgm = Bgm_Config[nodeInfo.type]
    if not SoundManager.IsPlayActBgMusic(bgm) then
        SoundManager.PlayActBgMusic(bgm)
    end
end

function M:GameFlow()
    local uiElemsBinder = self.uiElemsBinder

    local roomInfo = self.transformerCardModel:GetRoomInfo()
    local round = roomInfo.maxActionTimes - roomInfo.remainActionTimes + 1
    uiElemsBinder.targetScoreText.text = roomInfo.targetPoint

    local initActionData = self.transformerCardModel:GetInitActionData()
    if initActionData then
        -- TODO 如果有场地效果则先表现场地效果
        self.transformerCardModel:AddLog("【回合开始】", true)

        --print("---------------->>> 播放初始效果表现")
        self.transformerCardModel:ClearInitActionData()

        if roomInfo.maxActionTimes == roomInfo.remainActionTimes and roomInfo.modeEffectId > 0 then
            UIHelper.ShowView(UIViewDef.TransformerCardBoss)
        end

        local waitTime = 0
        waitTime = self:PlayEvents(initActionData.events, EnumDefine.TransformerEventTriggerType.BeforeSettle, waitTime)
        waitTime = self:PlayEvents(initActionData.events, EnumDefine.TransformerEventTriggerType.AfterSettle, waitTime)

        self:RefreshView()
    else
        --print("---------------->>> 战斗")
        self:UpdateTotalScore(roomInfo.totalPoint)
        self:UpdateRemainActionTimes(round ~= 1)
        --uiElemsBinder.stepCntText.text = roomInfo.remainActionTimes

        self.transformerCardModel:AddLog(string.format("关卡:%s  回合:%s  房间号:%s", self.transformerCardModel:GetCurLevelName(), round, roomInfo.roomId))
        self:UpdateRandCardType()

        self:MatchCardAddLog()

        self:UpdateMatchCards()
        self:UpdateHandCards()

        local globalSettleData = self.transformerCardModel:GetGlobalSettleData()
        if globalSettleData and not self:HasCmdStep() then
            self:AddCmdStep(NetEvt.cmd_transformer_global_settle, globalSettleData, true)
        end
    end
end

function M:UpdateRemainActionTimes(isPlayAnim)
    local roomInfo = self.transformerCardModel:GetRoomInfo()
    self.uiElemsBinder.stepCntText.text = roomInfo.remainActionTimes
    if isPlayAnim then
        self.uiElemsBinder.stepCntTextRoot:Play("StepCntTextRoot", 0, 0)
    else
        self.uiElemsBinder.stepCntTextRoot:Play("StepCntTextRoot_Default", 0, 0)
    end
end

function M:UpdateRandCardType()
    local uiElemsBinder = self.uiElemsBinder
    local roomInfo = self.transformerCardModel:GetRoomInfo()

    local wanCnt = roomInfo.randCardType[tostring(EnumDefine.TransformerBattleCardType.Wang)] or 0
    local tongCnt = roomInfo.randCardType[tostring(EnumDefine.TransformerBattleCardType.Tong)] or 0
    local suoCnt = roomInfo.randCardType[tostring(EnumDefine.TransformerBattleCardType.Suo)] or 0
    local ziCnt = roomInfo.randCardType[tostring(EnumDefine.TransformerBattleCardType.Zi)] or 0

    uiElemsBinder.wanCntText.text = wanCnt
    uiElemsBinder.tongCntText.text = tongCnt
    uiElemsBinder.suoCntText.text = suoCnt
    uiElemsBinder.ziCntText.text = ziCnt

    self.transformerCardModel:AddLog(string.format("万:%s  筒:%s  索:%s  字:%s", wanCnt, tongCnt, suoCnt, ziCnt))
end

function M:UpdateMatchCards()
    Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_UP)
    self.matchCardSelected = {}

    if self.matchCardListView.list_data and #self.matchCardListView.list_data > 0 then
        self:MatchMjItemPlayAnim("MatchMjItem_FadeOut")

        self.timerTable:Append(function()
            self:InnerUpdateMatchCards()
        end, 0.5 * self.speedFactor, 1)
    else
        self:InnerUpdateMatchCards()
    end

    self:UpdateDiacardButtonState()
    self:UpdateChooseButtonState()
end

function M:InnerUpdateMatchCards(noPlayAnim)
    local roomInfo = self.transformerCardModel:GetRoomInfo()
    self.matchCardsGroup = TableUtil.CloneTable(roomInfo.matchCardsGroup)
    self.matchCardListView:UpdateListData(self.matchCardsGroup)

    if not noPlayAnim then
        self:MatchMjItemPlayAnim("MatchMjItem_FadeIn")
    end
end

function M:MatchMjItemPlayAnim(animName)
    for i = 1, #self.matchCardListView.list_data do
        local itemInfo = self.matchCardListView:GetItemInfoByIdx(i)
        local mjGroupListView = itemInfo.mjGroupListView
        for j = 1, #mjGroupListView.list_data do
            local mjItemInfo = mjGroupListView:GetItemInfoByIdx(j)
            mjItemInfo.elemsBinder.rootAnimator:Play(animName, 0, 0)
            mjItemInfo.elemsBinder.rootAnimator.speed = self.speed
        end
    end
end

function M:UpdateHandCards()
    Event.Brocast(InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_UP)
    local roomInfo = self.transformerCardModel:GetRoomInfo()

    for i, mjItem in ipairs(self.handCardItemList) do
        local data = roomInfo.handCards[i]
        mjItem.itemGo:SetActive(data ~= nil)
        if data then
            mjItem:UpdateData(data)
        end
    end

    self.uiElemsBinder.unknown:SetActive(#roomInfo.handCards < 5)
end

function M:MapFlow()
    local uiElemsBinder = self.uiElemsBinder

    local basicInfo = self.transformerCardModel:GetBasicInfo()
    local nodeInfo = self.transformerCardModel:GetCurNodeInfo()

    self:UpdateTotalScore(nodeInfo.gamePoint)
    uiElemsBinder.targetScoreText.text = nodeInfo.targetPoint

    if basicInfo.status == EnumDefine.TransformerUserSaveStatus.BattleFailed then
        --print("---------------->>> 战斗失败")
        self:GameOver()

    elseif self.transformerCardModel:IsNodeDone() then
        if self.transformerCardModel:IsEndNode() then
            --print("---------------->>> 下一层")
            UIHelper.HideView(UIViewDef.TransformerCardMapEventSelect)
            -- TODO 要判断是不是普通模式的最后一层
            if basicInfo.mode == EnumDefine.TransformerGameMode.Normal then
                UIHelper.ShowView(UIViewDef.TransformerCardMapEnd)
            else
                self.transformerCardModel:transformerEndGame(EnumDefine.TransformerGameEndType.NextLevel)
            end
        end
    else
        if self.transformerCardModel:HasEvent() then
            --print("---------------->>> 处理事件")
            self.transformerCardEventSelect:UpdateView(nodeInfo)
        else
            if not self.isWaitBattle and self.transformerCardModel:IsBattleNode() then
                self.isWaitBattle = true
                --print("---------------->>> 开战")
                self.transformerCardModel:transformerStartBattle()
            end
        end
    end
end

function M:TryRefreshViewOnStartBattle()
    if not self.isWaitBattle then
        return
    end

    local data = self.transformerCardModel:GetInitActionData()

    if data and self.transformerCardModel:IsOnRoom() then
        self.isWaitBattle = false
        self:AddCmdStep(NetEvt.cmd_transformer_init_action, data, true)
    end
end

function M:GetSelectedMatchCardIds()
    local ids = {}
    for k, v in pairs(self.matchCardSelected) do
        table.insert(ids, self.matchCardsGroup[k].id)
    end

    return ids
end

function M:PlayBubble(val)
    local effectId = GameModules.EffectMgr:PlayEffect(EResType.UI, "TransformCardEventTips", EffectType.TOP, Vector3.zero, 4)
    local effect = GameModules.EffectMgr:GetEffectTrans(effectId)
    if effect ~= nil then
        local binder = CommonHelper.GetUIElemBinder(effect.gameObject)
        binder.value.text = val
    end
end

function M:AddCmdStep(stepType, data, isPlay)
    self.cmdStepDict[stepType] = data

    if isPlay then
        self:PlayCmdStep(stepType)
    end
end

function M:ClearCmdStep()
    self.cmdStepDict = {}
end

function M:HasCmdStep()
    return next(self.cmdStepDict) ~= nil
end

function M:PlayCmdStep(stepType)
    self.curStepIndex = Cmd_Step_Index[stepType]
    self:ExecuteCmdStep()
end

function M:ExecuteCmdStep()
    local curStepType = Cmd_Step_Sort[self.curStepIndex]
    if curStepType == nil then
        return
    end

    self.curStepIndex = self.curStepIndex + 1
    local data = self.cmdStepDict[curStepType]
    self.cmdStepDict[curStepType] = nil
    if data == nil then
        self:ExecuteCmdStep()
        return
    end

    if curStepType == NetEvt.cmd_transformer_base_settle then
        self:CmdBaseSettle(data)
    elseif curStepType == NetEvt.cmd_transformer_card_settle then
        self:CmdCardSettle(data)
    elseif curStepType == NetEvt.cmd_transformer_lucky_settle then
        self:CmdLuckySettle(data)
    elseif curStepType == NetEvt.cmd_transformer_global_settle then
        self:CmdGlobalSettle(data)
    elseif curStepType == NetEvt.cmd_transformer_init_action then
        self:CmdInitAction(data)
    end
end

function M:PlayEvents(events, triggerType, waitTime)
    for i, skill in ipairs(events.skillList) do
        if skill.triggerType == triggerType then
            local data = skill.data

            local pointChangeList = skill.data.pointChangeList
            local pointMulRatioList = skill.data.pointMulRatioList
            if not FunctionUtil.IsLuaNil(pointChangeList) and #pointChangeList > 1 then
                self.timerTable:Append(function()
                    self.skillItemRoot:PlaySkillUse(skill.id)

                    local type = self.transformerCardModel:SkillIsPro(skill) and 1 or 0
                    local desc = self.transformerCardModel:GetLanguage(string.format("t_chip_des_%s_%s", skill.skillID, type))
                    local bubble = string.format("技能 %s : %s", skill.skillID, desc)
                    --self:PlayBubble(bubble)
                    self.transformerCardModel:AddLog(bubble)

                end, waitTime, 1)

                for j = 2, #pointChangeList do
                    local score = pointChangeList[j]
                    self.timerTable:Append(function()
                        self.transformerCardModel:AddLog(self.roundScore .. " -> " .. score)
                        self.skillItemRoot:PlaySkillUse(skill.id)
                        self:UpdateRoundScore(score)
                        local ratio = not FunctionUtil.IsLuaNil(pointMulRatioList) and pointMulRatioList[j-1]
                        if ratio then
                            local value = ratio
                            self.skillItemRoot:PlayScoreChange(skill.id, value, false)
                        else
                            self.skillItemRoot:PlayScoreChange(-1)
                        end
                    end, waitTime, 1)
                    waitTime = waitTime + 0.5 * self.speedFactor
                end
            else
                self.timerTable:Append(function()
                    self.skillItemRoot:PlaySkillUse(skill.id)

                    local type = self.transformerCardModel:SkillIsPro(skill) and 1 or 0
                    local desc = self.transformerCardModel:GetLanguage(string.format("t_chip_des_%s_%s", skill.skillID, type))
                    local bubble = string.format("技能 %s : %s", skill.skillID, desc)
                    --self:PlayBubble(bubble)
                    self.transformerCardModel:AddLog(bubble)

                end, waitTime, 1)
                waitTime = waitTime + 0.5 * self.speedFactor
            end

            self.timerTable:Append(function()
                local matchChangeCardGroup = data.matchChangeCardGroup
                local matchModifyCardGroup = data.matchModifyCardGroup
                local needUpdateMatchCards = false

                if not FunctionUtil.IsLuaNil(matchChangeCardGroup) then
                    needUpdateMatchCards = true
                    self.transformerCardModel:SetRoomInfoMatchChangeCardGroup(matchChangeCardGroup)
                end

                if not FunctionUtil.IsLuaNil(matchModifyCardGroup) then
                    needUpdateMatchCards = true
                    self.transformerCardModel:SetRoomInfoMatchModifyCardGroup(matchModifyCardGroup)
                end

                -- TODO 要针对具体数据做表现，暂时先全刷
                if needUpdateMatchCards then
                    self:UpdateMatchCards()
                    self:MatchCardAddLog()
                end

                if data.remainActionTimes > 0 then
                    self.transformerCardModel:SetRoomInfoRemainActionTimes(data.remainActionTimes)
                    self:UpdateRemainActionTimes(true)
                end

                if data.remainChangeTimes > 0 then
                    self.transformerCardModel:SetRoomInfoRemainChangeTimes(data.remainChangeTimes)
                    self:UpdateDiacardButtonState()
                end
            end, waitTime, 1)
            waitTime = waitTime + 0.5 * self.speedFactor

            if skill.skillID == EnumDefine.TransformerSkillType.RollTouZi and data.remainChangeTimes > 0 then
                -- TODO 骰子界面
            end
        end
    end

    self.timerTable:Append(function()
        self.skillItemRoot:PlayScoreChange(-1)
    end, waitTime, 1)

    local nodeInfo = self.transformerCardModel:GetCurNodeInfo()
    local basicInfo = self.transformerCardModel:GetBasicInfo()

    for i, effect in ipairs(events.gameModeEffectList) do
        if effect.triggerType == triggerType then
            local data = effect.data

            local pointChangeList = effect.data.pointChangeList
            local pointMulRatioList = effect.data.pointMulRatioList
            if not FunctionUtil.IsLuaNil(pointChangeList) and #pointChangeList > 1 then
                self.timerTable:Append(function()
                    self.uiElemsBinder.bossHeadAnim:Play("CardBoss1_Shake", 0, 0)

                    local name = self.transformerCardModel:GetEnemyName(effect.effectId, nodeInfo.type, basicInfo.mode)
                    local desc = self.transformerCardModel:GetEnemyDesc(effect.effectId, nodeInfo.type)
                    local bubble = string.format("场地 %s %s : %s", effect.effectId, name, desc)
                    --self:PlayBubble(bubble)
                    self.transformerCardModel:AddLog(bubble)

                end, waitTime, 1)

                for j = 2, #pointChangeList do
                    local score = pointChangeList[j]
                    self.timerTable:Append(function()
                        self.transformerCardModel:AddLog(self.roundScore .. " -> " .. score)
                        self:UpdateRoundScore(score)
                        local ratio = not FunctionUtil.IsLuaNil(pointMulRatioList) and pointMulRatioList[j-1]
                        self.bossScoreChangeItem:SetActive(ratio ~= nil)
                        if ratio then
                            local value = ratio
                            self.bossScoreChangeItem:UpdateData(value, false)
                        end
                    end, waitTime, 1)
                    waitTime = waitTime + 0.5 * self.speedFactor
                end
            else
                self.timerTable:Append(function()
                    self.uiElemsBinder.bossHeadAnim:Play("CardBoss1_Shake", 0, 0)

                    local name = self.transformerCardModel:GetEnemyName(effect.effectId, nodeInfo.type, basicInfo.mode)
                    local desc = self.transformerCardModel:GetEnemyDesc(effect.effectId, nodeInfo.type)
                    local bubble = string.format("场地 %s %s : %s", effect.effectId, name, desc)
                    --self:PlayBubble(bubble)
                    self.transformerCardModel:AddLog(bubble)

                end, waitTime, 1)
                waitTime = waitTime + 0.5 * self.speedFactor
            end

            self.timerTable:Append(function()
                if not FunctionUtil.IsLuaNil(data.skillList) then
                    self.transformerCardModel:SetRoomInfoSkillList(data.skillList)
                    self:OnSkillListChange()
                end

                if data.remainActionTimes > 0 then
                    self.transformerCardModel:SetRoomInfoRemainActionTimes(data.remainActionTimes)
                    self:UpdateRemainActionTimes(true)
                end

                if data.targetPoint ~= nil and data.targetPoint ~= "" then
                    local targetPoint = tonumber(data.targetPoint)
                    self.transformerCardModel:SetRoomInfoTargetPoint(targetPoint)
                    self.uiElemsBinder.targetScoreText.text = targetPoint
                end
            end, waitTime, 1)
            waitTime = waitTime + 0.5 * self.speedFactor
        end
    end

    self.timerTable:Append(function()
        self.bossScoreChangeItem:SetActive(false)
    end, waitTime, 1)

    return waitTime
end

function M:UpdateRoundScore(roundScore, isImmediate)
    local lastRoundScore = self.roundScore
    self.roundScore = math.floor(roundScore)

    if isImmediate then
        self.uiElemsBinder.roundScoreText.text = self.roundScore
    else
        local waitTime = 0
        local frame = math.floor(15 * self.speedFactor)
        local addScore = math.floor((self.roundScore - lastRoundScore) / frame)
        for i = 1, frame do
            local score = i == frame and self.roundScore or lastRoundScore + addScore
            lastRoundScore = math.floor(score)
            self.timerTable:Append(function()
                self.uiElemsBinder.roundScoreText.text = score
            end, waitTime, 1)
            waitTime = waitTime + 0.03
        end
    end
end

function M:UpdateTotalScore(totalScore, isTween)
    local lastTotalScore = self.totalScore
    self.totalScore = totalScore

    if isTween then
        local waitTime = 0
        local frame = math.floor(15 * self.speedFactor)
        local addScore = math.floor((self.totalScore - lastTotalScore) / frame)
        for i = 1, frame do
            local score = i == frame and self.totalScore or lastTotalScore + addScore
            lastTotalScore = math.floor(score)
            self.timerTable:Append(function()
                self.uiElemsBinder.curScoreText.text = score
            end, waitTime, 1)
            waitTime = waitTime + 0.03
        end
    else
        self.uiElemsBinder.curScoreText.text = self.totalScore
    end
end

function M:ShowMjScoreChange(index, valueStr, isAddOrSub)
    for i, v in ipairs(self.mjScoreChangeItemList) do
        local isShow = i == index
        v:SetActive(isShow)
        if isShow then
            v:UpdateData(valueStr, isAddOrSub)
            self.uiElemsBinder.handCardAnimList[i]:Play("SkillItem_Into", 0, 0)
        end
    end
end

function M:CmdBaseSettle(data)
    --print("---------------->>> 基础结算")
    self.transformerCardModel:AddLog("【基础结算】", true)

    local uiElemsBinder = self.uiElemsBinder

    uiElemsBinder.yiRoot:SetActive(true)
    uiElemsBinder.minTips:SetActive(false)

    local yiInfos = {}
    for i, v in ipairs(data.huList) do
        table.insert(yiInfos, {
            yiType = v.type,
            point = v.point,
            isConfirm = true,
            isShowBg = true,
            level = v.level,
        })
    end
    self:SortYiInfoList(yiInfos)

    local haveYi = #yiInfos > 0
    uiElemsBinder.haveYiRoot:SetActive(haveYi)
    uiElemsBinder.notHaveYiRoot:SetActive(not haveYi)

    local waitTime = 0
    self:UpdateRoundScore(0, true)

    waitTime = self:PlayEvents(data.events, EnumDefine.TransformerEventTriggerType.BeforeSettle, waitTime)

    if haveYi then
        self.yiListView:UpdateListData({})
        local roundScore = self.roundScore
        for i, v in ipairs(yiInfos) do
            self.timerTable:Append(function()
                self.yiListView:AppendListData({ v })
                local yiName = self.transformerCardModel:GetLanguage("t_winning_hand_" .. v.yiType)
                --self:UpdateRoundScore(self.roundScore + v.point)
                roundScore = roundScore + v.point
                self.transformerCardModel:AddLog(string.format("%s +%s -> %s", yiName, v.point, roundScore))
            end, waitTime, 1)
            waitTime = waitTime + 0.5 * self.speedFactor
        end

        self.timerTable:Append(function()
            local point = 0
            for i, v in ipairs(yiInfos) do
                point = point + v.point
            end
            self:UpdateRoundScore(self.roundScore + point)
        end, waitTime, 1)
        waitTime = waitTime + 0.5 * self.speedFactor
    else
        self.yiListView:UpdateListData(yiInfos)
    end

    waitTime = self:PlayEvents(data.events, EnumDefine.TransformerEventTriggerType.AfterSettle, waitTime)

    self.timerTable:Append(function()
        self:ExecuteCmdStep()
    end, waitTime + 0.5, 1)
end

function M:CmdCardSettle(data)
    --print("---------------->>> 麻将牌结算")
    self.transformerCardModel:AddLog("【麻将牌结算】", true)

    local waitTime = 0
    waitTime = self:PlayEvents(data.events, EnumDefine.TransformerEventTriggerType.BeforeSettle, waitTime)

    local lastCurCardIdx = nil
    local resetCardIdx = nil
    for i, v in pairs(data.handCards) do
        if not FunctionUtil.IsLuaNil(v.effectPointChangeList) then
            for j = 2, #v.effectPointChangeList do
                local score = v.effectPointChangeList[j]
                self.timerTable:Append(function()
                    if lastCurCardIdx ~= i then
                        if lastCurCardIdx then
                            self.handCardItemList[lastCurCardIdx]:SetSelected(false)
                        end
                        self.handCardItemList[i]:SetSelected(true)
                        lastCurCardIdx = i
                    end
                    self.transformerCardModel:AddLog(string.format("%s %s -> %s", self:CardInfoToString(self.handCardItemList[i].cardInfo), self.roundScore, score))
                    self:UpdateRoundScore(score)
                    local config = Single_Effect_Config[v.singleEffect]
                    self:ShowMjScoreChange(i, config.value, config.isAddOrSub)
                end, waitTime, 1)
                waitTime = waitTime + 0.5 * self.speedFactor
            end
            resetCardIdx = i
        end
    end

    if resetCardIdx then
        waitTime = waitTime + 1
        self.timerTable:Append(function()
            self.handCardItemList[resetCardIdx]:SetSelected(false)
            self:ShowMjScoreChange(-1)
        end, waitTime, 1)
    end

    waitTime = self:PlayEvents(data.events, EnumDefine.TransformerEventTriggerType.AfterSettle, waitTime)

    self.timerTable:Append(function()
        self:ExecuteCmdStep()
    end, waitTime + 0.5, 1)
end

function M:CmdLuckySettle(data)
    --print("---------------->>> 幸运牌结算")
    self.transformerCardModel:AddLog("【幸运牌结算】", true)

    local waitTime = 0.5 * self.speedFactor

    self.uiElemsBinder.luckyRoot:SetActive(true)

    -- TODO 如果幸运牌不生效，则置灰
    self.luckyCardListView:UpdateListData({})
    for i, v in ipairs(data.luckyCards) do
        self.timerTable:Append(function()
            self.luckyCardListView:AppendListData({ v })
        end, waitTime, 1)
        waitTime = waitTime + 0.5 * self.speedFactor
    end

    waitTime = self:PlayEvents(data.events, EnumDefine.TransformerEventTriggerType.BeforeSettle, waitTime)

    local hitHitLuckyCardInfos = {}
    if data.luckyActive then
        for i, cardInfo in ipairs(data.handCards) do
            for j, luckyCardInfo in ipairs(data.luckyCards) do
                if self.transformerCardModel:IsHitLuckyCard(cardInfo, luckyCardInfo) then
                    table.insert(hitHitLuckyCardInfos, {
                        handCardIdx = i,
                        luckyCardIdx = j,
                    })
                end
            end
        end
    end

    local log = "幸运牌："
    for i, v in ipairs(data.luckyCards) do
        log = log .. self:CardInfoToString(v) .. " "
    end
    self.transformerCardModel:AddLog(log)

    local lastCurCardIdx = nil
    for i, v in ipairs(hitHitLuckyCardInfos) do
        self.timerTable:Append(function()
            if lastCurCardIdx ~= v.handCardIdx then
                if lastCurCardIdx then
                    self.handCardItemList[lastCurCardIdx]:SetSelected(false)
                end
                self.handCardItemList[v.handCardIdx]:SetSelected(true)
                lastCurCardIdx = v.handCardIdx
            end
            self.curLuckyIndex = v.luckyCardIdx
            self.luckyCardListView:ReloadDatas()

            local score = data.luckyPointChangeList[i + 1]
            self:UpdateRoundScore(score)
            self:ShowMjScoreChange(v.handCardIdx, data.luckyRatio, false)
            self.transformerCardModel:AddLog(string.format("%s 中马 %s -> %s", self:CardInfoToString(self.handCardItemList[v.handCardIdx].cardInfo), self:CardInfoToString(data.luckyCards[v.luckyCardIdx]), self.roundScore))
        end, waitTime, 1)
        waitTime = waitTime + 1 * self.speedFactor
    end

    if #hitHitLuckyCardInfos > 0 then
        self.timerTable:Append(function()
            local lastInfo = hitHitLuckyCardInfos[#hitHitLuckyCardInfos]
            self.handCardItemList[lastInfo.handCardIdx]:SetSelected(false)
            self.curLuckyIndex = nil
            self.luckyCardListView:ReloadDatas()
            self:ShowMjScoreChange(-1)
        end, waitTime, 1)
    else
        waitTime = waitTime + 1 * self.speedFactor
    end

    waitTime = self:PlayEvents(data.events, EnumDefine.TransformerEventTriggerType.AfterSettle, waitTime)

    self.timerTable:Append(function()
        self.uiElemsBinder.luckyRoot:SetActive(false)
        self:ExecuteCmdStep()
    end, waitTime + 0.5, 1)
end

function M:CmdGlobalSettle(data)
    --print("---------------->>> 总结算")
    self.transformerCardModel:AddLog("【总结算】", true)

    self.transformerCardModel:ApplyGlobalSettleData()

    local waitTime = 0
    waitTime = self:PlayEvents(data.events, EnumDefine.TransformerEventTriggerType.BeforeSettle, waitTime)
    waitTime = self:PlayEvents(data.events, EnumDefine.TransformerEventTriggerType.AfterSettle, waitTime)

    if self.roundScore > 0 then
        self:UpdateRoundScore(0)
        self:UpdateTotalScore(data.globalTotalPoint, true)
        waitTime = waitTime + 1 * self.speedFactor
    end

    self.timerTable:Append(function()
        self.transformerCardModel:AddLog(string.format("轮次分:%s  总分:%s  目标分:%s  %s", data.totalPoint, data.globalTotalPoint, data.targetPoint, data.isWin and "胜利" or "失败"))

        if data.gameContinue then
            self:ExecuteCmdStep()
        else
            if data.isWin then
                --print("---------------->>> 下一关")
                UIHelper.ShowView(UIViewDef.TransformerCardSuccess, data)
                self:ReinitGameData()
            elseif data.canRevert then
                --print("---------------->>> 回溯")
                UIHelper.ShowView(UIViewDef.TransformerCardConfirm, self.transformerCardModel:GetLanguage("t_gameplay_special_skill_return"), function()
                    self.isPlayRandCard = true
                    self.transformerCardModel:transformerRoomUserAction(EnumDefine.TransformerRoomUserAction.revert, nil, true)
                end, function()
                    self.isPlayRevert = true
                    self.transformerCardModel:transformerRoomUserAction(EnumDefine.TransformerRoomUserAction.revert, nil, false)
                end, function()
                    self.isPlayRevert = true
                    self.transformerCardModel:transformerRoomUserAction(EnumDefine.TransformerRoomUserAction.revert, nil, false)
                end)
                self.transformerCardModel:ClearSettlementData()
            else
                --print("---------------->>> 游戏结束")
                self:GameOver()
            end
        end

    end, waitTime + 0.5, 1)
end

function M:GameOver()
    UIHelper.ShowView(UIViewDef.TransformerCardFail)

end

function M:CmdInitAction(data)
    if not self.transformerCardModel:GetInitActionData() then
        return
    end

    --print("---------------->>> 新轮次")
    self.transformerCardModel:ApplyInitActionData()
    self.transformerCardModel:ClearSettlementData()
    self:RefreshView()
end

function M:CardInfoToString(cardInfo)
    local type = cardInfo.calcType or cardInfo.type
    local cardId = cardInfo.calcCardId or cardInfo.cardId
    local isChi = cardInfo.calcIsChi or cardInfo.isChi

    local flag = type == 0 and 0 or self.transformerCardModel:ConvertCardFlagStr(type, cardId, isChi)
    local multiEffect = "["
    if not FunctionUtil.IsLuaNil(cardInfo.multiEffect) then
        for i, v in ipairs(cardInfo.multiEffect) do
            if i ~= 1 then
                multiEffect = multiEffect .. ","
            end
            multiEffect = multiEffect .. v
        end
    end
    multiEffect = multiEffect .. "]"
    return string.format("(id:%s flag:%s singleEff:%s multiEff:%s)", cardInfo.id, flag, cardInfo.singleEffect, multiEffect)
end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.transformerRoomInfo, self.OnTransformerRoomInfo)
    Event.AddSelfListener(self, NetEvt.transformerRoomUserAction, self.OnTransformerRoomUserAction)
    Event.AddSelfListener(self, NetEvt.transformerRoomDiscardSkill, self.OnSkillListChange)
    Event.AddSelfListener(self, NetEvt.transformerRoomAdjustSkill, self.OnSkillListChange)
    Event.AddSelfListener(self, NetEvt.transformerRoomTingInfo, self.OnTransformerRoomTingInfo)

    Event.AddSelfListener(self, NetEvt.transformerHandleMapEvent, self.OnTransformerHandleMapEvent)
    Event.AddSelfListener(self, NetEvt.transformerHandleMapEventFinish, self.RefreshView)
    Event.AddSelfListener(self, NetEvt.transformerResetMapEvent, self.RefreshView)
    Event.AddSelfListener(self, NetEvt.transformerEndGame, self.OnTransformerEndGame)
    Event.AddSelfListener(self, NetEvt.transformerGameDiscardSkill, self.OnSkillListChange)
    Event.AddSelfListener(self, NetEvt.transformerGameAdjustSkill, self.OnSkillListChange)

    Event.AddSelfListener(self, NetEvt.cmd_transformer_init_action, self.OnCmdTransformerInitAction)
    Event.AddSelfListener(self, NetEvt.cmd_transformer_base_settle, self.OnCmdTransformerBaseSettle)
    Event.AddSelfListener(self, NetEvt.cmd_transformer_card_settle, self.OnCmdTransformerCardSettle)
    Event.AddSelfListener(self, NetEvt.cmd_transformer_lucky_settle, self.OnCmdTransformerLuckySettle)
    Event.AddSelfListener(self, NetEvt.cmd_transformer_global_settle, self.OnCmdTransformerGlobalSettle)

    Event.AddSelfListener(self, InternalEvt.transformer_settle_change, self.OnTransformerSettleChange)
    Event.AddSelfListener(self, InternalEvt.transformer_init_game_data, self.OnTransformerInitGameData)
    Event.AddSelfListener(self, InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_DOWN, self.OnTipsClickDown)
    Event.AddSelfListener(self, InternalEvt.ON_TRANSFORMER_CARD_TIPS_CLICK_UP, self.OnTipsClickUp)
    Event.AddSelfListener(self, InternalEvt.ON_TRANSFORMER_CARD_SKILL_ITEM_SHAKE, self.OnSkillItemShake)
    Event.AddSelfListener(self, InternalEvt.ON_TRANSFORMER_CARD_SKILL_UPGRADE, self.OnSkillItemUpgrade)
    Event.AddSelfListener(self, InternalEvt.ON_TRANSFORMER_CARD_ADD_NEW_SKILL, self.OnAddNewSkill)

    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.enumButton, self.OnEnumButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.nanoButton, self.OnNanoButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.deckButton, self.OnDeckButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.skillButton, self.OnSkillButtonClick)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.diacardButton, self.OnDiacardButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.chooseButton, self.OnChooseButtonClick)

    self.transformerCardEventSelect:OnInitEvent()
end

function M:StopTipsTimer()
    self.tipsTimerTable:Clear()
end

function M:OnTipsClickDown(go, tipsType, args, offset)
    self:StopTipsTimer()
    self.tipsTimerTable:Append(function()
        UIHelper.ShowView(UIViewDef.TransformerCardPopTips, go, tipsType, args, offset)
    end, 0.2, 1)
end

function M:OnTipsClickUp()
    self:StopTipsTimer()
    UIHelper.HideView(UIViewDef.TransformerCardPopTips)
    UIHelper.HideView(UIViewDef.TransformerCardMapSkillPop)
end

function M:OnSkillItemShake()
    self.uiElemsBinder.skillItemRoot.transform:DOShakePosition(1, Vector3.New(5, 5, 0), 10)
end

function M:OnSkillItemUpgrade(isActive)
    self.uiElemsBinder.skillUpgrade:SetActive(isActive)
end

function M:OnAddNewSkill(data)
    self.skillItemRoot:AddNewSkill(data)
end

function M:OnTransformerRoomInfo()
    self:TryRefreshViewOnStartBattle()
end

function M:OnTransformerEndGame(type, data)
    if type == EnumDefine.TransformerGameEndType.NextLevel then
        self:ReinitGameData()
    else
        UIHelper.ShowView(UIViewDef.TransformerCardGameEnd, data)
        self:Close()
    end
end

function M:OnSkillListChange()
    self.skillItemRoot:UpdateData()
end

function M:OnTransformerRoomUserAction(data, req_data)
    if req_data.actionType == EnumDefine.TransformerRoomUserAction.diacardCard then
        -- TODO 处理事件的表现

        self:PlayEvents(data.events, EnumDefine.TransformerEventTriggerType.BeforeSettle, 0)
        self:PlayEvents(data.events, EnumDefine.TransformerEventTriggerType.AfterSettle, 0)

        self:MatchCardAddLog()

        local roomInfo = self.transformerCardModel:GetRoomInfo()
        self.transformerCardModel:AddLog(string.format("剩余换牌次数：%s", roomInfo.remainChangeTimes))

        local lastMatchCardSelected = self.matchCardSelected

        self.matchCardSelected = {}
        self.matchCardListView:ReloadDatas()
        self:UpdateDiacardButtonState()
        self:UpdateChooseButtonState()

        self:SelectedMatchMjItemPlayAnim("MatchMjItem_FadeOut", lastMatchCardSelected)

        self.timerTable:Append(function()
            self:InnerUpdateMatchCards(true)
            self:SelectedMatchMjItemPlayAnim("MatchMjItem_FadeIn", lastMatchCardSelected)
        end, 0.5 * self.speedFactor, 1)

    elseif req_data.actionType == EnumDefine.TransformerRoomUserAction.chooseCard then
        self:PlayChooseCard()
    elseif req_data.actionType == EnumDefine.TransformerRoomUserAction.revert and req_data.isRevert then
        self.transformerCardModel:AddLog("【回溯】", true)
        self:UpdateRandCardType()
        self:UpdateMatchCards()
        self:UpdateHandCards()
        self:PlayRandCard()
    end
end

function M:SelectedMatchMjItemPlayAnim(animName, selectedGroupIds)
    for k, v in pairs(selectedGroupIds) do
        local itemInfo = self.matchCardListView:GetItemInfoByIdx(k)
        local mjGroupListView = itemInfo.mjGroupListView
        for i = 1, #mjGroupListView.list_data do
            local mjItemInfo = mjGroupListView:GetItemInfoByIdx(i)
            mjItemInfo.elemsBinder.rootAnimator:Play(animName, 0, 0)
            mjItemInfo.elemsBinder.rootAnimator.speed = self.speed
        end
    end
end

function M:PlayChooseCard()
    self.uiElemsBinder.chooseCardEffRoot:SetActive(true)

    local tweenTime = 0.5 * self.speedFactor

    local idx = 0
    for k, v in pairs(self.matchCardSelected) do
        local itemInfo = self.matchCardListView:GetItemInfoByIdx(k)
        local mjGroupListView = itemInfo.mjGroupListView
        for i = 1, #mjGroupListView.list_data do
            local mjItemInfo = mjGroupListView:GetItemInfoByIdx(i)
            local data = mjGroupListView.list_data[i]
            idx = idx + 1
            self.chosseCardItemList[idx]:UpdateData(data)
            local transform = self.chosseCardItemList[idx].itemGo.transform
            transform.position = mjItemInfo.itemGo.transform.position
            transform:DOMove(self.handCardItemList[idx].itemGo.transform.position, tweenTime)
        end
        FunctionUtil.SetCanvasGroupAlpha(itemInfo.elemsBinder.rootCanvasGroup, 0)
        local tween = itemInfo.itemGo.transform:DOScaleX(0, tweenTime)
        tween:OnUpdate(function()
            csharp.Util.ForceRebuildLayoutImmediate(self.uiElemsBinder.matchCardListView)
        end)
    end

    self.matchCardSelected = {}
    --self.matchCardListView:ReloadDatas()
    self:UpdateDiacardButtonState()
    self:UpdateChooseButtonState()

    self.timerTable:Append(function()
        self.uiElemsBinder.chooseCardEffRoot:SetActive(false)
        self:UpdateHandCards()
        self:PlayRandCard()
    end, tweenTime, 1)
end

function M:PlayRandCard()
    self.transformerCardModel:AddLog("【随机滚动】", true)

    local uiElemsBinder = self.uiElemsBinder

    uiElemsBinder.yiRoot:SetActive(false)
    self:ShowMjScoreChange(-1)

    local randCards = self.transformerCardModel:GetRandCards()
    local waitTime = 0

    self.uiElemsBinder.randCardTips:SetActive(true)

    local cardItem = self.handCardItemList[5]
    cardItem.itemGo:SetActive(false)
    cardItem:UpdateData(randCards[#randCards])

    local rollAnimRoot = uiElemsBinder.rollAnimRoot
    rollAnimRoot.gameObject:SetActive(true)
    local animLen = rollAnimRoot:GetCurrentAnimatorStateInfo(0).length * self.speedFactor
    rollAnimRoot:Update(0)
    rollAnimRoot.speed = self.speed

    uiElemsBinder.unknown:SetActive(false)
    uiElemsBinder.rollAnimUnknown:SetActive(true)
    self.rollCardItemList[1].itemGo:SetActive(false)

    for i, cardInfo in ipairs(randCards) do
        self.timerTable:Append(function()
            uiElemsBinder.randCardTipsText.text = string.format(self.transformerCardModel:GetLanguage("t_gameplay_tips_2"), i, i, 10)

            local isFirst = i == 1
            uiElemsBinder.rollAnimUnknown:SetActive(isFirst)
            self.rollCardItemList[1].itemGo:SetActive(not isFirst)
            for j, v in ipairs(self.rollCardItemList) do
                local randomCardInfo
                if j == 1 and not isFirst then
                    randomCardInfo = randCards[i - 1]
                elseif j == #self.rollCardItemList then
                    randomCardInfo = cardInfo
                else
                    randomCardInfo = self:RandomCardInfo()
                end
                v:UpdateData(randomCardInfo)
            end
            rollAnimRoot:Play("RollAnimRoot_Run", 0, 0)

            self.transformerCardModel:AddLog(self:CardInfoToString(cardInfo))
        end, waitTime, 1)
        waitTime = waitTime + animLen + 0.1 * self.speedFactor
    end

    self.timerTable:Append(function()
        rollAnimRoot.gameObject:SetActive(false)
        cardItem.itemGo:SetActive(true)
        self.uiElemsBinder.randCardTips:SetActive(false)
        self.isPlayRandCard = false
        if self.cmdStepDict[NetEvt.cmd_transformer_base_settle] then
            self:PlayCmdStep(NetEvt.cmd_transformer_base_settle)
        end
    end, waitTime, 1)
end

function M:RandomCardInfo()
    local type = math.random(1, 4)
    local cardId
    local isChi
    if type == EnumDefine.TransformerBattleCardType.Zi then
        cardId = math.random(1, 7)
        isChi = false
    else
        cardId = math.random(1, 9)
        isChi = cardId == 5 and math.random(0, 1) == 1
    end
    return { type = type, cardId = cardId, isChi = isChi, singleEffect = 0, multiEffect = {} }
end

function M:HandCardAddLog()
    local roomInfo = self.transformerCardModel:GetRoomInfo()
    local log = "手牌"
    for i, v in ipairs(roomInfo.handCards) do
        log = log .. self:CardInfoToString(v) .. "  "
    end
    self.transformerCardModel:AddLog(log)
end

function M:MatchCardAddLog()
    local roomInfo = self.transformerCardModel:GetRoomInfo()

    local log = "备牌\n"
    for i, group in ipairs(roomInfo.matchCardsGroup) do
        if i ~= 1 then
            log = log .. "\n"
        end
        log = log .. "【"
        for j, v in ipairs(group.cards) do
            if j ~= 1 then
                log = log .. "  "
            end
            log = log .. self:CardInfoToString(v)
        end
        log = log .. "】"
    end
    self.transformerCardModel:AddLog(log)
end

function M:SelectedMatchCardAddLog()
    local log = "选择备牌 (id:["

    local isFirst = true
    for k, v in pairs(self.matchCardSelected) do
        if isFirst then
            isFirst = false
        else
            log = log .. ","
        end
        log = log .. self.matchCardsGroup[k].id
    end

    log = log .. "])\n"

    local selectedGroups = {}
    for k, v in pairs(self.matchCardSelected) do
        table.insert(selectedGroups, self.matchCardsGroup[k])
    end

    for i, group in ipairs(selectedGroups) do
        if i ~= 1 then
            log = log .. "\n"
        end
        log = log .. "【"
        for j, v in ipairs(group.cards) do
            if j ~= 1 then
                log = log .. "  "
            end
            log = log .. self:CardInfoToString(v)
        end
        log = log .. "】"
    end

    self.transformerCardModel:AddLog(log)
end

function M:OnTransformerRoomTingInfo(data, key)
    local curKey = self.transformerCardModel:GroupIdsToKey(self:GetSelectedMatchCardIds())

    if curKey == key then
        self:UpdateTingInfo(data)
    end
end

function M:OnCmdTransformerInitAction(data)
    if self.isWaitBattle then
        self:TryRefreshViewOnStartBattle()
    else
        self:AddCmdStep(NetEvt.cmd_transformer_init_action, data)
    end
end

function M:OnCmdTransformerBaseSettle(data)
    self:AddCmdStep(NetEvt.cmd_transformer_base_settle, data, not self.isPlayRandCard)
end

function M:OnCmdTransformerCardSettle(data)
    self:AddCmdStep(NetEvt.cmd_transformer_card_settle, data)
end

function M:OnCmdTransformerLuckySettle(data)
    self:AddCmdStep(NetEvt.cmd_transformer_lucky_settle, data)
end

function M:OnCmdTransformerGlobalSettle(data)
    self:AddCmdStep(NetEvt.cmd_transformer_global_settle, data, self.isPlayRevert)
    self.isPlayRevert = false
end

function M:OnTransformerSettleChange()
    if self.transformerCardModel:IsCanChooseOrDiscard() then
        return
    end

    UIHelper.HideView(UIViewDef.TransformerCardMapSkillPop)
    UIHelper.HideView(UIViewDef.TransformerCardMapNano)
    UIHelper.HideView(UIViewDef.TransformerCardPreview)
    UIHelper.HideView(UIViewDef.TransformerCardMapEnum)
end

function M:OnTransformerInitGameData()
    if not self.isWaitNext then
        return
    end

    self:InitGame()
end

function M:OnTransformerHandleMapEvent(ret_data, req_data)
    if req_data.type == EnumDefine.TransformerAwardEventType.Skill then
        Event.Brocast(NetEvt.transformerHandleMapEventSkillSelect, ret_data, req_data)
    elseif req_data.type == EnumDefine.TransformerAwardEventType.Buff then
        Event.Brocast(NetEvt.transformerHandleMapEventBuffSelect, ret_data, req_data)
    elseif req_data.type == EnumDefine.TransformerAwardEventType.EffectA or req_data.type == EnumDefine.TransformerAwardEventType.EffectB then
        Event.Brocast(NetEvt.transformerHandleMapEventEffectSelect, ret_data, req_data)
    elseif req_data.type == EnumDefine.TransformerAwardEventType.Upgrade then
        Event.Brocast(NetEvt.transformerHandleMapEventUpgradeSelect, ret_data, req_data)
    else
        self:RefreshView()
    end
end

function M:OnEnumButtonClick()
    --if not self.transformerCardModel:IsCanChooseOrDiscard() then
    --    CommonHelper.ShowTips(self.transformerCardModel:GetLanguage("t_gameplay_tips_4"))
    --    return
    --end

    UIHelper.ShowView(UIViewDef.TransformerCardMapEnum)
end

function M:OnNanoButtonClick()
    if not self:IsCanChooseOrDiscard() then
        CommonHelper.ShowTips(self.transformerCardModel:GetLanguage("t_gameplay_tips_4"))
        return
    end

    UIHelper.ShowView(UIViewDef.TransformerCardMapNano)
end

function M:OnDeckButtonClick()
    if not self:IsCanChooseOrDiscard() then
        CommonHelper.ShowTips(self.transformerCardModel:GetLanguage("t_gameplay_tips_4"))
        return
    end

    --local hasVisible = false
    --if self.transformerCardModel:IsOnRoom() then
    --    for i, matchCard in ipairs(self.matchCardsGroup) do
    --        for j, card in ipairs(matchCard.cards) do
    --            if card.type == 0 then
    --                hasVisible = true
    --                break
    --            end
    --        end
    --    end
    --end
    --
    --if hasVisible then
    --    -- TODO 多语言
    --    CommonHelper.ShowTips("存在隐藏麻将子，无法操作")
    --    return
    --end

    UIHelper.ShowView(UIViewDef.TransformerCardPreview)
end

function M:OnSkillButtonClick()
    UIHelper.ShowView(UIViewDef.TransformerCardMapRoleInfo)
end

function M:OnDiacardButtonClick()
    self.transformerCardModel:AddLog("【弃牌】", true)
    self:SelectedMatchCardAddLog()

    self.transformerCardModel:transformerRoomUserAction(EnumDefine.TransformerRoomUserAction.diacardCard, self:GetSelectedMatchCardIds())
end

function M:OnChooseButtonClick()
    if not self.isCanChoose then
        return
    end

    self.transformerCardModel:AddLog("【出牌】", true)
    self:SelectedMatchCardAddLog()

    self.isPlayRandCard = true
    self.transformerCardModel:transformerRoomUserAction(EnumDefine.TransformerRoomUserAction.chooseCard, self:GetSelectedMatchCardIds())
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)

    self.transformerCardEventSelect:OnUnInitEvent()
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.tipsTimerTable ~= nil then
        self.tipsTimerTable:Clear()
        self.tipsTimerTable = nil
    end

    self:UnloadRole()

    self.transformerCardModel:ClearGameData()
    GameHelper.PlayDefaultBGM()
end

--界面销毁
function M:OnDestroy()
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.transformerCardEventSelect:UpdateLanguage()
end

return M
