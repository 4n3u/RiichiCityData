local PacManRoleBase = require "UIView/PacMan/PacManRoleBase"

---@class PacManEnemy
local M = treeclass("PacManEnemy", PacManRoleBase)

local ChaseLogic = {
    [EnumDefine.PacManEnemyType.Red] = "RedChaseLogic",
    [EnumDefine.PacManEnemyType.Pink] = "PinkChaseLogic",
    [EnumDefine.PacManEnemyType.Blue] = "BlueChaseLogic",
    [EnumDefine.PacManEnemyType.Orange] = "OrangeChaseLogic",
}

local CheckDirections = {
    EnumDefine.PacManDirectionType.Left,
    EnumDefine.PacManDirectionType.Up,
    EnumDefine.PacManDirectionType.Right,
    EnumDefine.PacManDirectionType.Down,
}

local MaxPhase = 2

local OrangeFearDistance = Configuration.pac_man_const_config.OrangeFearDistance.int_value
local PinkOffsetDistance = Configuration.pac_man_const_config.PinkOffsetDistance.int_value
local FearEndWaitSpawnTime = Configuration.pac_man_const_config.FearEndWaitSpawnTime.float_value
local EnemyDeathMoveSpeed = Configuration.pac_man_const_config.EnemyDeathMoveSpeed.float_value

local SceneThreshold = 0.0001

---@class PacManEnemyBinder
---@field animator UnityEngine.Animator
---@field targetPreview UnityEngine.Transform

function M:ctor(gameObject, enemyType, fnOnCache)
    PacManRoleBase.ctor(self, gameObject, fnOnCache)
    self.enemyType = enemyType

    ---@type PacManEnemyBinder
    self.elemsBinder = self.elemsBinder

    self.animator = self.elemsBinder.animator
    self.targetPreview = self.elemsBinder.targetPreview

    -- 调试用的目标预览
    self:SetDebug(false)

    self:ClearData()
end

function M:SetData(id, parent, x, y, level, waitTime, isAward)
    PacManRoleBase.SetData(self, id, parent, x, y, level)
    self.isAward = isAward
    if waitTime then
        self:InnerSetMoveDir(EnumDefine.PacManDirectionType.Up)
        self:SetWaitTime(waitTime)
    else
        self:InnerSetMoveDir(EnumDefine.PacManDirectionType.None)
        self:SetTargetDir(EnumDefine.PacManDirectionType.None, x, y)
    end
    self.phase = 0
end

function M:SetDebug(isDebug)
    PacManRoleBase.SetDebug(self, isDebug)
    self.targetPreview.gameObject:SetActive(isDebug)
end

function M:PhaseUp()
    self.phase = self.phase + 1
    self:SetCruel(self.phase >= MaxPhase)
end

function M:SetParent(parent, x, y)
    PacManRoleBase.SetParent(self, parent, x, y)
    self:SetTargetPreviewParent(parent)
end

function M:SetTargetPreviewParent(parent)
    self.targetPreview:SetParent(parent)
    self.targetPreview.localScale = Vector3.one * 0.5
    self.targetPreview.localRotation = Quaternion.identity
end

function M:SetPreviewPos(x, y)
    x, y = self.pacManModel:PosToScenePos(x, y)
    self.targetPreview.localPosition = Vector3(x, y, 0)
end

function M:SetWaitTime(waitTime)
    self.waitTime = waitTime or 0
    self.isSpawnExit = true
    self:UpdateState()
end

function M:SetFear(isFear)
    self.isFear = isFear

    if not isFear then
        self.relieveFearTime = self.time
        if self.waitTime > 0 then
            self:SetWaitTime(FearEndWaitSpawnTime)
        else
            self:UpdateState()
        end
    else
        self.lastPreferenceIndex = nil
        self:UpdateState()
    end
end

function M:SetDisperse(isDisperse)
    self.isDisperse = isDisperse
end

function M:SetCruel(isCruel)
    self.isCruel = isCruel
    self:UpdateState()
end

function M:Death()
    if self.isAward then
        self:Cache()
    else
        self.isDeath = true
        self.isSpawnEnter = true
        self:UpdateState()
    end
end

function M:IsDeath()
    return self.isDeath or self.isSpawnExit or self.isSpawnEnter or self.waitTime > 0
end

function M:IsChase()
    if self.isDeath or self.waitTime > 0 or self.isSpawnExit or self.isFear or self.isDisperse or self.isAward then
        return false
    else
        return true
    end
end

function M:IsAward()
    return self.isAward
end

