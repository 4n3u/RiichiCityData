local UIViewBase = require "Modules/UIView/UIViewBase"

---@class ShopBuyGalleryBgView:UIViewBase
local M = class(UIViewBase)

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ShopBuyGalleryBgViewBinder
---@field closeBtn UnityEngine.GameObject
---@field titleTxt UnityEngine.UI.Text
---@field poster UnityEngine.UI.Image
---@field shopName UnityEngine.UI.Text
---@field shopDesc UnityEngine.UI.Text
---@field mask UnityEngine.GameObject
---@field animator UnityEngine.Animator
---@field btnLayout UnityEngine.GameObject
function M:OnBindVariable()
    ---@type ShopBuyGalleryBgViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.buyBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.btnLayout)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask,self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)

    local buyBinder = self.buyBinder
    UITools.AddSelfClickHandle(self,buyBinder.buyBtn,self.OnClickOk)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnShow(shop_data)
    if shop_data == nil then
        self:Close()
        return
    end

    local item_cfg = Configuration.item_config[shop_data.itemID]
    if item_cfg == nil then
        self:Close()
        return
    end
    self.shop_data = shop_data
    local uiElemsBinder = self.uiElemsBinder
    local buyBinder = self.buyBinder
    uiElemsBinder.shopName.text = item_cfg.name
    uiElemsBinder.shopDesc.text = item_cfg.des
    
    local sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ShopNewGallery, "gallery_bg_show_" .. shop_data.itemID)
    uiElemsBinder.poster.sprite = sprite
    
    uiElemsBinder.totalCostNum.text = shop_data.currencyNum
    uiElemsBinder.hasNum.text = self.bagpackModel:GetItemNum(shop_data.currencyID)

    --刷新货币显示
    local spr = UIHelper.LoadCostIcon(shop_data.currencyID, self.uiResLoaderCmptCache)
    buyBinder.icon.sprite = spr
    uiElemsBinder.costIcon1.sprite = spr
    uiElemsBinder.costIcon2.sprite = spr

    if shop_data.isExchangeLimit then
        buyBinder.buyBtn:SetActive(false)
        buyBinder.ownBtn:SetActive(true)
    else
        buyBinder.buyBtn:SetActive(true)
        buyBinder.ownBtn:SetActive(false)
        buyBinder.price.text = shop_data.currencyNum
    end
end

function M:OnClickOk()
    local currencyID = self.shop_data.currencyID
    CommonHelper.GameFlowLog("shop2_goods_outfit_item_exchange",self.shop_data.itemID)
    local currencyNum = self.shop_data.currencyNum
    local hasNum = self.bagpackModel:GetItemNum(currencyID)
    if hasNum >= currencyNum  then
        self.shopModel:buyProduct(self.shop_data.productID, 1,nil)
    else
        CommonHelper.JumpBuyItem(currencyID, function()
            UIHelper.HideView(UIViewDef.GalleryBgPreview)
            self:Close()
        end)
    end
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnBuyProduct(data,req_data)
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.titleTxt.text = i18NStr.EXCHANGE_TITLE
    uiElemsBinder.totalName.text = i18NStr.EXCHANGE_TOTAL
    uiElemsBinder.hasName.text = i18NStr.EXCHANGE_HAS_CONSUME

    local buyBinder = self.buyBinder
    buyBinder.ownTxt.text = i18NStr.SHOP_ALD_HAVE
end

return M
