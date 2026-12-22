local DropMjItem = require "UIView/DropMjGame/DropMjItem"
local MjItem = require "UIView/DropMjGame/MjItem"
local MeldDropMjItem = require "UIView/DropMjGame/MeldDropMjItem"
local SimpleListView = require "UIView.Common.SimpleListView"
local TimerTable = require "Common/TimerTable"

local Wait_Spawn_Ready_Card_Time = 1
local Add_Substitute_Cnt = 6
local Max_Substitute_Cnt = 6
local Substitute_Col_Cnt = 3
local Substitute_Row_Cnt = Max_Substitute_Cnt / Substitute_Col_Cnt
local Max_Round = 20
local Max_BaoPai_Cnt = 5
local Move_Speed = 3
local Max_Prop_Cnt = 6
local Prop_Col_Cnt = 3
local Prop_Row_Cnt = Max_Prop_Cnt / Prop_Col_Cnt
local Show_Debuff_Min_Layer = 31
local Show_Debuff_Setp_Layer = 10
local Show_Debuff_Tips_Layer = 3

local HookMoveRange = 3.91

local MaxPlayTime = 86400 -- 24小时

local Default_Width = 9.8220291137695
local Default_Orthographic_Size = 5.4

local UIViewBase = require "Modules/UIView/UIViewBase"
---@class DropMjGameView
local M = class(UIViewBase)

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DropMjGameBinder
---@field dropMjItemPrefab UnityEngine.GameObject
---@field mjItemPrefab UnityEngine.GameObject
---@field gameArea UnityEngine.GameObject
---@field cacheRoot UnityEngine.RectTransform
---@field closeBtn ButtonAnimation
---@field meldGroup UnityEngine.RectTransform
---@field uiMjItemPrefab UnityEngine.GameObject
---@field downBtn ButtonAnimation
---@field leftBtn UnityEngine.GameObject
---@field rightBtn UnityEngine.GameObject
---@field substituteGroup UnityEngine.RectTransform
---@field roundWindText UnityEngine.UI.Text
---@field seatWindText UnityEngine.UI.Text
---@field scoreText UnityEngine.UI.Text
---@field roundText UnityEngine.UI.Text
---@field baoPaiGroup UnityEngine.RectTransform
---@field kanBtn ButtonAnimation
---@field propGroup UnityEngine.RectTransform
---@field propItemPrefab UnityEngine.GameObject
---@field mask UnityEngine.GameObject
---@field cancelSelectBtn UnityEngine.GameObject
---@field meldDropMjItemRoot UnityEngine.RectTransform
---@field meldDropMjItemPrefab UnityEngine.GameObject
---@field animRoot UnityEngine.Animator
---@field buffInfoItem UnityEngine.GameObject
---@field buffInfoListView UnityEngine.RectTransform
---@field buffInfoBtn UnityEngine.GameObject
---@field modeBtn UnityEngine.GameObject
---@field modeBg UnityEngine.UI.Image
---@field modeBtnText UnityEngine.UI.Text
---@field buffInfoPopView UnityEngine.GameObject
---@field buffInfoPopCloseBtn UnityEngine.GameObject
function M:OnBindVariable()
    ---@type DropMjGameBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiCamera = GameModules.UIMgr:GetCamera()
    self.timerTable = TimerTable.new()

    ---@type DropMjGameModel
    self.dropMjGameModel = GameModules.ModelMgr:GetModel(EModelType.DropMjGameModel)

    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    local uiElemsBinder = self.uiElemsBinder

    self.uiMjItemPool = {}
    self.dropMjItemPool = {}
    self.mjItemPool = {}
    self.meldDropMjItemPool = {}

    self.meldDropMjDict = {}

    ---@type DropMjItem[]
    self.dropMjItemDict = {}

    self.collisionDict = {}

    ---@type MeldData[]
    self.meldDatas = {}
    self.sortMeldDatas = {}
    self.meldItems = {}

    self.substitutes = {}
    self.substituteItems = {}

    self.fnOnDropMjItemCache = function(item)
        self:InnerCacheDropMjItem(item)
    end
    self.fnOnMjItemGet = function()
        return self:GetMjItem()
    end
    self.fnOnMjItemCache = function(item)
        self:CacheMjItem(item)
    end
    self.fnOnCollisionEnter2D = function(go, targetGo)
        self:OnCollisionEnter2D(go, targetGo)
    end
    self.fnOnCollisionExit2D = function(go, targetGo)
        self:OnCollisionExit2D(go, targetGo)
    end
    self.fnOnMeldDropMjItemCache = function(item)
        self:CacheMeldDropMjItem(item)
    end

    self.nextMjItems = {}
    for i, gameObject in ipairs(uiElemsBinder.nextMjItems) do
        self.nextMjItems[i] = CommonHelper.GetUIElemBinder(gameObject)
    end

    self.id = 0
    ---@type DropMjItem
    self.readyDropMjItem = nil
    self.waitSpawnReadyCardTime = 0
    self.uiMjItemWidth = uiElemsBinder.uiMjItemPrefab.transform.sizeDelta.x
    self.meldMjGroupWidth = uiElemsBinder.meldGroup.sizeDelta.x
    self.lineY = 0

    self.isCuoHu = false
    self.isLeftDown = false
    self.isRightDown = false
    self.shootCnt = 0
    self.totalShootCnt = 0
    self.round = 0
    self.isTweenScore = false
    self.tweenScoreT = 0
    self.score = 0
    self.targetScore = 0
    self.isKan = false
    self.kanDropMjItemId = nil
    self.isYiFa = false
    self.yiFaDropMjItemId = nil

    self.isStop = false
    self.isRoundPlaying = false
    self.isPlaying = false

    self.isDropMjItemRaycast = false

    self.serverResultData = nil
    self.clientResultData = nil

    self.isSelectSubstitute = false
    self.isSelectProp = false
    self.selectedSubstituteIndex = nil
    self.selectedPropIndex = nil

    self.isCanCancelProp = false

    self.usingPropIndex = nil
    self.propCheckEndFunc = nil
    self.propCheckUseFuncs = nil
    self.isCheckMeld = false
    self.propUseCntDict = {}

    self.isNeedCheckAllCollision = false
    self.isPropWaitUpdate = false

    self.gameAreaTrans = uiElemsBinder.gameArea.transform

    self.baoPaiFlags = {}
    self.baoPaiItems = {}
    local baoPaiGroup = uiElemsBinder.baoPaiGroup
    for i = 0, baoPaiGroup.childCount-1 do
        local go = baoPaiGroup:GetChild(i).gameObject
        local item = {
            gameObject = go,
            transform = go.transform,
            elemsBinder = CommonHelper.GetUIElemBinder(go)
        }
        table.insert(self.baoPaiItems, item)
    end

    self.debuffLayerDatas = {}
    self.recoverData = nil
    self.gameType = EnumDefine.DropMjGameType.Normal

    self.props = {}
    self.propListView = SimpleListView.new(uiElemsBinder.propGroup, uiElemsBinder.propItemPrefab, self.OnInitPropItem, self.OnUpdatePropItem, self)

    self.buffInfoListView = SimpleListView.new(uiElemsBinder.buffInfoListView, uiElemsBinder.buffInfoItem, self.OnInitBuffInfoItem, self.OnUpdateBuffInfoItem, self)
    self.buffInfoListView:UpdateListData(DropMjGameHelper.Buff_Type_List)

    self:UpdateLanguage()

    UpdateBeat:Add(self.OnUpdate, self)
end

--function M:OnInitBuffInfoItem(itemInfo, params, index)
--end

function M:OnUpdateBuffInfoItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder
    local conf = DropMjGameHelper.Buff_Config[data]
    elemsBinder.titleText.text = i18NStr[conf.title]
    elemsBinder.descText.text = string.format(i18NStr[conf.desc], self:GetBuffValue(data))
end

function M:GetBuffValue(buffType, debuffLayer)
    local conf = DropMjGameHelper.Buff_Config[buffType]
    if debuffLayer == nil then
        debuffLayer = self:GetBuffLayer(buffType)
    end
    if debuffLayer > conf.debuffMaxLayer then
        debuffLayer = conf.debuffMaxLayer
    end
    return conf.value + debuffLayer * conf.debuffValue
end

function M:GetBuffLayer(buffType)
    return self.debuffLayerDatas[buffType] or 0
end

function M:AddDebuffLayer(buffType)
    local conf = DropMjGameHelper.Buff_Config[buffType]
    local debuffLayer = self:GetBuffLayer(buffType) + 1
    if debuffLayer > conf.debuffMaxLayer then
        debuffLayer = conf.debuffMaxLayer
    end
    self.debuffLayerDatas[buffType] = debuffLayer
    self.buffInfoListView:ReloadDatas()
end

function M:GetUniqueId()
    self.id = self.id + 1
    return self.id
end

function M:GetGameData()
    local mjDatas = {}
    for go, item in pairs(self.dropMjItemDict) do
        if not item.isCache then
            table.insert(mjDatas, item:EncodeData())
        end
    end

    local propIds = {}
    for i, v in ipairs(self.props) do
        local isSave = true
        if self.usingPropIndex then
            if not self.isCanCancelProp and self.usingPropIndex == i then
                isSave = false
            end
        end
        if isSave then
            table.insert(propIds, v.id)
        end
    end

    local readyMjData = nil
    if self.readyDropMjItem then
        readyMjData = self.readyDropMjItem:EncodeData(true)
    end

    -- 把预备池、宝牌、备牌算到里面
    local randomCards = TableUtil.CloneTable(self.randomCards)
    -- 备牌
    for i, substitute in ipairs(self.substitutes) do
        table.insert(randomCards, substitute.flag)
    end

    -- 宝牌
    for i, flag in ipairs(self.baoPaiFlags) do
        table.insert(randomCards, flag)
    end

    -- 预备池
    for i, meldData in ipairs(self.meldDatas) do
        for j, flagData in ipairs(meldData.flagDatas) do
            table.insert(randomCards, flagData.flag)
        end
    end

    local debuff = {}
    for i, buffType in ipairs(DropMjGameHelper.Buff_Type_List) do
        debuff[buffType] = self:GetBuffLayer(buffType)
    end

    -- 关卡数、分数由服务器提供
    local gameData = {
        self.id, -- 唯一id当前值
        mjDatas, -- 游戏区的牌
        readyMjData, -- 准备下落的牌
        randomCards, -- 随机池
        self.nextCards, -- 后面会出现的牌
        propIds, -- 道具
        self.isCuoHu and 1 or 0, -- 错胡
        debuff, -- debuff
    }

    return gameData
end

