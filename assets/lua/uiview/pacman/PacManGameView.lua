local PacManCell = require "UIView/PacMan/PacManCell"
local PacManEnemy = require "UIView/PacMan/PacManEnemy"
local PacManPlayer = require "UIView/PacMan/PacManPlayer"
local PacManAward = require "UIView/PacMan/PacManAward"
local PacManFlyText = require "UIView/PacMan/PacManFlyText"

local PrefabLoader = require "Modules/Resource/PrefabLoader"
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"

local M = class(UIViewBase)

local LogicTime = 0.01

local Default_Width = 12.660000324249
local Default_Orthographic_Size = 5.4

local AwardTime = Configuration.pac_man_const_config.AwardTime.int_value
local AddCruelPointCnt = Configuration.pac_man_const_config.AddCruelPointCnt.int_value
local CruelManCnt = Configuration.pac_man_const_config.CruelManCnt.int_value

local EnemyDisperseProgressList = Configuration.pac_man_const_config.EnemyDisperseProgressList.json_value
local CreateAwardItemProgress = Configuration.pac_man_const_config.CreateAwardItemProgress.float_value

local MapHp = Configuration.pac_man_const_config.MapHp.int_value

local SmallPointScore = Configuration.pac_man_const_config.SmallPointScore.int_value
local BigPointScore = Configuration.pac_man_const_config.BigPointScore.int_value
local EnemyAwardScore = Configuration.pac_man_const_config.EnemyAwardScore.int_value
local EatEnemyScoreList = Configuration.pac_man_const_config.EnemyScoreList.json_value
local EnemyAllScore = Configuration.pac_man_const_config.EnemyAllScore.int_value

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.prefabLoader = PrefabLoader.new()
    self.timerTable = TimerTable.new()
    self.uiCamera = GameModules.UIMgr:GetCamera()

    ---@type PacManModel
    self.pacManModel = GameModules.ModelMgr:GetModel(EModelType.PacManModel)
    ---@type CyberpunkModel
    self.cyberpunkModel = GameModules.ModelMgr:GetModel(EModelType.CyberpunkModel)

    self.id = 0

    self.directionPointState = {
        [EnumDefine.PacManDirectionType.Up] = false,
        [EnumDefine.PacManDirectionType.Down] = false,
        [EnumDefine.PacManDirectionType.Left] = false,
        [EnumDefine.PacManDirectionType.Right] = false,
    }

    self.isSendingResult = false

    self.enemyPool = {}
    self.cellPool = {}
    self.flyTextPool = {}
    self.playerCache = nil
    self.awardCache = nil

    self.isPlaying = false
    self.deltaTime = 0

    ---@type PacManPlayer
    self.player = nil

    ---@type PacManAward
    self.award = nil

    ---@type PacManEnemy[]
    self.enemys = {}

    ---@type PacManCell[]
    self.points = {}
    self.pointCnt = 0

    ---@type PacManCell[]
    self.cells = {}

    ---@type PacManFlyText
    self.flyTexts = {}

    self.fnOnEnemyCache = function(enemy)
        self:CacheEnemy(enemy)
    end

    self.fnOnCellCache = function(cell)
        self:CacheCell(cell)
    end

    self.fnOnPlayerCache = function(player)
        self:CachePlayer(player)
    end

    self.fnOnAwardCache = function(award)
        self:CacheAward(award)
    end

    self.fnOnFlyTextCache = function(flyText)
        self:CacheFlyText(flyText)
    end

    UpdateBeat:Add(self.OnUpdate, self)
end

function M:OnShow(data)
    self:SetDebug(false)
    self:PlayGame()
    LoadingSceneHelper.LoadScene(SceneType.PacManGame)
end

function M:ReplayGame()
    self:PlayGame()
    self:LoadMap(1, 1)
end

function M:PlayGame()
    self.isSendingResult = false
    self.playGameTime = 0
    self:SetScore(0)
    self.scoreTimes = {}
    for k, v in pairs(EnumDefine.PacManScoreType) do
        self.scoreTimes[v] = 0
    end
    self.useCruelTimes = 0

    -- 不会因为关卡切换而刷新
    self.cruelCnt = 0
    self.eatBigPointCnt = 0
    self:RefreshCruelCnt()
    self.deathTime = 0
    self:SetHp(MapHp)