function M:UpdateState()
    local stateType
    if self.isDeath then
        stateType = EnumDefine.PacManEnemyStateType.Death
    elseif self.waitTime > 0 or self.isSpawnExit or self.isSpawnEnter then
        stateType = EnumDefine.PacManEnemyStateType.Idle
    elseif self.isFear then
        stateType = EnumDefine.PacManEnemyStateType.Fear
    elseif self.isCruel then
        stateType = EnumDefine.PacManEnemyStateType.Cruel
    else
        stateType = EnumDefine.PacManEnemyStateType.Chase
    end

    if self:IsOnChase() and not self:IsOnChase(stateType) then
        -- 从追击转为非追击则运行强行转向
        self.isForceTurn = true
    end
    self.stateType = stateType

    self.animator:SetInteger("State", stateType)
end

function M:IsOnChase(stateType)
    if not stateType then
        stateType = self.stateType
    end
    return stateType == EnumDefine.PacManEnemyStateType.Chase or stateType == EnumDefine.PacManEnemyStateType.Cruel
end

function M:OnUpdate(dt)
    self.time = self.time + dt

    if self.isDeath then
        self:DeathLogic(dt)
    elseif self.isSpawnEnter then
        self:SpawnEnterLogic(dt)
    elseif self.waitTime > 0 then
        self.waitTime = self.waitTime - dt
        self:WaitLogic(dt)
    elseif self.isSpawnExit then
        self:SpawnExitLogic(dt)
    elseif self:IsRandomMove() then
        self:RandomMoveLogic(dt)
    elseif self.isFear or self.isDisperse then
        self:FearLogic(dt)
    else
        -- 追击
        if self:IsCheckTurn() or self:IsCheckForceTurn() then
            local logicName = ChaseLogic[self.enemyType]
            self[logicName](self, dt)
        end
        self:Move(dt)
    end
end

-- 移动速度，根据状态读表
function M:GetMoveSpeed()
    local speed
    if self.isDeath then
        speed = self.defaultSpeed * EnemyDeathMoveSpeed
    elseif self.isFear then
        speed = self.defaultSpeed * self.levelConfig.enemy_fear_speed
    elseif self.phase == 1 then
        speed = self.defaultSpeed * self.levelConfig.enemy_phase_one_speed
    elseif self.phase == 2 then
        speed = self.defaultSpeed * self.levelConfig.enemy_phase_two_speed
    else
        speed = self.defaultSpeed * self.levelConfig.enemy_speed
    end
    return speed
end

function M:Move(dt)
    local moveDist = self:GetMoveSpeed() * dt

    if self.turningDirectionType then
        -- 拐弯
        local targetDist = Vector3.Distance(self.turningScenePos, self.transform.localPosition)
        if moveDist >= targetDist then
            self:SetScenePos(self.turningScenePos)
            self:InnerSetMoveDir(self.turningDirectionType)
        else
            self:SetScenePos(self.transform.localPosition + self.moveDir * moveDist)
        end
    else
        self:SetScenePos(self.transform.localPosition + self.moveDir * moveDist)
    end
end

function M:IsRandomMove()
    if self.isAward then
        return true
    end

    local player = self.pacManModel:GetPlayer()
    return player:GetState() == EnumDefine.PacManPlayerStateType.Death
end

function M:RandomMoveLogic(dt)
    if self:IsCheckTurn() then
        local ignoreDirection = self.pacManModel:GetContraDirection(self.directionType)

        local randomDirections = {}
        for i, direction in ipairs(CheckDirections) do
            if direction ~= ignoreDirection and self:IsCanTurn(direction) then
                table.insert(randomDirections, direction)
            end
        end

        local len = #randomDirections
        if len > 0 then
            local randomDirection = randomDirections[math.random(1,len)]
            self:SetMoveDir(randomDirection)
        end
    end
    self:Move(dt)
end

function M:WaitLogic(dt)
    local x, y = self:GetNextPos()
    local cellType = self.pacManModel:GetCellType(x, y)

    if cellType ~= EnumDefine.PacManCellType.Spawn and cellType ~= EnumDefine.PacManCellType.SpawnExit then
        self:InnerSetMoveDir(self.pacManModel:GetContraDirection(self.directionType))
    end

    self:Move(dt)
end

function M:FearLogic(dt)
    if self:IsCheckTurn() or self:IsCheckForceTurn() then
        self:InnerFearLogic(dt)
    end
    self:Move(dt)
end