function M:RecoverGame(recoverData)
    local gameData = TableUtil.CloneTable(DropMjGameHelper.DecodeGameData(recoverData.gameData))

    self.id = gameData.id
    self.isCuoHu = recoverData.isCuoHu
    self.round = recoverData.round
    self.score = recoverData.score
    self.targetScore = self.score
    self.isRoundPlaying = false
    self.isPlaying = true

    local mjRoot = self.sceneRootElemsBinder.gameArea.transform
    for i, mjData in ipairs(gameData.mjDatas) do
        local item = self:GetDropMjItem()
        item:SetData(mjData.id, mjData.flagDatas, mjData.isLock, true, mjRoot, mjData.pos)
        item:SetRotate(mjData.rotate)
        self.dropMjItemDict[item.gameObject] = item
    end

    local readyMjData = gameData.readyMjData
    if readyMjData then
        self.readyDropMjItem = self:GetDropMjItem()
        self.readyDropMjItem:SetData(readyMjData.id, readyMjData.flagDatas, false, false, self.sceneRootElemsBinder.spawnNode, Vector3.zero)
    end

    self.randomCards = gameData.randomCards

    self.nextCards = gameData.nextCards

    self.props = {}
    for i, propId in ipairs(gameData.propIds) do
        table.insert(self.props, Configuration.drop_mj_game_prop_config[propId])
    end
    self.propListView:UpdateListData(self.props)

    self.debuffLayerDatas = gameData.debuff
    self.buffInfoListView:ReloadDatas()

    self:OnGameResultSingleClose()
end

