local UIViewBase = require "Modules/UIView/UIViewBase"

---@class GalleryBgPreviewView:UIViewBase
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class GalleryBgPreviewViewBinder
---@field closeBtn UnityEngine.GameObject
---@field contentRtf UnityEngine.RectTransform
---@field scrollView UnityEngine.UI.ScrollRect
---@field content UnityEngine.UI.Image
---@field buyBtn UnityEngine.GameObject
---@field ownBtn UnityEngine.GameObject
---@field icon UnityEngine.UI.Image
---@field price UnityEngine.UI.Text
---@field ownTxt UnityEngine.UI.Text
---@field leftBtn UnityEngine.GameObject
---@field rightBtn UnityEngine.GameObject
---@field currencyNode UnityEngine.GameObject

function M:OnBindVariable()
    ---@type GalleryBgPreviewViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.product_info = nil
    self.topcurrencyView = nil
end

function M:OnInitChildView()
    local tmpUIElemsBinder = self.uiElemsBinder
    self.topcurrencyView = self:CreateChildView(nil, UISubViewDef.TopCurrency, tmpUIElemsBinder.currencyNode)
end

function M:OnShow(id, product_info)
    self.topcurrencyView:Show()
    self.product_info = product_info

    local uiElemsBinder = self.uiElemsBinder
    self.uiElemsBinder.bg.gameObject:SetActive(true)
    self.uiElemsBinder.bgImg.gameObject:SetActive(false)
    self.uiElemsBinder.bg.texture = GameModules.ResMgr:LoadTexture("StartUpBg", string.format("gallery_bg_%s", id))
    if product_info then
        uiElemsBinder.ownBtn:SetActive(product_info.isExchangeLimit)
        uiElemsBinder.buyBtn:SetActive(not product_info.isExchangeLimit)
        uiElemsBinder.currencyNode:SetActive(true)
        --价格
        uiElemsBinder.icon.sprite = UIHelper.LoadCostIcon(product_info.currencyID, self.uiResLoaderCmptCache)
        uiElemsBinder.price.text = product_info.currencyNum
    else
        uiElemsBinder.ownBtn:SetActive(false)
        uiElemsBinder.buyBtn:SetActive(false)
        uiElemsBinder.currencyNode:SetActive(false)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.buyBtn, self.OnClickBuy)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickBuy()
    if self.product_info then
        UIHelper.ShowView(UIViewDef.ShopBuyGalleryBg, self.product_info)
    end
end

function M:OnBuyProduct()
    self:Close()
end

function M:UpdateLanguage()
    self.uiElemsBinder.ownTxt.text = i18NStr.SHOP_ALD_HAVE
end

return M
