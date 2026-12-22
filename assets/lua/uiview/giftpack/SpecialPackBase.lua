--[[
    %@des
]]

--local SpecialPackBase = require "UIView/GiftPack/SpecialPackBase"

local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class SpecialPackBase
---@field logoImg UnityEngine.UI.Image
---@field rolename_nameImg UnityEngine.UI.Image
---@field text_describeTxt UnityEngine.UI.Text
---@field time UnityEngine.UI.Text
---@field ownTag UnityEngine.UI.Image
---@field roleName UnityEngine.UI.Text
---@field buyBtn UnityEngine.GameObject
---@field buyCost UnityEngine.UI.Text
---@field buyCutCost UnityEngine.UI.Text
---@field buyNor UnityEngine.GameObject
---@field buyAld UnityEngine.GameObject
---@field buyAldTxt UnityEngine.UI.Text
function M:OnBindVariable()
    ---@type SpecialPackBase
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

local get_time_desc = function(timestamp)
    return os.date("%m.%d %H:%M", timestamp)
end

local get_time_desc2 = function(timestamp)
    return os.date("%m.%d", timestamp)
end

local greyColor = Color.New(154 / 255,144 / 255, 144 / 255, 1)
local lightColor = Color.New(1, 1, 1, 1)

function M:ctor()

end

function M:OnInit(viewGo)
    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.items = {}


    self.sample_skin = nil --1003002
    self.sample_role  = nil -- 10030
    self.prefs_key  = nil -- PrefsKey.special_fengjian_alice;
    self.specialPackType  = nil -- EnumDefine.SpecialPackType.FengJian
end


function M:OnRefresh( ... )
    self.data = self.activityModel:GetSpecialPackByType(self.specialPackType)
    self:RefreshBaseInfo()
end

function M:SetPackData(data)
    self.data = data
    self.bagpack_type = data.bagType
    self.role_id = self.sample_role

end

function M:OnShow()
    self.data = self.activityModel:GetSpecialPackByType(self.specialPackType)
    self.bagpack_type = self.specialPackType
    self:RefreshBaseInfo()
    local red = csharp.CryptoPrefs.GetInt(PrefsKey[self.prefs_key], 0)
    if red == 0 then
        csharp.CryptoPrefs.SetInt(PrefsKey[self.prefs_key], 1)
        Event.Brocast(InternalEvt.refresh_local_special_redpoint)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.RemoveSelfClickHandle(self,uiElemsBinder.buyBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.buyBtn, self.OnClickBuy)
    for k,go in pairs(uiElemsBinder.items or {} ) do
        UITools.RemoveSelfClickHandle(self,go)
        UITools.AddSelfClickHandle(self, go, self.OnClickGoods,k)
    end
    if uiElemsBinder.skillPreviewBtn then
        UITools.AddSelfClickHandle(self, uiElemsBinder.skillPreviewBtn, self.OnClickSkillPreviewBtn)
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
    local data = self.data
    local uiElemsBinder = self.uiElemsBinder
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
            elseif item_cfg.type == EnumDefine.ItemType.AvatarFrame then
                ele.itemName.text = i18NStr.WHITELOVER_SPECIALPACK_FRAME_TIPS
            elseif item_cfg.type == EnumDefine.ItemType.PersonalHead then
                ele.itemName.text = i18NStr.WHITELOVER_SPECIALPACK_AVATAR_TIPS
            end

            if item_cfg.type == EnumDefine.ItemType.PersonalHead then
                ele.goods.sprite = UIHelper.LoadCustomHead(tonumber(item_cfg.icon),nil,nil,nil,self.uiResLoaderCmptCache)
            else
                ele.goods.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            end
         
            ele.goods:SetNativeSize()
            ele.bg:SetActive(item_cfg.type == EnumDefine.ItemType.Tablecloth)
            local has = get_has_that_item(id)
            --ele.ownTag.gameObject:SetActive(has)
            ele.goods.color = has and greyColor or lightColor
        end
    end
    --uiElemsBinder.roleName.text = i18NStr["role_name_"..self.sample_role]
    uiElemsBinder.time.text = string.format("%s ~ %s",get_time_desc2(product_info.startTime),get_time_desc(product_info.endTime))
    uiElemsBinder.buyCost.text = product_info.realCurrencyNum
    uiElemsBinder.buyCutCost.text = product_info.fullCurrencyNum
    local has_skin = get_has_that_item(skin_id)
    uiElemsBinder.buyCut:SetActive(#product_info.hasItemList <= 0)
    uiElemsBinder.ownTag.gameObject:SetActive(has_skin)
    uiElemsBinder.buyAld:SetActive(#product_info.hasItemList >= 3)
    uiElemsBinder.buyNor:SetActive(#product_info.hasItemList < 3)
    uiElemsBinder.cutTag:SetActive(#product_info.hasItemList <= 0)
end

function M:OnClickGoods(go,idx)
    local item = self.items[idx]
    if item == nil then
        return
    end
    log("the item id is %s", item.itemID)
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = item.itemID, num = 1}, go.transform.position)
end

function M:OnBuyProduct(data,req_data)
    self.activityModel:specialBag()
end

function M:OnClickSkillPreviewBtn()
    CommonHelper.ShowSkillPreview(self.sample_role,self.sample_skin,0,1)
end

function M:OnClickBuy()
    --货币不足，
    if self.bagpack_type == nil then
        return
    end
    local product_info = self.data.discountGiftBagInfo[1]
    if #product_info.hasItemList >= 3 then
        return
    end
    local skin_id = self.sample_skin
    UIHelper.ShowView(UIViewDef.SpecialBagBuy,self.data,skin_id)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
