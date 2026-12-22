local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local btnStateColor = {
    Color.New(10 / 255, 10 / 255, 10 / 255, 1),
    Color.New(191 / 255, 191 / 255, 191 / 255, 1),
}

local btnStateSprites = {
    "center_pop3_yxz_button_image",
    "center_pop3_wxz_button_image",
}

local levelStateColors = {
    Color.New(143 / 255, 169 / 255, 204 / 255, 1),
    Color.New(72 / 255, 23 / 255, 45 / 255, 1),
}

local levelStateSprites = {
    "center_pop3_piyolist_item1_tab",
    "center_pop3_piyolist_item2_tab",
}

local bgStateSprites = {
    "center_pop3_piyolist_item3_di",
    "center_pop3_piyolist_item2_di",
    "center_pop3_piyolist_item1_di",
}

---@field imgStateObj UnityEngine.GameObject
---@field textName UnityEngine.UI.Text
---@field textState UnityEngine.UI.Text
---@field textRewardNum UnityEngine.UI.Text
---@field imgRewardStateObj UnityEngine.GameObject
---@field imgRewardObj UnityEngine.GameObject
---@field imgBg UnityEngine.GameObject
---@class TransformerCardLevelsItem
local levelsItem

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class TransformerCardLevelsViewBinder
---@field normalButton UnityEngine.GameObject
---@field endlessButton UnityEngine.GameObject
---@field levelsItem UnityEngine.GameObject
---@field content UnityEngine.GameObject
function M:OnBindVariable()
    ---@type TransformerCardLevelsViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)
    self.curMode = EnumDefine.TransformerGameMode.Normal
    self.selectMode = EnumDefine.TransformerGameMode.Normal
    self.levelsList = SimpleListView.new(self.uiElemsBinder.content, self.uiElemsBinder.levelsItem, nil, self.OnUpdateLevelItem, self)
    self.normalButtonUIElemsBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.normalButton.gameObject)
    self.endlessButtonUIElemsBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.endlessButton.gameObject)

    self.normalList = {}
    self.endLessList = {}
end

function M:OnShow(closeCallback)
    self.closeCallback = closeCallback
    self.transformerCardModel:transformerUserLayerInfo()
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeButton, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.normalButton, self.OnButtonClick, EnumDefine.TransformerGameMode.Normal)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.endlessButton, self.OnButtonClick, EnumDefine.TransformerGameMode.Endless)

    Event.AddSelfListener(self, NetEvt.transformerUserLayerInfo, self.OnTransformerUserLayerInfo)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.closeCallback ~= nil then
        self.closeCallback()
        self.returnModule = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

function M:OnUpdateLevelItem(itemInfo, data, index)
    ---@type TransformerCardLevelsItem
    local elemsBinder = itemInfo.elemsBinder
    local status = data.status
    elemsBinder.imgStateObj:SetActive(status ~= EnumDefine.TransformerUserLayerRecordStatusType.Lock)
    elemsBinder.imgRewardStateObj:SetActive(status == EnumDefine.TransformerUserLayerRecordStatusType.Finish)
    elemsBinder.textState.text = status == EnumDefine.TransformerUserLayerRecordStatusType.Finish and self.transformerCardModel:GetLanguage("t_menu_btn_node_tip2") or self.transformerCardModel:GetLanguage("t_menu_btn_node_tip3")
    elemsBinder.textState.color = levelStateColors[status == EnumDefine.TransformerUserLayerRecordStatusType.Finish and 1 or 2]
    elemsBinder.imgState.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardShopPop", levelStateSprites[status == EnumDefine.TransformerUserLayerRecordStatusType.Finish and 1 or 2])
    elemsBinder.imgBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardShopPop", bgStateSprites[status + 1])
    elemsBinder.textName.text = self.transformerCardModel:GetLevelName(data.layer, data.nodeId, self.selectMode)
    elemsBinder.textRewardNum.text = data.syncPoint
end

function M:OnButtonClick(go, mode)
    if mode == EnumDefine.TransformerGameMode.Endless and self.curMode ~= EnumDefine.TransformerGameMode.Endless then
        CommonHelper.ShowTips(self.transformerCardModel:GetLanguage("t_menu_btn_node_tip1"))
        return
    end
    self:OnSelectMod(mode)
end

function M:OnSelectMod(mode)
    self.selectMode = mode
    local isNormal = mode == EnumDefine.TransformerGameMode.Normal
    self.normalButtonUIElemsBinder.imgBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardShopPop", btnStateSprites[isNormal and 1 or 2])
    self.normalButtonUIElemsBinder.textName.color = btnStateColor[isNormal and 1 or 2]
    self.endlessButtonUIElemsBinder.imgBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TransformerCardShopPop", btnStateSprites[isNormal and 2 or 1])
    self.endlessButtonUIElemsBinder.textName.color = btnStateColor[isNormal and 2 or 1]
    self.levelsList:UpdateListData(isNormal and self.normalList or self.endLessList)
end

function M:OnClickClose()
    self:Close()
end

function M:OnTransformerUserLayerInfo(data)
    self.normalList = data.normal
    self.endLessList = data.endLess
    local lastLayer = self.endLessList[#self.endLessList]
    self.curMode = self.transformerCardModel:GetCurMod()
    self:OnSelectMod(self.curMode)
    self.normalButtonUIElemsBinder.finishStateObj:SetActive(self.curMode == EnumDefine.TransformerGameMode.Endless)
    self.endlessButtonUIElemsBinder.lockStateObj:SetActive(self.curMode == EnumDefine.TransformerGameMode.Normal)
    self.endlessButtonUIElemsBinder.finishStateObj:SetActive(lastLayer ~= nil and lastLayer.status == EnumDefine.TransformerUserLayerRecordStatusType.Finish)
end

return M
