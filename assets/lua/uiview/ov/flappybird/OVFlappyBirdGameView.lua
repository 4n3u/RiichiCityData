local UIViewBase = require "Modules/UIView/UIViewBase"
local FlappyBirdPlayerItem = require "UIView/OV/FlappyBird/FlappyBirdPlayerItem"
local FlappyBirdMoveItem = require "UIView/OV/FlappyBird/FlappyBirdMoveItem"
local ObjectPool = require "Common/ObjectPool"

local M = class(UIViewBase)

local flappy_bird_config = Configuration.flappy_bird_config
local FlappyBirdItemType = EnumDefine.FlappyBirdItemType

local ValueFactor = 0.01

local SceneWidth = 1920 * 0.5 * ValueFactor
local SceneHeight = 1080 * 0.5 * ValueFactor

local MoveSpeed = flappy_bird_config.MoveSpeed * ValueFactor
local SprintSpeed = flappy_bird_config.SprintSpeed * ValueFactor

local ReadyTime = flappy_bird_config.ReadyTime
local SprintTime = flappy_bird_config.SprintTime
local InvincibleTime = flappy_bird_config.InvincibleTime
local ItemAddScoreValue = flappy_bird_config.ItemAddScoreValue

local ObstacleMin = flappy_bird_config.ObstacleMin
local ObstacleMax = flappy_bird_config.ObstacleMax

local ObstacleChangeMin = flappy_bird_config.ObstacleChangeMin * ValueFactor
local ObstacleChangeMax = flappy_bird_config.ObstacleChangeMax * ValueFactor

local NormalSpace = flappy_bird_config.NormalSpace * ValueFactor
local ItemSpace = flappy_bird_config.ItemSpace * ValueFactor

local ObstacleSpace = flappy_bird_config.ObstacleSpace * ValueFactor

local CreateItemOffset = 15
local InitMoveDist = -CreateItemOffset + ObstacleSpace

local ItemProb = flappy_bird_config.ItemProb
local ItemDiffCnt = flappy_bird_config.ItemDiffCnt

local RelaxSpace = flappy_bird_config.RelaxSpace
local RelaxCnt = flappy_bird_config.RelaxCnt
local RelaxObstacleMin = flappy_bird_config.RelaxObstacleMin
local RelaxObstacleMax = flappy_bird_config.RelaxObstacleMax
local RelaxObstacleRange = flappy_bird_config.RelaxObstacleRange

local BgLoopSpeedFactor = flappy_bird_config.BgLoopSpeedFactor
local BgLoopRepeatX = -35

local PlayerSize = 1.1
local PlayerHeightMax = SceneHeight + PlayerSize
local PlayerHeightMin = -SceneHeight - PlayerSize
local PlayerDeathHeight = -SceneHeight - PlayerSize * 0.5

local ItemPrefabNames = {
    [FlappyBirdItemType.Score] = "scoreItem",
    [FlappyBirdItemType.Sprint] = "sprintItem",
    [FlappyBirdItemType.ObstacleUp] = "obstacleUp",
    [FlappyBirdItemType.ObstacleDown] = "obstacleDown",
    [FlappyBirdItemType.ObstacleUp2] = "obstacleUp2",
    [FlappyBirdItemType.ObstacleDown2] = "obstacleDown2",
}

local ProgressAwardIcons = {
    [EnumDefine.TaskStatus.Lock] = "center_jiangli_icon3",
    [EnumDefine.TaskStatus.Todo] = "center_jiangli_icon3",
    [EnumDefine.TaskStatus.Finish] = "center_jiangli_icon2",
    [EnumDefine.TaskStatus.Received] = "center_jiangli_icon1",
    [EnumDefine.TaskStatus.Doing] = "center_jiangli_icon3",
}

local ItemType = EnumDefine.ItemType
local VirtualItemID = EnumDefine.VirtualItemID

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    self.data = nil
    self.curRewardTipsIndex = nil

    ---@type OVModel
    self.ovModel = GameModules.ModelMgr:GetModel(EModelType.OVModel)

    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)

    self.mainElemsBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.mainRoot)
    self.gameElemsBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.gameRoot)

    self.progressItems = {}
    for i, v in ipairs(self.mainElemsBinder.progressItems) do
        self.progressItems[i] = CommonHelper.GetUIElemBinder(v)
    end

    self.isWaitingAnim = false

    self.isPlaying = false
    self.isGameOver = false
    self.isSendingResult = false
    self.isPause = false
    self.isSceneInit = false
    self.resendResultTime = 0

    self.playerItem = nil
    self.moveItems = {}
    self.readyTime = ReadyTime
    self.sprintTime = 0
    self.invincibleTime = 0
    self.score = 0
    self.moveDist = InitMoveDist
    self.lastCreateItemDist = 0
    self.lastAddScoreDist = 0
    self.itemCreateTypeFlag = {}
    self.firstRelaxY = nil

    self:InitFlagData()


    self.itemPools = {}

    self.fnOnItemCache = function(item)
        self:CacheItem(item)
    end

    self.fnGameOverCache = nil

    UpdateBeat:Add(self.OnUpdate, self)
