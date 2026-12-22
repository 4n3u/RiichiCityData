--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/12/23 10:28:38
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.anniversaryModel = GameModules.ModelMgr:GetModel(EModelType.AnniversaryModel)
    local uiElemsBinder = self.uiElemsBinder
    self.shop_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.shopItem, self.OnInitShopItem, self.OnUpdateShopItem, self)
    self.activity_id = nil
end

function M:OnShow(activity_data)
    self.activity_id = activity_data.activityId
    self.anniversaryModel:anniversaryStore(self.activity_id)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.anniversaryStore, self.OnAnniversaryStore)
    Event.AddSelfListener(self, NetEvt.anniversaryProductBuy, self.OnAnniversaryProductBuy)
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
    self:Close()
end

function M:OnInitShopItem(item_info)


    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.shopItem, self.OnClickShopItem, item_info)
    UITools.AddSelfClickHandle(self,elemsBinder.goodsItem,self.OnClickGoodsItem,item_info)
end

function M:OnUpdateShopItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.priceTxt.text = i18NStr.EXCHANGE_PRICE
    local payment = data.payment
    local product = data.product
    local itemId = product.itemId
    elemsBinder.price.text = payment.count
    elemsBinder.mask:SetActive(data.leftNum == 0)
    elemsBinder.name.text = i18NStr["item_name_"..itemId]
    LocalizationUtil.UpdateUILanguage(elemsBinder)
    if data.leftNum == 0 then
        elemsBinder.limit.text = i18NStr.SOLD_OUT
    else
        local less = data.leftNum < 0 and "∞" or data.leftNum
        elemsBinder.limit.text = string.format(i18NStr.AC_CHRISTMAS_SHOP_LEFT,less)
    end   
    local item_cfg = Configuration.item_config[itemId]
    local ele = CommonHelper.GetUIElemBinder(elemsBinder.goodsItem)
    if ele and item_cfg  then
        if item_cfg.type == EnumDefine.ItemType.AvatarFrame then
            ele.avatar:SetActive(true)
            ele.icon.gameObject:SetActive(false)
            ele.frame.gameObject:SetActive(false)
            CommonHelper.SetAvatarFrame(itemId,ele.avatar.transform)
        else
            ele.avatar:SetActive(false)
            ele.icon.gameObject:SetActive(true)
            ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            ele.icon:SetNativeSize()
            local item_type = item_cfg.type
            if item_type == EnumDefine.ItemType.Tablecloth then
                ele.frame.gameObject:SetActive(true)
                ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
            elseif item_type == EnumDefine.ItemType.SpecialEffect then
                ele.frame.gameObject:SetActive(true)
                ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
            elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
                ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
                ele.frame.gameObject:SetActive(true)
            else
                ele.frame.gameObject:SetActive(false)
                ele.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
            end
        end
    end
end

function M:OnClickShopItem(go,item_info)
     --弹出购买弹窗
     local data = item_info.data
     if data then
         if data.leftNum == 0 then
             CommonHelper.ShowTips(i18NStr.SOLD_OUT)
         else
             UIHelper.ShowView(UIViewDef.ActivityShopBuy,data,function(num,item_id)
                 self.anniversaryModel:anniversaryProductBuy(self.activity_id,data.id,num)
             end)
         end
     end
end

function M:OnClickGoodsItem(go,item_info)

    local data = item_info.data
    if data then
        local id = data.product.itemId
        local num = 1
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
    end
end

function M:OnAnniversaryStore(data,req_data)
    local shop_data = self.anniversaryModel:GetShopData()
    if shop_data == nil then
        return
    end
    log("the shop data is %s",TableUtil.ToString(shop_data))
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.currencyNum.text = shop_data.ActivityItemNum
    if shop_data.products then
        self:SortShopData(shop_data.products)
        self.shop_list_view:UpdateListData(shop_data.products)
    end
end

function M:OnAnniversaryProductBuy(data,req_data)

    if UIHelper.IsViewShow(UIViewDef.ActivityShopBuy) then
        UIHelper.HideView(UIViewDef.ActivityShopBuy)
    end
    local item_id = nil
    local count = 1
    local shop_data = self.anniversaryModel:GetShopData()
    if shop_data and shop_data.products then
        for k,v in pairs(shop_data.products or {}) do
            if v and v.id == req_data.id then
                item_id = v.product.itemId
                count = v.product.count
                break
            end
        end
        if item_id then
            local awards = {}
            awards[1] = {itemID = item_id, num = count * req_data.num, category = 0}
            CommonHelper.ShowReward(awards)
            self.anniversaryModel:anniversaryStore(self.activity_id)
            self.anniversaryModel:anniversaryMainPage(self.activity_id) 
        end
    end
end

function M:SortShopData(shop_list)

    if shop_list == nil then
        return 
    end
    table.sort(shop_list,function(a,b)
        local less_a = a.leftNum
        local less_b = b.leftNum
        local price_a = a.payment.count
        local price_b = b.payment.count
        if less_a == 0 and less_b ~= 0 then
            return false
        elseif less_a == 0 and less_b == 0 then
            if price_a > price_b then
                return true
            elseif price_a < price_b then
                return false
            else
                return a.product.itemId > b.product.itemId
            end
        elseif less_a ~= 0 and less_b == 0 then
            return true
        elseif less_a ~= 0 and less_b ~= 0 then
            if price_a > price_b then
                return true
            elseif price_a < price_b then
                return false
            else
                return a.product.itemId > b.product.itemId
            end
        end
    end)
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.ACT_ANN_TAB_SHOP

    local shop_ele = CommonHelper.GetUIElemBinder(uiElemsBinder.shopItem)
    LocalizationUtil.UpdateUILanguage(shop_ele)
end

return M
