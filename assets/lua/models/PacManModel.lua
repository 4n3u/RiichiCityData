---@class PacManModel
local M = class()

---@type PacManModel
local _instance

--网络消息
local RSP = {}

--初始化
function M:Init()
    _instance = self

    self.ColCnt = 21
    self.RowCnt = 15

    self.MaxMapId = Configuration.pac_man_const_config.MaxMapId.int_value

    self.CellSize = 0.6 -- 格子资源像素60 / 单位像素100
    self.HalfCellSize = self.CellSize * 0.5

    self.SceneWidth = self.ColCnt * self.CellSize
    self.SceneHeight = self.RowCnt * self.CellSize

    self.HalfSceneWidth = self.SceneWidth * 0.5
    self.HalfSceneHeight = self.SceneHeight * 0.5

    self.SideDirections = {
        [EnumDefine.PacManDirectionType.Left] = {x = -1, y = 0},    -- 左
        [EnumDefine.PacManDirectionType.Up] = {x = 0, y = -1},      -- 上
        [EnumDefine.PacManDirectionType.Right] = {x = 1, y = 0},    -- 右
        [EnumDefine.PacManDirectionType.Down] = {x = 0, y = 1},     -- 下
    }

    self.Directions = {
        EnumDefine.PacManDirectionType.Left,
        EnumDefine.PacManDirectionType.Up,
        EnumDefine.PacManDirectionType.Right,
        EnumDefine.PacManDirectionType.Down,
    }

    self.enemys = {}
    self.player = nil
    self.curMapConfig = nil
end

--清理
function M:Release()
    _instance = nil
end

function M:LoadMapConfig(mapId, level)
    local num
    if mapId == self.MaxMapId then -- 第五个只有一张图
        num = 1
    else
        num = math.min(3, level)
    end
    local path = string.format("Config/mapconfig/map_%s_%s", mapId, num)
    local jsonStr = require(path)
    package.loaded[path] = nil
    package.preload[path] = nil
    local config = Json.decode(jsonStr)

    local cellDict = {}
    local map = {}
    for x = 1, self.ColCnt do
        for y = 1, self.RowCnt do
            if not map[x] then
                map[x] = {}
            end
            local index = self:PosToIndex(x, y)
            local cellType = config.cellTypes[index]
            map[x][y] = cellType
            if not cellDict[cellType] then
                cellDict[cellType] = {}
            end
            table.insert(cellDict[cellType], index)
        end
    end

    local turning = {}
    for _, turningData in ipairs(config.turningDatas) do
        local nextTurnings = {}
        for direction, index in ipairs(turningData.nextTurnings) do
            if index >= 0 then
                nextTurnings[direction] = index + 1
            end
        end
        turning[turningData.index+1] = nextTurnings
    end

    local nextTurnings = {}
    for direction, index in ipairs(config.spawnExitTurningData.nextTurnings) do
        if index >= 0 then
            nextTurnings[direction] = index + 1
        end
    end
    local spawnExitTurning = {
        index = config.spawnExitTurningData.index + 1,
        nextTurnings = nextTurnings,
    }

    nextTurnings = {}
    for direction, index in ipairs(config.startPointTurningData.nextTurnings) do
        if index >= 0 then
            nextTurnings[direction] = index + 1
        end
    end
    local startPointTurning = {
        index = config.startPointTurningData.index + 1,
        nextTurnings = nextTurnings,
    }
    local award = (config.award and config.award >= 0) and config.award + 1 or startPointTurning.index

    local preferences = {
        [EnumDefine.PacManEnemyType.Red] = {},
        [EnumDefine.PacManEnemyType.Pink] = {},
        [EnumDefine.PacManEnemyType.Orange] = {},
        [EnumDefine.PacManEnemyType.Blue] = {},
    }

    for _, index in ipairs(config.redPreferenceTurnings) do
        table.insert(preferences[EnumDefine.PacManEnemyType.Red], index + 1)
    end

    for _, index in ipairs(config.pinkPreferenceTurnings) do
        table.insert(preferences[EnumDefine.PacManEnemyType.Pink], index + 1)
    end

    for _, index in ipairs(config.bluePreferenceTurnings) do
        table.insert(preferences[EnumDefine.PacManEnemyType.Blue], index + 1)
    end

    for _, index in ipairs(config.orangePreferenceTurnings) do
        table.insert(preferences[EnumDefine.PacManEnemyType.Orange], index + 1)
    end

    local preferenceCells = {
        [EnumDefine.PacManEnemyType.Red] = {},
        [EnumDefine.PacManEnemyType.Pink] = {},
        [EnumDefine.PacManEnemyType.Orange] = {},
        [EnumDefine.PacManEnemyType.Blue] = {},
    }

    for _, index in ipairs(config.redPreferences) do
        if index ~= config.redSpawn then
            table.insert(preferenceCells[EnumDefine.PacManEnemyType.Red], index + 1)
        end
    end

    for _, index in ipairs(config.pinkPreferences) do
        if index ~= config.pinkSpawn then
            table.insert(preferenceCells[EnumDefine.PacManEnemyType.Pink], index + 1)
        end
    end

    for _, index in ipairs(config.bluePreferences) do
        if index ~= config.blueSpawn then
            table.insert(preferenceCells[EnumDefine.PacManEnemyType.Blue], index + 1)
        end
    end

    for _, index in ipairs(config.orangePreferences) do
        if index ~= config.orangeSpawn then
            table.insert(preferenceCells[EnumDefine.PacManEnemyType.Orange], index + 1)
        end
    end

    local spawns = {
        [EnumDefine.PacManEnemyType.Red] = config.redSpawn + 1,
        [EnumDefine.PacManEnemyType.Pink] = config.pinkSpawn + 1,
        [EnumDefine.PacManEnemyType.Blue] = config.blueSpawn + 1,
        [EnumDefine.PacManEnemyType.Orange] = config.orangeSpawn + 1,
    }

    local data = {
        map = map,
        cellDict = cellDict,
        turning = turning,
        preferences = preferences,
        spawnExitTurning = spawnExitTurning,
        startPointTurning = startPointTurning,
        award = award,
        spawns = spawns,
        preferenceCells = preferenceCells,
    }

    self.curMapConfig = data