end

function M:InitFlagData()
    self.flagData = {
        score = 0,
        scoreItemCnt = 0,
        sprintItemCnt = 0,
        jumpCnt = 0,
        time = 0,
    }
end

function M:GetFirstOpenFlagKey()
    return string.format("%s_%s", PrefsKey.ov_flappy_bird_first_enter, self.playerModel:GetUserID())
end

function M:IsFirstOpen()
    local key = self:GetFirstOpenFlagKey()
    local state = csharp.PlayerPrefs.GetInt(key, 0)
    return state == 0
end

function M:FirstOpenDone()
    local key = self:GetFirstOpenFlagKey()
    csharp.PlayerPrefs.SetInt(key, 1)
end

function M:OnShow(data)
    LoadingSceneHelper.LoadScene(SceneType.FlappyBirdGame)
    self:RefreshInfo()
    self.ovModel:RefreshBGM()
end

function M:RefreshInfo()
    self.ovModel:ovGameInfo()
end

function M:OnUpdate()
    if self.playerItem and self.playerItem:IsDeath() then
        self.playerItem:OnUpdate(Time.deltaTime)
        if self.fnGameOverCache and self.playerItem:IsDeathOver() then
            self:ShowGameOverResult()
        end
    end

    if not self:IsCanOperate() then
        return
    end

    if csharp.Input.GetKeyDown(csharp.KeyCode.Space) then
        self:Jump()
    end

    local dt = Time.deltaTime
    self.flagData.time = self.flagData.time + dt

    if self.readyTime <= 0 then
        self.playerItem:OnUpdate(dt)
        if self:IsCanDeath() and self.playerItem:GetHeight() <= PlayerDeathHeight then
            self:GameOver()
            return
        end
    else
        self.readyTime = self.readyTime - dt
        if self.readyTime <= 0 then
            self.readyTime = 0
        end
    end

    local cacheItems = {}

    local moveSpeed = self:IsSprint() and SprintSpeed or MoveSpeed
    for gameObject, item in pairs(self.moveItems) do
        item:OnUpdate(dt, moveSpeed)
        if item:IsNeedCache() then
            table.insert(cacheItems, item)
        end
    end
    self:BgLoop(dt, moveSpeed)
    self.moveDist = self.moveDist + moveSpeed * dt

    for i, item in ipairs(cacheItems) do
        item:Cache()
    end

    if self:IsSprint() then
        self.sprintTime = self.sprintTime - dt
        if not self:IsSprint() then
            self.sprintTime = 0
            self.playerItem:SetSprint(false)

            if self:IsInvincible() then
                self.playerItem:SetInvincible(true)
            end
        end
    else
        if self:IsInvincible() then
            self.invincibleTime = self.invincibleTime - dt
            if not self:IsInvincible() then
                self.invincibleTime = 0
                self.playerItem:SetInvincible(false)
            end
        end
    end

    local curMoveDist = self.moveDist + CreateItemOffset
    local dist = curMoveDist - self.lastCreateItemDist
    if dist >= ObstacleSpace then
        local createCnt = math.floor((dist / ObstacleSpace) + 0.5)
        for i = 1, createCnt do
            local isRelax = self:IsRelax(self.lastCreateItemDist + (i-1) * ObstacleSpace)
            self:CreateItems(CreateItemOffset + (i-1) * ObstacleSpace, isRelax)
        end
        self.lastCreateItemDist = self.lastCreateItemDist + createCnt * ObstacleSpace
    end

    local scoreDist = self.moveDist - self.lastAddScoreDist
    if scoreDist >= ObstacleSpace then
        local score = math.floor((scoreDist / ObstacleSpace) + 0.5)
        self:AddScore(score)
        self.lastAddScoreDist = self.lastAddScoreDist + score * ObstacleSpace
    end
end