function M:DeathLogic(dt)
    local targetX, targetY = self.pacManModel:GetSpawnExitPos()
    local x, y = self:GetPos()

    if x == targetX and y == targetY then
        local moveDist = self:GetMoveSpeed() * dt
        local scenePos =  self:GetScenePos()
        local targetScenePosX, targetScenePosY = self.pacManModel:PosToScenePos(targetX, targetY)
        local targetScenePos = Vector3(targetScenePosX, targetScenePosY, 0)
        local dist = Vector3.Distance(scenePos, targetScenePos)

        if moveDist >= dist then
            self:SetScenePos(targetScenePos)
            self.isDeath = false
        else
            self:Move(dt)
        end
    else
        if self:IsCheckTurn() or self:IsCheckForceTurn() then
            self:TryTurn(targetX, targetY)
        end
        self:Move(dt)
    end
end

function M:SpawnEnterLogic(dt)
    local x, y = self.pacManModel:GetEnemySpawnPos(self.enemyType)
    local sceneX, sceneY = self.pacManModel:PosToScenePos(x, y)

    local scenePos = self:GetScenePos()

    local moveDist = self:GetMoveSpeed() * dt
    local yDist = Mathf.Abs(sceneY - scenePos.y)

    if yDist > moveDist then
        if sceneY > scenePos.y then
            self:InnerSetMoveDir(EnumDefine.PacManDirectionType.Up)
            self:SetScenePos(Vector3(scenePos.x, scenePos.y + moveDist, 0), true)
        else
            self:InnerSetMoveDir(EnumDefine.PacManDirectionType.Down)
            self:SetScenePos(Vector3(scenePos.x, scenePos.y - moveDist, 0), true)
        end
    elseif yDist < moveDist and yDist > SceneThreshold then
        self:SetScenePos(Vector3(scenePos.x, sceneY, 0), true)
    else
        local xDist = Mathf.Abs(sceneX - scenePos.x)

        if xDist > moveDist then
            if sceneX > scenePos.x then
                self:InnerSetMoveDir(EnumDefine.PacManDirectionType.Right)
                self:SetScenePos(Vector3(scenePos.x + moveDist, scenePos.y, 0), true)
            else
                self:InnerSetMoveDir(EnumDefine.PacManDirectionType.Left)
                self:SetScenePos(Vector3(scenePos.x - moveDist, scenePos.y, 0), true)
            end
        else
            self:InnerSetMoveDir(EnumDefine.PacManDirectionType.Down)
            self:SetScenePos(Vector3(sceneX, sceneY, 0))

            self.isSpawnEnter = false
            -- 惊恐状态解除的时间+恐惧解除后出发等待时间-当前时间 ，这样才能保证是一起出发的
            local waitTime = self.isFear and 99999 or (self.relieveFearTime + FearEndWaitSpawnTime - self.time)
            self:SetWaitTime(waitTime)
        end
    end
end

function M:SpawnExitLogic(dt)
    local x, y = self.pacManModel:GetSpawnExitPos()
    local sceneX, sceneY = self.pacManModel:PosToScenePos(x, y)
    sceneY = sceneY - self.pacManModel.HalfCellSize

    local scenePos = self:GetScenePos()

    local moveDist = self:GetMoveSpeed() * dt
    local xDist = Mathf.Abs(sceneX - scenePos.x)

    if xDist > moveDist then
        if sceneX > scenePos.x then
            self:InnerSetMoveDir(EnumDefine.PacManDirectionType.Right)
            self:SetScenePos(Vector3(scenePos.x + moveDist, scenePos.y, 0), true)
        else
            self:InnerSetMoveDir(EnumDefine.PacManDirectionType.Left)
            self:SetScenePos(Vector3(scenePos.x - moveDist, scenePos.y, 0), true)
        end
    elseif xDist < moveDist and xDist > SceneThreshold then
        self:SetScenePos(Vector3(sceneX, scenePos.y, 0), true)
    else
        local yDist = Mathf.Abs(sceneY - scenePos.y)
        if yDist > moveDist then
            if sceneY > scenePos.y then
                self:InnerSetMoveDir(EnumDefine.PacManDirectionType.Up)
                self:SetScenePos(Vector3(scenePos.x, scenePos.y + moveDist, 0), true)
            else
                self:InnerSetMoveDir(EnumDefine.PacManDirectionType.Down)
                self:SetScenePos(Vector3(scenePos.x, scenePos.y - moveDist, 0), true)
            end
        else
            self:InnerSetMoveDir(EnumDefine.PacManDirectionType.Up)
            self:SetScenePos(Vector3(sceneX, sceneY, 0))

            self:SetTargetDir(self.directionType, x, y)

            self.isSpawnExit = false
            self:UpdateState()
        end
    end