end

function M:QuitGame(callback)
    GameModules.ProceMgr:ChangeProce(EProceStateType.Hall, UIViewDef.ActivityCyberpunkGameEnter, nil, nil, callback)
end

function M:InitScene()
    local sceneRoot = csharp.GameObject.Find("SceneRoot")

    ---@class PacMainGameSceneRoot
    ---@field camera UnityEngine.Camera
    ---@field cacheRoot UnityEngine.Transform
    ---@field map UnityEngine.SpriteRenderer
    ---@field gameEntityRoot UnityEngine.Transform
    ---@field smallPoint UnityEngine.GameObject
    ---@field bigPoint UnityEngine.GameObject
    ---@field portal UnityEngine.GameObject
    ---@field award UnityEngine.GameObject
    ---@field enemyRed UnityEngine.GameObject
    ---@field enemyPink UnityEngine.GameObject
    ---@field enemyBlue UnityEngine.GameObject
    ---@field enemyOrange UnityEngine.GameObject
    ---@field player UnityEngine.GameObject
    ---@field gameRootAnim UnityEngine.Animator
    ---@field gameRootEventTrigger AnimEventTrigger
    self.sceneRootElemsBinder = CommonHelper.GetUIElemBinder(sceneRoot)

    self.enemyPrefabs = {
        [EnumDefine.PacManEnemyType.Red] = self.sceneRootElemsBinder.enemyRed,
        [EnumDefine.PacManEnemyType.Pink] = self.sceneRootElemsBinder.enemyPink,
        [EnumDefine.PacManEnemyType.Blue] = self.sceneRootElemsBinder.enemyBlue,
        [EnumDefine.PacManEnemyType.Orange] = self.sceneRootElemsBinder.enemyOrange,
    }

    self.cellPrefabs = {
        [EnumDefine.PacManCellType.SmallPoint] = self.sceneRootElemsBinder.smallPoint,
        [EnumDefine.PacManCellType.BigPoint] = self.sceneRootElemsBinder.bigPoint,
        [EnumDefine.PacManCellType.Portal] = self.sceneRootElemsBinder.portal,
    }

    self.sceneRootElemsBinder.gameRootEventTrigger.luaFunc = function(index)
        self:DoTransitionEvent(index)
    end

    self:LoadMap(1, 1)

    self.uiElemsBinder.bg:SetActive(false)

    self:FixScreenSize()
end

function M:GetUniqueId()
    self.id = self.id + 1
    return self.id
end

