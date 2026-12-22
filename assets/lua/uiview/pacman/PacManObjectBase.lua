---@class PacManObjectBase
local M = treeclass("PacManObjectBase")

function M:ctor(gameObject, fnOnCache)
    self.gameObject = gameObject
    self.fnOnCache = fnOnCache

    ---@type UnityEngine.RectTransform
    self.transform = gameObject.transform

    ---@type PacManEnemyBinder
    self.elemsBinder = CommonHelper.GetUIElemBinder(gameObject)

    ---@type PacManModel
    self.pacManModel = GameModules.ModelMgr:GetModel(EModelType.PacManModel)

    self.isCache = true
end

function M:SetData(id, parent, x, y)
    self.id = id
    self:SetParent(parent, x, y)
    self.isCache = false
end

function M:SetParent(parent, x, y)
    self.transform:SetParent(parent)
    self:SetPos(x or 1, y or 1)
    self.transform.localScale = Vector3.one
    self.transform.localRotation = Quaternion.identity
end

function M:GetPos()
    local scenePos = self:GetScenePos()
    return self.pacManModel:ScenePosToPos(scenePos.x, scenePos.y)
end

function M:SetPos(x, y)
    x, y = self.pacManModel:PosToScenePos(x, y)
    self:SetScenePos(Vector3(x, y, 0))
end

function M:GetScenePos()
    return self.transform.localPosition
end

function M:SetScenePos(pos)
    self.transform.localPosition = pos
end

function M:Cache()
    if self.isCache then
        return
    end

    self:OnCache()
    if self.fnOnCache then
        self:fnOnCache()
    end
end

function M:OnCache()
    self.isCache = true
end

return M