end

---@param player PacManPlayer
function M:SetPlayer(player)
    self.player = player
end

function M:GetPlayer()
    return self.player
end

---@param enemy PacManEnemy
function M:SetEnemy(enemy)
    self.enemys[enemy.enemyType] = enemy
end

function M:GetEnemy(enemyType)
    return self.enemys[enemyType]
end

function M:ClearEnemy()
    self.enemys = {}
end

function M:GetMapConfig()
    return self.curMapConfig
end

function M:ClearMapConfig()
    self.curMapConfig = nil
end

function M:GetEnemyPreferences(enemyType)
    return self.curMapConfig.preferences[enemyType]
end

function M:GetEnemySpawnPos(enemyType)
    return self:IndexToPos(self.curMapConfig.spawns[enemyType])
end

function M:GetSpawnExitPos()
    return self:IndexToPos(self.curMapConfig.spawnExitTurning.index)
end

function M:GetCellIndexsByType(cellType)
    return self.curMapConfig.cellDict[cellType] or {}
end

function M:GetStartPointPos()
    return self:IndexToPos(self.curMapConfig.startPointTurning.index)
end

function M:GetAwardPointPos()
    return self:IndexToPos(self.curMapConfig.award)
end

function M:IndexToPos(index)
    index = index - 1
    local x = (index % self.ColCnt) + 1
    local y = math.floor(index / self.ColCnt) + 1
    return x, y
end

function M:PosToIndex(x, y)
    return (y - 1) * self.ColCnt + (x + 1) - 1
end

function M:IndexToScenePos(index)
    local x, y = self:IndexToPos(index)
    return self:PosToScenePos(x, y)
end

function M:PosToScenePos(x, y, isVirtual)
    -- 计算时要转成 (0,0) 为左上角坐标
    x = (x - 1) * self.CellSize - self.HalfSceneWidth + self.HalfCellSize
    y = -((y - 1) * self.CellSize - self.HalfSceneHeight) - self.HalfCellSize
    return x, y
end

function M:ScenePosToPos(x, y)
    x = Mathf.Round((x - self.HalfCellSize + self.HalfSceneWidth) / self.CellSize + 1)
    y = Mathf.Round(-(y + self.HalfCellSize - self.HalfSceneHeight) / self.CellSize + 1)
    return x, y
end

function M:ScenePosToIndex(x, y)
    x, y = self:ScenePosToPos(x, y)
    return self:PosToIndex(x, y)
end

function M:IsTurning(x, y)
    local index = self:PosToIndex(x, y)
    return self:IsTurningByIndex(index)
end

function M:IsTurningByIndex(index)
    return self.curMapConfig.turning[index] ~= nil
end

function M:GetCellType(x, y)
    return self.curMapConfig.map[x][y]
end

function M:GetCellTypeByIndex(index)
    local x, y = self:IndexToPos(index)
    return self:GetCellType(x, y)
end

function M:GetNextTurnings(index)
    return self.curMapConfig.turning[index]
end

function M:GetContraDirection(directionType)
    if directionType == EnumDefine.PacManDirectionType.Left then
        return EnumDefine.PacManDirectionType.Right
    elseif directionType == EnumDefine.PacManDirectionType.Right then
        return EnumDefine.PacManDirectionType.Left
    elseif directionType == EnumDefine.PacManDirectionType.Up then
        return EnumDefine.PacManDirectionType.Down
    elseif directionType == EnumDefine.PacManDirectionType.Down then
        return EnumDefine.PacManDirectionType.Up
    end
    return directionType
end