function M:LoadMap(mapId, level)
    self.mapId = mapId
    self.level = level

    self:ClearRoundAll()

    self.levelConfig = self.pacManModel:GetLevelConfigByLevel(level)

    self.enemyPhaseProgressList = { self.levelConfig.phase_one_progress, self.levelConfig.phase_two_progress }

    self.pacManModel:LoadMapConfig(mapId, level)
    self.mapConfig = self.pacManModel:GetMapConfig()

    self.sceneRootElemsBinder.map.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("PacManGame", "center_map" .. mapId)

    self.isAwardLevel = mapId >= self.pacManModel.MaxMapId

    for cellType, prefab in pairs(self.cellPrefabs) do
        local indexs = self.pacManModel:GetCellIndexsByType(cellType)
        for i, index in ipairs(indexs) do
            local x, y = self.pacManModel:IndexToPos(index)
            self:CreateCell(cellType, x, y)
        end
    end
    self.orgPointCnt = self.pointCnt

    local x, y = self.pacManModel:GetStartPointPos()
    local player = self:CreatePlayer(x, y, self.isAwardLevel)
    self.pacManModel:SetPlayer(player)

    if self.isAwardLevel then
        local preferenceCells = TableUtil.CloneTable(self.mapConfig.preferenceCells)
        for _, enemyType in pairs(EnumDefine.PacManEnemyType) do
            local preferences = preferenceCells[enemyType]
            for i = 1, self.levelConfig.award_enemy_round do
                local index = math.random(1, #preferences)
                local cellIndex = preferences[index]
                table.remove(preferences, index)
                local x, y = self.pacManModel:IndexToPos(cellIndex)
                local enemy = self:CreateEnemy(enemyType, x, y, nil, self.isAwardLevel)
                self.pacManModel:SetEnemy(enemy)
            end
        end
        self.time = AwardTime
        self:RefreshTime()
    else
        for _, enemyType in pairs(EnumDefine.PacManEnemyType) do
            local x, y = self.pacManModel:GetEnemySpawnPos(enemyType)
            local waitTime = (enemyType - 1) * 2
            local enemy = self:CreateEnemy(enemyType, x, y, waitTime, self.isAwardLevel)
            self.pacManModel:SetEnemy(enemy)
        end
        self.time = 0
    end

    self.uiElemsBinder.timeText.gameObject:SetActive(self.isAwardLevel)
    self.isPlaying = true
    self.isWaitingInput = true
end

function M:ClearRoundAll()
    self:CacheAllEnemy()
    self:CacheAllCell()
    self:CachePlayer()
    self:CacheAward()
    self:CacheAllFlyText()

    self.pacManModel:SetPlayer(nil)
    self.pacManModel:ClearEnemy()

    self.id = 0
    self.deltaTime = 0
    self.time = 0
    self.isPlaying = false
    self.orgPointCnt = 0
    self.isEnemyCruel = false
    self.fearCurIndex = 1
    self.enemyPhaseCurIndex = 1
    self.disperseTime = 0
    self.eatEnemyCnt = 0
end

function M:CreateEnemy(enemyType, x, y, waitTime, isAward)
    ---@type PacManEnemy
    local enemy
    local pool = self.enemyPool[enemyType]
    if pool and #pool > 0 then
        local len = #pool
        enemy = pool[len]
        pool[len] = nil
    else
        local prefab = self.enemyPrefabs[enemyType]
        local go = FunctionUtil.newObject(prefab)
        enemy = PacManEnemy.new(go, enemyType, self.fnOnEnemyCache)
    end
    local id = self:GetUniqueId()
    enemy:SetData(id, self.sceneRootElemsBinder.gameEntityRoot, x, y, self.level, waitTime, isAward)
    enemy:SetDebug(self.isDebug)
    self.enemys[id] = enemy
    return enemy
end

---@param enemy PacManEnemy
function M:CacheEnemy(enemy)
    self.enemys[enemy.id] = nil
    self:InnerCacheEnemy(enemy)
end

function M:CacheAllEnemy()
    for id, enemy in pairs(self.enemys) do
        self:InnerCacheEnemy(enemy)
    end
    self.enemys = {}
end

function M:InnerCacheEnemy(enemy)
    enemy.transform:SetParent(self.sceneRootElemsBinder.cacheRoot)
    enemy:OnCache()
    local pool = self.enemyPool[enemy.enemyType]
    if not pool then
        pool = {}
        self.enemyPool[enemy.enemyType] = pool
    end
    table.insert(pool, enemy)
end

function M:CreateCell(cellType, x, y)
    ---@type PacManCell
    local cell
    local pool = self.cellPool[cellType]
    if pool and #pool > 0 then
        local len = #pool
        cell = pool[len]
        pool[len] = nil
    else
        local prefab = self.cellPrefabs[cellType]
        local go = FunctionUtil.newObject(prefab)
        cell = PacManCell.new(go, cellType, self.fnOnCellCache)
    end
    local id = self:GetUniqueId()
    cell:SetData(id, self.sceneRootElemsBinder.gameEntityRoot, x, y)

    if cellType == EnumDefine.PacManCellType.BigPoint or cellType == EnumDefine.PacManCellType.SmallPoint then
        if not self.points[x] then
            self.points[x] = {}
        end
        self.points[x][y] = cell
        self.pointCnt = self.pointCnt + 1
    end

    self.cells[id] = cell
    return cell
end

---@param cell PacManCell
function M:CacheCell(cell)
    self.cells[cell.id] = nil
    self:InnerCacheCell(cell)
end

function M:CacheAllCell()
    for id, cell in pairs(self.cells) do
        self:InnerCacheCell(cell)
    end
    self.cells = {}
end

function M:InnerCacheCell(cell)
    local x, y = cell:GetPos()
    if self:GetPointCell(x, y) ~= nil then
        self.points[x][y] = nil
        self.pointCnt = self.pointCnt - 1
    end

    cell.transform:SetParent(self.sceneRootElemsBinder.cacheRoot)
    cell:OnCache()
    local pool = self.cellPool[cell.cellType]
    if not pool then
        pool = {}
        self.cellPool[cell.cellType] = pool
    end
    table.insert(pool, cell)
end

function M:GetPointCell(x, y)
    return self.points[x] and self.points[x][y]
end

function M:CreatePlayer(x, y, isAward)
    ---@type PacManPlayer
    local player
    if self.playerCache then
        player = self.playerCache
        self.playerCache = nil
    else
        local prefab = self.sceneRootElemsBinder.player
        local go = FunctionUtil.newObject(prefab)
        player = PacManPlayer.new(go, self.fnOnPlayerCache)
    end
    local id = self:GetUniqueId()
    player:SetData(id, self.sceneRootElemsBinder.gameEntityRoot, x, y, self.level, isAward)
    self.player = player
    return player
end

function M:CachePlayer()
    if self.player == nil then
        return
    end

    self.player.transform:SetParent(self.sceneRootElemsBinder.cacheRoot)
    self.player:OnCache()
    self.playerCache = self.player
    self.player = nil
end

function M:CreateAward(x, y)
    ---@type PacManAward
    local award
    if self.awardCache then
        award = self.awardCache
        self.awardCache = nil
    else
        local prefab = self.sceneRootElemsBinder.award
        local go = FunctionUtil.newObject(prefab)
        award = PacManAward.new(go, self.uiResLoaderCmptCache, self.fnOnAwardCache)
    end
    local id = self:GetUniqueId()
    award:SetData(id, self.sceneRootElemsBinder.gameEntityRoot, x, y, self.level)
    self.award = award

    local cell = self:GetPointCell(x, y)
    if cell then
        cell:Cache()
    end

    return award
end

function M:CacheAward()
    if self.award == nil then
        return
    end

    self.award.transform:SetParent(self.sceneRootElemsBinder.cacheRoot)
    self.award:OnCache()
    self.awardCache = self.award
    self.award = nil
end

function M:CreateFlyText(text, x, y)
    ---@type PacManCell
    local flyText
    local pool = self.flyTextPool
    if pool and #pool > 0 then
        local len = #pool
        flyText = pool[len]
        pool[len] = nil
    else
        local prefab = self.sceneRootElemsBinder.flyText
        local go = FunctionUtil.newObject(prefab)
        flyText = PacManFlyText.new(go, self.fnOnFlyTextCache)
    end
    local id = self:GetUniqueId()
    flyText:SetData(id, self.sceneRootElemsBinder.gameEntityRoot, x, y, text)

    self.flyTexts[id] = flyText
    return flyText
end

function M:CacheFlyText(flyText)
    self.flyTexts[flyText.id] = nil
    self:InnerCacheFlyText(flyText)
end

function M:CacheAllFlyText()
    for id, flyText in pairs(self.flyTexts) do
        self:InnerCacheFlyText(flyText)
    end
    self.flyTexts = {}
end

function M:InnerCacheFlyText(flyText)
    flyText.transform:SetParent(self.sceneRootElemsBinder.cacheRoot)
    flyText:OnCache()
    table.insert(self.flyTextPool, flyText)
end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfPointHandle(self, uiElemsBinder.upBtn, self.OnDirectionBtnPoint, EnumDefine.PacManDirectionType.Up)
    UITools.AddSelfPointHandle(self, uiElemsBinder.downBtn, self.OnDirectionBtnPoint, EnumDefine.PacManDirectionType.Down)
    UITools.AddSelfPointHandle(self, uiElemsBinder.leftBtn, self.OnDirectionBtnPoint, EnumDefine.PacManDirectionType.Left)
    UITools.AddSelfPointHandle(self, uiElemsBinder.rightBtn, self.OnDirectionBtnPoint, EnumDefine.PacManDirectionType.Right)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.cruelBtn, self.OnCruelBtnClick)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.stopBtn, self.OnClickClose)

    Event.AddSelfListener(self, InternalEvt.CMD_LEVEL_LOADED, self.OnInnerEvtLevelLoaded)
    Event.AddSelfListener(self, NetEvt.cyberGameResult, self.OnCyberGameResult)
    Event.AddSelfListener(self, InternalEvt.ON_TCP_CONNECT_GAME, self.OnTCPConnectGame)
    Event.AddSelfListener(self, InternalEvt.ON_RESOLUTION_CHANGE, self.OnResolutionChange)
