---@class TransformerCardModel
local M = class()

local RSP = {}

NetEvt.transformerRoomUserAction = "transformerRoomUserAction" -- 换牌和弃牌
NetEvt.transformerRoomInfo = "transformerRoomInfo" -- 获取房间信息
NetEvt.transformerRoomCardTypeInfo = "transformerRoomCardTypeInfo" -- 获取房间胡牌种类信息
NetEvt.transformerRoomBattleCards = "transformerRoomBattleCards" -- 获取房间战斗牌组列表
NetEvt.transformerRoomDiscardSkill = "transformerRoomDiscardSkill" -- 丢掉技能
NetEvt.transformerRoomAdjustSkill = "transformerRoomAdjustSkill" -- 调整技能
NetEvt.transformerRoomTingInfo = "transformerRoomTingInfo" -- 获取听牌信息

NetEvt.transformerGameConfig = "transformerGameConfig" -- 获取活动配置相关信息
NetEvt.transformerUserBasicInfo = "transformerUserBasicInfo" -- 获取玩家存档基础信息
NetEvt.transformerUserQuit = "transformerUserQuit" -- 玩家退出
NetEvt.transformerUserMapInfo = "transformerUserMapInfo" -- 获取玩家存档地图信息
NetEvt.transformerUserBattleCardInfo = "transformerUserBattleCardInfo" -- 获取玩家存档战斗牌组信息
NetEvt.transformerUserCardTypeInfo = "transformerUserCardTypeInfo" -- 获取玩家存档胡牌种类信息
NetEvt.transformerGameCreate = "transformerGameCreate" -- 玩家创建存档
NetEvt.transformerGameDiscardSkill = "transformerGameDiscardSkill" -- 玩家丢弃技能卡
NetEvt.transformerGameAdjustSkill = "transformerGameAdjustSkill" -- 玩家调整技能卡顺序
NetEvt.transformerSelectMapEvent = "transformerSelectMapEvent" -- 玩家选择地图事件
NetEvt.transformerResetMapEvent = "transformerResetMapEvent" -- 玩家重置地图事件
NetEvt.transformerHandleMapEvent = "transformerHandleMapEvent" -- 玩家处理地图事件
NetEvt.transformerHandleMapEventFinish = "transformerHandleMapEventFinish" -- 玩家处理地图事件结束
NetEvt.transformerHandleMapEventBuffSelect = "transformerHandleMapEventBuffSelect" -- 玩家处理强化纳米事件
NetEvt.transformerHandleMapEventSkillSelect = "transformerHandleMapEventSkillSelect" -- 玩家处理编程芯片事件
NetEvt.transformerHandleMapEventEffectSelect = "transformerHandleMapEventEffectSelect" -- 玩家处理序列软盘事件
NetEvt.transformerHandleMapEventUpgradeSelect = "transformerHandleMapEventUpgradeSelect" -- 玩家处理锻造事件
NetEvt.transformerHandleMapEventDrawSelect = "transformerHandleMapEventDrawSelect" -- 玩家处理抽卡事件
NetEvt.transformerStartBattle = "transformerStartBattle" -- 开始战斗
NetEvt.transformerEndGame = "transformerEndGame" -- 结束游戏
NetEvt.transformerUserLayerInfo = "transformerUserLayerInfo" -- 获取玩家历史层数记录

InternalEvt.transformer_init_game_data = "transformer_init_game_data" -- 初始化数据
InternalEvt.transformer_settle_change = "transformer_settle_change" -- 广播数据变化

NetEvt.cmd_transformer_init_action = "cmd_transformer_init_action" -- transformer初始化配牌
NetEvt.cmd_transformer_base_settle = "cmd_transformer_base_settle" -- transformer基础结算
NetEvt.cmd_transformer_card_settle = "cmd_transformer_card_settle" -- transformer麻将牌结算
NetEvt.cmd_transformer_lucky_settle = "cmd_transformer_lucky_settle" -- transformer马牌结算
NetEvt.cmd_transformer_global_settle = "cmd_transformer_global_settle" -- transformer全局结算
NetEvt.cmd_transformer_update_energy = "cmd_transformer_update_energy" -- transformer同步率广播

---@type TransformerCardModel
local _instance
local RuntimePlatform = UnityEngine.RuntimePlatform
local Application = UnityEngine.Application

