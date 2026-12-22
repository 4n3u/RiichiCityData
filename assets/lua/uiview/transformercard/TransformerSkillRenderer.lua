---@class TransformerCardMapSkillItem
---@field emptyNode UnityEngine.GameObject
---@field skillNode UnityEngine.GameObject
---@field skillIcon UnityEngine.UI.Image
---@field stateIcon UnityEngine.UI.Image

---@class TransformerSkillRenderer
local M = class()

function M:ctor(go, uiResLoaderCmptCache)
    self.itemGo = go
    self.transform = go.transform
    self.uiResLoaderCmptCache = uiResLoaderCmptCache

    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)

    ---@type TransformerCardMapSkillItem
    self.uiElemsBinder = CommonHelper.GetUIElemBinder(go)
end

function M:UpdateData(skillInfo, roleInfo)
    self.skillInfo = skillInfo
    local hasSkill = skillInfo ~= nil
    local uiElemsBinder = self.uiElemsBinder

    uiElemsBinder.emptyNode:SetActive(not hasSkill)
    uiElemsBinder.skillNode:SetActive(hasSkill)

    if not hasSkill then
        return
    end

    local isInvisible = self.transformerCardModel:HasStatus(skillInfo, EnumDefine.TransformerCardSkillStateType.Invisible)

    local stateIconName = nil
    if self.transformerCardModel:HasStatus(skillInfo, EnumDefine.TransformerCardSkillStateType.Disable) then
        stateIconName = "SkillStateIcon_Disable"
    elseif self.transformerCardModel:HasStatus(skillInfo, EnumDefine.TransformerCardSkillStateType.Invalid) then
        stateIconName = "SkillStateIcon_Invalid"
    elseif self.transformerCardModel:HasStatus(skillInfo, EnumDefine.TransformerCardSkillStateType.Incompatible) then
        stateIconName = "SkillStateIcon_Incompatible"
    end

    uiElemsBinder.stateMask:SetActive(stateIconName ~= nil)
    uiElemsBinder.stateIcon.gameObject:SetActive(stateIconName ~= nil)
    if stateIconName then
        uiElemsBinder.stateIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardSkill", stateIconName)
    end

    uiElemsBinder.proIcon.gameObject:SetActive(not isInvisible)

    if isInvisible then
        uiElemsBinder.skillIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardSkill", "SkillStateIcon_Invisible")
    else
        local iconName = "skill_" .. skillInfo.skillId
        uiElemsBinder.skillIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardSkill", iconName)

        local isPro = self.transformerCardModel:SkillIsPro(skillInfo, roleInfo)
        uiElemsBinder.proIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardSkill", isPro and "skill_on" or "skill_off")
    end
end

return M