end

function M:OnDirectionBtnPoint(isDown, go, directionType)
    self.directionPointState[directionType] = isDown
end

function M:OnCruelBtnClick()
    self:UseCruel()
end

function M:OnClickClose()
    self.isPlaying = false
    UIHelper.ShowView(UIViewDef.PacManGameStop, function()
        self:GameOver()
    end, function()
        self:ReplayGame()
    end, function()
        self.isPlaying = true
    end)
end

function M:OnInnerEvtLevelLoaded(level)
    if level == SceneType.PacManGame then
        GameModules.UIMgr:CloseAllBut(UIViewDef.PacManGame.viewName)
        self:InitScene()
        self.pacManModel:PlayActivityBgMusic()
    else
        self:Close()
    end
end

function M:OnCyberGameResult(ret_data, req_data)
    if not self.isSendingResult then
        return
    end

    if ret_data.code ~= ErrorCode.OK then
        self:QuitGame(function()
            CommonHelper.ShowTips(i18NStr["error_code_" .. ret_data.code])
        end)
        return
    end

    UIHelper.HideView(UIViewDef.PacManGameStop)
    UIHelper.HideView(UIViewDef.ActivityCyberpunkGuide)

    self.isSendingResult = false
    UIHelper.ShowView(UIViewDef.ActivityCyberpunkGameEnd, self.score, function()
        self:QuitGame()
    end, function()
        self:ReplayGame()
    end)
