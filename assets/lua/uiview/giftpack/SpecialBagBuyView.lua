--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2023/03/02 18:45:13
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIToggleComp =  require "UIView.Common.UIToggleComp"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)

local role_skin=Configuration.role_skin_config

---物品名字去掉前缀
local get_goods_short_name= function(origin_name,split_char)
    if origin_name == nil  then
        return 
    end
    local names = string.split(origin_name, split_char)
    if #names > 1 then
        local res = names[2]
        for i = 3,#names do
            res = res..split_char..names[i]
        end
      return  FormatUtil.Trim(res) 
    end
    return names[1]
end


function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.shop_list_view = SimpleListView.new(uiElemsBinder.content,uiElemsBinder.shopItem, self.OnInitShopItem, self.OnUpdateShopItem, self)
    self.role_id = nil
    self.bg_id = nil
    self.passRwardFlag = nil
    self.use_discount_coupon = false --是否使用折扣劵
    self.can_use_discount = false
end

function M:get_has_that_item(product_info,id)
    for _,v in pairs(product_info.hasItemList or {}) do
        if v.itemID == id then
            return true
        end
    end
    return false
end

function M:OnShow(shop_data,role_id,bg_id, noShowOwn,notSort,passRwardFlag)
    self.shop_data = shop_data
    self.role_id = role_id
    self.bg_id = bg_id
    self.passRwardFlag = passRwardFlag
    local product_info = shop_data.discountGiftBagInfo[1]
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.costIcon.sprite = UIHelper.LoadCostIcon(product_info.currencyID, self.uiResLoaderCmptCache)
    uiElemsBinder.costIcon2.sprite = UIHelper.LoadCostIcon(product_info.currencyID, self.uiResLoaderCmptCache)
    uiElemsBinder.priceTxt.text = product_info.fullCurrencyNum
    uiElemsBinder.priceTxt2.text = product_info.realCurrencyNum
    uiElemsBinder.line:SetActive(true)
    self.can_use_discount = product_info.hasDiscount
    --拥有
    uiElemsBinder.ownBgObj:SetActive(not noShowOwn)
    if not noShowOwn then
        local hasNum = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(product_info.currencyID)
        uiElemsBinder.ownTxt2.text = hasNum .. ")"
        uiElemsBinder.ownIconImg.sprite = UIHelper.LoadCostIcon(product_info.currencyID, self.uiResLoaderCmptCache)        
    end
    local newItemList = {}
    for i,v in pairs(shop_data.itemList) do
        if v.num and v.num > 0 then
            table.insert(newItemList,v)
        end
    end
    --排序，皮肤 > 桌布 > 牌背的顺序。
    local datas = self:SortShopData(newItemList,notSort)
    self.shop_list_view:UpdateListData(datas)
    if self.bg_id then
        CommonHelper.GameFlowLog("feature_BGMpack_popup_display",nil,nil,self.bg_id)
    else
        CommonHelper.GameFlowLog("feature_specialpack2_popup_display",nil,nil,self.role_id)
    end
    --造型礼包折扣劵 （90天）
    self:CheckCouponDisplay(product_info.realCurrencyNum)
    if #datas>=5 then
        self.shop_list_view:ScrollTo(1)
    end
end

function M:GetSkinGiftDiffItem()
    local skinGiftTicketIds = {EnumDefine.ItemID.SkinGiftBagCoupon,EnumDefine.ItemID.SkinGiftBagCoupon2}
    local aimItem
    local expiredAt = -1
    local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    for i,itemId in pairs(skinGiftTicketIds) do
        local item = bagpackModel:GetItem(itemId)
        if item and item.num > 0 and (item.expiredAt < expiredAt or expiredAt == -1) then
            aimItem = item
            expiredAt = item.expiredAt
        end
    end
    return aimItem
end

function M:CheckCouponDisplay(realCurrencyNum)
    --是否有劵
    local uiElemsBinder = self.uiElemsBinder
    local item = self:GetSkinGiftDiffItem()
    local has_coupon = false
    --某些礼包才能使用
    if self.can_use_discount and item and item.num > 0 then
      --且没有过期
        if item.expiredAt > 0 then 
            if  CommonHelper.GetCurrSrvTime() < item.expiredAt then
                has_coupon = true
            else
                has_coupon = false
            end
        else
            has_coupon = true
        end 
    end
    uiElemsBinder.useCardToggle:SetActive(has_coupon)
    --local free_str = string.format("<color=#FF9E4A>%s</color>",math.floor(realCurrencyNum * 0.2))
    --local price_str = string.format("<color=#FF9E4A>%s</color>",math.floor(realCurrencyNum * 0.8))
    local price_str = math.floor(realCurrencyNum * 0.8)
    uiElemsBinder.useText.text = has_coupon and string.format(i18NStr.SPECIAL_PACK_COUPON_20,price_str) or ""
    return has_coupon
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.okbtn,self.OnClickOk)
    UIToggleComp.new(uiElemsBinder.useCardToggle, false, nil, function(is_select,idx)
        self.use_discount_coupon = is_select
    end,self)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)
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

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:SortShopData(datas,notSort)
    if notSort then
        return datas
    end
    if datas == nil then
        return
    end
    table.sort(datas,function(a,b)
        local skin_a = a.itemModule == 1 
        local skin_b = b.itemModule == 1
        if skin_a and skin_b then

            return a.itemID > b.itemID
        elseif skin_a and skin_b == false then
            return true
        elseif skin_a == false and skin_b == true then
            return false
        else
            return a.itemID > b.itemID
        end
    end)
    return datas
