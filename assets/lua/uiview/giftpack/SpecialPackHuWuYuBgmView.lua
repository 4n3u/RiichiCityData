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

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class SpecialPackHuWuYuBgm
---@field logoImg UnityEngine.UI.Image
---@field rolename_limited UnityEngine.UI.Image
---@field name_jp UnityEngine.UI.Image
---@field desc UnityEngine.UI.Text
---@field timeDes UnityEngine.UI.Text
---@field ownTag UnityEngine.UI.Image
---@field goodsName UnityEngine.UI.Text
---@field buyBtn UnityEngine.GameObject
---@field buyCost UnityEngine.UI.Text
---@field buyCutCost UnityEngine.UI.Text
---@field buyCut UnityEngine.GameObject
---@field buyNor UnityEngine.GameObject
---@field buyAld UnityEngine.GameObject
---@field cutTag UnityEngine.GameObject
---@field buyAldTxt UnityEngine.UI.Text
---@field checkBtn UnityEngine.GameObject
function M:OnBindVariable()
    ---@type SpecialPackSpringBgmViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end

function M:ctor()
end

--- END ------------------------------------------------------------
--------------------------------------------------------------------

local sample_skin = 0
local sample_role = 0
local prefs_key = "specialpack_hwy_bgm"

local greyColor = Color.New(154 / 255,144 / 255, 144 / 255, 1)
local lightColor = Color.New(1, 1, 1, 1)

local get_time_desc2 = function(timestamp)
    return os.date("%m.%d", timestamp)
end

local get_time_desc = function(timestamp)
    return os.date("%m.%d %H:%M", timestamp)
end

function M:OnInit(viewGo)
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.items = {}
    self.role_id = nil
    self.lobby_item_id=25010
end

function M:OnRefresh( ... )
    self.data = self.activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.HuWuYuBgmGift)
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
    --CommonHelper.GameFlowLog("feature_BGMpack_tab_click",nil,nil,25004)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.RemoveSelfClickHandle(self,uiElemsBinder.buyBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.buyBtn, self.OnClickBuy)
    for k,go in pairs(uiElemsBinder.items or {} ) do
        local ele = CommonHelper.GetUIElemBinder(go)
        UITools.RemoveSelfClickHandle(self,ele.playBtn)
        UITools.AddSelfClickHandle(self,ele.playBtn,self.OnClickPlay,k)
    end
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)
    if uiElemsBinder.checkBtn then
        UITools.AddSelfClickHandle(self,uiElemsBinder.checkBtn,function()
            CommonHelper.ShowEquiPreview(self.lobby_item_id)
            CommonHelper.GameFlowLog("feature_BGMpack_btn_view_click",nil,nil,self.lobby_item_id)
        end)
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
    local bg_id = nil
    local goods = {}
    for k,v in pairs( data.itemList or {}) do
        local item_cfg = Configuration.item_config[v.itemID]
        if item_cfg and item_cfg.type ~= EnumDefine.ItemType.HallBg then
            table.insert(goods,v)
        else
            bg_id = v.itemID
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
            if CommonHelper.IsAnyBGM(item_cfg.type) then
                local has = get_has_that_item(id)
                ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                ele.name.text = item_cfg.name
                ele.icon.color = has and greyColor or lightColor
                ele.icon:SetNativeSize()
                ele.icon.transform.localScale =  Vector3(0.6436,0.6436,0.6436)
            end
        end
    end
    uiElemsBinder.timeDes.text = string.format("%s ~ %s",get_time_desc2(product_info.startTime),get_time_desc(product_info.endTime))
    uiElemsBinder.goodsName.text = i18NStr["item_name_"..bg_id]
    uiElemsBinder.buyCost.text = product_info.realCurrencyNum
    uiElemsBinder.buyCutCost.text = product_info.fullCurrencyNum
    local has_bg = get_has_that_item(bg_id)
    uiElemsBinder.ownTag.gameObject:SetActive(has_bg)
    --是否有折扣
    uiElemsBinder.buyCut:SetActive(#product_info.hasItemList <= 0)
    uiElemsBinder.buyAld:SetActive(#product_info.hasItemList >= 4)
    uiElemsBinder.buyNor:SetActive(#product_info.hasItemList < 4)
    uiElemsBinder.cutTag:SetActive(#product_info.hasItemList <= 0)
end

function M:OnClickPlay(go,idx)
    local item = self.items[idx]
    if item == nil then
        return
    end
    local id = item.itemID
    --UIHelper.ShowView(UIViewDef.BgmPreview,id,nil)
    CommonHelper.ShowEquiPreview(id, nil);
end

function M:OnBuyProduct(data,req_data)
    self.activityModel:specialBag()
end

function M:OnClickBuy()
    --货币不足，
    if self.bagpack_type == nil then
        return
    end
    local product_info = self.data.discountGiftBagInfo[1]
    if #product_info.hasItemList >= 4 then
        return
    end
    local skin_id = sample_skin
    UIHelper.ShowView(UIViewDef.SpecialBagBuy,self.data,skin_id,25005,nil,true)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.desc.text = i18NStr.SPECIAL_PACK_BG_PRICE_TIPS
    uiElemsBinder.buyAldTxt.text = i18NStr.WHITELOVER_SPECIALPACK_BUY_ALD
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