function M:BgLoop(dt, moveSpeed)
    local bgLoop = self.sceneRootElemsBinder.bgLoop
    local pos = bgLoop.localPosition
    pos.x = pos.x - moveSpeed * dt * BgLoopSpeedFactor
    if pos.x < BgLoopRepeatX then
        pos.x = pos.x - BgLoopRepeatX
    end
    bgLoop.localPosition = pos
end

function M:IsRelax(x)
    local index = math.floor((x / ObstacleSpace) + 0.5) + 1

    if index < RelaxSpace then
        return false
    end

    local localIndex = (index + 1) % RelaxSpace
    if localIndex >= 1 and localIndex <= RelaxCnt then
        return true
    end

    return false
end

function M:CreateItems(x, isRelax)
    local y
    local offset
    if isRelax then
        if not self.firstRelaxY then
            offset = math.random(RelaxObstacleMin, RelaxObstacleMax) * ValueFactor
            y = SceneHeight - offset
            self.firstRelaxY = y
        else
            offset = math.random(-RelaxObstacleRange, RelaxObstacleRange) * ValueFactor
            y = self.firstRelaxY + offset
        end
    else
        offset = math.random(ObstacleMin, ObstacleMax) * ValueFactor
        y = SceneHeight - offset
        self.firstRelaxY = nil
    end

    local upItemType = offset > ObstacleChangeMax and FlappyBirdItemType.ObstacleUp2 or FlappyBirdItemType.ObstacleUp
    local upItem = self:GetItem(upItemType)
    upItem:SetPos(Vector3.New(x, y, 0))

    local isCreateAward = math.random() <= ItemProb
    if isCreateAward then
        local itemType = math.random() <= 0.5 and FlappyBirdItemType.Score or FlappyBirdItemType.Sprint
        -- 连续生成了三次一样的，则换另外一种
        if #self.itemCreateTypeFlag >= ItemDiffCnt then
            local itemType1 = self.itemCreateTypeFlag[1]
            local itemType2 = self.itemCreateTypeFlag[2]
            local itemType3 = self.itemCreateTypeFlag[3]
            if itemType1 == itemType2 and itemType2 == itemType3 then
                itemType = itemType1 == FlappyBirdItemType.Score and FlappyBirdItemType.Sprint or FlappyBirdItemType.Score
            end
        end
        table.insert(self.itemCreateTypeFlag, 1, itemType)
        self.itemCreateTypeFlag[4] = nil

        local awardItem = self:GetItem(itemType)
        awardItem:SetPos(Vector3.New(x, y - ItemSpace * 0.5, 0))
    end

    local downItemType = offset < ObstacleChangeMin and FlappyBirdItemType.ObstacleDown2 or FlappyBirdItemType.ObstacleDown
    local downSpace = isCreateAward and ItemSpace or NormalSpace
    local downItem = self:GetItem(downItemType)
    downItem:SetPos(Vector3.New(x, y - downSpace, 0))
end

function M:InitScene()
    self.uiElemsBinder.loadingMask:SetActive(false)

    local sceneRoot = csharp.GameObject.Find("SceneRoot")

    self.sceneRootElemsBinder = CommonHelper.GetUIElemBinder(sceneRoot)

    self.playerItem = FlappyBirdPlayerItem.new(self.sceneRootElemsBinder.player, function(gameObject)
        self:OnCollisionEnter2D(gameObject)
    end, PlayerHeightMin, PlayerHeightMax)

    if self:IsFirstOpen() then
        self:FirstOpenDone()
        UIHelper.ShowView(UIViewDef.OVFlappyBirdHelp)
    end

    self.isSceneInit = true
end

function M:OnCollisionEnter2D(gameObject)
    if not self:IsCanOperate() then
        return
    end

    local item = self.moveItems[gameObject]
    if not item then
        return
    end

    if self:IsObstacle(item.itemType) then
        if self:IsCanDeath() then
            self:GameOver()
        end
    elseif item.itemType == FlappyBirdItemType.Sprint then
        self.flagData.sprintItemCnt = self.flagData.sprintItemCnt + 1
        self:Sprint()
        item:Cache()
    elseif item.itemType == FlappyBirdItemType.Score then
        self.flagData.scoreItemCnt = self.flagData.scoreItemCnt + 1
        self:AddScore(ItemAddScoreValue)
        item:Cache()
        self.playerItem:Smile()
    end
end

function M:IsObstacle(itemType)
    if itemType == FlappyBirdItemType.ObstacleUp or itemType == FlappyBirdItemType.ObstacleDown
    or itemType == FlappyBirdItemType.ObstacleUp2 or itemType == FlappyBirdItemType.ObstacleDown2 then
        return true
    end

    return false