end

function M:SetTargetDir(directionType, x, y)
    local player = self.pacManModel:GetPlayer()
    local targetX, targetY = player:GetPos()
    local direction = self.pacManModel:FindDirectionByTarget(x, y, targetX, targetY, false, directionType)
    self:SetMoveDir(direction)
end

function M:InnerFearLogic(dt)
    local preferences = self.pacManModel:GetEnemyPreferences(self.enemyType)

    if self.lastPreferenceIndex == nil then
        self.lastPreferenceIndex = self:GetNearestPreferenceIndex(preferences)
    end

    if self.lastPreferenceIndex == nil then
        -- 如果找不到喜好区域，保底走远离玩家的逻辑
        local player = self.pacManModel:GetPlayer()
        local targetX, targetY = player:GetPos()

        self:TryTurn(targetX, targetY, true)
    else
        local index = preferences[self.lastPreferenceIndex]
        local targetX, targetY = self.pacManModel:IndexToPos(index)
        local x, y = self:GetNextPos()

        if x == targetX and y == targetY then
            self.lastPreferenceIndex = self.lastPreferenceIndex + 1
            if self.lastPreferenceIndex > #preferences then
                self.lastPreferenceIndex = 1
            end
            index = preferences[self.lastPreferenceIndex]
            targetX, targetY = self.pacManModel:IndexToPos(index)
        end

        self:TryTurn(targetX, targetY)
    end
end

function M:GetNearestPreferenceIndex(preferences)
    local minDist = 99999
    local minIndex = nil
    for i, index in ipairs(preferences) do
        local sceneX, sceneY = self.pacManModel:IndexToScenePos(index)
        local preferenceScenePos = Vector3(sceneX, sceneY, 0)
        local scenePos = self:GetScenePos()
        local dist = Vector3.Distance(scenePos, preferenceScenePos)
        if dist < minDist then
            minDist = dist
            minIndex = i
        end
    end
    return minIndex
end

function M:SetMoveDir(directionType)
    if self.turningDirectionType ~= nil or self.directionType == directionType or not self:IsCanTurn(directionType) then
        return
    end

    self.turningDirectionType = directionType
    local x, y = self:GetNextPos()
    x, y = self.pacManModel:PosToScenePos(x, y)
    self.turningScenePos = Vector3(x, y, 0)
end

function M:InnerSetMoveDir(directionType)
    self.directionType = directionType
    self.turningDirectionType = nil
    self.turningScenePos = nil

    local vector = self:GetMoveDirectionVector(directionType)

    self.animator:SetFloat("X", vector.x)
    self.animator:SetFloat("Y", vector.y)
    self.moveDir = Vector3(vector.x, vector.y, 0)
end

function M:IsCanTurn(directionType)
    local x, y = self:GetNextPos()
    local index = self.pacManModel:PosToIndex(x, y)

    local nextTurnings = self.pacManModel:GetNextTurnings(index)
    if not nextTurnings then
        nextTurnings = {}
        for i, direction in ipairs(CheckDirections) do
            local nextTurning = self.pacManModel:GetNextTurning(x, y, direction)
            if nextTurning then
                nextTurnings[direction] = nextTurning
            end
        end
    end

    local nextTurning = nextTurnings and nextTurnings[directionType]
    if not nextTurning then
        return false
    end

    local step = self.pacManModel.SideDirections[directionType]
    x = x + step.x
    y = y + step.y

    return self.pacManModel:GetCellType(x, y) ~= EnumDefine.PacManCellType.Portal
end

function M:IsCheckForceTurn()
    if self.isForceTurn then
        self.isForceTurn = false
        return true
    end
    return false
end

function M:IsCheckTurn()
    local x, y = self:GetNextPos()
    x, y = self.pacManModel:GetVirtualPos(x, y)
    local cellType = self.pacManModel:GetCellType(x, y)

    if cellType == EnumDefine.PacManCellType.Portal or (self.lastCheckX == x and self.lastCheckY == y) then
        return false
    end

    self.lastCheckX = x
    self.lastCheckY = y

    return self.pacManModel:IsTurning(x, y)
end

