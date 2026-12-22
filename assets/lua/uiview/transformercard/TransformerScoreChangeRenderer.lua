--- @class TransformerScoreChangeRenderer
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

function M:UpdateData(valueStr, isAddOrSub)
    local uiElemsBinder = self.uiElemsBinder

    local value = tonumber(valueStr) or 0
    local symbol
    local bgName
    if isAddOrSub then
        if value >= 0 then
            symbol = "+"
            bgName = "jiesuan_jia"
        else
            symbol = "-"
            bgName = "jiesuan_jian"
        end
    else
        symbol = "x"
        if value >= 1 then
            bgName = "jiesuan_cheng"
        else
            bgName = "jiesuan_chu"
        end
    end
    uiElemsBinder.scoreText.text = symbol .. valueStr
    uiElemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardMain", bgName)
    uiElemsBinder.animator:Play("Common_Ball", 0, 0)
    uiElemsBinder.animator:Update(0)
end

function M:SetActive(isActive)
    self.itemGo:SetActive(isActive)
end

return M