--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/11/30 16:29:23
    Comment: 商品列表
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

function M:OnShow(datas, is_show_leave, title, name_key)
    --self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.btnLeave.gameObject:SetActive(is_show_leave)
    uiElemsBinder.title.sprite = LocalizationUtil.GetLanSprite(title, EnumDefine.AtlasName.ActivityChristmas, self.uiResLoaderCmptCache)
    uiElemsBinder.title:SetNativeSize()
    uiElemsBinder.nameTxt1.text = i18NStr[name_key]
    self.is_lock = nil
    self:UpdateBuyList(datas)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.btnLeave, self.OnClickLeave)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.is_lock = nil
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickLeave()
    if self.on_leave ~= nil then
        self.on_leave()
    end
    self:Close()
end

function M:OnClickItem(go, product_info)
    if product_info.leftNum == 0 then
        CommonHelper.ShowTips(i18NStr.AC_CHRISTMAS_SHOP_SOLD_OUT)
        return
    end
    if self.is_lock then
        CommonHelper.ShowTips(i18NStr.AC_CHRISTMAS_SHOP_FORBID_BUY)
        return
    end
    UIHelper.ShowView(UIViewDef.ActivityShopBuy,product_info,function(num,item_id)
        if self.is_lock then
            CommonHelper.ShowTips(i18NStr.AC_CHRISTMAS_SHOP_FORBID_BUY)
            return
        end
        if product_info.leftNum == 0 then
            CommonHelper.ShowTips(i18NStr.AC_CHRISTMAS_SHOP_SOLD_OUT)
            return
        end
        local itemId = product_info.payment.itemId
        local cost_num = product_info.payment.count
        local num = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(itemId)
        if num < cost_num then
            if itemId == EnumDefine.ItemID.FukaseCoin then
                CommonHelper.ShowTips(i18NStr.AC_CHRISTMAS_SHOP_FUKASE_LIMIT)
                return
            end
            CommonHelper.JumpBuyItem(itemId, function()
                
            end)
            return
        end
        UIHelper.HideView(UIViewDef.ActivityShopBuy)
        if self.on_buy_click ~= nil then
            self.on_buy_click(product_info)
        end
    end, true)
   
end

function M:OnClickIcon(go, product_info)
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = product_info.product.itemId, num = product_info.product.count}, go.transform.position)
end

function M:OnClickCostIcon(go, product_info)
    self:OnClickItem(nil, product_info)
end

--[[
    0 require int   id;      // 商品id
    1 require Award product; // 商品内容
    2 require Award payment; // 支付物品
    3 require int   leftNum; // 剩余可购买数量
]]
function M:UpdateBuyList(data, is_lock)
    self.is_lock = is_lock
    local uiElemsBinder = self.uiElemsBinder
    for i, product_info in ipairs(data) do
        local itemGo = UIHelper.GetChildObj(uiElemsBinder.content, uiElemsBinder.shopItem, i)
        local binder = CommonHelper.GetUIElemBinder(itemGo)
        LocalizationUtil.UpdateUILanguage(binder, self.uiResLoaderCmptCache)
        UITools.RemoveSelfClickHandle(self, itemGo)
        UITools.AddSelfClickHandle(self, itemGo, self.OnClickItem, product_info)
        UITools.RemoveSelfClickHandle(self, binder.icon.gameObject)
        UITools.AddSelfClickHandle(self, binder.icon.gameObject, self.OnClickIcon, product_info)
        UITools.RemoveSelfClickHandle(self, binder.costIcon.gameObject)
        UITools.AddSelfClickHandle(self, binder.costIcon.gameObject, self.OnClickCostIcon, product_info)
        local itemID = product_info.product.itemId
        local cfg_item = Configuration.item_config[itemID]
        local item_type = cfg_item.type
        binder.frame:SetActive(false)
        if cfg_item == nil then
            logError("cfg_item is nil %s", itemID)
        else
            binder.nameTxt.text = i18NStr["item_name_" .. itemID]
            binder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(cfg_item.icon)
            if product_info.leftNum <= 0 then
                binder.leftNum.text = i18NStr.AC_CHRISTMAS_SHOP_SOLD_OUT
            else
                binder.leftNum.text = string.format(i18NStr.AC_CHRISTMAS_SHOP_LEFT, product_info.leftNum)
            end
            binder.icon:SetNativeSize()
        end
        if item_type == EnumDefine.ItemType.Tablecloth or item_type == EnumDefine.ItemType.SpecialEffect or item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
            binder.frame:SetActive(true)
            binder.icon.transform.localScale = cache_vec3:Set(1, 1, 1)
        elseif item_type == EnumDefine.ItemType.AvatarFrame then
            binder.icon.transform.localScale = cache_vec3:Set(0.8, 0.8, 0.8)
        else
            binder.icon.transform.localScale = cache_vec3:Set(0.9, 0.9, 0.9)
        end

        local cost_cfg_item = Configuration.item_config[product_info.payment.itemId]
        binder.costIcon.sprite = self.uiResLoaderCmptCache:LoadItem(cost_cfg_item.icon)
        binder.costNum.text = product_info.payment.count
        binder.mask:SetActive(product_info.leftNum <= 0)
    end
    UIHelper.HideLeftObj(uiElemsBinder.content, #data)
end

function M:UpdateLimitName(str)
    self.uiElemsBinder.nameTxt1.text = str 
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
    uiElemsBinder.btnLeaveTxt.text = i18NStr.AC_CHRISTMAS_SHOP_LEAVE
    --uiElemsBinder.nameTxt1.text = i18NStr.AC_CHRISTMAS_SHOP_TAG
end

return M