-- 通过目标点查找拐点
function M:FindDirectionByTarget(x, y, targetX, targetY, isFar, curDirection, checkDeepCnt)
    if not checkDeepCnt then
        -- 默认查找2层拐点
        checkDeepCnt = 2
    end

    checkDeepCnt = checkDeepCnt - 1
    local ignoreDirection = self:GetContraDirection(curDirection)

    if not isFar then
        -- 如果当前方向能直接碰到目标，则直接返回当前方向
        for direction, _ in pairs(self.Directions) do
            if ignoreDirection ~= direction and self:IsCanTouchTarget(x, y, targetX, targetY, direction) then
                return direction
            end
        end
    end

    local index = self:PosToIndex(x, y)
    local nextTurnings = self.curMapConfig.turning[index]

    if not nextTurnings then
        -- 自身不是拐点
        -- 从目标方向找出最近的拐点
        nextTurnings = {}
        for direction, _ in pairs(self.Directions) do
            if ignoreDirection ~= direction then
                local nextTurning = self:GetNextTurning(x, y, direction, true)
                if nextTurning then
                    nextTurnings[direction] = nextTurning
                end
            end
        end
    end

    if nextTurnings ~= nil then
        local factor = isFar and -1 or 1
        local curF = 99999 * factor
        local curG = 99999 * factor
        local curH = 99999 * factor
        local nextDirection = nil
        for direction, _ in pairs(self.Directions) do
            local nextIndex = nextTurnings[direction]

            if ignoreDirection ~= direction and nextIndex and self:GetCellTypeByIndex(nextIndex) ~= EnumDefine.PacManCellType.Portal then
                local nextX, nextY = self:IndexToPos(nextIndex)

                -- 当前点到拐点的距离 Vector2.Distance
                local h = math.sqrt((x - nextX) ^ 2 + (y - nextY) ^ 2)
                -- 目标点到拐点的距离 Vector2.Distance
                local g = math.sqrt((nextX - targetX) ^ 2 + (nextY - targetY) ^ 2)

                if checkDeepCnt >= 0 then
                    local tempDirection, tempH, tempG = self:FindDirectionByTarget(nextX, nextY, targetX, targetY, isFar, direction, checkDeepCnt)
                    if tempH and tempG then
                        h = h + tempH
                        g = g + tempG
                    end
                end

                local f = h + g

                local isPass = false
                if isFar then
                    isPass = f > curF or (f == curF and curG > g)
                else
                    isPass = f < curF or (f == curF and curG < g)
                end

                if isPass then
                    curF = f
                    curG = g
                    curH = h
                    nextDirection = direction
                end
            end
        end
        if not nextDirection then
            local direction, nextIndex = next(nextTurnings)
            nextDirection = direction
            curF = nil
            curG = nil
            curH = nil
        end
        return nextDirection, curH, curG
    end
    return nil
end

function M:GetNextTurning(x, y, direction, isVirtual)
    local step = self.SideDirections[direction]
    local targetX = x + step.x
    local targetY = y + step.y

    if isVirtual then
        targetX, targetY = self:GetVirtualPos(targetX, targetY)
    end

    if not self:IsCanMove(targetX, targetY) then
        return nil
    end

    if not self:IsTurning(targetX, targetY) then
        return self:GetNextTurning(targetX, targetY, direction, isVirtual)
    end

    return self:PosToIndex(targetX, targetY)
end

function M:IsCanTouchTarget(x, y, targetX, targetY, direction)
    if x ~= targetX and y ~= targetY then
        return false
    end

    local step = self.SideDirections[direction]
    local nextX = x + step.x
    local nextY = y + step.y

    if not self:IsCanMove(nextX, nextY) then
        return false
    elseif x ~= targetX or y ~= targetY then
        return self:IsCanTouchTarget(nextX, nextY, targetX, targetY, direction)
    else
        return true
    end
end

function M:GetVirtualPos(x, y)
    if x < 1 then
        x = self.ColCnt - x - 1
    elseif x > self.ColCnt then
        x = x - self.ColCnt
    end

    if y < 1 then
        y = self.RowCnt - y - 1
    elseif y > self.RowCnt then
        y = y - self.RowCnt
    end

    return x, y
end

function M:FixPos(x, y)
    x = Mathf.Clamp(x, 1, self.ColCnt)
    y = Mathf.Clamp(y, 1, self.RowCnt)
    return x, y
end

function M:IsCanMove(x, y, isVirtual)
    if isVirtual then
        x, y = self:GetVirtualPos(x, y)
    end

    if x < 1 or x > self.ColCnt or y < 1 or y > self.RowCnt then
        return false
    end
    local cellType = self.curMapConfig.map[x][y]

    if cellType == EnumDefine.PacManCellType.Obstruct
    or cellType == EnumDefine.PacManCellType.Spawn
    or cellType == EnumDefine.PacManCellType.SpawnExit then
        return false
    end

    return true
end

function M:GetLevelConfigByLevel(level)
    level = Mathf.Clamp(level, 1, #Configuration.pac_man_level_config)
    return Configuration.pac_man_level_config[level]
end

function M:PlayActivityBgMusic()
    local bg_name = EnumDefine.SoundName.PacManGame_Bgm
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayActBgMusic(bg_name)
    end
end

--region-----------------------------------------REQ----------------------------

--endregion--------------------------------------REQ---------------------------


--region-----------------------------------------RSP----------------------------

--endregion--------------------------------------RSP----------------------------

return M