end

function M:OnTCPConnectGame(state)
    if state == EnumDefine.ServerConnectState.START and self.isPlaying then
        self:OnClickClose()
    elseif state == EnumDefine.ServerConnectState.CONNECTED and self.isSendingResult then
        self:GameOver()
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

    local corners = self.uiElemsBinder.mapArea:GetWorldCorners()

    local camera = self.sceneRootElemsBinder.camera

    camera.orthographicSize = Default_Orthographic_Size

    local worldPos1 = camera:ScreenToWorldPoint(self.uiCamera:WorldToScreenPoint(corners[0]))
    local worldPos2 = camera:ScreenToWorldPoint(self.uiCamera:WorldToScreenPoint(corners[2]))

    local width = worldPos2.x - worldPos1.x

    camera.orthographicSize = Default_Orthographic_Size * Default_Width / width
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:SetDebug(isDebug)
    self.isDebug = isDebug
    self.uiElemsBinder.debugText.gameObject:SetActive(isDebug)
    for id, enemy in pairs(self.enemys) do
        enemy:SetDebug(isDebug)
    end
end

function M:OnUpdate()
    self:TweenScore()

    if not self.isPlaying or self:IsGameOver() or self.isOnNextLevel then
        return
    end

    if self.isDebug then
        local debugText = string.format("关卡:%s-%s\n玩家:%s", self.mapId, self.level, self.player:GetMoveSpeed())
        if self.isAwardLevel then
            local id, enemy = next(self.enemys)
            if enemy then
                debugText = debugText .. "\n怪物:" .. enemy:GetMoveSpeed()
            end
        else
            local red = self.pacManModel:GetEnemy(EnumDefine.PacManEnemyType.Red)
            local pink = self.pacManModel:GetEnemy(EnumDefine.PacManEnemyType.Pink)
            local blue = self.pacManModel:GetEnemy(EnumDefine.PacManEnemyType.Blue)
            local orange = self.pacManModel:GetEnemy(EnumDefine.PacManEnemyType.Orange)
            debugText = debugText .. string.format("\n红:%s\n粉:%s\n蓝:%s\n橙:%s", red:GetMoveSpeed(), pink:GetMoveSpeed(), blue:GetMoveSpeed(), orange:GetMoveSpeed())
        end

        self.uiElemsBinder.debugText.text = debugText
    end

    self:CheckMoveDirInput()

    if self.isWaitingInput then
        return
    end

    if csharp.Input.GetKeyDown(csharp.KeyCode.Space) then
        self:UseCruel()
    end

    self.deltaTime = self.deltaTime + Time.deltaTime

    while self.deltaTime >= LogicTime do
        self.deltaTime = self.deltaTime - LogicTime
        self:Logic(LogicTime)
    end