end

function M:OnInitShopItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self,elemsBinder.goods,self.OnClickShopGoodsItem,item_info)
end

function M:OnUpdateShopItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local itemId = data.itemID 
    if data.itemModule == 1 then --皮肤
        elemsBinder.skin.gameObject:SetActive(true)
        elemsBinder.goods:SetActive(false)
        elemsBinder.skin.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ShopSkins, "shop_skin_" ..itemId)
        local skin_name = CommonHelper.GetRealSkinName(itemId)
        elemsBinder.shopName.text = skin_name
        local skinCfg=role_skin[itemId]
        if skinCfg and skinCfg.skin_level and skinCfg.skin_level > 0 then
            elemsBinder.spFlag:SetActive(true)
        else
            elemsBinder.spFlag:SetActive(false)
        end
    else
        elemsBinder.spFlag:SetActive(false)
        elemsBinder.skin.gameObject:SetActive(false)
        elemsBinder.goods:SetActive(true)
       
        local item_cfg = Configuration.item_config[itemId]
        if item_cfg then

            local split_char = LocalizationUtil.GetLanguage() == LanguageType.English and "-" or "・"
            local short_name = item_cfg.name
            if CommonHelper.IsEquip(item_cfg.type) then
              short_name = get_goods_short_name(item_cfg.name,split_char)
            end
            elemsBinder.shopName.text = short_name
            if item_cfg.type == EnumDefine.ItemType.AvatarFrame then
                elemsBinder.avatarFrame:SetActive(true)
                elemsBinder.icon.gameObject:SetActive(false)
                elemsBinder.frame.gameObject:SetActive(false)
                CommonHelper.SetAvatarFrame(itemId,elemsBinder.avatarFrame.transform)
            else
                elemsBinder.avatarFrame:SetActive(false)
                elemsBinder.icon.gameObject:SetActive(true)
                if item_cfg.type == EnumDefine.ItemType.PersonalHead then
                    elemsBinder.icon.sprite = UIHelper.LoadCustomHead(itemId,nil,nil,nil,self.uiResLoaderCmptCache)
                else
                    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                end
                elemsBinder.icon:SetNativeSize()
                local item_type = item_cfg.type
                if item_type == EnumDefine.ItemType.Tablecloth then
                    elemsBinder.frame.gameObject:SetActive(true)
                elseif item_type == EnumDefine.ItemType.SpecialEffect then
                    elemsBinder.frame.gameObject:SetActive(true)
                elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
                    elemsBinder.frame.gameObject:SetActive(true)
                else
                    elemsBinder.frame.gameObject:SetActive(false)
                end
                if item_type == EnumDefine.ItemType.TableEdge then
                    elemsBinder.icon.transform.localScale = cache_vec3:Set(0.8,0.8,0.8)
                else
                    elemsBinder.icon.transform.localScale = cache_vec3:Set(1,1,1)
                end

            end
        end
    end
    local product_info = self.shop_data.discountGiftBagInfo[1]
    local is_own = self:get_has_that_item(product_info,data.itemID)
    elemsBinder.ownBg:SetActive(is_own)
    elemsBinder.normalBg:SetActive(not is_own)

    elemsBinder.ownTxt.text = i18NStr.SHOP_ALD_HAVE
    elemsBinder.notHave.text = i18NStr.SPECIAL_PACK_ITEM_OWNED_NOT
    --策划要求强制写死
    if data.itemID == EnumDefine.ItemID.SpSkinUpgrade then
        local itemNum = self.bagpackModel:GetItemNum(EnumDefine.ItemID.SpSkinUpgrade)
        local itemDesc = i18NStr.EXCHANGE_HAS_CONSUME .. itemNum
        elemsBinder.notHave.text = itemDesc
        elemsBinder.ownTxt.text = itemDesc
    end
end

function M:OnClickShopGoodsItem(go,item_info)
    --弹出购买弹窗
    local data = item_info.data
    if data then
        local id = data.itemID
        local num = 1
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
    end
end

