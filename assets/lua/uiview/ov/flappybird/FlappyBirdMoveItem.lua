local M = class()

function M:ctor(gameObject, itemType, fnOnCache)
    self.fnOnCache = fnOnCache

    self.gameObject = gameObject
    self.transform = gameObject.transform
    self.itemType = itemType
    self.isCache = true
end

function M:SetPos(pos)
    self.isCache = false
    self.transform.localPosition = pos
end

function M:OnUpdate(dt, moveSpeed)
    if self.isCache then
        return
    end

    local pos = self.transform.localPosition
    pos.x = pos.x - moveSpeed * dt
    self.transform.localPosition = pos
end

function M:IsNeedCache()
    return self.transform.localPosition.x < -15
end

function M:Cache()
    self.isCache = true

    if self.fnOnCache then
        self.fnOnCache(self)
    end
end

return M