end

function M:IsCanOperate()
    if not self.isSceneInit or not self.isPlaying or self.isPause or self.isGameOver then
        return false
    end
    return true
end

function M:IsSprint()
    return self.sprintTime > 0
end

function M:IsInvincible()
    return self.invincibleTime > 0
end

function M:IsCanDeath()
    return not self:IsSprint() and not self:IsInvincible()
end

function M:Sprint()
    self.sprintTime = SprintTime
    self.invincibleTime = InvincibleTime
    self.playerItem:SetSprint(true)
    self.playerItem:SetInvincible(false)
end

function M:Jump()
    self.flagData.jumpCnt = self.flagData.jumpCnt + 1

    self.readyTime = 0
    self.playerItem:Jump()
end

function M:AddScore(score)
    self.score = self.score + score
    self:UpdateScore()
end

function M:UpdateScore()
    self.gameElemsBinder.scoreText.text = self.score
    self.flagData.score = self.score
end

function M:GetItemObjectPool(itemType)
    if not self.itemPools[itemType] then
        self.itemPools[itemType] = ObjectPool.new(self, function(handler)
            return self:OnItemCreate(itemType)
        end, self.OnItemGet, self.OnItemCache)
    end
    return self.itemPools[itemType]
end

function M:OnItemCreate(itemType)
    local prefabName = ItemPrefabNames[itemType]
    local prefab = self.sceneRootElemsBinder[prefabName]
    local gameObject = FunctionUtil.newObject(prefab)
    return FlappyBirdMoveItem.new(gameObject, itemType, self.fnOnItemCache)
end

function M:OnItemGet(item)
    self.moveItems[item.gameObject] = item
    FunctionUtil.setParent(item.gameObject, self.sceneRootElemsBinder.mapRoot, true)
end

function M:OnItemCache(item)
    self.moveItems[item.gameObject] = nil
    FunctionUtil.setParent(item.gameObject, self.sceneRootElemsBinder.cacheRoot, true)
end

function M:GetItem(itemType)
    local pool = self:GetItemObjectPool(itemType)
    if pool then
        return pool:Get()
    end
end

function M:CacheItem(item)
    local pool = self:GetItemObjectPool(item.itemType)
    if pool then
        pool:Cache(item)
    end
end

function M:GameOver()
    self.isGameOver = true
    self.isSendingResult = true
    self.ovModel:ovGameResult(self.flagData.score, self.flagData.scoreItemCnt, self.flagData.sprintItemCnt, self.flagData.jumpCnt, self.flagData.time)
    self.playerItem:GameOver()
end

function M:IsPlaying()
    return not self.isGameOver and (self.isPlaying or self.isWaitingAnim)
end

function M:StartGame()
    if not self.isSceneInit or self.isWaitingAnim then
        return
    end

    self.ovModel:ovGameStart()
end

function M:InnerStartGame()
    if self.isPlaying or self.isWaitingAnim then
        return
    end

    self.isWaitingAnim = true
    self:UpdateScore()
    self.uiElemsBinder.rootAnimator:Play("StartGame", 0, 0)
end

function M:OnStartGameAnimStart()
    self.mainElemsBinder.animator:Play("OVGame_MainRoot_Out", 0, 0)
end

function M:OnStartGameAnimEnd()
    self.isPlaying = true
    self.isGameOver = false
    self.isSendingResult = false
    self.isPause = false
    self.resendResultTime = 0
    self.fnGameOverCache = nil

    self.playerItem:Start()
end

function M:RestartGame()
    self:Reset()
    self:StartGame()
end

function M:QuitGame()
    self:RefreshInfo()

    self.uiElemsBinder.rootAnimator:Play("Normal", 0, 0)

    self:Reset()
end

function M:Reset()
    self.playerItem:Reset()

    local cacheItems = {}
    for i, item in pairs(self.moveItems) do
        table.insert(cacheItems, item)
    end

    for i, item in ipairs(cacheItems) do
        item:Cache()
    end

    self.sceneRootElemsBinder.bgLoop.localPosition = Vector3.zero

    self.isWaitingAnim = false
    self.isPlaying = false
    self.isGameOver = false
    self.isPause = false

    self.readyTime = ReadyTime
    self.sprintTime = 0
    self.invincibleTime = 0
    self.score = 0
    self.moveDist = InitMoveDist
    self.lastCreateItemDist = 0
    self.lastAddScoreDist = 0
    self.itemCreateTypeFlag = {}
    self.firstRelaxY = nil

    self:InitFlagData()