end

function M:Logic(dt)
    self.playGameTime = self.playGameTime + dt

    local isCruel = self.player:IsCruel()
    self.player:OnUpdate(dt)
    if isCruel ~= self.player:IsCruel() then
        self:RefreshEnemyFearState()
    end

    if self.disperseTime > 0 then
        self.disperseTime = self.disperseTime - dt
        if self.disperseTime <= 0 then
            self:RefreshEnemyDisperseState()
        end
    end

    local x, y = self.player:GetPos()
    local cell = self:GetPointCell(x, y)
    if cell and Vector3.Distance(cell:GetScenePos(), self.player:GetScenePos()) <= self.pacManModel.CellSize * 0.25 then
        self:EatPoint(cell)
    end

    for id, enemy in pairs(self.enemys) do
        enemy:OnUpdate(dt)

        if self:IsBeTouchByPlayer(enemy) then
            self:EatEnemy(enemy)
        elseif self:IsTouchPlayer(enemy) then
            self:PlayerDeath()
        end
    end

    if self.isAwardLevel then
        self.time = self.time - dt
        self:RefreshTime()

        if self.time <= 0 or not next(self.enemys) then
            self:NextLevel()
        end
    else
        if self:IsGameOver() then
            self:GameOver()
        end

        local eatCnt = self:GetEatCnt()

        local disperseProgress = EnemyDisperseProgressList[self.fearCurIndex]
        if disperseProgress then
            local fearEatCnt = self:ProgressToCnt(disperseProgress)
            if eatCnt >= fearEatCnt then
                self.fearCurIndex = self.fearCurIndex + 1
                self.disperseTime = self:GetEnemyDisperseTime()
                self:RefreshEnemyDisperseState()
            end
        end

        local phaseProgress = self.enemyPhaseProgressList[self.enemyPhaseCurIndex]
        if phaseProgress then
            local phaseEatCnt = self:ProgressToCnt(phaseProgress)
            if eatCnt >= phaseEatCnt then
                self.enemyPhaseCurIndex = self.enemyPhaseCurIndex + 1
                for id, enemy in pairs(self.enemys) do
                    enemy:PhaseUp()
                end
            end
        end

        local createAwardItemEatCnt = self:ProgressToCnt(CreateAwardItemProgress)

        if self.award then
            if Vector3.Distance(self.award:GetScenePos(), self.player:GetScenePos()) <= self.pacManModel.CellSize * 0.25 then
                self:NextLevel()
                self:AddScore(self.levelConfig.award_score, EnumDefine.PacManScoreType.Award)
            end
        elseif eatCnt >= createAwardItemEatCnt then
            SoundManager.Play(EnumDefine.SoundName.PacManGame_CreateAward, SoundType.GameAct)
            local x, y = self.pacManModel:GetAwardPointPos()
            self:CreateAward(x, y)
        end
    end
end

function M:RefreshTime()
    self.uiElemsBinder.timeText.text = DateUtil.FormatTime2HMS(math.ceil(self.time))
end

function M:NextLevel()
    if self:IsGameOver() or self.isOnNextLevel then
        return
    end

    self.isOnNextLevel = true
    self:CacheAward()

    SoundManager.Play(EnumDefine.SoundName.PacManGame_SwitchMap, SoundType.GameAct)
    self.sceneRootElemsBinder.gameRootAnim:Play("PacManGame_Transitions", 0, 0)
    self.uiElemsBinder.transitionsAnim:Play("TransitionsAnim", 0, 0)
