--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/3/2 14:22:52
    Comment:
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local prefs_key = "special_giftbag_speedfast"

local get_time_desc = function(timestamp)
    return os.date("%m.%d %H:%M", timestamp)
end

local get_time_desc2 = function(timestamp)
    return os.date("%m.%d", timestamp)
end

local greyColor = Color.New(154 / 255,144 / 255, 144 / 255, 1)
local lightColor = Color.New(1, 1, 1, 1)

local roleIdMap = {
    [1000403] = 10004,
    [1000503] = 10005,
    [1002102] = 10021,
}

function M:ctor()

end

function M:OnInit(viewGo)
    self.bagpack_type = nil
    self.items = {}
    self.data = nil
    self.role_id = nil
    self.detailDataMap = {}
    self.curDetailSkinId = nil
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.viewsBinders = {}
    self.viewsBinders[1002102] = CommonHelper.GetUIElemBinder(self.uiElemsBinder.packViewList[1])
    self.viewsBinders[1000403] = CommonHelper.GetUIElemBinder(self.uiElemsBinder.packViewList[2])
    self.viewsBinders[1000503] = CommonHelper.GetUIElemBinder(self.uiElemsBinder.packViewList[3])

    self.headClickBinders = {}
    self.headClickBinders[1002102] = CommonHelper.GetUIElemBinder(self.uiElemsBinder.packHeadList[1])
    self.headClickBinders[1000403] = CommonHelper.GetUIElemBinder(self.uiElemsBinder.packHeadList[2])
    self.headClickBinders[1000503] = CommonHelper.GetUIElemBinder(self.uiElemsBinder.packHeadList[3])

    self.viewGos = {}
    self.viewGos[1002102] = self.uiElemsBinder.packViewList[1]
    self.viewGos[1000403] = self.uiElemsBinder.packViewList[2]
    self.viewGos[1000503] = self.uiElemsBinder.packViewList[3]
end



function M:OnRefresh( ... )
    self.data = self.activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.SpeedFastIntegrate)
    self:SetPackDetailData(self.data)
    self:RefreshBaseInfo()
end

function M:SetPackData(data)
    self.data = data
    self.curDetailSkinId = self.curDetailSkinId or 1002102
    self:SetPackDetailData(self.data)
    self.bagpack_type = data.bagType
end

function M:SetPackDetailData(data)
    if data then
        self.detailDataMap = {}
        for i,data in pairs(self.data.nestedGifts) do
            for i,itemData in pairs(data.itemList) do
                if itemData.itemModule == 1 then
                    self.detailDataMap[itemData.itemID] = data
                    if nil == self.curDetailSkinId and data.state == 2 then
                        self.curDetailSkinId = itemData.itemID
                    end
                    break
                end
            end
        end
    end
end

function M:OnShow()
    self:RefreshBaseInfo()
    local red = csharp.CryptoPrefs.GetInt(PrefsKey[prefs_key], 0)
    if red == 0 then
        csharp.CryptoPrefs.SetInt(PrefsKey[prefs_key], 1)
        Event.Brocast(InternalEvt.refresh_local_special_redpoint)
    end
end

function M:SetDefaultIndex(defaultIndex)
    self.curDetailSkinId = defaultIndex
end

--订阅事件
function M:OnInitEvent()
    for i,uiElemsBinder in pairs(self.viewsBinders) do
        UITools.RemoveSelfClickHandle(self,uiElemsBinder.buyBtn)
        UITools.AddSelfClickHandle(self, uiElemsBinder.buyBtn, self.OnClickBuy)
        for k,go in pairs(uiElemsBinder.items or {} ) do
            UITools.RemoveSelfClickHandle(self,go)
            UITools.AddSelfClickHandle(self, go, self.OnClickGoods,k)
        end
    end
    for skinId,uiElemsBinder in pairs(self.headClickBinders) do
        uiElemsBinder.skinId = skinId
        UITools.RemoveSelfClickHandle(self,uiElemsBinder.avatarClick)
        UITools.AddSelfClickHandle(self, uiElemsBinder.avatarClick, self.OnClickAvatarClick,skinId)
    end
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

