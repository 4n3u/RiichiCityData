--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

local prefs_key = PrefsKey.special_spring_gift_alice;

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

local get_time_desc = function(timestamp)
    return os.date("%m.%d %H:%M", timestamp)
end

local get_time_desc2 = function(timestamp)
    return os.date("%m.%d", timestamp)
end

local greyColor = Color.New(154 / 255,144 / 255, 144 / 255, 1)
local lightColor = Color.New(1, 1, 1, 1)


--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class SpecialPackSpringGiftViewBinder
---@field logoImg UnityEngine.UI.Image
---@field ownTag UnityEngine.UI.Image
---@field limited_nameImg UnityEngine.UI.Image
---@field preText UnityEngine.UI.Text
---@field time UnityEngine.UI.Text
---@field buyBtn UnityEngine.GameObject
---@field buyCutCost UnityEngine.UI.Text
---@field buyCost UnityEngine.UI.Text
---@field buyAld UnityEngine.GameObject
---@field buyNor UnityEngine.GameObject
---@field preAllBtn UnityEngine.GameObject
---@field buyAldTxt UnityEngine.UI.Text
---@field animator UnityEngine.RectTransform
function M:OnBindVariable()
    ---@type SpecialPackSpringGiftViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------


function M:OnInit(viewGo)
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.items = {}
end


function M:OnRefresh( ... )
    self.data = self.activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.WarmthSpring)
    self:RefreshBaseInfo()
end

function M:SetPackData(data)
    self.data = data
    self.bagpack_type = data.bagType
    self:SetRewardData()
end

function M:OnShow()
    self.data = self.activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.WarmthSpring)
    self.bagpack_type = EnumDefine.SpecialPackType.WarmthSpring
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
    UITools.RemoveSelfClickHandle(self,uiElemsBinder.buyBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.buyBtn, self.OnClickBuy)
    UITools.RemoveSelfClickHandle(self,uiElemsBinder.preAllBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.preAllBtn, self.OnPreAllBtn)
    for k,go in pairs(uiElemsBinder.items or {} ) do
        UITools.RemoveSelfClickHandle(self,go)
        UITools.AddSelfClickHandle(self, go, self.OnClickGoods,k)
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


function M:SetRewardData()
    self.rewardDataMap = {}
    for i,v in pairs(self.data.itemList or {}) do
        self.rewardDataMap[v.itemID] = v
    end
    self.showReward = {self.rewardDataMap[36004],self.rewardDataMap[14137],self.rewardDataMap[13040]}
    self.buyReward = {self.rewardDataMap[15083],self.rewardDataMap[36004],self.rewardDataMap[14137],self.rewardDataMap[13040]}
end


function M:RefreshBaseInfo()
    if self.bagpack_type == nil or self.data == nil then
        return
    end
    local data = self.data
    local uiElemsBinder = self.uiElemsBinder
    local table_id = nil
    local goods = {}
    for k,v in pairs( data.itemList or {}) do
        if v.itemModule ~= 1 then
            table.insert(goods,v)
        end
        if v.itemID == 36004 then
            table_id = v.itemID
        end
    end

    self.items = self.showReward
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
        local id = self.showReward[k].itemID
        local ele = CommonHelper.GetUIElemBinder(v)
        local item_cfg = Configuration.item_config[id]
        if item_cfg then

           --[[ if item_cfg.type == EnumDefine.ItemType.CardBack then
                ele.itemName.text = i18NStr.WHITELOVER_SPECIALPACK_TILES_TIPS
            elseif item_cfg.type == EnumDefine.ItemType.Tablecloth then
                ele.itemName.text = i18NStr.WHITELOVER_SPECIALPACK_TABLETOPS_TIPS
            end]]
            local item_type = item_cfg.type
            local short_name = item_cfg.name
            local split_char = LocalizationUtil.GetLanguage() == LanguageType.English and "-" or "・"
            if CommonHelper.IsEquip(item_type) then
                short_name = get_goods_short_name(item_cfg.name,split_char)
            end
            ele.itemName.text = short_name
            ele.goods.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            ele.goods:SetNativeSize()
            --ele.bg:SetActive(item_cfg.type == EnumDefine.ItemType.Tablecloth)
            local has = get_has_that_item(id)
            --ele.ownTag.gameObject:SetActive(has)
            ele.goods.color = has and greyColor or lightColor
        end
    end
    uiElemsBinder.time.text = string.format("%s ~ %s",get_time_desc2(product_info.startTime),get_time_desc(product_info.endTime))
    uiElemsBinder.buyCost.text = product_info.realCurrencyNum
    uiElemsBinder.buyCutCost.text = product_info.fullCurrencyNum
    local has_skin = get_has_that_item(table_id)
    uiElemsBinder.ownTag.gameObject:SetActive(has_skin)

    uiElemsBinder.buyAld:SetActive(#product_info.hasItemList >= 3)
    uiElemsBinder.buyNor:SetActive(#product_info.hasItemList < 3)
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

function M:OnPreAllBtn()
    ---@type EquipPreParam
    local param = {}
    param.tableEdgeId = 36004
    param.cardId = 14137
    param.lizhiId = 13040
    param.tableId = 15083
    --UIHelper.ShowView(UIViewDef.TableEquipPreview,15083,nil,nil,param)
    UIHelper.ShowView(UIViewDef.TableEquipPreviewAll,param)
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
    local data = {[1] = self.rewardDataMap[15083],[2] = self.rewardDataMap[36004],[3] = self.rewardDataMap[14137],[4] = self.rewardDataMap[13040]}
    self.data.itemList = data
    UIHelper.ShowView(UIViewDef.SpecialBagBuy,self.data)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