function M:Init()
    self:ClearLog()
    self:ClearGameData()

    _instance = self
    self.isPcPlatform = Application.platform == RuntimePlatform.WindowsPlayer or Application.isEditor or Application.platform == RuntimePlatform.OSXPlayer or Application.platform == RuntimePlatform.LinuxPlayer
    Event.AddListener(NetEvt.transformerRoomInfo, self.OnTransformerRoomInfo)
    Event.AddListener(NetEvt.transformerUserBasicInfo, self.OnTransformerUserBasicInfo)
    Event.AddListener(NetEvt.transformerUserMapInfo, self.OnTransformerUserMapInfo)
end

function M:Release()
    Event.RemoveListener(NetEvt.transformerRoomInfo, self.OnTransformerRoomInfo)
    Event.RemoveListener(NetEvt.transformerUserBasicInfo, self.OnTransformerUserBasicInfo)
    Event.RemoveListener(NetEvt.transformerUserMapInfo, self.OnTransformerUserMapInfo)
end

function M:EnterGame()
    self.isWaitEnterGame = true
    self:InitGameData()
end

function M:AddLog(log, isTitle)
    table.insert(self.logs, {
        log = log,
        isTitle = isTitle,
    })
end

function M:GetLog()
    return self.logs
end

function M:ClearLog()
    self.logs = {}
end

function M:InitGameData()
    self:ClearGameData()
    self.isInitGameData = true

    self:transformerUserBasicInfo()
end

function M:IsOnGame()
    return self.roomInfo ~= nil or self.mapInfo ~= nil
end

function M:IsOnRoom()
    return self.roomInfo ~= nil
end

function M:GetRoomInfo()
    return self.roomInfo
end

function M:GetMapInfo()
    return self.mapInfo
end

function M:GetBasicInfo()
    return self.basicInfo
end

function M:GetCurNodeInfo()
    return self.mapInfo ~= nil and self.mapNodeInfoDict[self.mapInfo.position] or nil
end

function M:IsEndNode()
    return self.mapInfo ~= nil and self.mapInfo.position == self.mapInfo.endId or false
end

function M:IsNodeDone()
    local nodeInfo = self:GetCurNodeInfo()

    if not nodeInfo then
        return false
    end

    if nodeInfo.type == EnumDefine.TransformerMapNodeType.Empty
    or nodeInfo.status == EnumDefine.TransformerMapNodeStatus.Leave
    or nodeInfo.status == EnumDefine.TransformerMapNodeStatus.FinishEvent
    or (nodeInfo.status == EnumDefine.TransformerMapNodeStatus.FinishBattle and not self:HasEvent()) then
        return true
    end
    return false
end

function M:IsBattleNode()
    local nodeInfo = self:GetCurNodeInfo()

    if not nodeInfo then
        return false
    end

    local type = nodeInfo.type
    return type == EnumDefine.TransformerMapNodeType.NormalGame or type == EnumDefine.TransformerMapNodeType.EliteGame or type == EnumDefine.TransformerMapNodeType.BossGame
end

