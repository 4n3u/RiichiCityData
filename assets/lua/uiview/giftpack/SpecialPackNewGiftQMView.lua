local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)

local sample_skin = 1000105
local sample_role = 10001

local prefs_key = "special_giftbag_qingmeiskin"

local greyColor = Color.New(154 / 255,144 / 255, 144 / 255, 1)
local lightColor = Color.New(1, 1, 1, 1)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor()

end

function M:OnInit(viewGo)
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.bagpack_type = nil
    self.items = {}
    self.data = nil
    self.role_id = nil
    self.itemListView1 = SimpleListView.new(self.uiElemsBinder.itemList1, self.uiElemsBinder.item, self.OnInitItem, self.OnUpdateItem, self)
    self.itemListView2 = SimpleListView.new(self.uiElemsBinder.itemList2, self.uiElemsBinder.item, self.OnInitItem, self.OnUpdateItem, self)
    self.itemListView3 = SimpleListView.new(self.uiElemsBinder.itemList3, self.uiElemsBinder.item, self.OnInitItem, self.OnUpdateItem, self)
end

function M:OnInitItem(item_info,data)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.frame.gameObject, self.OnClickItemInfo, item_info)
end

---@param data
function M:OnUpdateItem(item_info, data, data_idx)
    local uiElemsBinder = item_info.elemsBinder
    if data.itemModule == 1 then
        uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SpecialPackNewGiftQM", "qm_headImg")
        uiElemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_light")
        uiElemsBinder.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
        uiElemsBinder.numTxt.text = ""
    else
        local item_cfg = Configuration.item_config[data.itemID]
        uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        uiElemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg.frame)
        if item_cfg.type == EnumDefine.ItemType.Tablecloth then
            uiElemsBinder.icon.transform.localScale = cache_vec3:Set(0.77, 0.77, 0.77)
        else
            uiElemsBinder.icon.transform.localScale = cache_vec3:Set(0.6, 0.6, 0.6)
        end
        uiElemsBinder.numTxt.text = data.num
    end
    uiElemsBinder.locked:SetActive(data.isLocked)
    uiElemsBinder.icon:SetNativeSize()
end

---@param item_info
function M:OnClickItemInfo(go,item_info)
    if item_info.data.itemModule == 1 then
        self:OnCheckSkinBtn()
    else
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = item_info.data.itemID, num = item_info.data.num == nil and 1 or item_info.data.num}, go.transform.position)
    end
end

function M:OnRefresh( ... )
    self.data = self.activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.NewGiftQM)
    self:RefreshBaseInfo()
end

function M:SetPackData(data)
    self.data = data
    self.bagpack_type = data.bagType
    self.role_id = sample_role
end

function M:OnShow()
    
    self:RefreshBaseInfo()
    local red = csharp.CryptoPrefs.GetInt(PrefsKey[prefs_key], 0)
    if red == 0 then
        csharp.CryptoPrefs.SetInt(PrefsKey[prefs_key], 1)
        Event.Brocast(InternalEvt.refresh_local_special_redpoint)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    --UITools.RemoveSelfClickHandle(self,uiElemsBinder.buyBtn)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.checkSkinBtn, self.OnCheckSkinBtn)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.buyButton1, self.OnClickBuyButton,1)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.notButton1, self.OnClickNotButton,1)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.buyButton2, self.OnClickBuyButton,2)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.notButton2, self.OnClickNotButton,2)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.buyButton3, self.OnClickBuyButton,3)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.notButton3, self.OnClickNotButton,3)
    --Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)
    --Event.AddSelfListener(self, NetEvt.cmd_pay_success, self.OnBuyProduct)
    Event.AddSelfListener(self, NetEvt.specialBag, self.OnRefresh)
    if uiElemsBinder.skillPreviewBtn then
        UITools.AddSelfClickHandleSafe(self, uiElemsBinder.skillPreviewBtn, self.OnClickSkillPreviewBtn)
    end
end

function M:OnClickSkillPreviewBtn()
    CommonHelper.ShowSkillPreview(sample_role,sample_skin,0,1)
end

function M:OnCheckSkinBtn()
    UIHelper.ShowView(UIViewDef.RoleSkin,sample_skin, sample_role,0)
end

function M:ShowNotLockTips(giftLevel,isSoldOut)
    if isSoldOut then
        CommonHelper.ShowTips(i18NStr.SOLD_OUT)
        return
    end
    if giftLevel == 2 then
        CommonHelper.ShowTips(i18NStr.NEW_PLAYER_PACK_ERROR_CODE_1)
    else
        CommonHelper.ShowTips(i18NStr.NEW_PLAYER_PACK_ERROR_CODE_2)
    end
end

