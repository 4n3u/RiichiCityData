local PacManObjectBase = require "UIView/PacMan/PacManObjectBase"

local MoveDirectionVector = {
    [EnumDefine.PacManDirectionType.Up] = Vector3(0, 1, 0),
    [EnumDefine.PacManDirectionType.Down] = Vector3(0, -1, 0),
    [EnumDefine.PacManDirectionType.Left] = Vector3(-1, 0, 0),
    [EnumDefine.PacManDirectionType.Right] = Vector3(1, 0, 0),
}

local SceneThreshold = 0.0001

---@class PacManRoleBase
local M = treeclass("PacManRoleBase", PacManObjectBase)

function M:ctor(gameObject, fnOnCache)
    PacManObjectBase.ctor(self, gameObject, fnOnCache)
    self.elemsBinder = CommonHelper.GetUIElemBinder(gameObject)
    self.defaultSpeed = Configuration.pac_man_const_config.DefaultMoveSpeed.float_value
end

function M:SetData(id, parent, x, y, level)
    PacManObjectBase.SetData(self, id, parent, x, y)
    self.level = level

    self.levelConfig = self.pacManModel:GetLevelConfigByLevel(level)
end

function M:GetPos(scenePosOffset)
    local scenePos = self:GetScenePos()
    if scenePosOffset then
        scenePos = scenePos + scenePosOffset
    end
    return self.pacManModel:ScenePosToPos(scenePos.x, scenePos.y)
end

function M:GetNextPos(directionType)
    if not directionType then
        directionType = self.directionType
    end

    local offset
    if directionType ~= EnumDefine.PacManDirectionType.None then
        offset = self:GetMoveDirectionVector(directionType) * self.pacManModel.HalfCellSize
    end
    return self:GetPos(offset)
end

function M:GetNextScenePos(directionType)
    if not directionType then
        directionType = self.directionType
    end

    local scenePos = self:GetScenePos()
    if directionType ~= EnumDefine.PacManDirectionType.None then
        scenePos = scenePos + self:GetMoveDirectionVector(directionType) * self.pacManModel.HalfCellSize
    end

    return scenePos
end

function M:SetDebug(isDebug)
    self.isDebug = isDebug
end

function M:SetScenePos(pos, ignoreCheck)
    -- 边缘传送
    if pos.x < -self.pacManModel.HalfSceneWidth then
        pos.x = pos.x + self.pacManModel.SceneWidth
    elseif pos.x > self.pacManModel.HalfSceneWidth then
        pos.x = pos.x - self.pacManModel.SceneWidth
    end

    if pos.y < -self.pacManModel.HalfSceneHeight then
        pos.y = pos.y + self.pacManModel.SceneHeight
    elseif pos.y > self.pacManModel.HalfSceneHeight then
        pos.y = pos.y - self.pacManModel.SceneHeight
    end

    self.transform.localPosition = pos

    --if self.isDebug then
    --    local x, y = self.pacManModel:ScenePosToPos(pos.x, pos.y)
    --    local scenePosX, scenePosY = self.pacManModel:PosToScenePos(x, y)
    --
    --    if ignoreCheck or Mathf.Abs(pos.x - scenePosX) < SceneThreshold or Mathf.Abs(pos.y - scenePosY) < SceneThreshold then
    --        self.transform.localPosition = pos
    --    else
    --        logError(string.format("期望位置:(x:%s, y:%s), 检测格子:(x:%s, y:%s), 检测位置:(x:%s, y:%s)\n%s", pos.x, pos.y, x, y , scenePosX, scenePosY, debug.traceback()))
    --    end
    --else
    --    self.transform.localPosition = pos
    --end
end

function M:IsOnMove(directionType)
    if not directionType then
        directionType = self.directionType
    end

    return directionType ~= EnumDefine.PacManDirectionType.None
end

function M:IsCanMove(directionType)
    if not directionType then
        directionType = self.directionType
    end

    if not self:IsOnMove(directionType) then
        return false
    end

    local x, y = self:GetNextPos(directionType)
    return self.pacManModel:IsCanMove(x, y, true)
end

function M:SetMoveDir(directionType)
    self.directionType = directionType

    local vector = self:GetMoveDirectionVector(directionType)

    self.elemsBinder.animator:SetFloat("X", vector.x)
    self.elemsBinder.animator:SetFloat("Y", vector.y)
    self.moveDir = Vector3(vector.x, vector.y, 0)
end

function M:GetMoveDirectionVector(directionType)
    return MoveDirectionVector[directionType] or Vector3.zero
end

function M:OnCache()
    self.isCache = true
    self.directionType = nil
end

return M