function M:RefreshBaseInfo()
    if self.bagpack_type == nil or self.data == nil then
        return
    end
    for i,v in pairs(self.viewGos) do
        if i ~= self.curDetailSkinId then
            v.gameObject:SetActive(false)
        end
    end
    for i,v in pairs(self.headClickBinders) do
        v.avatarSelected.gameObject:SetActive(false)
    end
    self.headClickBinders[self.curDetailSkinId].avatarSelected.gameObject:SetActive(true)
    self.viewGos[self.curDetailSkinId].gameObject:SetActive(true)
    local data = self.detailDataMap[self.curDetailSkinId]
    self:SetPackDetailData()
    local uiElemsBinder = self.viewsBinders[self.curDetailSkinId]
    local skin_id = nil
    local goods = {}
    for k,v in pairs( data.itemList or {}) do
        if v.itemModule ~= 1 then
            table.insert(goods,v)
        else
            skin_id = v.itemID
        end
    end

    self.items = goods
    local product_info = data.discountGiftBagInfo[1]

    local get_has_that_item = function(id)
        for _,v in pairs(product_info.hasItemList or {}) do
            if v.itemID == id then
                return true
            end
        end
        return false
    end

    --物品信息
    for k,v in pairs(uiElemsBinder.items or {}) do
        local id = goods[k].itemID
        local ele = CommonHelper.GetUIElemBinder(v)
        local item_cfg = Configuration.item_config[id]
        if item_cfg then

            if item_cfg.type == EnumDefine.ItemType.CardBack then
                ele.itemName.text = i18NStr.WHITELOVER_SPECIALPACK_TILES_TIPS
            elseif item_cfg.type == EnumDefine.ItemType.Tablecloth then
                ele.itemName.text = i18NStr.WHITELOVER_SPECIALPACK_TABLETOPS_TIPS
            end

            ele.goods.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            ele.goods:SetNativeSize()
            ele.bg:SetActive(item_cfg.type == EnumDefine.ItemType.Tablecloth)
            local has = get_has_that_item(id)
            ele.ownTag.gameObject:SetActive(has)
            ele.goods.color = has and greyColor or lightColor
        end
    end

    uiElemsBinder.roleName.text = i18NStr["role_name_"..roleIdMap[self.curDetailSkinId]]
    uiElemsBinder.time.text = string.format("%s ~ %s",get_time_desc2(product_info.startTime),get_time_desc(product_info.endTime))
    uiElemsBinder.buyCost.text = product_info.realCurrencyNum
    uiElemsBinder.buyCutCost.text = product_info.fullCurrencyNum
    local has_skin = get_has_that_item(skin_id)
    uiElemsBinder.ownTag.gameObject:SetActive(has_skin)
    --是否有折扣
    uiElemsBinder.buyCut:SetActive(#product_info.hasItemList <= 0)
    uiElemsBinder.buyAld:SetActive(#product_info.hasItemList >= 3)
    uiElemsBinder.buyNor:SetActive(#product_info.hasItemList < 3)
    uiElemsBinder.cutTag:SetActive(#product_info.hasItemList <= 0)

    if product_info.realCurrencyNum and product_info.realCurrencyNum <= 200 then
        uiElemsBinder.desc.text = i18NStr.SP_Upgrade_Featured_Text_2
    else
        uiElemsBinder.desc.text = i18NStr.SP_Upgrade_Featured_Text_1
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
    self.activityModel:specialBag()
end

function M:OnClickAvatarClick(itemGo,skinId)
    self.curDetailSkinId = skinId
    self:RefreshBaseInfo()
end

function M:OnClickBuy()
    --货币不足，
    if self.bagpack_type == nil then
        return
    end
    local data = self.detailDataMap[self.curDetailSkinId]
    local product_info = data.discountGiftBagInfo[1]
    if #product_info.hasItemList >= 3 then
        return
    end

    UIHelper.ShowView(UIViewDef.SpecialBagBuy,data,self.curDetailSkinId)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    --uiElemsBinder.desc.text = i18NStr.WHITELOVER_SPECIALPACK_PRICE_TIPS
    --uiElemsBinder.buyAldTxt.text = i18NStr.WHITELOVER_SPECIALPACK_BUY_ALD
    for i,v in pairs(self.viewsBinders) do
        LocalizationUtil.UpdateUILanguage(v)
    end
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