end

function M:CloseView()
    GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, UIViewDef.OVActivityMain)
end

function M:SetPause(isPause)
    self.isPause = isPause
end

--订阅事件
function M:OnInitEvent()
    self.uiElemsBinder.rootAnimationEventHelper.onIntArgEvent = function(value)
        if value == 0 then
            self:OnStartGameAnimStart()
        elseif value == 1 then
            SoundManager.Play(EnumDefine.SoundName.OV_Start, SoundType.GameAct)
        else
            self:OnStartGameAnimEnd()
        end
    end

    local mainElemsBinder = self.mainElemsBinder
    local gameElemsBinder = self.gameElemsBinder

    UITools.AddSelfClickHandleSafe(self, mainElemsBinder.closeButton, self.OnCloseButtonClick)
    UITools.AddSelfClickHandleSafe(self, mainElemsBinder.helpButton, self.OnHelpButtonClick)
    UITools.AddSelfClickHandleSafe(self, mainElemsBinder.ruleButton, self.OnRuleButtonClick)
    UITools.AddSelfClickHandleSafe(self, mainElemsBinder.storyButton, self.OnStoryButtonClick)
    UITools.AddSelfClickHandleSafe(self, mainElemsBinder.homeButton, self.OnHomeButtonClick)

    UITools.AddSelfClickHandleSafe(self, mainElemsBinder.startButton, self.OnStartButtonClick)
    UITools.AddSelfClickHandleSafe(self, mainElemsBinder.rankButton, self.OnRankButtonClick)

    UITools.AddSelfClickHandleSafe(self, gameElemsBinder.stopButton, self.OnStopButtonClick)
    UITools.AddSelfClickHandleSafe(self, gameElemsBinder.touch, self.OnTouchClick)

    Event.AddSelfListener(self, InternalEvt.CMD_LEVEL_LOADED, self.OnInnerEvtLevelLoaded)
    Event.AddSelfListener(self, NetEvt.ovGameStart, self.OnOVGameStart)
    Event.AddSelfListener(self, NetEvt.ovGameResult, self.OnOVGameResult)
    Event.AddSelfListener(self, NetEvt.ovGameInfo, self.OnOVGameInfo)
    Event.AddSelfListener(self, InternalEvt.ON_TCP_CONNECT_GAME, self.OnTCPConnectGame)

    mainElemsBinder.rayCastMask.onPointEvent = function()
        if mainElemsBinder.rewardTips.activeSelf  then
            mainElemsBinder.rewardTips:SetActive(false)
        end
    end

    for i, v in ipairs(mainElemsBinder.progressItems) do
        UITools.AddSelfClickHandleSafe(self, v, self.OnProgressItemClick, i)
    end
    UITools.AddSelfClickHandleSafe(self, mainElemsBinder.rewardTipsItem, self.OnRewardTipsItemClick)

    Event.AddSelfListener(self, NetEvt.ovReceiveGameProgress, self.OnOVReceiveGameProgress)
end

function M:OnCloseButtonClick()
    self:CloseView()
    CommonHelper.GameFlowLog("activity_ov_game_main_btn_back_click")
end

function M:OnHelpButtonClick()
    UIHelper.ShowView(UIViewDef.OVFlappyBirdHelp)
end

function M:OnRuleButtonClick()
    UIHelper.ShowView(UIViewDef.OVRule)
end

function M:OnStoryButtonClick()
    UIHelper.ShowView(UIViewDef.OVStory)
end

function M:OnHomeButtonClick()
    self.ovModel:CloseAllPanel(true)
    CommonHelper.GameFlowLog("activity_ov_game_main_btn_home_click")
end

function M:OnStartButtonClick()
    self:StartGame()
end

function M:OnRankButtonClick()
    UIHelper.ShowView(UIViewDef.OVFlappyBirdRank)
end

function M:OnTouchClick()
    if not self:IsCanOperate() then
        return
    end

    self:Jump()
end

function M:OnStopButtonClick()
    if self.isGameOver or not self.isPlaying then
        return
    end

    self:SetPause(true)

    UIHelper.ShowView(UIViewDef.OVFlappyBirdMenu, function()
        self:GameOver()
    end, function()
        self:RestartGame()
    end, function()
        self:SetPause(false)
    end)

    CommonHelper.GameFlowLog("activity_ov_game_play_btn_stop_click")
end