function M:SetShowNextCnt(cnt)
    self.showNextCnt = Mathf.Clamp(cnt, 1,#self.nextMjItems)

    local nextCnt = #self.nextCards
    if nextCnt > self.showNextCnt then
        local removeCnt = nextCnt - self.showNextCnt
        for i = 1, removeCnt do
            local flag = self.nextCards[#self.nextCards]
            self:CacheRandomFlag(flag)
            self.nextCards[#self.nextCards] = nil
        end
    else
        local addCnt = self.showNextCnt - nextCnt
        for i = 1, addCnt do
            table.insert(self.nextCards, self:RandomFlag())
        end
    end

    for i, gameObject in ipairs(self.uiElemsBinder.nextMjItems) do
        gameObject:SetActive(i <= self.showNextCnt)
    end
    self:UpdateNextGroup()
end

function M:GameStart()
    self.randomCards = TableUtil.CloneTable(DropMjGameHelper.All_Cards)
    self.nextCards = {}

    self:RoundStart()

    local maxGetCnt = self:GetBuffValue(DropMjGameHelper.Buff_Type.GetPropCnt)

    if maxGetCnt > 0 then
        UIHelper.ShowView(UIViewDef.DropMjGameItemSelect, self:CanGetPropCnt(), maxGetCnt, function(props)
            self:AddProps(props)
            self.isPlaying = true
        end)
    else
        self.isPlaying = true
    end
end

function M:GameRestart()
    self.isPlaying = false
    self.round = 0
    self.sceneRootElemsBinder.hook.localPosition = Vector3.zero
    self.isStop = false
    self.isCuoHu = false

    self.isSelectSubstitute = false
    self.isSelectProp = false
    self.selectedSubstituteIndex = nil
    self.selectedPropIndex = nil

    self.isCanCancelProp = false

    self.usingPropIndex = nil
    self.propCheckEndFunc = nil
    self.propCheckUseFuncs = nil
    self.isCheckMeld = false

    self.isKan = false
    self.kanDropMjItemId = nil
    self.isYiFa = false
    self.yiFaDropMjItemId = nil

    self.isNeedCheckAllCollision = false
    self.isPropWaitUpdate = false

    self.isTweenScore = false
    self.tweenScoreT = 0
    self.score = 0
    self.targetScore = 0
    self.uiElemsBinder.scoreText.text = self.score

    if self.readyDropMjItem then
        self:CacheDropMjItem(self.readyDropMjItem)
        self.readyDropMjItem = nil
        self.waitSpawnReadyCardTime = 0
    end

    self:CacheAllDropMjItems()
    self:SetDropMjItemRaycast(false)

    self.meldDatas = {}
    self:UpdateMelds()

    self.substitutes = {}
    self:UpdateSubstitute()

    self.baoPaiFlags = {}
    self:UpdateBaoPai()

    self.debuffLayerDatas = {}
    self.buffInfoListView:ReloadDatas()

    self.props = {}
    self.propListView:UpdateListData(self.props)

    self:CacheAllMeldDropMjItems()

    self:GameStart()
end

function M:IsMaxRound()
    return self.gameType == EnumDefine.DropMjGameType.Normal and self.round >= Max_Round
end

function M:SwitchMode(isPairMode)
    if isPairMode == nil then
        isPairMode = not self.isPairMode
    end

    local meldCnt = 0
    for i, meldData in ipairs(self.meldDatas) do
        if #meldData.flagDatas == 2 then
            isPairMode = false
            break
        else
            meldCnt = meldCnt + 1
        end
    end

    if meldCnt >= 4 then
        isPairMode = true
    end

    -- 没和牌才会切换
    if #self.meldDatas <= 4 then
        self.isPairMode = isPairMode
    end

    self.uiElemsBinder.modeBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DropMjGame", isPairMode and "right_quetoubutton_frame" or "right_mianzibutton_frame")
    self.uiElemsBinder.modeBtnText.text = isPairMode and i18NStr.Mahjong_Meldscape_btn_004 or i18NStr.Mahjong_Meldscape_btn_010

    self.isNeedCheckAllCollision = true
end

function M:RoundStart()
    if self:IsMaxRound() then
        return
    end

    self.propUseCntDict = {}
    self.serverResultData = nil
    self.clientResultData = nil

    self.isRoundPlaying = true
    self.shootCnt = 0
    self.totalShootCnt = 0
    self.round = self.round + 1

    self.isKan = false
    self.kanDropMjItemId = nil
    self.isYiFa = false
    self.yiFaDropMjItemId = nil

    self.isPropWaitUpdate = false

    self:SetShowNextCnt(1)
    if self.usingPropIndex then
        if self.isCanCancelProp then
            self:CancelProp()
        else
            self:OnPropUseDone()
        end
    end
    self:ClearPropSelected()
    self:ClearSubstituteSelected()

    local randomRoundWind = {}
    for k, wind in pairs(DropMjGameHelper.All_Round_Wind) do
        if wind ~= self.roundWind then
            table.insert(randomRoundWind, wind)
        end
    end
    self.roundWind = randomRoundWind[math.random(1, #randomRoundWind)]

    local randomSeatWind = {}
    for k, wind in pairs(EPlayerType) do
        if wind ~= self.seatWind then
            table.insert(randomSeatWind, wind)
        end
    end
    self.seatWind = randomSeatWind[math.random(1, #randomSeatWind)]

    self:UpdateWind()

    for go, item in pairs(self.dropMjItemDict) do
        item:ClearSubstitute()
        --item:SetLock(false)
    end

    for i, meldData in ipairs(self.meldDatas) do
        for j, flagData in ipairs(meldData.flagDatas) do
            self:CacheRandomFlag(flagData.flag)
        end
    end
    self.meldDatas = {}
    self:UpdateMelds()

    for i, substitute in ipairs(self.substitutes) do
        self:CacheRandomFlag(substitute.flag)
    end
    self.substitutes = {}
    self:UpdateSubstitute()

    for i, flag in ipairs(self.baoPaiFlags) do
        self:CacheRandomFlag(flag)
    end
    self.baoPaiFlags = {}
    self:AddBaoPai()

    self:SwitchMode(false)

    self.uiElemsBinder.scoreText.text = self.score

    local roundText = nil
    if self.gameType == EnumDefine.DropMjGameType.Normal then
        roundText = string.format("%s/%s", self.round, Max_Round)
    else
        roundText = self.round
    end
    self.uiElemsBinder.roundText.text = roundText

    self.isNeedCheckAllCollision = true
end

function M:CheckRemove()
    local mjCnt = 0
    local dropMjItems = {}
    for go, item in pairs(self.dropMjItemDict) do
        mjCnt = mjCnt + #item.flagDatas
        if not item.isLock then
            table.insert(dropMjItems, item)
        end
    end

    if mjCnt >= self:GetBuffValue(DropMjGameHelper.Buff_Type.MjItemCheckRemoveCnt) then
        local removeCnt = self:GetBuffValue(DropMjGameHelper.Buff_Type.MjItemRemoveCnt)
        local len = #dropMjItems
        while removeCnt > 0 and len > 0 do
            local index = math.random(1, len)
            local item = dropMjItems[index]
            removeCnt = removeCnt - #item.flagDatas
            dropMjItems[index] = dropMjItems[len]
            dropMjItems[len] = nil
            len = #dropMjItems
            self:CacheDropMjItem(item, true, true)
        end
    end
end

function M:UpdateWind()
    self.uiElemsBinder.roundWindText.text = i18NStr[DropMjGameHelper.Round_Wind_Lan[self.roundWind]]
    self.uiElemsBinder.seatWindText.text = i18NStr[DropMjGameHelper.Seat_Wind_Lan[self.seatWind]]
end

function M:OnShow(gameType, recoverData)
    self.gameType = gameType or EnumDefine.DropMjGameType.Normal
    self.recoverData = recoverData

    self.uiElemsBinder.animRoot:Update(0)
    LoadingSceneHelper.LoadScene(SceneType.DropMjGame)
    CommonHelper.GameFlowLog("aciton_casualgame_gaming_all")
    CommonHelper.GameFlowLog("aciton_casualgame_gaming_mahjongmeldscape")
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    local cmp = csharp.EventHandlerComp.GetOrAdd(uiElemsBinder.gameArea)

    cmp.onDrag = function(cmp, eventData)
        self:OnGameAreaDrag(eventData)
    end
    cmp.onEndDrag = function(cmp, eventData)
        self:OnGameAreaEndDrag(eventData)
    end
    cmp.onBeginDrag = function(cmp, eventData)
        self:OnGameAreaBeginDrag(eventData)
    end

    cmp.onPointerDown = function(cmp, eventData)
        self:OnGameAreaDown(eventData)
    end
    cmp.onPointerUp = function(cmp, eventData)
        self:OnGameAreaUp(eventData)
    end

    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.downBtn, self.OnDownBtnClick)
    UITools.AddSelfButtonClick(self, uiElemsBinder.kanBtn, self.OnKanBtnClick)
    UITools.AddSelfPointHandle(self, uiElemsBinder.leftBtn, self.OnLeftBtnPoint)
    UITools.AddSelfPointHandle(self, uiElemsBinder.rightBtn, self.OnRightBtnPoint)
    UITools.AddSelfPointHandle(self, uiElemsBinder.cancelSelectBtn, self.OnCancelSelectBtnClick)
    UITools.AddSelfClickHandle(self, uiElemsBinder.buffInfoBtn, self.OnBuffInfoBtnClick)
    UITools.AddSelfClickHandle(self, uiElemsBinder.buffInfoPopCloseBtn, self.OnBuffInfoPopCloseBtnClick)
    UITools.AddSelfClickHandle(self, uiElemsBinder.modeBtn, self.OnModeBtnClick)
    UITools.AddSelfClickHandle(self, uiElemsBinder.propTipsBtn, self.OnPropTipsBtnClick)

    Event.AddSelfListener(self, NetEvt.mjTetrisResult, self.OnMjTetrisResult)
    Event.AddSelfListener(self, InternalEvt.CMD_LEVEL_LOADED, self.OnInnerEvtLevelLoaded)
    Event.AddSelfListener(self, InternalEvt.on_game_result_single_close, self.OnGameResultSingleClose)
    Event.AddSelfListener(self, InternalEvt.ON_RESOLUTION_CHANGE, self.OnResolutionChange)
    Event.AddSelfListener(self, InternalEvt.ON_TCP_CONNECT_GAME, self.OnTCPConnectGame)
end

function M:OnPropTipsBtnClick()
    UIHelper.ShowView(UIViewDef.DropMjGameHelp, 5)
end

function M:OnMjTetrisResult(rsp_data, req_data)
    local data = rsp_data.data

    self.serverResultData = data
    self.clientResultData = req_data

    if req_data.gameInfo then
        local winInfo = data.winInfo[1]

        self.targetScore = data.totalScore

        if winInfo == nil or winInfo.fangInfo == nil or #winInfo.fangInfo <= 0 then
            self.isCuoHu = true
            UIHelper.ShowView(UIViewDef.DropMjGameGameResultCheat)
        else
            self.isCuoHu = false
            UIHelper.ShowView(UIViewDef.DropMjGameGameResult, winInfo, req_data.gameInfo[1], self.huCard)
        end
    else
        self:ShowResult()
    end
end

function M:OnGameResultSingleClose()
    if not self:IsMaxRound() and self.isPlaying then
        self:NextRound()
    else
        self:ShowResult()
    end
end

function M:OnResolutionChange()
    self.timerTable:Append(function()
        self:FixScreenSize()
    end, 0.01, 1)
end

function M:FixScreenSize()
    if not self.sceneRootElemsBinder then
        return
    end

    local corners = self.uiElemsBinder.gameArea.transform:GetWorldCorners()

    local uiCamera = GameModules.UIMgr:GetCamera()
    local camera = self.sceneRootElemsBinder.camera

    camera.orthographicSize = Default_Orthographic_Size

    local worldPos1 = camera:ScreenToWorldPoint(uiCamera:WorldToScreenPoint(corners[0]))
    local worldPos2 = camera:ScreenToWorldPoint(uiCamera:WorldToScreenPoint(corners[2]))

    local width = worldPos2.x - worldPos1.x

    camera.orthographicSize = Default_Orthographic_Size * Default_Width / width
end

function M:OnTCPConnectGame(state)
    if not self.dropMjGameModel.isSendingGameResult or state ~= EnumDefine.ServerConnectState.START then
        return
    end

    GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, UIViewDef.DropMjGameMain)
end

function M:OnInnerEvtLevelLoaded(level)
    if level == SceneType.DropMjGame then
        GameModules.UIMgr:CloseAllBut(UIViewDef.DropMjGame.viewName)
        self:InitScene()
        DropMjGameHelper.PlayGameBgMusic()
        CommonHelper.UpdateDiscordState(EnumDefine.GamePlayType.CombineMahjong)
    else
        self:Close()
        CommonHelper.UpdateDiscordState()
    end
end

function M:InitScene()
    local sceneRoot = csharp.GameObject.Find("SceneRoot")

    ---@class DropMjGameSceneRoot
    ---@field hook UnityEngine.Transform
    ---@field spawnNode UnityEngine.Transform
    ---@field lineY UnityEngine.Transform
    ---@field mjItemPrefab UnityEngine.GameObject
    ---@field dropMjItemPrefab UnityEngine.GameObject
    ---@field cacheRoot UnityEngine.Transform
    ---@field camera UnityEngine.Camera
    ---@field hookRoot UnityEngine.Transform
    self.sceneRootElemsBinder = CommonHelper.GetUIElemBinder(sceneRoot)
    self.lineY = self.sceneRootElemsBinder.lineY.localPosition.y

    self.uiElemsBinder.mask:SetActive(false)

    self:FixScreenSize()

    if self.gameType == EnumDefine.DropMjGameType.Endless and self.recoverData ~= nil then
        self:RecoverGame(self.recoverData)
        self.recoverData = nil
    else
        self:GameStart()
    end
end

function M:NextRound()
    self:RoundStart()
    self.isRoundPlaying = false

    self:TryShowBuffSelectView()
end

function M:TryShowBuffSelectView()
    if self.gameType == EnumDefine.DropMjGameType.Endless
    and self.round >= Show_Debuff_Min_Layer and (self.round - Show_Debuff_Min_Layer) % Show_Debuff_Setp_Layer == 0
    and not self:IsDebuffMax() then
        local buffDatas = {}

        local totalLayer = 0
        for i, layer in pairs(self.debuffLayerDatas) do
            totalLayer = totalLayer + layer
        end
        local isShowTips = totalLayer >= Show_Debuff_Tips_Layer

        for i, buffType in ipairs(DropMjGameHelper.Buff_Type_List) do
            local debuffLayer = self:GetBuffLayer(buffType)
            local data = {
                buffType = buffType,
                debuffLayer = debuffLayer,
                curValue = self:GetBuffValue(buffType),
                nextValue = self:GetBuffValue(buffType, debuffLayer + 1),
            }
            table.insert(buffDatas, data)
        end

        UIHelper.ShowView(UIViewDef.DropMjGameBuffSelect, buffDatas, isShowTips, function(buffType)
            self:AddDebuffLayer(buffType)
            self:TryShowItemSelectView()
        end)
    else
        self:TryShowItemSelectView()
    end
end

function M:TryShowItemSelectView()
    local maxGetCnt = self:GetBuffValue(DropMjGameHelper.Buff_Type.GetPropCnt)

    if self.isCuoHu or maxGetCnt <= 0 then
        self:InnerNextRound()
    else
        UIHelper.ShowView(UIViewDef.DropMjGameItemSelect, self:CanGetPropCnt(), maxGetCnt, function(props)
            self:AddProps(props)
            self:InnerNextRound()
        end)
    end
end

function M:IsDebuffMax()
    for i, buffType in pairs(DropMjGameHelper.Buff_Type) do
        local conf = DropMjGameHelper.Buff_Config[buffType]
        local debuffLayer = self:GetBuffLayer(buffType)
        if debuffLayer < conf.debuffMaxLayer then
            return false
        end
    end
    return true
end

function M:InnerNextRound()
    self:CheckRemove()

    self.isTweenScore = true
    self.tweenScoreT = 0
    self.isRoundPlaying = true
    self.isNeedCheckAllCollision = true

    SoundManager.Play(EnumDefine.SoundName.NumRoll, SoundType.GameAct)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnKanBtnClick()
    if not self.readyDropMjItem then
        return
    end

    local flagData = self.readyDropMjItem:GetFlagData(1)

    local meldData = self.meldDatas[self.kanMeldIndex]
    table.insert(meldData.flagDatas, flagData)

    if flagData.isSubstitute then
        meldData.hasSubstitute = true
    end

    self:SortMeldData(meldData)

    self:UpdateMelds()

    self:CacheDropMjItem(self.readyDropMjItem)
    self.readyDropMjItem = nil

    self:ReadyDropMjItem()
    self.isKan = true

    self:AddBaoPai()
end

function M:OnClickClose()
    self.isStop = true

    local fnOnLeave = nil
    if self.gameType == EnumDefine.DropMjGameType.Endless then
        fnOnLeave = function()
            GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, UIViewDef.DropMjGameMain)
        end
    end

    UIHelper.ShowView(UIViewDef.DropMjGameSetting, function()
        self:GameOver()
    end, function()
        self.isStop = false
    end, fnOnLeave)
end

function M:OnDownBtnClick()
    self:ClearPropSelected()
    self:ClearSubstituteSelected()
    self:Shoot()
end

function M:OnLeftBtnPoint(isDown)
    if isDown then
        self:ClearPropSelected()
        self:ClearSubstituteSelected()
    end
    self.isLeftDown = isDown
end

function M:OnRightBtnPoint(isDown)
    if isDown then
        self:ClearPropSelected()
        self:ClearSubstituteSelected()
    end
    self.isRightDown = isDown
end

function M:OnCancelSelectBtnClick()
    self:ClearPropSelected()
    self:ClearSubstituteSelected()
end

function M:OnBuffInfoBtnClick()
    self.uiElemsBinder.buffInfoPopView:SetActive(true)
end

function M:OnBuffInfoPopCloseBtnClick()
    self.uiElemsBinder.buffInfoPopView:SetActive(false)
end

function M:OnModeBtnClick()
    local isPairMode = self.isPairMode
    self:SwitchMode()
    if self.isPairMode == isPairMode then
        CommonHelper.ShowTips(i18NStr.Mahjong_Meldscape_tip_003)
    end
end

function M:ScreenToHookPos(screenPos)
    local worldPos = self.sceneRootElemsBinder.camera:ScreenToWorldPoint(screenPos)
    local localPos = self.sceneRootElemsBinder.hookRoot:InverseTransformPoint(worldPos)
    return localPos
end

function M:OnGameAreaDrag(eventData)
    local localPos = self:ScreenToHookPos(eventData.position)
    self:MoveHook(localPos.x)
end

function M:OnGameAreaBeginDrag(eventData)
    local localPos = self:ScreenToHookPos(eventData.position)
    self:MoveHook(localPos.x)
end

function M:OnGameAreaEndDrag(eventData)
end

function M:OnGameAreaDown(eventData)
    if self.isDropMjItemRaycast then
        return
    end

    self:ClearPropSelected()
    self:ClearSubstituteSelected()
    local localPos = self:ScreenToHookPos(eventData.position)
    self:MoveHook(localPos.x)
end

function M:OnGameAreaUp(eventData)
    if self.isDropMjItemRaycast then
        local worldPos = self.sceneRootElemsBinder.camera:ScreenToWorldPoint(eventData.position)
        local hit = UnityEngine.Physics2D.Raycast(worldPos, Vector2.zero,20, 1 << LayerMask.NameToLayer("DropMj"))
        if hit and hit.collider then
            local item = self.dropMjItemDict[hit.collider.gameObject]
            if item then
                self:OnDropMjItemClick(item)
                return
            end
        end
    end

    local localPos = self:ScreenToHookPos(eventData.position)
    self:MoveHook(localPos.x)

    local gameAreaTrans = self.uiElemsBinder.gameArea.transform
    local halfWidth = gameAreaTrans.rect.width * 0.5
    local halfHeight = gameAreaTrans.rect.height * 0.5
    local worldPos = self.uiCamera:ScreenToWorldPoint(eventData.position)
    localPos = gameAreaTrans:InverseTransformPoint(worldPos)

    -- 超出范围取消下落
    if localPos.x >= -halfWidth and localPos.x <= halfWidth and localPos.y >= -halfHeight and localPos.y <= halfHeight then
        self:Shoot()
    end
end

function M:GameOver(resultData)
    self.isPlaying = false

    self.dropMjGameModel:mjTetrisResult(self.gameType,true, self.round, resultData)
end

function M:ShowResult()
    local data = {
        rankList = self.serverResultData.rankList,
        score = self.serverResultData.totalScore
    }

    UIHelper.ShowView(UIViewDef.DropMjGameOver, data, self.gameType == EnumDefine.DropMjGameType.Endless, function()
        GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, UIViewDef.DropMjGameMain)
    end, function()
        self:GameRestart()
    end)
end

function M:GetResultBaseData()
    local baoPaiList = {}
    for i, flag in ipairs(self.baoPaiFlags) do
        table.insert(baoPaiList, flag)
    end

    local liBaoPaiList = {}
    if self:IsLiZhi() then
        for i = 1, #baoPaiList do
            table.insert(liBaoPaiList, self:RandomFlag())
        end
    end

    for i, flag in ipairs(liBaoPaiList) do
        self:CacheRandomFlag(flag)
    end

    local endlessCurData = self.gameType == EnumDefine.DropMjGameType.Endless and Json.encode(self:GetGameData()) or ""

    local data = {
        cardList = {},
        baoPaiList = baoPaiList,
        liBaoPaiList = liBaoPaiList,
        changFeng = DropMjGameHelper.Drop_Mj_Wind[self.roundWind],
        menFeng = DropMjGameHelper.Drop_Mj_Wind[self.seatWind],
        fangList = {},
        endlessCurData = endlessCurData,
        huCard = self.huCard,
    }
    return data
end

function M:GetGuoShiWuShuangResultData(itemDict)
    local data = self:GetResultBaseData()

    local useItems = {}
    for flag, items in pairs(itemDict) do
        for i, item in ipairs(items) do
            table.insert(useItems, item)
        end
    end

    table.sort(useItems, function(a, b)
        return a.id < b.id
    end)

    local cardList = data.cardList
    for i, item in ipairs(useItems) do
        local meld = {}
        for j, flagData in ipairs(item.flagDatas) do
            local data = {}
            data.card = flagData.flag
            data.isBackup = flagData.isSubstitute
            table.insert(meld, data)
        end
        table.insert(cardList, meld)
    end

    table.insert(data.fangList, EMjFangType.fangTypeGuoShiWuShuang)
    if self.totalShootCnt <= 1 then
        table.insert(data.fangList, EMjFangType.fangTypeTianHe)
    end
    return data
end

function M:GetResultData(isLingShangKaiHua, isYiFa)
    local data = self:GetResultBaseData()

    local cardList = data.cardList
    for i, meldData in ipairs(self.meldDatas) do
        local meld = {}
        for j, flagData in ipairs(meldData.flagDatas) do
            local data = {}
            data.card = flagData.flag
            data.isBackup = flagData.isSubstitute
            table.insert(meld, data)
        end
        table.insert(cardList, meld)
    end

    local fangList = data.fangList
    if self:IsLiZhi() then
        table.insert(fangList, EMjFangType.fangTypeLiZhi)
    end
    if isLingShangKaiHua then
        table.insert(fangList, EMjFangType.fangTypeLingShangKaihua)
    end
    if isYiFa then
        table.insert(fangList, EMjFangType.fangTypeYiFa)
    end
    if self.totalShootCnt <= 1 then
        table.insert(fangList, EMjFangType.fangTypeTianHe)
    end
    return data
end

function M:RoundWin(isLingShangKaiHua, isYiFa, huCard)
    self.isRoundPlaying = false
    self.huCard = huCard

    local isMaxRound = self:IsMaxRound()

    if isMaxRound then
        self:GameOver(self:GetResultData(isLingShangKaiHua, isYiFa))
    else
        self.dropMjGameModel:mjTetrisResult(self.gameType,false, self.round, self:GetResultData(isLingShangKaiHua, isYiFa))
    end
end

function M:GuoShiWuShuangRoundWin(itemDict)
    self.isRoundPlaying = false

    local huCard = nil
    local useItems = {}

    for flag, items in pairs(itemDict) do
        for i, item in ipairs(items) do
            table.insert(useItems, item)
            if huCard == nil and item:IsSubstitute(1) then
                huCard = item:GetFlag(1)
            end
        end
    end
    table.sort(useItems, function(a, b)
        return a.id < b.id
    end)

    if not huCard then
        huCard = useItems[#useItems]:GetFlag(1)
    end
    self.huCard = huCard

    local isMaxRound = self:IsMaxRound()

    if isMaxRound then
        self:GameOver(self:GetGuoShiWuShuangResultData(itemDict))
    else
        self.dropMjGameModel:mjTetrisResult(self.gameType,false, self.round, self:GetGuoShiWuShuangResultData(itemDict))
    end
end

function M:IsCanInput(isOnCheckDrop)
    return self.isPlaying and self.isRoundPlaying
           and (isOnCheckDrop
               or (not self.usingPropIndex
                   and not next(self.meldDropMjDict)
                   and not self.isStop
                   and not UIHelper.IsViewShow(UIViewDef.DropMjGamePropItemTips)
                   and not self.isPropWaitUpdate
                   and not self.uiElemsBinder.buffInfoPopView.activeSelf
                   )
               )
end

function M:OnUpdate()
    if self.isNeedCheckAllCollision then
        self.isNeedCheckAllCollision = false
        self:CheckAllCollision()
    end

    if self.isTweenScore and self.score ~= self.targetScore then
        self.tweenScoreT = self.tweenScoreT + Time.deltaTime
        local score = Mathf.Ceil(Mathf.Lerp(self.score, self.targetScore, self.tweenScoreT))
        if score == self.score then
            score = self.targetScore
        end
        self.score = score
        self.uiElemsBinder.scoreText.text = self.score
        if self.score == self.targetScore then
            self.isTweenScore = false
        end
    end

    if not self:IsCanInput() then
        return
    end

    if not self.readyDropMjItem then
        if self.waitSpawnReadyCardTime > 0 then
            self.waitSpawnReadyCardTime = self.waitSpawnReadyCardTime - Time.deltaTime
        else
            self:ReadyDropMjItem()
        end
    else
        for k, v in pairs(self.dropMjItemDict) do
            local pos = v:GetPos()
            if pos.y >= self.lineY then
                self:GameOver()
                return
            end
        end
    end

    self:CheckSubstituteSelect()
    self:CheckPropSelect()
    self:CheckMove()

    if csharp.Input.GetKeyDown(csharp.KeyCode.Space) then
        if self.isSelectSubstitute then
            self:SwitchReadyBySubstitute()
        elseif self.isSelectProp then
            self:UseProp()
        else
            self:Shoot()
        end
    end
end

function M:CheckMove()
    local leftKeyDown = csharp.Input.GetKey(csharp.KeyCode.A) or csharp.Input.GetKey(csharp.KeyCode.LeftArrow)
    local rightKeyDown = csharp.Input.GetKey(csharp.KeyCode.D) or csharp.Input.GetKey(csharp.KeyCode.RightArrow)

    local isMoveLeft = self.isLeftDown or (not self.isSelectSubstitute and not self.isSelectProp and leftKeyDown)
    local isMoveRight = self.isRightDown or (not self.isSelectSubstitute and not self.isSelectProp and rightKeyDown)

    local moveX = 0
    moveX = moveX + (isMoveLeft and -1 or 0)
    moveX = moveX + (isMoveRight and 1 or 0)

    if moveX ~= 0 then
        local x = self.sceneRootElemsBinder.hook.localPosition.x
        self:MoveHook(x + moveX * Time.deltaTime * Move_Speed)
    end
end

function M:IsCanSwitchReadyBySubstitute()
    return #self.substitutes > 0 and (not self.readyDropMjItem or not self.readyDropMjItem:IsSubstitute(1)) and not self.usingPropIndex
end

function M:CheckSubstituteSelect()
    local isUpdateSubstituteSelected = false
    if self:IsCanSwitchReadyBySubstitute() then
        if csharp.Input.GetKeyDown(csharp.KeyCode.J) then
            if not self.isSelectSubstitute then
                self.selectedSubstituteIndex = 1
                self:ClearPropSelected()
                SoundManager.Play(EnumDefine.SoundName.DropMjGame_BeiPai, SoundType.GameAct)
            end
            self.isSelectSubstitute = not self.isSelectSubstitute
            isUpdateSubstituteSelected = true
        end
    elseif self.isSelectSubstitute then
        self.isSelectSubstitute = false
        isUpdateSubstituteSelected = true
    end

    if self.isSelectSubstitute then
        local index = self:CheckDirectionInput(self.selectedSubstituteIndex, Substitute_Col_Cnt, Substitute_Row_Cnt)

        if index ~= self.selectedSubstituteIndex and index <= #self.substitutes then
            self.selectedSubstituteIndex = index
            isUpdateSubstituteSelected = true
            SoundManager.Play(EnumDefine.SoundName.DropMjGame_BeiPai, SoundType.GameAct)
        end
    else
        self.selectedSubstituteIndex = nil
    end

    if isUpdateSubstituteSelected then
        self:UpdateSubstituteSelected()
    end
end

function M:CheckPropSelect()
    local isUpdatePropSelected = false
    if #self.props > 0 and not self.usingPropIndex then
        if csharp.Input.GetKeyDown(csharp.KeyCode.K) then
            if not self.isSelectProp then
                self.selectedPropIndex = 1
                self:ClearSubstituteSelected()
                SoundManager.Play(EnumDefine.SoundName.BtnClick, SoundType.GameAct)
            end
            self.isSelectProp = not self.isSelectProp
            isUpdatePropSelected = true
        end
    elseif self.isSelectProp then
        self.isSelectProp = false
        isUpdatePropSelected = true
    end

    if self.isSelectProp then
        local index = self:CheckDirectionInput(self.selectedPropIndex, Prop_Col_Cnt, Prop_Row_Cnt)

        if index ~= self.selectedPropIndex and index <= #self.props then
            self.selectedPropIndex = index
            isUpdatePropSelected = true
            SoundManager.Play(EnumDefine.SoundName.BtnClick, SoundType.GameAct)
        end
    else
        self.selectedPropIndex = nil
    end

    if isUpdatePropSelected then
        self.propListView:ReloadDatas()
    end
end

function M:UpdateSubstituteSelected()
    for i, v in ipairs(self.substituteItems) do
        local isSelected = self.isSelectSubstitute and i == self.selectedSubstituteIndex
        v.elemsBinder.selected:SetActive(isSelected)
    end
end

function M:ClearSubstituteSelected()
    if not self.isSelectSubstitute then
        return
    end

    self.isSelectSubstitute = false
    self:UpdateSubstituteSelected()
end

function M:ClearPropSelected()
    if not self.isSelectProp then
        return
    end

    self.isSelectProp = false
    self.propListView:ReloadDatas()
end

function M:CheckDirectionInput(index, xMax, yMax)
    local x = ((index - 1) % xMax) + 1
    local y = math.ceil(index / xMax)

    if csharp.Input.GetKeyDown(csharp.KeyCode.A) or csharp.Input.GetKeyDown(csharp.KeyCode.LeftArrow) then
        x = x - 1
    end
    if csharp.Input.GetKeyDown(csharp.KeyCode.D) or csharp.Input.GetKeyDown(csharp.KeyCode.RightArrow) then
        x = x + 1
    end

    if csharp.Input.GetKeyDown(csharp.KeyCode.W) or csharp.Input.GetKeyDown(csharp.KeyCode.UpArrow) then
        y = y - 1
    end
    if csharp.Input.GetKeyDown(csharp.KeyCode.S) or csharp.Input.GetKeyDown(csharp.KeyCode.DownArrow) then
        y = y + 1
    end

    x = Mathf.Clamp(x, 1, xMax)
    y = Mathf.Clamp(y, 1, yMax)

    local index = (y - 1) * xMax + x

    return index
end

function M:SwitchReadyBySubstitute()
    if not self.readyDropMjItem then
        SoundManager.Play(EnumDefine.SoundName.DropMjGame_Error, SoundType.GameAct)
        return
    end

    SoundManager.Play(EnumDefine.SoundName.DropMjGame_Tips, SoundType.GameAct)

    self.isSelectSubstitute = false
    local substitute = self.substitutes[self.selectedSubstituteIndex]
    table.remove(self.substitutes, self.selectedSubstituteIndex)
    self:UpdateSubstitute()

    self:CacheRandomFlag(self.readyDropMjItem:GetFlag(1))
    self.readyDropMjItem:UpdateMjItems({{flag = substitute.flag, isSubstitute = substitute.isSubstitute}})
    self:CheckKan()

    self.isKan = false
    self.kanDropMjItemId = nil
end

function M:CheckKan()
    if not self.readyDropMjItem or #self.meldDatas <= 0 then
        self.uiElemsBinder.kanBtn.gameObject:SetActive(false)
        return
    end

    local isShowKan = false
    local flagData = self.readyDropMjItem:GetFlagData(1)
    for i, meldData in ipairs(self.meldDatas) do
        if self:IsMeldCanKan(meldData, flagData) then
            isShowKan = true
            self.kanMeldIndex = i
            SoundManager.Play(EnumDefine.SoundName.DropMjGame_Tips, SoundType.GameAct)
            break
        end
    end
    self.uiElemsBinder.kanBtn.gameObject:SetActive(isShowKan)
end

function M:IsMeldCanKan(meldData, targetFlagData)
    if #meldData.flagDatas ~= 3 or (meldData.hasSubstitute and targetFlagData.isSubstitute) then
        return false
    end

    local flag = DropMjGameHelper.GetFlag(targetFlagData.flag)
    for i, flagData in ipairs(meldData.flagDatas) do
        if flag ~= DropMjGameHelper.GetFlag(flagData.flag) then
            return false
        end
    end

    return true
end

function M:MoveHook(x)
    if not self:IsCanInput() then
        return
    end

    x = Mathf.Clamp(x, -HookMoveRange, HookMoveRange)
    self.sceneRootElemsBinder.hook.localPosition = Vector3(x, 0, 0)
end

function M:Shoot()
    if not self.readyDropMjItem or not self:IsCanInput() or self.isSelectSubstitute then
        return
    end

    SoundManager.Play(EnumDefine.SoundName.DropMjGame_Shoot, SoundType.GameAct)

    self.readyDropMjItem:SetParent(self.sceneRootElemsBinder.gameArea.transform)
    self.readyDropMjItem:ResetZ()
    self.readyDropMjItem:SetSimulated(true)

    self.dropMjItemDict[self.readyDropMjItem.gameObject] = self.readyDropMjItem
    if self.isKan then
        self.isKan = false
        self.kanDropMjItemId = self.readyDropMjItem.id
    else
        self.kanDropMjItemId = nil
    end

    if self.isYiFa then
        self.isYiFa = false
        self.yiFaDropMjItemId = self.readyDropMjItem.id
    else
        self.yiFaDropMjItemId = nil
    end

    self.readyDropMjItem = nil
    self.waitSpawnReadyCardTime = Wait_Spawn_Ready_Card_Time
    self:CheckKan()

    self.shootCnt = self.shootCnt + 1
    self.totalShootCnt = self.totalShootCnt + 1
    if self.shootCnt >= Add_Substitute_Cnt then
        self.shootCnt = 0
        self:AddSubstitute()
    end

    self:UpdateMjItemKyuushuKyuuhaiState()
end

function M:AddBaoPai(args)
    local addCnt = args and args.cnt or 1

    if #self.baoPaiFlags >= Max_BaoPai_Cnt then
        return
    end

    addCnt = Mathf.Clamp(addCnt, 0, Max_BaoPai_Cnt - #self.baoPaiFlags)

    for i = 1, addCnt do
        table.insert(self.baoPaiFlags, self:RandomFlag())
    end

    self:UpdateBaoPai()
end

function M:UpdateBaoPai()
    for i, item in ipairs(self.baoPaiItems) do
        local flag = self.baoPaiFlags[i]

        item.elemsBinder.bg:SetActive(flag == nil)
        item.elemsBinder.bgWhite:SetActive(flag ~= nil)

        if flag then
            DropMjGameHelper.SetMjImgSprite(item.elemsBinder.mjImg, flag, self.uiResLoaderCmptCache)
        end
    end
end

function M:CanGetPropCnt()
    return Mathf.Clamp(Max_Prop_Cnt - #self.props,0, self:GetBuffValue(DropMjGameHelper.Buff_Type.GetPropCnt))
end

function M:AddProps(props)
    for i, prop in ipairs(props) do
        if #self.props >= Max_Prop_Cnt then
            break
        end
        table.insert(self.props, prop)
    end
    self.propListView:UpdateListData(self.props)
end

function M:OnInitPropItem(itemInfo, params, index)
    UITools.AddSelfClickHandleSafe(self, itemInfo.itemGo, self.OnPropItemClick, index)
    UITools.AddSelfLongPressHandle(self, itemInfo.itemGo, self.OnPropItemLongress, index)
end

function M:OnUpdatePropItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DropMjGame", data.icon)
    elemsBinder.selected:SetActive(self.isSelectProp and self.selectedPropIndex == index)
    elemsBinder.using:SetActive(self.usingPropIndex == index)
end

function M:OnPropItemLongress(go, index)
    local data = self.props[index]
    UIHelper.ShowView(UIViewDef.DropMjGamePropItemTips, go, data)
end

function M:OnPropItemClick(go, index)
    if self.usingPropIndex then
        if self.isCanCancelProp and self.usingPropIndex == index then
            SoundManager.Play(EnumDefine.SoundName.BtnClick, SoundType.GameAct)
            self:CancelProp()
        end
        return
    end

    if not self.isSelectProp then
        self.isSelectProp = true
        self.selectedPropIndex = index
        self.propListView:ReloadDatas()
        self:ClearSubstituteSelected()
        SoundManager.Play(EnumDefine.SoundName.BtnClick, SoundType.GameAct)
    else
        if self.selectedPropIndex == index then
            self:UseProp()
        else
            self.selectedPropIndex = index
            self.propListView:ReloadDatas()
            SoundManager.Play(EnumDefine.SoundName.BtnClick, SoundType.GameAct)
        end
    end
end

function M:CancelProp()
    if not self.isCanCancelProp or not self.usingPropIndex then
        return
    end

    self:OnPropUseDone(true)
end

function M:UseProp()
    if not self.isSelectProp or not self.selectedPropIndex or not self.props[self.selectedPropIndex] then
        return
    end

    local prop = self.props[self.selectedPropIndex]
    local useCnt = self.propUseCntDict[prop.id] or 0
    if prop.max_use_cnt > 0 and useCnt >= prop.max_use_cnt then
        CommonHelper.ShowTips(i18NStr.activity_2_5anniv_tip_026)
        SoundManager.Play(EnumDefine.SoundName.DropMjGame_Error, SoundType.GameAct)
        return
    end

    local logicConf = DropMjGameHelper.Prop_Logic_Config[prop.id]
    local isCanUse = false
    local errorMessage

    self.usingPropIndex = nil
    self.propCheckEndFunc = nil
    self.propCheckUseFuncs = nil
    self.isCheckMeld = false

    if logicConf then
        isCanUse, errorMessage = self[logicConf.logic](self, logicConf.args)
    else
        errorMessage = "无道具配置"
    end

    if not isCanUse then
        self.usingPropIndex = nil
        self.propCheckEndFunc = nil
        self.propCheckUseFuncs = nil
        self.isCheckMeld = false
        self.isCanCancelProp = false
        CommonHelper.ShowTips(i18NStr.activity_2_5anniv_tip_026)
        SoundManager.Play(EnumDefine.SoundName.DropMjGame_Error, SoundType.GameAct)
    else
        if self.propCheckUseFuncs then
            self.isCanCancelProp = true
            self.usingPropIndex = self.selectedPropIndex
            self.isSelectProp = false
            self.propListView:ReloadDatas()

            self:SetDropMjItemRaycast(not self.isCheckMeld)
        else
            self:OnPropUseDone()
        end
    end
end

function M:DoPropCheckUseFunc(...)
    local func = self.propCheckUseFuncs[1]

    if not func then
        self:OnPropUseDone()
    end

    if func(self, ...) then
        table.remove(self.propCheckUseFuncs, 1)
        if #self.propCheckUseFuncs <= 0 or (self.propCheckEndFunc and self.propCheckEndFunc(self)) then
            self:OnPropUseDone()
        else
            self.isCanCancelProp = false
        end
    else
        SoundManager.Play(EnumDefine.SoundName.DropMjGame_Error, SoundType.GameAct)
    end
end

function M:OnPropUseDone(notRemoveProp, notPlaySound)
    local index = self.selectedPropIndex

    if not notRemoveProp then
        if self.selectedPropIndex == nil then
            return
        end

        local prop = self.props[self.selectedPropIndex]
        local useCnt = self.propUseCntDict[prop.id] or 0
        self.propUseCntDict[prop.id] = useCnt + 1

        table.remove(self.props, self.selectedPropIndex)
    end

    if not self.isCheckMeld then
        self:SetDropMjItemRaycast(false)
    end

    self.isCanCancelProp = false

    self.isSelectProp = false
    self.selectedPropIndex = nil

    self.usingPropIndex = nil
    self.propCheckEndFunc = nil
    self.propCheckUseFuncs = nil
    self.isCheckMeld = false

    if notRemoveProp then
        self.isPropWaitUpdate = false
        self.propListView:UpdateListData(self.props)
    else
        self.isPropWaitUpdate = true
        local child = self.propListView.parent:GetChild(index - 1)
        csharp.EffectMgr:PlayEffect(EResType.Effect, "DropMjGame_DispareFX", 0.5, child, Vector3.zero, Vector3.one)

        SoundManager.Play(EnumDefine.SoundName.DropMjGame_Water, SoundType.Extension)

        self.timerTable:Append(function()
            self.isPropWaitUpdate = false
            self.propListView:UpdateListData(self.props)
        end, 0.5, 1)
    end
end

function M:SetDropMjItemRaycast(bValue)
    self.isDropMjItemRaycast = bValue
end

function M:AddSubstitute()
    if #self.substitutes >= Max_Substitute_Cnt then
        local index = #self.substitutes
        local substitute = self.substitutes[index]
        self:CacheRandomFlag(substitute.flag)
        self.substitutes[index] = nil
    end
    table.insert(self.substitutes, 1, {
        flag = self:RandomFlag(),
        isSubstitute = true,
    })

    self:UpdateSubstitute()
end

function M:UpdateSubstitute()
    self:CacheAllSubstituteItems()
    for i, substitute in ipairs(self.substitutes) do
        local item = self:GetUIMjItem(self.uiElemsBinder.substituteGroup)
        UITools.AddSelfClickHandle(self, item.gameObject, self.OnSubstituteClick, i)
        table.insert(self.substituteItems, item)
        DropMjGameHelper.SetMjImgSprite(item.elemsBinder.mjImg, substitute.flag, self.uiResLoaderCmptCache)
        item.elemsBinder.isLock:SetActive(not substitute.isSubstitute)
    end
end

function M:OnSubstituteClick(go, index)
    if not self:IsCanSwitchReadyBySubstitute() then
        return
    end

    local isUpdateSubstituteSelected = true
    if self.isSelectSubstitute then
        if self.selectedSubstituteIndex ~= index then
            self.selectedSubstituteIndex = index
        else
            isUpdateSubstituteSelected = false
            self:SwitchReadyBySubstitute()
        end
    else
        self.isSelectSubstitute = true
        self.selectedSubstituteIndex = index
        self:ClearPropSelected()
    end

    if isUpdateSubstituteSelected then
        self:UpdateSubstituteSelected()
    end
end

function M:ReadyDropMjItem()
    if self.readyDropMjItem then
        return
    end

    local flag = self.nextCards[1]

    for i = 1, self.showNextCnt-1 do
        self.nextCards[i] = self.nextCards[i+1]
    end
    self.nextCards[self.showNextCnt] = self:RandomFlag()
    self:UpdateNextGroup()

    self.readyDropMjItem = self:GetDropMjItem()
    self.readyDropMjItem:SetData(self:GetUniqueId(), {{flag = flag, isSubstitute = false}}, false, false, self.sceneRootElemsBinder.spawnNode, Vector3.zero)
    self:CheckKan()

    self:CheckGuoShiWuShuang()
end

function M:UpdateNextGroup()
    for i = 1, self.showNextCnt do
        local nextMjItem = self.nextMjItems[i]
        DropMjGameHelper.SetMjImgSprite(nextMjItem.mjImg, self.nextCards[i], self.uiResLoaderCmptCache)
    end
end

function M:CacheRandomFlag(flag)
    table.insert(self.randomCards, flag)
end

function M:RandomFlag()
    local len = #self.randomCards
    local index = math.random(1, len)
    local flag = self.randomCards[index]
    self.randomCards[index] = self.randomCards[len]
    self.randomCards[len] = nil
    return flag
end

function M:OnCollisionEnter2D(go, targetGo)
    if targetGo.name == "Edge" then
        return
    end

    local item = self.dropMjItemDict[go]
    local targetItem = self.dropMjItemDict[targetGo]
    if item == nil or targetItem == nil or item.isCache or targetItem.isCache then
        return
    end

    if not self.collisionDict[go] then
        self.collisionDict[go] = {}
    end
    self.collisionDict[go][targetGo] = true

    self:CheckDrop(item, targetItem)
end

function M:OnCollisionExit2D(go, targetGo)
    if targetGo.name == "Edge" then
        return
    end

    if not self.collisionDict[go] then
        return
    end
    self.collisionDict[go][targetGo] = nil
end

function M:OnDropMjItemClick(item)
    if not self.propCheckUseFuncs or self.isCheckMeld then
        return
    end

    self:DoPropCheckUseFunc(item)
end

function M:CheckAllCollision()
    for go, targetGos in pairs(self.collisionDict) do
        for targetGo, v in pairs(targetGos) do
            self:TryCheckDrop(go, targetGo)
        end
    end

    self:CheckGuoShiWuShuang()

    if self.propCheckEndFunc and self.propCheckEndFunc(self) then
        if self.isCanCancelProp then
            self:CancelProp()
        else
            self:OnPropUseDone()
        end
    end
end

function M:UpdateMjItemKyuushuKyuuhaiState(isKyuushuKyuuhai)
    if isKyuushuKyuuhai == nil then
        isKyuushuKyuuhai = self:IsKyuushuKyuuhaiState()
    end

    for go, item in pairs(self.dropMjItemDict) do
        item:UpdateMjItemKyuushuKyuuhaiState(isKyuushuKyuuhai)
    end

    if self.readyDropMjItem then
        self.readyDropMjItem:UpdateMjItemKyuushuKyuuhaiState(isKyuushuKyuuhai)
    end
end

function M:CheckGuoShiWuShuang()
    local isGuoShiWuShuang, terminalsAndHonorCnt, itemDict = self:IsGuoShiWuShuang()
    self:UpdateMjItemKyuushuKyuuhaiState(terminalsAndHonorCnt >= 9)
    if isGuoShiWuShuang then
        SoundManager.Play(EnumDefine.SoundName.DropMjGame_Combine, SoundType.GameAct)

        for i, meldData in ipairs(self.meldDatas) do
            for j, flagData in ipairs(meldData.flagDatas) do
                self:CacheRandomFlag(flagData.flag)
            end
        end
        self.meldDatas = {}
        self:UpdateMelds()

        local camera = self.sceneRootElemsBinder.camera

        local fnOnDone = function(item)
            self:UpdateMelds()
            self:GuoShiWuShuangRoundWin(itemDict)
        end

        local tempItems = {}

        for flag, items in pairs(itemDict) do
            for i, item in ipairs(items) do
                table.insert(tempItems, item)
            end
        end

        for i, item in ipairs(tempItems) do
            local meldData = {
                id = self:GetUniqueId(),
                hasSubstitute = false,
                flagDatas = {}
            }

            item:Cache()

            for i, v in ipairs(item.flagDatas) do
                if v.isSubstitute then
                    meldData.hasSubstitute = true
                end
                table.insert(meldData.flagDatas, v)
            end

            local uiWorldPos = LuaUtil.Pos3DTo2D(camera, self.uiCamera, item:GetWorldPos(), 0)
            local isLast = i == #tempItems
            local cb = isLast and fnOnDone or nil
            self:CreaetMeldDropMjItem(meldData, uiWorldPos, cb)

            table.insert(self.meldDatas, meldData)
        end

        --local sortMap = GameHelper.GetSortTable(1)

        --table.sort(self.meldDatas, function(a, b)
        --    return sortMap[a.flagDatas[1].flag] < sortMap[b.flagDatas[1].flag]
        --end)

        self:UpdateMelds()

        self.isNeedCheckAllCollision = true
    end
end

function M:IsKyuushuKyuuhaiState()
    local flags = {0x01, 0x09, 0x11, 0x19, 0x21, 0x29, 0x31, 0x41, 0x51, 0x61, 0x71, 0x81, 0x91}
    local flagDict = {}
    for _, flag in ipairs(flags) do
        flagDict[flag] = 0
    end

    for go, item in pairs(self.dropMjItemDict) do
        local flag = DropMjGameHelper.GetFlag(item:GetFlag(1))
        if not item:IsGroup() and not item:IsSubstitute(1) and flagDict[flag] == 0 then
            flagDict[flag] = 1
        end
    end

    local terminalsAndHonorCnt = 0
    for i, cnt in pairs(flagDict) do
        if cnt > 0 then
            terminalsAndHonorCnt = terminalsAndHonorCnt + 1
        end
    end
    return terminalsAndHonorCnt >= 9
end

function M:IsGuoShiWuShuang()
    local flags = {0x01, 0x09, 0x11, 0x19, 0x21, 0x29, 0x31, 0x41, 0x51, 0x61, 0x71, 0x81, 0x91}
    local flagDict = {}
    local itemDict = {}
    for _, flag in ipairs(flags) do
        flagDict[flag] = 0
    end

    for go, item in pairs(self.dropMjItemDict) do
        local flag = DropMjGameHelper.GetFlag(item:GetFlag(1))
        if not item:IsGroup() and not item:IsSubstitute(1) and flagDict[flag] == 0 then
            flagDict[flag] = 1
            itemDict[flag] = {item}
        end
    end

    local noneCnt = 0
    for i, cnt in pairs(flagDict) do
        if cnt == 0 then
            noneCnt = noneCnt + 1
        end
    end
    local terminalsAndHonorCnt = #flags - noneCnt

    if noneCnt > 1 then
        return false, terminalsAndHonorCnt
    end

    if noneCnt == 0 then
        for go, item in pairs(self.dropMjItemDict) do
            local flag = DropMjGameHelper.GetFlag(item:GetFlag(1))
            if flagDict[flag] == 1 and (not item:IsGroup() or item:GroupIsPair()) then
                if item:GroupIsPair() then
                    flagDict[flag] = 2
                    itemDict[flag] = {item}
                    return true, terminalsAndHonorCnt, itemDict
                elseif item ~= itemDict[flag][1] then
                    flagDict[flag] = 2
                    table.insert(itemDict[flag], item)
                    return true, terminalsAndHonorCnt, itemDict
                end
            end
        end
    else
        for go, item in pairs(self.dropMjItemDict) do
            local flag = DropMjGameHelper.GetFlag(item:GetFlag(1))
            if flagDict[flag] == 0 and item:GroupIsPair() then
                flagDict[flag] = 2
                itemDict[flag] = {item}
                return true, terminalsAndHonorCnt, itemDict
            end
        end
    end

    return false, terminalsAndHonorCnt
end

function M:IsLiZhi()
    if not self:IsReadyHand() then
        return false
    end

    for i = 1, 4 do
        local meldData = self.meldDatas[i]
        if meldData.hasSubstitute then
            return false
        end
    end

    return true
end

function M:IsReadyHand()
    return #self.meldDatas >= 4
end

function M:IsCanCombineMeld()
    return #self.meldDatas < 5
end

function M:TryCheckDrop(go, targetGo)
    local item = self.dropMjItemDict[go]
    local targetItem = self.dropMjItemDict[targetGo]
    if item == nil or targetItem == nil or item.isCache or targetItem.isCache then
        return
    end

    self:CheckDrop(item, targetItem)
end

---@param item1 DropMjItem
---@param item2 DropMjItem
function M:CheckDrop(item1, item2)
    -- 两个都是组合则不做判断
    if not self:IsCanInput(true) or (item1:IsGroup() and item2:IsGroup()) then
        return
    end

    -- 保持组合判断在左
    if item2:IsGroup() then
        local temp = item1
        item1 = item2
        item2 = temp
    end

    local isSubstitute1 = item1:IsSubstitute(1)
    local isSubstitute2 = item2:IsSubstitute(1)

    local isNoSubstitute = not isSubstitute1 and not isSubstitute2

    if self.isPairMode then
        if item1:IsGroup() then
            local flag = DropMjGameHelper.GetFlag(item2:GetFlag(1))
            if not item1:IsCanCombine(flag) and not item2:IsSubstitute(1) and item1:GroupIsIntervalSequence() then -- 顺子（缺中间）
                self:DropIntervalSequence(item1, item2)
            end
        else
            local flag1 = DropMjGameHelper.GetFlag(item1:GetFlag(1))
            local flag2 = DropMjGameHelper.GetFlag(item2:GetFlag(1))

            if flag1 == flag2 and (isNoSubstitute or (self:IsReadyHand() and isSubstitute1 ~= isSubstitute2)) then -- 对子
                self:CombineMeld(item1, item2)
            elseif flag1 < 0x30 and flag2 < 0x30 and math.abs(flag1 - flag2) <= 2 and isNoSubstitute then -- 顺子
                self:DropContinuouSequence(item1, item2)
            end
        end
    else
        if item1:IsGroup() then
            local flag = DropMjGameHelper.GetFlag(item2:GetFlag(1))
            if item1:IsCanCombine(flag) then -- 刻子 / 顺子
                self:CombineMeld(item1, item2)
            elseif not item2:IsSubstitute(1) and item1:GroupIsIntervalSequence() then -- 顺子（缺中间）
                self:DropIntervalSequence(item1, item2)
            end
        elseif isNoSubstitute then
            local flag1 = DropMjGameHelper.GetFlag(item1:GetFlag(1))
            local flag2 = DropMjGameHelper.GetFlag(item2:GetFlag(1))

            if flag1 == flag2 or ((flag1 < 0x30 and flag2 < 0x30) and math.abs(flag1 - flag2) <= 2) then
                self:DropContinuouSequence(item1, item2)
            end
        end
    end
end

function M:DropContinuouSequence(item1, item2)
    local flagDatas = {item1:GetFlagData(1), item2:GetFlagData(1)}
    item2:Cache()
    item1:UpdateMjItems(flagDatas, pos, isLock)
    self.isNeedCheckAllCollision = true
    SoundManager.Play(EnumDefine.SoundName.DropMjGame_Combine, SoundType.GameAct)
end

function M:DropIntervalSequence(item1, item2)
    local flag = DropMjGameHelper.GetFlag(item2:GetFlag(1))
    local pos = (item1:GetPos() + item2:GetPos()) * 0.5
    local isLock = item1.isLock and item2.isLock

    local flag1 = DropMjGameHelper.GetFlag(item1:GetFlag(1))
    local flag2 = DropMjGameHelper.GetFlag(item1:GetFlag(2))
    if math.abs(flag1 - flag) == 1 then
        local flagDatas = {item1:GetFlagData(1), item2:GetFlagData(1)}
        item2:UpdateMjItems({item1:GetFlagData(2)}, pos + Vector3(item2.width * 0.5, 0, 0), isLock)
        item1:UpdateMjItems(flagDatas, pos, isLock)
        self.isNeedCheckAllCollision = true
        SoundManager.Play(EnumDefine.SoundName.DropMjGame_Combine, SoundType.GameAct)
    elseif math.abs(flag2 - flag) == 1 then
        local flagDatas = {item1:GetFlagData(2), item2:GetFlagData(1)}
        item2:UpdateMjItems({item1:GetFlagData(1)}, pos - Vector3(item2.width * 0.5, 0, 0), isLock)
        item1:UpdateMjItems(flagDatas, pos, isLock)
        self.isNeedCheckAllCollision = true
        SoundManager.Play(EnumDefine.SoundName.DropMjGame_Combine, SoundType.GameAct)
    end
end

function M:CombineMeld(item1, item2)
    if not self:IsCanCombineMeld() then
        return
    end

    SoundManager.Play(EnumDefine.SoundName.DropMjGame_Combine, SoundType.GameAct)

    local worldPos = (item1:GetWorldPos() + item2:GetWorldPos()) * 0.5

    item1:Cache()
    item2:Cache()

    ---@class MeldData
    ---@field id number
    ---@field hasSubstitute boolean
    ---@field flagDatas FlagData[]
    local meldData = {
        id = self:GetUniqueId(),
        hasSubstitute = false,
        flagDatas = {}
    }
    for i, v in ipairs(item1.flagDatas) do
        if v.isSubstitute then
            meldData.hasSubstitute = true
        end
        table.insert(meldData.flagDatas, v)
    end
    for i, v in ipairs(item2.flagDatas) do
        if v.isSubstitute then
            meldData.hasSubstitute = true
        end
        table.insert(meldData.flagDatas, v)
    end

    self:SortMeldData(meldData)

    local camera = self.sceneRootElemsBinder.camera
    local uiWorldPos = LuaUtil.Pos3DTo2D(camera, self.uiCamera, worldPos, 0)

    local id1 = item1.id
    local id2 = item2.id
    local huCard = id1 > id2 and item1:GetFlag(1) or item2:GetFlag(1)
    local isReadyHand = self:IsReadyHand()

    local fnOnDone = function(item)
        self:UpdateMelds()
        if isReadyHand then
            local isLingShangKaiHua = self.kanDropMjItemId == id1 or self.kanDropMjItemId == id2
            local isYiFa = self.yiFaDropMjItemId == id1 or self.yiFaDropMjItemId == id2
            self:RoundWin(isLingShangKaiHua, isYiFa, huCard)
        end
    end

    self:CreaetMeldDropMjItem(meldData, uiWorldPos, fnOnDone)

    table.insert(self.meldDatas, meldData)

    --local sortMap = GameHelper.GetSortTable(1)

    --table.sort(self.meldDatas, function(a, b)
    --    return sortMap[a.flagDatas[1].flag] < sortMap[b.flagDatas[1].flag]
    --end)

    self:UpdateMelds()

    self.isNeedCheckAllCollision = true
end

function M:SortMeldData(meldData)
    local sortMap = GameHelper.GetSortTable(1)

    table.sort(meldData.flagDatas, function(a, b)
        local v1 = sortMap[a.flag]
        local v2 = sortMap[b.flag]
        if v1 == v2 then
            return b.isSubstitute
        else
            return v1 < v2
        end
    end)
end

function M:UpdateMelds()
    self:CacheAllMeldItems()

    self.sortMeldDatas = TableUtil.CloneTable(self.meldDatas)
    local sortMap = GameHelper.GetSortTable(1)
    table.sort(self.sortMeldDatas, function(a, b)
        return sortMap[a.flagDatas[1].flag] < sortMap[b.flagDatas[1].flag]
    end)

    local cnt = 0
    for i, meldData in ipairs(self.sortMeldDatas) do
        cnt = cnt + #meldData.flagDatas
    end

    local width = cnt * self.uiMjItemWidth
    local scale = width > self.meldMjGroupWidth and self.meldMjGroupWidth / width or 1

    for i, meldData in ipairs(self.sortMeldDatas) do
        if not self.meldDropMjDict[meldData.id] then
            for j, flagData in ipairs(meldData.flagDatas) do
                local item = self:GetUIMjItem(self.uiElemsBinder.meldGroup)
                UITools.AddSelfClickHandle(self, item.gameObject, self.OnMeldItemClick, i)
                table.insert(self.meldItems, item)
                item.transform.localScale = Vector3.one * scale
                DropMjGameHelper.SetMjImgSprite(item.elemsBinder.mjImg, flagData.flag, self.uiResLoaderCmptCache)
                item.elemsBinder.selected:SetActive(flagData.isSubstitute)
            end
        end
    end

    if self:IsLiZhi() then
        self.isYiFa = true
    end

    self:CheckKan()
    self:SwitchMode(self.isPairMode)
end

function M:OnMeldItemClick(go, meldIndex)
    if not self.propCheckUseFuncs or not self.isCheckMeld then
        return
    end

    self:DoPropCheckUseFunc(meldIndex)
end

function M:CacheAllMeldItems()
    for i, v in ipairs(self.meldItems) do
        self:CacheUIMjItem(v)
    end
    self.meldItems = {}
end

function M:CacheAllSubstituteItems()
    for i, v in ipairs(self.substituteItems) do
        self:CacheUIMjItem(v)
    end
    self.substituteItems = {}
end

function M:CreaetMeldDropMjItem(meldData, pos, fnOnDone)
    ---@type MeldDropMjItem
    local item
    local len = #self.meldDropMjItemPool
    if len <= 0 then
        local go = FunctionUtil.newObject(self.uiElemsBinder.meldDropMjItemPrefab)
        go:SetActive(true)
        item = MeldDropMjItem.new(go, self.uiResLoaderCmptCache, self.fnOnMeldDropMjItemCache)
    else
        item = self.meldDropMjItemPool[len]
        self.meldDropMjItemPool[len] = nil
    end
    FunctionUtil.setParent(item, self.uiElemsBinder.meldDropMjItemRoot, true)
    self.meldDropMjDict[meldData.id] = item
    item:SetData(meldData, pos, self.uiElemsBinder.meldGroup.position, fnOnDone)
    return item
end

function M:CacheMeldDropMjItem(item)
    self.meldDropMjDict[item.meldData.id] = nil
    item.transform:SetParent(self.uiElemsBinder.cacheRoot)
    table.insert(self.meldDropMjItemPool, item)
end

function M:CacheAllMeldDropMjItems()
    for id, item in pairs(self.meldDropMjDict) do
        item.transform:SetParent(self.uiElemsBinder.cacheRoot)
        item:OnCache()
        table.insert(self.meldDropMjItemPool, item)
    end
    self.meldDropMjDict = {}
end

function M:GetUIMjItem(parent)
    local item
    local len = #self.uiMjItemPool
    if len <= 0 then
        local go = FunctionUtil.newObject(self.uiElemsBinder.uiMjItemPrefab)
        go:SetActive(true)
        item = {
            gameObject = go,
            transform = go.transform,
            elemsBinder = CommonHelper.GetUIElemBinder(go),
        }
    else
        item = self.uiMjItemPool[len]
        self.uiMjItemPool[len] = nil
    end
    FunctionUtil.setParent(item, parent, true)
    return item
end

function M:CacheUIMjItem(item)
    UITools.RemoveSelfClickHandle(self, item.gameObject)
    item.elemsBinder.selected:SetActive(false)
    item.elemsBinder.isLock:SetActive(false)
    item.transform:SetParent(self.uiElemsBinder.cacheRoot)
    table.insert(self.uiMjItemPool, item)
end

function M:GetDropMjItem()
    local item
    local len = #self.dropMjItemPool
    if len <= 0 then
        local go = FunctionUtil.newObject(self.sceneRootElemsBinder.dropMjItemPrefab)
        go:SetActive(true)
        item = DropMjItem.new(go, self.uiResLoaderCmptCache, self.fnOnDropMjItemCache, self.fnOnMjItemGet, self.fnOnCollisionEnter2D, self.fnOnCollisionExit2D)
    else
        item = self.dropMjItemPool[len]
        self.dropMjItemPool[len] = nil
    end
    return item
end

function M:CacheDropMjItem(item, isCacheFlag, isPlayEffect)
    if isCacheFlag then
        for i, flagData in ipairs(item.flagDatas) do
            self:CacheRandomFlag(flagData.flag)
        end
    end

    if isPlayEffect then
        SoundManager.Play(EnumDefine.SoundName.DropMjGame_Water, SoundType.Extension)

        local parent = self.uiElemsBinder.meldDropMjItemRoot
        local screenPos = self.sceneRootElemsBinder.camera:WorldToScreenPoint(item:GetWorldPos())
        local b, pos = FunctionUtil.ScreenPointToLocalPointInRectangle(parent, screenPos)
        csharp.EffectMgr:PlayEffect(EResType.Effect, "DropMjGame_DispareFX", 0.5, parent, pos, item:GetRotate())
    end

    item:Cache()
end

function M:InnerCacheDropMjItem(item)
    self.dropMjItemDict[item.gameObject] = nil
    item.transform:SetParent(self.sceneRootElemsBinder.cacheRoot)
    table.insert(self.dropMjItemPool, item)
    self:UpdateMjItemKyuushuKyuuhaiState()
end

function M:CacheAllDropMjItems()
    for i, item in pairs(self.dropMjItemDict) do
        item.transform:SetParent(self.sceneRootElemsBinder.cacheRoot)
        item:Cache(true)
        table.insert(self.dropMjItemPool, item)
    end
    self.collisionDict = {}
    self.dropMjItemDict = {}
end

function M:GetMjItem()
    local item
    local len = #self.mjItemPool
    if len <= 0 then
        local go = FunctionUtil.newObject(self.sceneRootElemsBinder.mjItemPrefab)
        go:SetActive(true)
        item = MjItem.new(go, self.uiResLoaderCmptCache, self.fnOnMjItemCache)
    else
        item = self.mjItemPool[len]
        self.mjItemPool[len] = nil
    end
    return item
end

function M:CacheMjItem(item)
    item.transform:SetParent(self.sceneRootElemsBinder.cacheRoot)
    table.insert(self.mjItemPool, item)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    self.readyDropMjItem = nil
    UpdateBeat:Remove(self.OnUpdate, self)
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

--------------------------------------------------------------------
-- 道具使用逻辑 ------------------------------------------------------

function M:Prop_AddBaoPai(args)
    if #self.baoPaiFlags >= Max_BaoPai_Cnt then
        return false, "宝牌数量达到上限"
    end

    self:AddBaoPai(args)
    return true
end

function M:Prop_LockSelectedCards(args)
    for go, item in pairs(self.dropMjItemDict) do
        if not item.isLock then
            self.isCheckMeld = false
            self.propCheckEndFunc = self.PropCheckEnd_LockSelectedCards
            self.propCheckUseFuncs = {}
            for i = 1, args.cnt do
                table.insert(self.propCheckUseFuncs, self.InnerLockSelectedCard)
            end
            return true
        end
    end

    return false, "没有可锁定的麻将子"
end

function M:PropCheckEnd_LockSelectedCards()
    for go, item in pairs(self.dropMjItemDict) do
        if not item.isLock then
            return false
        end
    end
    return true
end

---@param dropMjItem DropMjItem
function M:InnerLockSelectedCard(dropMjItem)
    if dropMjItem.isLock then
        return false
    end

    dropMjItem:SetLock(true)
    return true
end

function M:Prop_RemoveSelectedCards(args)
    for go, item in pairs(self.dropMjItemDict) do
        if not item.isLock and not item:IsGroup() then
            self.isCheckMeld = false
            self.propCheckEndFunc = self.PropCheckEnd_RemoveSelectedCards
            self.propCheckUseFuncs = {}
            for i = 1, args.cnt do
                table.insert(self.propCheckUseFuncs, self.InnerRemoveSelectedCard)
            end
            return true
        end
    end

    return false, "没有可删除的麻将子"
end

function M:PropCheckEnd_RemoveSelectedCards()
    for go, item in pairs(self.dropMjItemDict) do
        if not item.isLock and not item:IsGroup() then
            return false
        end
    end
    return true
end

---@param dropMjItem DropMjItem
function M:InnerRemoveSelectedCard(dropMjItem)
    if dropMjItem.isLock or dropMjItem:IsGroup() then
        return false
    end

    self:CacheDropMjItem(dropMjItem, true, true)
    return true
end

function M:Prop_RemoveSelectedMelds(args)
    if #self.meldDatas <= 0 then
        return false, "没有可删除的面子"
    end

    self.isCheckMeld = true
    self.propCheckEndFunc = self.PropCheckEnd_RemoveSelectedMelds
    self.propCheckUseFuncs = {}
    for i = 1, args.cnt do
        table.insert(self.propCheckUseFuncs, self.InnerRemoveSelectedMeld)
    end

    return true
end

function M:PropCheckEnd_RemoveSelectedMelds()
    return #self.meldDatas <= 0
end

function M:InnerRemoveSelectedMeld(index)
    local sortMeldData = self.sortMeldDatas[index]

    if not sortMeldData then
        return false
    end

    for i, flagData in ipairs(sortMeldData.flagDatas) do
        self:CacheRandomFlag(flagData.flag)
    end

    for i, meldData in ipairs(self.meldDatas) do
        if sortMeldData.id == meldData.id then
            table.remove(self.meldDatas, i)
            break
        end
    end

    self:UpdateMelds()

    self.isNeedCheckAllCollision = true

    return true
end

function M:Prop_DoubleNextCard(args)
    if self.showNextCnt >= 2 then
        return false, "显示数量达到上限"
    end

    self:SetShowNextCnt(2)
    return true
end

function M:Prop_RemoveSelectedSuits(args)
    for go, item in pairs(self.dropMjItemDict) do
        if not item.isLock and not item:IsGroup() then

            self.isCheckMeld = false
            self.propCheckEndFunc = self.PropCheckEnd_RemoveSelectedSuits
            self.propCheckUseFuncs = {
                function(handler, item)
                    return self.InnerRemoveSelectedSuits(handler, item, args)
                end
            }

            return true
        end
    end

    return false, "没有可删除的麻将子"
end

function M:PropCheckEnd_RemoveSelectedSuits()
    for go, item in pairs(self.dropMjItemDict) do
        if not item.isLock and not item:IsGroup() then
            return false
        end
    end
    return true
end

---@param dropMjItem DropMjItem
function M:InnerRemoveSelectedSuits(dropMjItem, args)
    if dropMjItem.isLock or dropMjItem:IsGroup() then
        return false
    end

    local cnt = args.cnt - 1

    local suit = DropMjGameHelper.GetSuit(dropMjItem:GetFlag(1))

    local dropMjItems = {}
    for go, item in pairs(self.dropMjItemDict) do
        if dropMjItem ~= item and not item.isLock and not item:IsGroup() and DropMjGameHelper.IsSuit(item:GetFlag(1), suit) then
            table.insert(dropMjItems, item)
        end
    end

    local len = #dropMjItems
    while cnt > 0 and len > 0 do
        local index = math.random(1, len)
        local item = dropMjItems[index]
        cnt = cnt - 1
        dropMjItems[index] = dropMjItems[len]
        dropMjItems[len] = nil
        len = #dropMjItems
        self:CacheDropMjItem(item, true, true)
    end

    self:CacheDropMjItem(dropMjItem, true, true)

    return true
end

function M:Prop_SwitchSuit(args)
    if not self.readyDropMjItem then
        return false
    end

    local flag = self.readyDropMjItem:GetFlag(1)

    if DropMjGameHelper.GetFlag(flag) >= 0x30 then
        return false, "无法替换花色"
    elseif DropMjGameHelper.IsSuit(flag, args.suit) then
        return false, "已经是指定花色"
    end

    local targetFlag = flag & 0xF0F | args.suit
    local isCanSwitch = false

    for i, v in ipairs(self.randomCards) do
        if v == targetFlag then
            isCanSwitch = true
            self.randomCards[i] = flag
            break
        end
    end

    if not isCanSwitch then
        return false, "无法替换花色"
    end

    local flagData = self.readyDropMjItem:GetFlagData(1)
    flagData.flag = targetFlag
    self.readyDropMjItem:UpdateMjItems({flagData})
    self.readyDropMjItem:ClearSubstitute()
    self:CheckKan()

    return true
end

function M:Prop_ToSubstituteSelectedCards(args)
    for go, item in pairs(self.dropMjItemDict) do
        if not item.isLock and DropMjGameHelper.IsZi(item:GetFlag(1)) then
            self.isCheckMeld = false
            self.propCheckEndFunc = self.PropCheckEnd_ToSubstituteSelectedCards
            self.propCheckUseFuncs = {}
            for i = 1, args.cnt do
                table.insert(self.propCheckUseFuncs, self.InnerToSubstituteSelectedCard)
            end
            return true
        end
    end

    return false, "没有可转换的麻将子"
end

function M:PropCheckEnd_ToSubstituteSelectedCards()
    for go, item in pairs(self.dropMjItemDict) do
        if not item.isLock and DropMjGameHelper.IsZi(item:GetFlag(1)) then
            return false
        end
    end
    return true
end

---@param dropMjItem DropMjItem
function M:InnerToSubstituteSelectedCard(dropMjItem)
    if dropMjItem.isLock or not DropMjGameHelper.IsZi(dropMjItem:GetFlag(1)) then
        return false
    end

    for i, flagData in ipairs(dropMjItem.flagDatas) do
        if #self.substitutes >= Max_Substitute_Cnt then
            local index = #self.substitutes
            local substitute = self.substitutes[index]
            self:CacheRandomFlag(substitute.flag)
            self.substitutes[index] = nil
        end
        table.insert(self.substitutes, 1, {
            flag = flagData.flag,
            isSubstitute = false,
        })
    end

    self:UpdateSubstitute()

    self:CacheDropMjItem(dropMjItem, false, true)
    return true
end

--------------------------------------------------------------------
-- End -------------------------------------------------------------

return M