function M:OnClickOk()
    local itemList = self.shop_data.itemList
    for _,v in pairs(itemList or {}) do
        if v.itemID == 10509 and v.num > 0 then
            CommonHelper.ShowConfirm(i18NStr.SP_Upgrade_Featured_Text_3, function()
                self:SureToBuy()
            end)
            return
        end
    end
    self:SureToBuy()
end

function M:SureToBuy()
    if self.role_id == nil or self.role_id == 0 then
        self:Buy()
        return
    end
    local product_info = self.shop_data.discountGiftBagInfo[1]
    local is_own = self:get_has_that_item(product_info,self.role_id)
    if is_own then
        self:Buy()
    else
        CommonHelper.BuySkinCheck(self.role_id, self.Buy, self)
    end
end

function M:Buy()
    local product_info = self.shop_data.discountGiftBagInfo[1]
   local currencyID = product_info.currencyID
   if self.bg_id then
      CommonHelper.GameFlowLog("feature_BGMpack_buy_click",nil,nil,self.bg_id)
   else
      CommonHelper.GameFlowLog("feature_specialpack2_buy_click",nil,nil,self.role_id)
   end
   --判断货币是否足够
   local currencyNum = product_info.realCurrencyNum
   local hasNum = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(currencyID)

   local coupon = nil
   if self.use_discount_coupon then
        if self:CheckCouponDisplay(product_info.realCurrencyNum) then
            local item = self:GetSkinGiftDiffItem()
            coupon = item and item.itemID
            currencyNum = math.floor(currencyNum * 0.8)
        else
            CommonHelper.ShowTips(i18NStr.SPECIAL_PACK_COUPON_EXPIRED)
            self.use_discount_coupon = false
            return 
        end
   end

   if hasNum >= currencyNum then
      self.shopModel:buyProduct(product_info.productID, 1,coupon,true)
   else
    if self.bg_id then
        CommonHelper.GameFlowLog("feature_BGMpack_buy_fail_display",nil,nil,self.bg_id)
    else
        CommonHelper.GameFlowLog("feature_specialpack2_buy_fail_display",nil,nil,self.role_id)
    end
   
      CommonHelper.JumpBuyItem(currencyID, function()
        if self.bg_id then
            CommonHelper.GameFlowLog("feature_BGMpack_buy_fail_go_click",nil,nil,self.bg_id)
        else
            CommonHelper.GameFlowLog("feature_specialpack2_buy_fail_go_click",nil,nil,self.role_id)
        end
        if currencyID == EnumDefine.ItemID.FangCoupon or currencyID == EnumDefine.ItemID.OwlCoin or currencyID == EnumDefine.ItemID.OutfitTokens then
            --跳转到商城直接关闭当前界面
            self:Close()
        end
    end)
   end
end

function M:OnBuyProduct(data,req_data)
    --展示
    local product_info = self.shop_data.discountGiftBagInfo[1]
    local show_goods = {}
    local buySkin = false;
    for k,v in pairs(self.shop_data.itemList or {}) do
        if self.passRwardFlag and v.itemModule ~= 1 then  --如果是通行证而且不是皮肤，那么直接强制塞进去
            local item = {itemID = v.itemID,num = v.num,category = 0}
            table.insert(show_goods,item)
        else
            if not self:get_has_that_item(product_info,v.itemID) then
                if v.itemModule == 1 then
                    local skinNum= v.num
                    if v.num <= 0 then
                        skinNum = 1
                    end
                    local item = {itemID = v.itemID,num = skinNum,category = EnumDefine.Category.Skin}
                    table.insert(show_goods,item)
                    buySkin = true;
                else
                    local item = {itemID = v.itemID,num = v.num,category = 0}
                    if v.itemID ~= 10509 then
                        table.insert(show_goods,item)
                    end
                end
            end
        end
    end
    if #show_goods > 0 then
        CommonHelper.ShowReward(show_goods)
    end
    if self.bg_id == 1002108 then
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        playerModel:getRoleInfo(10021)
    end
    self:Close()
    if buySkin then
        CommonHelper.AdjustTrackEvent(EnumDefine.AdjustEventToken.firstBuy_skin)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.titleTxt.text = i18NStr.EXCHANGE_TITLE
    uiElemsBinder.okTxt.text = i18NStr.EXCHANGE_BTN_OK
    uiElemsBinder.priceName.text = i18NStr.EXCHANGE_PRICE  
    uiElemsBinder.shopDesc.text = i18NStr.WHITELOVER_SPECIALPACK_ITEM_DISPLAY
    uiElemsBinder.ownTxt.text = "(" .. i18NStr.EXCHANGE_HAS_NAME

    --[[local shop_ele = CommonHelper.GetUIElemBinder(uiElemsBinder.shopItem)
    shop_ele.ownTxt.text = i18NStr.SHOP_ALD_HAVE
    shop_ele.notHave.text = i18NStr.SPECIAL_PACK_ITEM_OWNED_NOT]]
end

return M