function M:HasEvent()
    local nodeInfo = self:GetCurNodeInfo()

    if not nodeInfo then
        return false
    end

    if nodeInfo.upgradeTimes > 0
    or (nodeInfo.buffList and #nodeInfo.buffList > 0)
    or (nodeInfo.skillList and #nodeInfo.skillList > 0)
    or (nodeInfo.effectList and #nodeInfo.effectList > 0 and nodeInfo.effectOptCardList and #nodeInfo.effectOptCardList > 0)
    or (nodeInfo.awardEvents and #nodeInfo.awardEvents > 0)then
        return true
    end
    return false
end

function M:IsCanSelectEvent(nodeInfo)
    return self:GetDoneEventCnt(nodeInfo) < nodeInfo.maxEventSelectNum
end

function M:GetDoneEventCnt(nodeInfo)
    local cnt = 0
    for i, v in ipairs(nodeInfo.awardEvents) do
        if v.status == 1 then
            cnt = cnt + 1
        end
    end
    return cnt
end

function M:SkillIsPro(skillInfo, roleInfo)
    if not roleInfo then
        roleInfo = self:GetRoleInfo()
    end

    if roleInfo and roleInfo.talent == EnumDefine.TransformerRoleTalentType.SkillPro then
        return true
    end

    return skillInfo.level and skillInfo.level > 0
end

function M:IsHitLuckyCard(cardInfo, luckyCardInfo)
    return (luckyCardInfo.singleEffect == EnumDefine.TransformerCardSingleEffectType.WanShu and cardInfo.calcType == luckyCardInfo.type)
    or (cardInfo.calcType == luckyCardInfo.type and cardInfo.calcCardId == luckyCardInfo.cardId and cardInfo.calcIsChi == cardInfo.isChi)
end

function M:IsCanChooseOrDiscard()
    return not self.initActionData and not self.baseSettleData and not self.cardSettleData and not self.luckySettleData and not self.globalSettleData
end

function M:ClearSettlementData()
    self.baseSettleData = nil
    self.cardSettleData = nil
    self.luckySettleData = nil
    self.globalSettleData = nil
    Event.Brocast(InternalEvt.transformer_settle_change)
end

function M:ClearInitActionData()
    self.initActionData = nil
    Event.Brocast(InternalEvt.transformer_settle_change)
end

function M:GetInitActionData()
    return self.initActionData
end

function M:GetGlobalSettleData()
    return self.globalSettleData
end

function M:GetRoleInfo()
    if not self:IsOnGame() then
        return
    end

    local roleInfo
    if self:IsOnRoom() then
        roleInfo = self.roomInfo.roleInfo
    else
        roleInfo = self.basicInfo.roleInfo
    end
    roleInfo.talentEffectCardType = self.talentEffectCardType
    return roleInfo
end

function M:GetBattleCardCnt()
    return self.battleCardCnt
end

function M:IsTalentCanChangePushCardType(talent)
    return talent == EnumDefine.TransformerRoleTalentType.PushCardChangeType
end

function M:GetCurLevelName()
    local basicInfo = self:GetBasicInfo()
    local nodeInfo = self:GetCurNodeInfo()
    return self:GetLevelName(basicInfo.layer, nodeInfo.id, basicInfo.mode)
end

function M:GetLevelName(layer, node, mode)
    local modeKey = mode == EnumDefine.TransformerGameMode.Normal and "t_mode_normal" or "t_mode_endless"
    local modeName = self:GetLanguage(modeKey)
    return string.format(self:GetLanguage("t_gameplay_info_level"), layer, node, modeName)
end

function M:GetCurMod()
    local basicInfo = self:GetBasicInfo()
    return basicInfo.mode
end

function M:GetSkillList()
    if self:IsOnRoom() then
        return self.roomInfo.skillList
    else
        return self.basicInfo.skillList
    end
end

function M:BackToHome()
    self:ClearLog()
    self:ClearGameData()

    UIHelper.HideView(UIViewDef.TransformerCardMain)
    UIHelper.HideView(UIViewDef.TransformerCardMapEnum)
    UIHelper.HideView(UIViewDef.TransformerCardRoleSelect)
    UIHelper.HideView(UIViewDef.TransformerCardFail)
    UIHelper.HideView(UIViewDef.TransformerCardGameEnd)
end

function M:GetLanguage(key)
    --local curLanguage = LocalizationUtil.GetLanguage()
    --local conf = Configuration.transformer_card_language_config[key]
    --return conf ~= nil and conf[curLanguage] or key
    return i18NStr[key] or key
end

function M:GetEnemyName(modeEffectId, nodeType, mode)
    local key = modeEffectId > 0 and "t_enemy_name_" .. modeEffectId or "t_enemy_node_name_" .. nodeType
    local name = self:GetLanguage(key)
    if mode == EnumDefine.TransformerGameMode.Endless then
        name = name .. self:GetLanguage("t_enemy_endless_suffix")
    end
    return name
end

function M:GetEnemyDesc(modeEffectId, nodeType)
    local key = modeEffectId > 0 and "t_enemy_des_" .. modeEffectId or "t_general_enemy_des"
    return self:GetLanguage(key)
end

function M:GetBiZhongIcon(mutilEffects)
    if #mutilEffects == 0 then
        return nil;
    end
    if #mutilEffects < 2 then
        if mutilEffects[1] == EnumDefine.TransformerCardMultiEffectType.BiZhong then
            return "bizhong_1"
        else
            return "bizhong_2"
        end
    else
        return "bizhong_3"
    end
end

function M:IsOnForge()
    local nodeInfo = self:GetCurNodeInfo()
    return nodeInfo and nodeInfo.upgradeTimes > 0
end

function M:HasStatus(skillInfo, status)
    if status == EnumDefine.TransformerCardSkillStateType.Active then
        return not skillInfo.status or skillInfo.status == status
    else
        return skillInfo.status and skillInfo.status & status > 0
    end
end

function M:ConvertCardFlag(type,cardId,isChi)
    return tonumber(self:ConvertCardFlagStr(type,cardId,isChi))
end

function M:ConvertCardFlagStr(type,cardId,isChi)
    local numberStr = "0x"
    if isChi then
        numberStr = numberStr.."1"..(type-1)..(cardId)
    else
        if type == EnumDefine.TransformerBattleCardType.Zi then
            numberStr = numberStr..(cardId+2)..1
        else
            numberStr = numberStr..(type-1)..(cardId)
        end
    end
    return numberStr
end

function M:IsSpecialCard(cardInfo)
    return cardInfo.isChi
            or cardInfo.singleEffect ~= EnumDefine.TransformerCardSingleEffectType.Empty
            or (not FunctionUtil.IsLuaNil(cardInfo.multiEffect) and #cardInfo.multiEffect > 0)
end

function M:GetCardHashKey(cardInfo)
    local flag = self:ConvertCardFlag(cardInfo.type, cardInfo.cardId, cardInfo.isChi)

    local hash = 17
    hash = hash * 31 + flag
    hash = hash * 31 + (cardInfo.isChi and 1 or 0)
    hash = hash * 31 + cardInfo.singleEffect

    if not FunctionUtil.IsLuaNil(cardInfo.multiEffect) then
        for i, v in ipairs(cardInfo.multiEffect) do
            hash = hash * 31 + v
        end
    end

    return hash
end

function M:GetRandCards()
    return self.randCards
end

function M:GetTingInfo(cardGroupList)
    local key = self:GroupIdsToKey(cardGroupList)
    local tingInfo = self.tingInfoDict[key]
    if not tingInfo then
        self:transformerRoomTingInfo(cardGroupList)
    else
        Event.Brocast(NetEvt.transformerRoomTingInfo, tingInfo, key)
    end
end

function M:ClearTingInfo()
    self.tingInfoDict = {}
end

function M:ClearGameData()
    self.isInitGameData = false
    self.roomInfo = nil
    self.basicInfo = nil
    self.mapInfo = nil
    self.mapNodeInfoDict = {}
    self.randCards = {}
    self.battleCardCnt = 0
    self.talentEffectCardType = EnumDefine.TransformerBattleCardType.Empty

    self:ClearTingInfo()
    self:ClearSettlementData()
    self:ClearInitActionData()
end

function M:GroupIdsToKey(ids)
    ids = TableUtil.CloneTable(ids)
    table.sort(ids, function(a, b)
        return a < b
    end)
    local key = ""
    for i, v in ipairs(ids) do
        if i == 1 then
            key = v
        else
            key = key .. "_" .. v
        end
    end
    return key
end

function M.OnTransformerRoomInfo(data)
    if not _instance.isInitGameData then
        return
    end

    _instance:OnInitGameDataEnd()
end

function M.OnTransformerUserBasicInfo(data)
    if not _instance.isInitGameData then
        return
    end

    if data == nil then
        _instance:OnInitGameDataEnd()
    else
        _instance:transformerUserMapInfo()
    end
end

function M.OnTransformerUserMapInfo(data)
    if not _instance.isInitGameData then
        return
    end

    _instance:transformerRoomInfo()
end

function M:OnInitGameDataEnd()
    self.isInitGameData = false
    Event.Brocast(InternalEvt.transformer_init_game_data)
    if self.isWaitEnterGame then
        self.isWaitEnterGame = false
        if self:IsOnGame() then
            UIHelper.ShowView(UIViewDef.TransformerCardContinue)
        else
            UIHelper.ShowView(UIViewDef.TransformerCardRoleSelect)
        end
    end
end

function M:SetNodeLeave(id)
    for i, nodeInfo in ipairs(self.mapInfo.Map) do
        if nodeInfo.id == id then
            nodeInfo.status = EnumDefine.TransformerMapNodeStatus.Leave
            break
        end
    end
end

-- TODO 临时的，后面左表现的时候要修改
--function M:ApplyEventChangeCard(events)
--    for _, skill in ipairs(events.skillList) do
--        local data = skill.data
--        local matchChangeCardGroup = data.matchChangeCardGroup
--        local matchModifyCardGroup = data.matchModifyCardGroup
--
--        if not FunctionUtil.IsLuaNil(matchChangeCardGroup) then
--            for i, v in pairs(matchChangeCardGroup) do
--                self.roomInfo.matchCardsGroup[i] = v
--            end
--        end
--
--        if not FunctionUtil.IsLuaNil(matchModifyCardGroup) then
--            for i, v in ipairs(matchModifyCardGroup) do
--                for j, matchCardGroup in ipairs(self.roomInfo.matchCardsGroup) do
--                    if v.id == matchCardGroup.id then
--                        self.roomInfo.matchCardsGroup[j] = v
--                    end
--                end
--            end
--        end
--
--        if data.remainActionTimes > 0 then
--            self.roomInfo.remainActionTimes = data.remainActionTimes
--        end
--
--        if data.remainChangeTimes > 0 then
--            self.roomInfo.remainChangeTimes = data.remainChangeTimes
--        end
--    end
--
--    for _, effect in ipairs(events.gameModeEffectList) do
--        local data = effect.data
--        if not FunctionUtil.IsLuaNil(data.skillList) then
--            self.roomInfo.skillList = data.skillList
--        end
--
--        if data.remainActionTimes > 0 then
--            self.roomInfo.remainActionTimes = data.remainActionTimes
--        end
--
--        if data.targetPoint ~= nil and data.targetPoint ~= "" then
--            self.roomInfo.targetPoint = tonumber(data.targetPoint)
--        end
--    end
--end

function M:SetRoomInfoRemainChangeTimes(remainChangeTimes)
    self.roomInfo.remainChangeTimes = remainChangeTimes
end

function M:SetRoomInfoMatchChangeCardGroup(matchChangeCardGroup)
    for i, v in pairs(matchChangeCardGroup) do
        self.roomInfo.matchCardsGroup[i] = v
    end
end

function M:SetRoomInfoMatchModifyCardGroup(matchModifyCardGroup)
    for i, v in ipairs(matchModifyCardGroup) do
        for j, matchCardGroup in ipairs(self.roomInfo.matchCardsGroup) do
            if v.id == matchCardGroup.id then
                self.roomInfo.matchCardsGroup[j] = v
            end
        end
    end
end

function M:SetRoomInfoSkillList(skillList)
    self.roomInfo.skillList = skillList
end

function M:SetRoomInfoRemainActionTimes(remainActionTimes)
    self.roomInfo.remainActionTimes = remainActionTimes
end

function M:SetRoomInfoTargetPoint(targetPoint)
    self.roomInfo.targetPoint = targetPoint
end

function M:ApplyInitActionData()
    local data = self.initActionData
    self.battleCardCnt = data.battleCardsNum
    self.talentEffectCardType = data.talentEffectCardType
    self.roomInfo.matchCardsGroup = data.matchCardGroup
    self.roomInfo.randCardType = data.randCardType
    self.roomInfo.handCards = {}
    self:ClearTingInfo()
end

function M:ApplyGlobalSettleData()
    local data = self.globalSettleData
    self.roomInfo.totalPoint = data.globalTotalPoint
    if not data.canRevert then
        self.roomInfo.remainActionTimes = self.roomInfo.remainActionTimes - 1
    end
end

--------------- 广播 --------------

function M:SetInitActionData(data)
    self.initActionData = data
    -- 数据的修改要改成在MainView里执行到对应步骤才执行
    --self.battleCardCnt = data.battleCardsNum
    --self.talentEffectCardType = data.talentEffectCardType
    --if self.roomInfo then
    --    self.roomInfo.matchCardsGroup = data.matchCardGroup
    --    self.roomInfo.randCardType = data.randCardType
    --    self.roomInfo.handCards = {}
    --    self:ApplyEventChangeCard(data.events)
    --end
    --self:ClearTingInfo()
    Event.Brocast(NetEvt.cmd_transformer_init_action, data)
    Event.Brocast(InternalEvt.transformer_settle_change)
end

function M:SetBaseSettleData(data)
    self.baseSettleData = data
    --self:ApplyEventChangeCard(data.events)
    Event.Brocast(NetEvt.cmd_transformer_base_settle, data)
    Event.Brocast(InternalEvt.transformer_settle_change)
end

function M:SetCardSettleData(data)
    self.cardSettleData = data
    Event.Brocast(NetEvt.cmd_transformer_card_settle, data)
    Event.Brocast(InternalEvt.transformer_settle_change)
end

function M:SetLuckySettleData(data)
    self.luckySettleData = data
    Event.Brocast(NetEvt.cmd_transformer_lucky_settle, data)
    Event.Brocast(InternalEvt.transformer_settle_change)
end

function M:SetGlobalSettleData(data)
    self.globalSettleData = data
    -- 数据的修改要改成在MainView里执行到对应步骤才执行
    --if self.roomInfo then
    --    self.roomInfo.totalPoint = data.globalTotalPoint
    --    if not data.canRevert then
    --        self.roomInfo.remainActionTimes = self.roomInfo.remainActionTimes - 1
    --    end
    --end
    Event.Brocast(NetEvt.cmd_transformer_global_settle, data)
    Event.Brocast(InternalEvt.transformer_settle_change)
end

------------- 房间协议 -------------

function M:transformerRoomUserAction(actionType, cardGroupList, isRevert)
    local data = {
        roomId = self.roomInfo.roomId,
        actionType = actionType,
        cardGroupList = cardGroupList,
        isRevert = isRevert,
    }
    HttpUtil.MjGamePost("lobbys/transformerRoomUserAction", data, RSP.transformerRoomUserAction, data)
end

function M:transformerRoomInfo()
    local data = nil
    HttpUtil.MjGamePost("lobbys/transformerRoomInfo", data, RSP.transformerRoomInfo, data, true)
end

function M:transformerRoomCardTypeInfo()
    local data = nil
    HttpUtil.MjGamePost("lobbys/transformerRoomCardTypeInfo", data, RSP.transformerRoomCardTypeInfo, data)
end

function M:transformerRoomBattleCards()
    local data = nil
    HttpUtil.MjGamePost("lobbys/transformerRoomBattleCards", data, RSP.transformerRoomBattleCards, data)
end

function M:transformerRoomDiscardSkill(id,type,chooseId)
    local data = {
        roomId = self.roomInfo.roomId,
        id = id,
        type = type,
        chooseId = chooseId,
    }
    HttpUtil.MjGamePost("lobbys/transformerRoomDiscardSkill", data, RSP.transformerRoomDiscardSkill, data)
end

function M:transformerRoomAdjustSkill(list)
    local data = {roomId = self.roomInfo.roomId, idList = list}
    HttpUtil.MjGamePost("lobbys/transformerRoomAdjustSkill", data, RSP.transformerRoomAdjustSkill, data)
end

function M:transformerRoomTingInfo(cardGroupList)
    local data = {roomId = self.roomInfo.roomId, cardGroupList = cardGroupList}
    HttpUtil.MjGamePost("lobbys/transformerRoomTingInfo", data, RSP.transformerRoomTingInfo, data)
end

------------- 地图协议 -------------

function M:transformerGameConfig()
    local data = nil
    HttpUtil.MjGamePost("lobbys/transformerGameConfig", data, RSP.transformerGameConfig, data)
end

function M:transformerUserBasicInfo(onlineMark)
    local data = {onlineMark = onlineMark}
    HttpUtil.MjGamePost("lobbys/transformerUserBasicInfo", data, RSP.transformerUserBasicInfo, data, true)
end

function M:transformerUserQuit()
    local data = nil
    HttpUtil.MjGamePost("lobbys/transformerUserQuit", data, RSP.transformerUserQuit, data)
end

function M:transformerUserMapInfo()
    local data = nil
    HttpUtil.MjGamePost("lobbys/transformerUserMapInfo", data, RSP.transformerUserMapInfo, data)
end

function M:transformerUserBattleCardInfo()
    local data = nil
    HttpUtil.MjGamePost("lobbys/transformerUserBattleCardInfo", data, RSP.transformerUserBattleCardInfo, data)
end

function M:transformerUserCardTypeInfo()
    local data = nil
    HttpUtil.MjGamePost("lobbys/transformerUserCardTypeInfo", data, RSP.transformerUserCardTypeInfo, data)
end

function M:transformerGameCreate(roleId, difficulty)
    local data = {
        roleId = roleId,
        difficulty = difficulty,
    }
    HttpUtil.MjGamePost("lobbys/transformerGameCreate", data, RSP.transformerGameCreate, data)
end

function M:transformerGameDiscardSkill(id, type, chooseId)
    local data = { id = id, type = type, chooseId = chooseId }
    HttpUtil.MjGamePost("lobbys/transformerGameDiscardSkill", data, RSP.transformerGameDiscardSkill, data)
end

function M:transformerGameAdjustSkill(list)
    local data = {idList = list}
    HttpUtil.MjGamePost("lobbys/transformerGameAdjustSkill", data, RSP.transformerGameAdjustSkill, data)
end

function M:transformerSelectMapEvent(id, type, skip)
    local data = {
        id = id,
        type = type,
        skip = skip,
    }
    HttpUtil.MjGamePost("lobbys/transformerSelectMapEvent", data, RSP.transformerSelectMapEvent, data)
end

function M:transformerResetMapEvent(type)
    local data = { type = type }
    HttpUtil.MjGamePost("lobbys/transformerResetMapEvent", data, RSP.transformerResetMapEvent, data)
end

function M:transformerHandleMapEvent(type, actionSkillIds, chooseSkillId, chooseBuffIds, chooseEffectId, effectCardIds)
    local data = {
        type = type,
        actionSkillIds = actionSkillIds,
        chooseSkillId = chooseSkillId,
        chooseBuffIds = chooseBuffIds,
        chooseEffectId = chooseEffectId,
        effectCardIds = effectCardIds,
    }
    HttpUtil.MjGamePost("lobbys/transformerHandleMapEvent", data, RSP.transformerHandleMapEvent, data)
end

function M:transformerStartBattle()
    local data = nil
    HttpUtil.MjGamePost("lobbys/transformerStartBattle", data, RSP.transformerStartBattle, data)
end

function M:transformerEndGame(type)
    local data = {type = type}
    HttpUtil.MjGamePost("lobbys/transformerEndGame", data, RSP.transformerEndGame, data)
end

function M:transformerUserLayerInfo()
    HttpUtil.MjGamePost("lobbys/transformerUserLayerInfo", data, RSP.transformerUserLayerInfo, data)
end

------------- RSP -------------

function RSP.transformerRoomUserAction(ret_data, req_data)
    local data = ret_data.data
    local roomInfo = _instance.roomInfo
    -- TODO 事件处理
    if req_data.actionType == EnumDefine.TransformerRoomUserAction.diacardCard then
        roomInfo.remainChangeTimes = roomInfo.remainChangeTimes - 1
        roomInfo.matchCardsGroup = data.matchCardGroup
        --_instance:ApplyEventChangeCard(data.events)
        _instance:ClearTingInfo()
    else
        roomInfo.handCards = TableUtil.CloneTable(data.handCards)
        table.remove(roomInfo.handCards, 5)
        _instance.randCards = data.randCards

        if req_data.actionType == EnumDefine.TransformerRoomUserAction.chooseCard then
            for _, id in ipairs(req_data.cardGroupList) do
                for i, matchCard in ipairs(roomInfo.matchCardsGroup) do
                    if matchCard.id == id then
                        table.remove(roomInfo.matchCardsGroup, i)
                        break
                    end
                end
            end
        elseif req_data.actionType == EnumDefine.TransformerRoomUserAction.revert and req_data.isRevert then
            local randCardType = {}
            for i, randCard in ipairs(_instance.randCards) do
                local type = tostring(randCard.type)
                randCardType[type] = (randCardType[type] or 0) + 1
            end
            roomInfo.randCardType = randCardType
        end
    end

    Event.Brocast(NetEvt.transformerRoomUserAction, data, req_data)
end

function RSP.transformerRoomInfo(ret_data, req_data)
    if ret_data.code == ErrorCode.OK  then
        _instance.roomInfo = ret_data.data
        -- TODO 这里得做成先表现变化再应用变更
        --if _instance.initActionData then
        --    _instance.roomInfo.matchCardsGroup = _instance.initActionData.matchCardGroup
        --    _instance.roomInfo.randCardType = _instance.initActionData.randCardType
        --    _instance:ApplyEventChangeCard(_instance.initActionData.events)
        --end
        _instance.battleCardCnt = _instance.roomInfo.battleCardsNum
    else
        _instance.roomInfo = nil
    end
    Event.Brocast(NetEvt.transformerRoomInfo, _instance.roomInfo)
end

function RSP.transformerRoomCardTypeInfo(ret_data, req_data)
    Event.Brocast(NetEvt.transformerRoomCardTypeInfo, ret_data.data)
end

function RSP.transformerRoomBattleCards(ret_data, req_data)
    Event.Brocast(NetEvt.transformerRoomBattleCards, ret_data.data)
end

function RSP.transformerRoomDiscardSkill(ret_data, req_data)
    _instance.roomInfo.skillList = ret_data.data
    Event.Brocast(NetEvt.transformerRoomDiscardSkill, ret_data.data)
end

function RSP.transformerRoomAdjustSkill(ret_data, req_data)
    _instance.roomInfo.skillList = ret_data.data
    Event.Brocast(NetEvt.transformerRoomAdjustSkill, ret_data.data)
end

function RSP.transformerRoomTingInfo(ret_data, req_data)
    local key = _instance:GroupIdsToKey(req_data.cardGroupList)
    _instance.tingInfoDict[key] = ret_data.data
    Event.Brocast(NetEvt.transformerRoomTingInfo, ret_data.data, key)
end

function RSP.transformerGameConfig(ret_data, req_data)
    Event.Brocast(NetEvt.transformerGameConfig, ret_data.data)
end

function RSP.transformerUserBasicInfo(ret_data, req_data)
    if ret_data.code == ErrorCode.OK then
        _instance.basicInfo = ret_data.data
        _instance.battleCardCnt = _instance.basicInfo.battleCardNum
    else
        _instance.basicInfo = nil
    end
    Event.Brocast(NetEvt.transformerUserBasicInfo, _instance.basicInfo)
end

function RSP.transformerUserQuit(ret_data, req_data)
    Event.Brocast(NetEvt.transformerUserQuit)
end

function RSP.transformerUserMapInfo(ret_data, req_data)
    _instance.mapNodeInfoDict = {}
    if ret_data.code == ErrorCode.OK then
        _instance.mapInfo = ret_data.data
        for i, nodeInfo in ipairs(_instance.mapInfo.Map) do
            _instance.mapNodeInfoDict[nodeInfo.id] = nodeInfo
        end
    else
        _instance.mapInfo = nil
    end
    Event.Brocast(NetEvt.transformerUserMapInfo, _instance.mapInfo)
end

function RSP.transformerUserBattleCardInfo(ret_data, req_data)
    Event.Brocast(NetEvt.transformerUserBattleCardInfo, ret_data.data)
end

function RSP.transformerUserCardTypeInfo(ret_data, req_data)
    Event.Brocast(NetEvt.transformerUserCardTypeInfo, ret_data.data)
end

function RSP.transformerGameCreate(ret_data, req_data)
    Event.Brocast(NetEvt.transformerGameCreate, ret_data.data)
end

function RSP.transformerGameDiscardSkill(ret_data, req_data)
    _instance.basicInfo = ret_data.data
    Event.Brocast(NetEvt.transformerGameDiscardSkill, ret_data.data)
end

function RSP.transformerGameAdjustSkill(ret_data, req_data)
    _instance.basicInfo.skillList = ret_data.data
    Event.Brocast(NetEvt.transformerGameAdjustSkill, ret_data.data)
end

function RSP.transformerSelectMapEvent(ret_data, req_data)
    if _instance.mapInfo then
        for i, nodeInfo in ipairs(_instance.mapInfo.Map) do
            if nodeInfo.id == ret_data.data.nodeInfo.id then
                _instance.mapInfo.Map[i] = ret_data.data.nodeInfo
                _instance.mapNodeInfoDict[nodeInfo.id] = ret_data.data.nodeInfo

                if _instance.mapInfo.position ~= nodeInfo.id and ret_data.data.nodeInfo.status == EnumDefine.TransformerMapNodeStatus.Arrive then
                    _instance:SetNodeLeave(_instance.mapInfo.position)
                    _instance.mapInfo.position = nodeInfo.id
                end
                break
            end
        end
    end
    _instance.battleCardCnt = ret_data.data.battleCardsNum
    Event.Brocast(NetEvt.transformerSelectMapEvent, ret_data.data, req_data)
end

function RSP.transformerResetMapEvent(ret_data, req_data)
    if _instance.mapInfo then
        for i, nodeInfo in ipairs(_instance.mapInfo.Map) do
            if nodeInfo.id == ret_data.data.nodeInfo.id then
                _instance.mapInfo.Map[i] = ret_data.data.nodeInfo
                _instance.mapNodeInfoDict[nodeInfo.id] = ret_data.data.nodeInfo

                if _instance.mapInfo.position ~= nodeInfo.id and ret_data.data.nodeInfo.status == EnumDefine.TransformerMapNodeStatus.Arrive then
                    _instance:SetNodeLeave(_instance.mapInfo.position)
                    _instance.mapInfo.position = nodeInfo.id
                end
                break
            end
        end
    end
    Event.Brocast(NetEvt.transformerResetMapEvent, ret_data.data)
end

function RSP.transformerHandleMapEvent(ret_data, req_data)
    if _instance.mapInfo then
        for i, nodeInfo in ipairs(_instance.mapInfo.Map) do
            if nodeInfo.id == ret_data.data.nodeInfo.id then
                _instance.mapInfo.Map[i] = ret_data.data.nodeInfo
                _instance.mapNodeInfoDict[nodeInfo.id] = ret_data.data.nodeInfo

                if _instance.mapInfo.position ~= nodeInfo.id and ret_data.data.nodeInfo.status == EnumDefine.TransformerMapNodeStatus.Arrive then
                    _instance:SetNodeLeave(_instance.mapInfo.position)
                    _instance.mapInfo.position = nodeInfo.id
                end

                break
            end
        end
    end
    _instance.basicInfo = ret_data.data.basicInfo

    Event.Brocast(NetEvt.transformerHandleMapEvent, ret_data.data, req_data)
end

function RSP.transformerStartBattle(ret_data, req_data)
    _instance:transformerRoomInfo()

    Event.Brocast(NetEvt.transformerStartBattle, ret_data.data)
end

function RSP.transformerEndGame(ret_data, req_data)
    _instance:ClearGameData()

    Event.Brocast(NetEvt.transformerEndGame, req_data.type, ret_data.data)
end

function RSP.transformerUserLayerInfo(ret_data, req_data)
    Event.Brocast(NetEvt.transformerUserLayerInfo, ret_data.data)
end

return M