end

function M:DoTransitionEvent(index)
    if index == 1 then
        self:InnerNextLevel()
    else
        self.isOnNextLevel = false
    end
end

function M:InnerNextLevel()
    local mapId = self.mapId + 1
    local level = self.level
    if mapId > self.pacManModel.MaxMapId then
        mapId = 1
        level = level + 1
    end

    self:LoadMap(mapId, level)
end

function M:GetEnemyDisperseTime()
    return self.levelConfig.enemy_disperse_time
end

function M:GetEatProgress()
    return self:GetEatCnt() / self.orgPointCnt
end

function M:GetEatCnt()
    return self.orgPointCnt - self.pointCnt
end

function M:ProgressToCnt(progress)
    return math.floor(self.orgPointCnt * progress)
end

function M:SetHp(hp)
    self.hp = hp
    for i, v in ipairs(self.uiElemsBinder.hpList) do
        v:SetActive(i <= hp)
    end
end

function M:IsGameOver()
    return self.hp <= 0
end

function M:GameOver()
    self.isPlaying = false
    self.isSendingResult = true
    self.cyberpunkModel:cyberGameResult(self.score, self.scoreTimes, self.hp, self.deathTime, math.ceil(self.playGameTime), self.mapId, self.level, self.useCruelTimes, self.cruelCnt)
end

function M:IsTouchPlayer(enemy)
    if self.isAwardLevel or enemy:IsDeath() then
        return false
    end

    local playerState = self.player:GetState()

    if playerState == EnumDefine.PacManPlayerStateType.Default then
        return self:IsTouch(self.player, enemy)
    end

    return false
end

function M:IsBeTouchByPlayer(enemy)
    if enemy:IsDeath() then
        return false
    end

    if self.player:IsCruel() or enemy:IsAward() then
        return self:IsTouch(self.player, enemy)
    end

    return false
end

function M:IsTouch(roleA, roleB)
    local aX, aY = roleA:GetPos()
    local bX, bY = roleB:GetPos()
    return (aX == bX or aY == bY) and Vector3.Distance(roleA:GetScenePos(), roleB:GetScenePos()) <= self.pacManModel.CellSize * 0.75
end

function M:EatPoint(cell)
    if cell.cellType == EnumDefine.PacManCellType.BigPoint and self.cruelCnt < CruelManCnt then
        self.eatBigPointCnt = self.eatBigPointCnt + 1
        if self.eatBigPointCnt >= AddCruelPointCnt then
            self.eatBigPointCnt = 0
            self:AddCruel()
        end
    end

    if cell.cellType == EnumDefine.PacManCellType.SmallPoint then
        self:AddScore(SmallPointScore, EnumDefine.PacManScoreType.SmallPoint)
    elseif cell.cellType == EnumDefine.PacManCellType.BigPoint then
        self:AddScore(BigPointScore, EnumDefine.PacManScoreType.BigPoint)
    end

    self:CacheCell(cell)
end

function M:EatEnemy(enemy)
    local x, y = enemy:GetPos()
    if self.isAwardLevel then
        self:AddScore(EnemyAwardScore, EnumDefine.PacManScoreType.EnemyAward)
        self:CreateFlyText(EnemyAwardScore, x, y)
    else
        self.eatEnemyCnt = self.eatEnemyCnt + 1
        local score = EatEnemyScoreList[self.eatEnemyCnt]
        local type = EnumDefine.PacManScoreType["Enemy" .. self.eatEnemyCnt]
        self:AddScore(score, type)
        self:CreateFlyText(score, x, y)
        if self.eatEnemyCnt >= #EatEnemyScoreList then
            self:AddScore(EnemyAllScore, EnumDefine.PacManScoreType.EnemyAward)
            self:CreateFlyText(EnemyAllScore, x, y-1)
        end
    end

    SoundManager.StopAudioByType(SoundType.Extension)
    SoundManager.Play(EnumDefine.SoundName.PacManGame_EnemyDeath, SoundType.Extension)

    enemy:Death()
end

