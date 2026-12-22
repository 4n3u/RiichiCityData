---@class TransformerCardItem
---@field cardBg UnityEngine.UI.Image
---@field cardFlag UnityEngine.UI.Image
---@field selectBg UnityEngine.GameObject
---@field cardWG UnityEngine.UI.Image
---@field biZHongTagImg UnityEngine.UI.Image
---@field biZHongTagObj UnityEngine.GameObject

---@class TransformerCardRenderer
local M = class()

function M:ctor(go, uiResLoaderCmptCache)
    self.itemGo = go
    self.transform = go.transform
    self.uiResLoaderCmptCache = uiResLoaderCmptCache

    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)

    ---@type TransformerCardItem
    self.uiElemsBinder = CommonHelper.GetUIElemBinder(go)
end

function M:UpdateData(cardInfo, isSelected)
    self.cardInfo = cardInfo
    local uiElemsBinder = self.uiElemsBinder

    local type = cardInfo.calcType or cardInfo.type
    local cardId = cardInfo.calcCardId or cardInfo.cardId
    local isChi = cardInfo.calcIsChi or cardInfo.isChi

    if type == 0 then
        self:Visible()
    else
        local flag = self.transformerCardModel:ConvertCardFlag(type, cardId, isChi)

        if GameHelper.IsBaiBan(flag) then
            uiElemsBinder.cardFlag.gameObject:SetActive(false)
        else
            uiElemsBinder.cardFlag.gameObject:SetActive(true)
            local path = EnumDefine.AtlasName.Cards .. "/card_26001"
            uiElemsBinder.cardFlag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(path, GameHelper.GetTexNameByFlag(flag))
        end
        uiElemsBinder.cardBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardMain", "teshumajiang_" .. cardInfo.singleEffect)
        if not FunctionUtil.IsLuaNil(cardInfo.multiEffect) and #cardInfo.multiEffect > 0 then
            uiElemsBinder.biZHongTagObj:SetActive(true);
            uiElemsBinder.biZHongTagImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardMain", self.transformerCardModel:GetBiZhongIcon(cardInfo.multiEffect));
        else
            uiElemsBinder.biZHongTagObj:SetActive(false);
        end
    end

    self:SetSelected(isSelected == true)
end

function M:Visible()
    local uiElemsBinder = self.uiElemsBinder

    uiElemsBinder.biZHongTagObj:SetActive(false);
    uiElemsBinder.cardFlag.gameObject:SetActive(false)
    uiElemsBinder.cardBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardMain", "center_pai_paibei")
end

function M:SetSelected(isSelected)
    self.uiElemsBinder.selectBg:SetActive(isSelected)
end

return M