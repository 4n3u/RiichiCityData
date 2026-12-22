---@class MjItem
local M = class()

---@class MjItemBinder
---@field mjImg UnityEngine.SpriteRenderer
---@field substitute UnityEngine.GameObject
---@field terminalsOrHonor UnityEngine.GameObject

---@param gameObject UnityEngine.GameObject
---@param fnOnCache function
function M:ctor(gameObject, uiResLoaderCmptCache, fnOnCache)
    self.gameObject = gameObject
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.fnOnCache = fnOnCache

    ---@type UnityEngine.RectTransform
    self.transform = gameObject.transform

    ---@type DropMjItemBinder
    self.elemsBinder = CommonHelper.GetUIElemBinder(gameObject)
end

---@param flagData FlagData
function M:SetData(flagData, parent, localPos)
    self.flagData = flagData
    DropMjGameHelper.SetMjImgSprite(self.elemsBinder.mjImg, flagData.flag, self.uiResLoaderCmptCache)
    self:UpdateSubstitute(flagData.isSubstitute)

    self.transform:SetParent(parent)
    self.transform.localPosition = localPos
    self.transform.localScale = Vector3.one
    self.transform.localRotation = Quaternion.identity
end

function M:UpdateSubstitute(isSubstitute)
    self.flagData.isSubstitute = isSubstitute
    self.elemsBinder.substitute:SetActive(isSubstitute)
    if isSubstitute then
        self:UpdateKyuushuKyuuhaiState(false)
    end
end

function M:UpdateKyuushuKyuuhaiState(isKyuushuKyuuhai)
    if self.flagData.isSubstitute then
        isKyuushuKyuuhai = false
    end

    self.elemsBinder.terminalsOrHonor:SetActive(isKyuushuKyuuhai)
end

function M:Cache()
    self:OnCache()
    if self.fnOnCache then
        self:fnOnCache()
    end
end

function M:OnCache()

end

return M