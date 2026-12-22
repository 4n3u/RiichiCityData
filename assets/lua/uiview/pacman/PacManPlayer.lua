local PacManRoleBase = require "UIView/PacMan/PacManRoleBase"

---@class PacManPlayer
local M = treeclass("PacManPlayer", PacManRoleBase)

local DeathTime = Configuration.pac_man_const_config.DeathTime.float_value
local InvincibilityTime = Configuration.pac_man_const_config.InvincibilityTime.float_value
local FlashTime = Configuration.pac_man_const_config.FlashTime.float_value
local TurningSpeedFactor = Configuration.pac_man_const_config.TurningSpeedFactor.float_value

---@class PacManPlayerBinder
---@field animator UnityEngine.Animator

function M:ctor(gameObject, fnOnCache)
    PacManRoleBase.ctor(self, gameObject, fnOnCache)

    ---@type PacManPlayerBinder
    self.elemsBinder = self.elemsBinder

    ---@type UnityEngine.Animator
    self.animator = self.elemsBinder.animator
end

function M:SetData(id, parent, x, y, level, isAward)
    PacManRoleBase.SetData(self, id, parent, x, y, level)
    self.deathTime = 0
    self.invincibilityTime = 0
    self.cruelTime = 0
    self.isAward = isAward
    self:SetMoveDir(EnumDefine.PacManDirectionType.None)
    self:SetState(EnumDefine.PacManPlayerStateType.Default)
    self:SetTrailing(false)
    if isAward then
        self:Cruel()
    end
end

function M:UpdateFlashState()
    local isFlash = self.cruelTime > 0 and self.cruelTime < FlashTime
    if self.isFlash == isFlash then
        return
    end

    if isFlash then
        SoundManager.Play(EnumDefine.SoundName.PacManGame_LoseCruel, SoundType.GameAct)
    end

    self.isFlash = isFlash
    self.animator:SetBool("Flash", isFlash)
end

function M:OnUpdate(dt)
    if self.cruelTime > 0 then
        self.cruelTime = self.cruelTime - dt
        self:UpdateFlashState()
        if self.cruelTime <= 0 then
            self:SetState(EnumDefine.PacManPlayerStateType.Default)
        end
    end

    if self.invincibilityTime > 0 then
        self.invincibilityTime = self.invincibilityTime - dt
        if self.invincibilityTime <= 0 then
            self:SetState(EnumDefine.PacManPlayerStateType.Default)
        end
    end

    if self.deathTime > 0 then
        self.deathTime = self.deathTime - dt
        if self.deathTime <= 0 then
            self:Revive()
        end
    elseif self.turningDirectionType then
        -- 拐弯加速
        local moveDist = self:GetMoveSpeed() * dt
        local targetDist = Vector3.Distance(self.turningScenePos, self.transform.localPosition)
        if moveDist >= targetDist then
            self:SetScenePos(self.turningScenePos)
            self:InnerSetMoveDir(self.turningDirectionType)
            self:SetTrailing(false)
        else
            self:SetScenePos(self.transform.localPosition + self.moveDir * moveDist)
            self:SetTrailing(true)
        end
    elseif self:IsCanMove() then
        -- 正常移动
        local move = self.moveDir * self:GetMoveSpeed() * dt
        self:SetScenePos(self.transform.localPosition + move)
    elseif self:IsOnMove() then
        -- 阻挡
        local x, y = self:GetPos()
        local cellType = self.pacManModel:GetCellType(x, y)

        if cellType == EnumDefine.PacManCellType.Portal then
            -- 传送门
            local scenePos = self:GetScenePos()
            if self.directionType == EnumDefine.PacManDirectionType.Left or self.directionType == EnumDefine.PacManDirectionType.Right then
                scenePos.x = -scenePos.x
            elseif self.directionType == EnumDefine.PacManDirectionType.Up or self.directionType == EnumDefine.PacManDirectionType.Down then
                scenePos.y = -scenePos.y
            end
            self.transform.localPosition = scenePos
        else
            self:SetPos(x, y)
            self.directionType = EnumDefine.PacManDirectionType.None
            self.turningDirectionType = nil
            self.turningScenePos = nil
        end
    end
end

function M:Death()
    SoundManager.Play(EnumDefine.SoundName.PacManGame_PlayerDeath, SoundType.GameAct)
    self.deathTime = DeathTime
    self:SetTrailing(false)
    self:SetState(EnumDefine.PacManPlayerStateType.Death)
end

function M:Revive()
    self.invincibilityTime = InvincibilityTime
    local x, y = self.pacManModel:GetStartPointPos()
    self:SetPos(x, y)
    self:InnerSetMoveDir(EnumDefine.PacManDirectionType.None)
    self:SetState(EnumDefine.PacManPlayerStateType.Invincibility)
end

function M:Cruel()
    self.cruelTime = self:GetCruelTime()
    self:UpdateFlashState()
    -- 会顶掉无敌
    self.invincibilityTime = 0
    self:SetState(EnumDefine.PacManPlayerStateType.Cruel)
end

function M:IsCruel()
    return self.cruelTime > 0
end

function M:IsDeath()
    return self.deathTime > 0
end

function M:SetState(stateType)
    self.stateType = stateType
    self.animator:SetInteger("State", stateType)
end

function M:GetState()
    return self.stateType
end

function M:SetTrailing(isTrailing)
    if self.isTrailing == isTrailing then
        return
    end

    self.isTrailing = isTrailing
    self.animator:SetBool("Trailing", isTrailing)
end

function M:SetMoveDir(directionType)
    if self.deathTime > 0 then
        return
    end

    local contraDirection = self.pacManModel:GetContraDirection(directionType)

    if self.directionType == contraDirection or self.directionType == directionType then
        self:InnerSetMoveDir(directionType)
        self:SetTrailing(false)
    else
        if directionType ~= EnumDefine.PacManDirectionType.None and not self:IsCanTurn(directionType) then
            return
        end

        self.turningDirectionType = directionType
        local x, y = self:GetNextPos()
        x, y = self.pacManModel:PosToScenePos(x, y)
        self.turningScenePos = Vector3(x, y, 0)
    end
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
    local config = self.pacManModel:GetMapConfig()

    local nextTurnings
    if self.directionType == EnumDefine.PacManDirectionType.None and config.startPointTurning.index == index then
        -- 之前没有移动方向，判断是否为起始点，如果是起始点就从起始点判断是否能转向
        nextTurnings = config.startPointTurning.nextTurnings
    else
        nextTurnings = self.pacManModel:GetNextTurnings(index)
    end

    return nextTurnings and nextTurnings[directionType]
end

-- 移动速度，根据状态读表
function M:GetMoveSpeed()
    local speed

    if self:IsCruel() then
        speed = self.defaultSpeed * self.levelConfig.player_cruel_speed
    else
        speed = self.defaultSpeed * self.levelConfig.player_speed
    end

    if self.turningDirectionType ~= nil then
        -- 冲刺加速
        speed = speed * TurningSpeedFactor
    end
    return speed
end

function M:GetCruelTime()
    return self.isAward and 99999 or self.levelConfig.player_cruel_time
end

function M:OnCache()
    PacManRoleBase.OnCache(self)
    self.turningDirectionType = nil
    self.turningScenePos = nil
end

return M