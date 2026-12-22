--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/3/2 14:22:52
    Comment:
]]
local SpecialPackBase = require "UIView/GiftPack/SpecialPackBase"
local M = class(SpecialPackBase)

local get_time_desc = function(timestamp)
    return os.date("%m.%d %H:%M", timestamp)
end

local get_time_desc2 = function(timestamp)
    return os.date("%m.%d", timestamp)
end

local greyColor = Color.New(154 / 255,144 / 255, 144 / 255, 1)
local lightColor = Color.New(1, 1, 1, 1)


function M:OnBindVariable()
    ---@type SpecialPackKcyhGiftBinder
    self.uiElemsBinder = self.uiElemsBinder
end

function M:ctor()

end

function M:OnInit(viewGo)
    self.super.OnInit(self)

    self.sample_skin = tonumber("1002108")  --1003002
    self.sample_role  = tonumber("10021") -- 10030
    self.prefs_key  = "specialpack_tabkey_138" -- PrefsKey.special_fengjian_alice;
    self.specialPackType  = tonumber("138") -- EnumDefine.SpecialPackType.FengJian
end

--订阅事件
function M:OnInitEvent()
    self.super.OnInitEvent(self)
end

--取消订阅时间
function M:OnUnInitEvent()
    self.super.OnUnInitEvent(self)
end


function M:RefreshBaseInfo()

    if self.bagpack_type == nil or self.data == nil then
        return
    end
    local data = self.data
    local uiElemsBinder = self.uiElemsBinder
    local skin_id = nil
    local goods = {}
    local isHaveUpgrade = false
    for k,v in pairs( data.itemList or {}) do
        if v.itemID ~= 10509 then
            if v.itemModule ~= 1 then
                table.insert(goods,v)
            else
                if v.num and v.num > 0 then
                    skin_id = v.itemID
                end
            end
        else
            isHaveUpgrade = true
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

    --uiElemsBinder.roleName.text = i18NStr["role_name_"..self.sample_role]
    uiElemsBinder.time.text = string.format("%s ~ %s",get_time_desc2(product_info.startTime),get_time_desc(product_info.endTime))
    uiElemsBinder.buyCost.text = product_info.realCurrencyNum
    uiElemsBinder.buyCutCost.text = product_info.fullCurrencyNum
    local has_skin = get_has_that_item(skin_id)
    uiElemsBinder.ownTag.gameObject:SetActive(has_skin)

    --是否有折扣
    local isHaveCut,isSaleOut = self:GetSaleState(product_info.realCurrencyNum,product_info.fullCurrencyNum)
    uiElemsBinder.buyCut:SetActive(isHaveCut)
    uiElemsBinder.cutTag:SetActive(isHaveCut)
    uiElemsBinder.buyAld:SetActive(isSaleOut)
    uiElemsBinder.buyNor:SetActive(not isSaleOut)

    uiElemsBinder.desc.text = isHaveUpgrade and i18NStr.SP_Upgrade_Featured_Text_1 or i18NStr.WHITELOVER_SPECIALPACK_PRICE_TIPS
end

function M:OnClickBuy()
    --货币不足，
    if self.bagpack_type == nil then
        return
    end
    local product_info = self.data.discountGiftBagInfo[1]
    local isHaveCut,isSaleOut = self:GetSaleState(product_info.realCurrencyNum,product_info.fullCurrencyNum)
    if isSaleOut then
        return
    end
    local skin_id = self.sample_skin
    UIHelper.ShowView(UIViewDef.SpecialBagBuy,self.data,skin_id)
end

--是否有折扣,是否售罄
function M:GetSaleState(realCurrencyNum,fullCurrencyNum)
    return realCurrencyNum < fullCurrencyNum,realCurrencyNum <= 0
end


function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.buyAldTxt.text = i18NStr.WHITELOVER_SPECIALPACK_BUY_ALD
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