function M:OnClickClose()
    if self.isGameOver or self.isWaitingAnim then
        return
    end

    if self.isPlaying then
        self:OnStopButtonClick()
    else
        self:CloseView()
    end
end

function M:OnInnerEvtLevelLoaded(level)
    if level == SceneType.FlappyBirdGame then
        GameModules.UIMgr:CloseAllBut(UIViewDef.OVFlappyBirdGame.viewName)
        self:InitScene()
    end
end

function M:OnOVGameStart()
    self:InnerStartGame()
end

function M:OnOVGameResult(ret_data, req_data, isTimeOut)
    if not self.isSendingResult then
        return
    end
    self.isSendingResult = false

    -- 断网状态就不用重试了，直接走断线重连逻辑
    if (isTimeOut or ret_data == nil) and csharp.networkMgr:IsConnected() then
        if self.resendResultTime >= 3 then
            self:QuitGame()
            UIHelper.HideView(UIViewDef.OVFlappyBirdMenu)
            CommonHelper.ShowTips(i18NStr.SDK_CONNECT_SRV_FAILED)
        else
            -- 请求超时就重新请求结算
            self.resendResultTime = self.resendResultTime + 1
            self:GameOver()
        end
        return
    end

    if ret_data == nil or ret_data.code ~= ErrorCode.OK then
        self:QuitGame()
        UIHelper.HideView(UIViewDef.OVFlappyBirdMenu)
        if ret_data then
            CommonHelper.ShowTips(i18NStr["error_code_" .. ret_data.code])
        end
        return
    end

    self.fnGameOverCache = function()
        UIHelper.ShowView(UIViewDef.OVFlappyBirdGameOver, ret_data.data, function()
            self:QuitGame()
        end)
    end

    if self.playerItem:IsDeathOver() then
        self:ShowGameOverResult()
    end
end

function M:ShowGameOverResult()
    if self.fnGameOverCache then
        self.fnGameOverCache()
        self.fnGameOverCache = nil
    end
end

function M:OnOVGameInfo(data)
    self.data = data

    self.mainElemsBinder.maxScoreText.text = string.format(i18NStr.act_ov_game_mark, data.score)

    local maxTimes = data.progressList[#data.progressList].awardTimes

    local progress = Mathf.Clamp(data.allTimes / maxTimes, 0, 1)
    self.mainElemsBinder.progressSlider.value = progress

    self.mainElemsBinder.progressText.text = math.floor(data.allTimes / maxTimes * 100) .. "%"

    for i, v in ipairs(data.progressList) do
        local item = self.progressItems[i]
        self:UpdateProgressItem(item, v)
    end
end

function M:OnTCPConnectGame(state)
    if state == EnumDefine.ServerConnectState.START and self.isPlaying then
        self:OnClickClose()
    elseif state == EnumDefine.ServerConnectState.CONNECTED and self.isSendingResult then
        self:GameOver()
    end
end

function M:UpdateProgressItem(item, data)
    local status = data.status

    local iconName = ProgressAwardIcons[status]
    item.awardIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("OVFlappyBirdGame", iconName)
    item.awardIcon:SetNativeSize()
end

function M:OnProgressItemClick(go, index)
    local data = self.data.progressList[index]
    if data.status == EnumDefine.TaskStatus.Finish then
        self.ovModel:ovReceiveGameProgress(data.id)
        CommonHelper.GameFlowLog("activity_ov_game_main_btn_item_claim", data.id)
    else
        self:ShowRewardTips(index)
        CommonHelper.GameFlowLog("activity_ov_game_main_btn_item_click", data.id)
    end
end

function M:OnRewardTipsItemClick(go)
    local data = self.data.progressList[self.curRewardTipsIndex]
    local award = data.awardList[1]
    CommonHelper.ShowItemTips(go, award.itemId, award.category)
end

function M:ShowRewardTips(index)
    if not self.data then
        return
    end
    self.curRewardTipsIndex = index
    local uiElemsBinder = self.mainElemsBinder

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

    uiElemsBinder.rewardTips:SetActive(true)

    uiElemsBinder.rewardTips.transform.position = uiElemsBinder.progressItems[index].transform.position
end

function M:OnOVReceiveGameProgress(data)
    self.ovModel:ovGameInfo()
    CommonHelper.ShowReward(data)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    UpdateBeat:Remove(self.OnUpdate, self)
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    LocalizationUtil.UpdateUILanguage(self.mainElemsBinder)
    LocalizationUtil.UpdateUILanguage(self.gameElemsBinder)
end

return M