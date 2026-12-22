---@class PlayerHeadBinder
---@field avatarImg UnityEngine.UI.Image
---@field frameRTran UnityEngine.RectTransform

---@class PlayerHead
local M = class()

function M:ctor(go, uiResLoaderCmptCache)
    self.itemGo = go
    self.transform = go.transform
    self.uiResLoaderCmptCache = uiResLoaderCmptCache

    ---@type PlayerHeadBinder
    self.uiElemsBinder = CommonHelper.GetUIElemBinder(go)
end

function M:SetDataByUserBaseData(userBaseData)
    local profileFrameId = userBaseData.profileFrameId or userBaseData.profileFrameID or userBaseData.frameId
    local roleId = userBaseData.roleId or userBaseData.roleID
    local skinID = userBaseData.skinId or userBaseData.skinID
    local headID = userBaseData.headId or userBaseData.headID
    local model = userBaseData.model
    self:SetData(profileFrameId, roleId, skinID, model, headID)
end

function M:SetData(frameID, roleID, skinID, model, headID)
    CommonHelper.SetAvatarFrame(frameID, self.uiElemsBinder.frameRTran)
    self.uiElemsBinder.avatarImg.sprite = UIHelper.LoadCustomHead(headID, roleID, skinID, model, self.uiResLoaderCmptCache)
end

return M