function M:TryTurn(targetX, targetY, isFar)
    local x, y = self.pacManModel:GetVirtualPos(self:GetNextPos())
    self:SetPreviewPos(targetX, targetY)

    if self.pacManModel:IsTurning(x, y) then
        local direction = self.pacManModel:FindDirectionByTarget(x, y, targetX, targetY, isFar, self.directionType)
        self:SetMoveDir(direction)
    else
        local direction = self.pacManModel:FindDirectionByTarget(x, y, targetX, targetY, isFar, EnumDefine.PacManDirectionType.None)
        local turnX, turnY = self.pacManModel:GetVirtualPos(self:GetNextPos(direction))
        if self.pacManModel:IsCanMove(turnX, turnY) and self.pacManModel:GetCellType(turnX, turnY) ~= EnumDefine.PacManCellType.Portal then
            local scenePos = self:GetNextScenePos(direction)
            local scenePosX, scenePosY = self.pacManModel:PosToScenePos(turnX, turnY)
            -- 避免因为强行拐弯导致走进墙体的情况
            if Mathf.Abs(scenePos.x - scenePosX) < SceneThreshold or Mathf.Abs(scenePos.y - scenePosY) < SceneThreshold then
                self:InnerSetMoveDir(direction)
            end
        end
    end
end

function M:GetPredictedPos(x, y, predictedX, predictedY, direction)
    local step = self.pacManModel.SideDirections[direction]
    local nextX = x + step.x
    local nextY = y + step.y

    nextX, nextY = self.pacManModel:GetVirtualPos(nextX, nextY)

    if not self.pacManModel:IsCanMove(nextX, nextY) or (x == predictedX and y == predictedY) then
        return x, y
    else
        return self:GetPredictedPos(nextX, nextY, predictedX, predictedY, direction)
    end
end

------------------ 追击逻辑 Start ------------------
function M:RedChaseLogic(dt)
    local player = self.pacManModel:GetPlayer()
    local targetX, targetY = player:GetPos()

    self:TryTurn(targetX, targetY)
end

function M:PinkChaseLogic(dt)
    local player = self.pacManModel:GetPlayer()
    local targetX, targetY = player:GetPos()

    local direction = player.directionType
    if direction ~= EnumDefine.PacManDirectionType.None then
        local step = self.pacManModel.SideDirections[direction]
        local predictedX = targetX + step.x * PinkOffsetDistance
        local predictedY = targetY + step.y * PinkOffsetDistance
        predictedX, predictedY = self.pacManModel:FixPos(predictedX, predictedY)
        targetX, targetY = self:GetPredictedPos(targetX, targetY, predictedX, predictedY, direction)
    end

    self:TryTurn(targetX, targetY)
end

function M:BlueChaseLogic(dt)
    local player = self.pacManModel:GetPlayer()
    local redEnemy = self.pacManModel:GetEnemy(EnumDefine.PacManEnemyType.Red)
    local cellSize = self.pacManModel.CellSize

    local redEnemyScenePos = redEnemy:GetScenePos()

    local playerScenePos = player:GetScenePos()
    if player.directionType ~= EnumDefine.PacManDirectionType.None then
        local step = self.pacManModel.SideDirections[player.directionType]
        playerScenePos = playerScenePos + Vector3(step.x * cellSize, step.y * cellSize, 0)
    end
    local vector = playerScenePos - redEnemyScenePos
    local targetScenePos = playerScenePos + vector:Normalize() * vector:Magnitude()
    local targetX, targetY = self.pacManModel:ScenePosToPos(targetScenePos.x, targetScenePos.y)
    targetX, targetY = self.pacManModel:FixPos(targetX, targetY)

    self:TryTurn(targetX, targetY)
end

function M:OrangeChaseLogic(dt)
    local player = self.pacManModel:GetPlayer()
    local dist = Vector3.Distance(player:GetScenePos(), self:GetScenePos())
    local targetX, targetY = player:GetPos()

    --if dist < self.pacManModel.CellSize * OrangeFearDistance then
    --    self:InnerFearLogic(dt)
    --else
    --    self.lastPreferenceIndex = nil
    --    self:TryTurn(targetX, targetY)
    --end

    self:TryTurn(targetX, targetY, dist < self.pacManModel.CellSize * OrangeFearDistance)
end
------------------- 追击逻辑 End -------------------

function M:ClearData()
    self.turningDirectionType = nil
    self.turningScenePos = nil
    self.lastCheckX = nil
    self.lastCheckY = nil
    self.lastPreferenceIndex = nil
    self.isForceTurn = false
    self.stateType = nil

    self.time = 0
    self.relieveFearTime = 0
    self.isAward = false

    self.isFear = false
    self.isCruel = false
    self.isDeath = false
    self.isSpawnEnter = false
    self.waitTime = 0
    self.isSpawnExit = false
end

function M:OnCache()
    PacManRoleBase.OnCache(self)
    self:ClearData()
    self:SetTargetPreviewParent(self.transform)
end

return M