function M:OnClickBuyButton(go,index)
    self.curSelect = index
    local shopInfo = self.nestedGiftsInfo[self.curSelect]
    if shopInfo == nil then
        return
    end
    if shopInfo.state == 1 then
        --未解锁
        self:ShowNotLockTips(self.curSelect)
    elseif shopInfo.state == 2 then
        --可以购买
        self:OnPayGift(self.curSelect)
    elseif shopInfo.state == 3 then
        --未解锁
        self:ShowNotLockTips(self.curSelect,true)
    end
    if self.curSelect == 1 then
        CommonHelper.GameFlowLog("feature_specialpack3_basic_buy_click",nil,nil,1000105)
    elseif self.curSelect == 2 then
        CommonHelper.GameFlowLog("feature_specialpack3_classic_buy_click",nil,nil,1000105)
    elseif self.curSelect == 3 then
        CommonHelper.GameFlowLog("feature_specialpack3_deluxe_buy_click",nil,nil,1000105)
    end
end

function M:OnPayGift()
    local shopInfo = self.nestedGiftsInfo[self.curSelect].discountGiftBagInfo[1]
    shopInfo.itemID = shopInfo.itemId
    --直接拉起支付
    --CommonHelper.AdjustTrackEvent(EnumDefine.AdjustEventToken.ChargeTryFirstDay)

    if CommonHelper.IsOtherPay() then
        if AppInfo.Channel == ChannelName.steam then
            GameModules.ModelMgr:GetModel(EModelType.Pay):createPaymentOrderByItemData(shopInfo, SteamManager.Instance:GetSteamUserId(), shopInfo.productSKU)
        else
            UIHelper.ShowView(UIViewDef.PcPay, shopInfo)
        end
        return
    else
        GameModules.ModelMgr:GetModel(EModelType.Pay):IAPPay(shopInfo.productSKU,nil,shopInfo)
    end
end

function M:OnClickNotButton(go,index)
    self.curSelect = index
    local shopInfo = self.nestedGiftsInfo[self.curSelect]
    if shopInfo == nil then
        return
    end
    if shopInfo.state == 1 then
        --未解锁
        self:ShowNotLockTips(self.curSelect)
    elseif shopInfo.state == 3 then
        --未解锁
        self:ShowNotLockTips(self.curSelect,true)
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:RefreshBaseInfo()
    if self.bagpack_type == nil or self.data == nil then
        return
    end
    local data = self.data
    local uiElemsBinder = self.uiElemsBinder
    local nestedGifts = data.nestedGifts
    self.nestedGiftsInfo = nestedGifts
    local isDMM = AppInfo.Channel == ChannelName.dmm
    for type,data in pairs(nestedGifts) do
        for i,v in pairs(data.itemList) do
            v.isLocked = data.state == 3
        end
        self["itemListView"..type]:UpdateListData(data.itemList)
        local payModel = GameModules.ModelMgr:GetModel(EModelType.Pay)
        local product = payModel:GetProductWithID(data.discountGiftBagInfo[1].productSKU)
        if product ~= nil and CommonHelper.IsOtherPay() == false then
            uiElemsBinder["currencyText"..type].text = product.metadata.isoCurrencyCode
            uiElemsBinder["level"..type.."PriceText"].text = LuaUtil.NumToStr(product.metadata.localizedPrice)
        else
            local currency, price,orinPrice = payModel:GetCurCurrency(data.discountGiftBagInfo[1].productSKU)
            uiElemsBinder["currencyText"..type].text = currency
            if currency == EnumDefine.PayCurrency.USD then
                uiElemsBinder["level"..type.."PriceText"].text = string.format("%.2f",price)
            else
                uiElemsBinder["level"..type.."PriceText"].text = string.format("%s",math.floor(price))
            end
        end
        if data.state == 1 then
            --未解锁
            uiElemsBinder["buyButton"..type]:SetActive(false)
            uiElemsBinder["notButton"..type]:SetActive(true)
            uiElemsBinder["discountPlate"..type]:SetActive(not isDMM)
            uiElemsBinder["notButtonText"..type].text = i18NStr.NEW_PLAYER_PACK_BUTTON_2
        elseif data.state == 2 then
            --可购买
            uiElemsBinder["buyButton"..type]:SetActive(true)
            uiElemsBinder["notButton"..type]:SetActive(false)
            uiElemsBinder["discountPlate"..type]:SetActive(not isDMM)
        elseif data.state == 3 then
            --卖完了
            uiElemsBinder["buyButton"..type]:SetActive(false)
            uiElemsBinder["notButton"..type]:SetActive(true)
            uiElemsBinder["discountPlate"..type]:SetActive(false)
            uiElemsBinder["notButtonText"..type].text = i18NStr.SOLD_OUT
        end
    end
end

function M:OnClickGoods(go,idx)
    local item = self.items[idx]
    if item == nil then
        return
    end
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = item.itemID, num = 1}, go.transform.position)
end

function M:OnBuyProduct(data,req_data)
    --self.activityModel:specialBag()
    self:OnRefresh()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.roleNameText.text = i18NStr["role_name_" .. sample_role]
    uiElemsBinder.skinNameText.text = i18NStr["skin_name_" .. sample_skin]
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