function M:PlayerDeath()
    self.deathTime = self.deathTime + 1
    self.player:Death()
    self:SetHp(self.hp - 1)
end

function M:AddScore(score, scoreType)
    self.score = self.score + score
    self.scoreTimes[scoreType] = self.scoreTimes[scoreType] + 1
    self.isTweenScore = true
    self.tweenScoreT = 0
end

function M:SetScore(score)
    self.score = score
    self.showScore = score
    self.isTweenScore = false
    self.uiElemsBinder.scoreText.text = score
end

function M:TweenScore()
    if not self.isTweenScore then
        return
    end

    self.tweenScoreT = self.tweenScoreT + Time.deltaTime * 4

    local score = Mathf.Ceil(Mathf.Lerp(self.showScore, self.score, self.tweenScoreT))
    self.showScore = score
    self.uiElemsBinder.scoreText.text = self.showScore
    if self.showScore == self.score then
        self.isTweenScore = false
    end
end

function M:CheckMoveDirInput()
    if not self.player then
        return
    end

    local directionType = nil
    if self.directionPointState[EnumDefine.PacManDirectionType.Up] or csharp.Input.GetKey(csharp.KeyCode.W) or csharp.Input.GetKey(csharp.KeyCode.UpArrow) then
        directionType = EnumDefine.PacManDirectionType.Up
    elseif self.directionPointState[EnumDefine.PacManDirectionType.Down] or csharp.Input.GetKey(csharp.KeyCode.S) or csharp.Input.GetKey(csharp.KeyCode.DownArrow) then
        directionType = EnumDefine.PacManDirectionType.Down
    elseif self.directionPointState[EnumDefine.PacManDirectionType.Left] or csharp.Input.GetKey(csharp.KeyCode.A) or csharp.Input.GetKey(csharp.KeyCode.LeftArrow) then
        directionType = EnumDefine.PacManDirectionType.Left
    elseif self.directionPointState[EnumDefine.PacManDirectionType.Right] or csharp.Input.GetKey(csharp.KeyCode.D) or csharp.Input.GetKey(csharp.KeyCode.RightArrow) then
        directionType = EnumDefine.PacManDirectionType.Right
    end
    if directionType then
        self.player:SetMoveDir(directionType)
        if self.isWaitingInput then
            self.isWaitingInput = false
        end
    end
end

function M:AddCruel()
    SoundManager.Play(EnumDefine.SoundName.PacManGame_AddCruel, SoundType.GameAct)
    self.cruelCnt = self.cruelCnt + 1
    self:RefreshCruelCnt()
end

function M:UseCruel()
    if self.isOnNextLevel or self.isWaitingInput
    or self.cruelCnt <= 0 or self.isAwardLevel
    or not self.player or self.player:IsCruel() or self.player:IsDeath() then
        return
    end
    SoundManager.Play(EnumDefine.SoundName.PacManGame_PlayerCruel, SoundType.GameAct)

    self.eatEnemyCnt = 0
    self.cruelCnt = self.cruelCnt - 1
    self:RefreshCruelCnt()
    self.player:Cruel()
    self:RefreshEnemyFearState()
end

function M:RefreshCruelCnt()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.cruelText.text = string.format("%02d", self.cruelCnt)
    for i, graphic in ipairs(uiElemsBinder.cruelBtnGraphicList) do
        graphic.color = self.cruelCnt > 0 and uiElemsBinder.cruelBtnColorList[1] or uiElemsBinder.cruelBtnColorList[2]
    end
    uiElemsBinder.cruelCanUseEff:SetActive(self.cruelCnt > 0)
end

function M:RefreshEnemyFearState()
    local isFear = self.player:IsCruel()

    for id, enemy in pairs(self.enemys) do
        enemy:SetFear(isFear)
    end
end

function M:RefreshEnemyDisperseState()
    local isDisperse = self.disperseTime > 0

    for id, enemy in pairs(self.enemys) do
        enemy:SetDisperse(isDisperse)
    end
end

function M:OnClose()
    UpdateBeat:Remove(self.OnUpdate, self)

    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end

    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    self.pacManModel:ClearMapConfig()
    GameHelper.PlayDefaultBGM()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M