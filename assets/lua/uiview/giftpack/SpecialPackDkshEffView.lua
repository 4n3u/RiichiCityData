--[[
    %@des 特效礼包（和牌特效、立直特效、鸣牌特效、点击特效）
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
---@class SpecialPackDkshEffViewBinder
---@field logoImg UnityEngine.UI.Image
---@field rolename_limited UnityEngine.UI.Image
---@field name_jp UnityEngine.UI.Image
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
    ---@type SpecialPackDkshEffViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end

function M:ctor()
end

--- END ------------------------------------------------------------
--------------------------------------------------------------------

local ItemType = EnumDefine.ItemType

local sample_skin = 0
local sample_role = 0
local prefs_key = PrefsKey.specialpack_tabkey_164

--礼包内特效，顺序与预设中items一一对应：和牌特效、立直特效、鸣牌特效、点击特效
local EFF_ITEM_IDS = { 16032, 17024, 28009, 27010 }

local greyColor = Color.New(154 / 255,144 / 255, 144 / 255, 1)
local lightColor = Color.New(1, 1, 1, 1)

local get_time_desc2 = function(timestamp)
    return os.date("%m.%d", timestamp)
end

local get_time_desc = function(timestamp)
    return os.date("%m.%d %H:%M", timestamp)
end

--先检查资源是否需要下载，下载完成后再打开预览界面
local show_preview_after_res_load = function(item_cfg, show_func)
    ---@type ResourceLoadModel
    local resourceLoaderModel = GameModules.ModelMgr:GetModel(EModelType.ResourceLoadModel)
    if resourceLoaderModel:CheckResNeedLoadByItemConfig(item_cfg, function(success)
        if success then
            show_func()
        end
    end, true) then
        return
    end
    show_func()
end

function M:OnInit(viewGo)
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.items = {}
    self.role_id = nil
end

function M:OnRefresh( ... )
    self.data = self.activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.DkshEff)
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
    UITools.RemoveSelfClickHandle(self,uiElemsBinder.buyBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.buyBtn, self.OnClickBuy)
    for k,go in pairs(uiElemsBinder.items or {} ) do
        local ele = CommonHelper.GetUIElemBinder(go)
        UITools.RemoveSelfClickHandle(self,ele.playBtn)
        UITools.AddSelfClickHandle(self,ele.playBtn,self.OnClickPlay,k)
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
    self.items = EFF_ITEM_IDS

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
    local own_count = 0
    for k,v in pairs(uiElemsBinder.items or {}) do
        local id = EFF_ITEM_IDS[k]
        local ele = CommonHelper.GetUIElemBinder(v)
        local item_cfg = id and Configuration.item_config[id]
        if item_cfg then
            local has = get_has_that_item(id)
            if has then
                own_count = own_count + 1
            end
            --ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            ele.name.text = item_cfg.name
            ele.icon.color = has and greyColor or lightColor
            --ele.icon:SetNativeSize()
            --ele.icon.transform.localScale =  Vector3(0.65,0.65,0.65)
        end
    end
    local all_own = own_count >= #EFF_ITEM_IDS
    uiElemsBinder.timeDes.text = string.format("%s ~ %s",get_time_desc2(product_info.startTime),get_time_desc(product_info.endTime))
    uiElemsBinder.buyCost.text = product_info.realCurrencyNum
    uiElemsBinder.buyCutCost.text = product_info.fullCurrencyNum
    uiElemsBinder.ownTag.gameObject:SetActive(all_own)
    --是否有折扣
    uiElemsBinder.buyCut:SetActive(#product_info.hasItemList <= 0)
    uiElemsBinder.buyAld:SetActive(all_own)
    uiElemsBinder.buyNor:SetActive(not all_own)
    uiElemsBinder.cutTag:SetActive(#product_info.hasItemList <= 0)
end

--四种特效的预览界面不同，按类型分别处理
function M:OnClickPlay(go,idx)
    local id = self.items[idx]
    if id == nil then
        return
    end
    local item_cfg = Configuration.item_config[id]
    if item_cfg == nil then
        return
    end
    local item_type = item_cfg.type
    if item_type == ItemType.SpecialEffect or item_type == ItemType.LiZhiEffect or item_type == ItemType.MingpaiEff then
        --和牌特效、立直特效、鸣牌特效：牌桌装扮预览
        show_preview_after_res_load(item_cfg, function()
            UIHelper.ShowView(UIViewDef.TableEquipPreview, id)
        end)
    elseif item_type == ItemType.ClickEff then
        --点击特效：点击特效预览
        show_preview_after_res_load(item_cfg, function()
            UIHelper.ShowView(UIViewDef.ClickEffectPreview, id)
        end)
    else
        CommonHelper.ShowEquiPreview(id, nil)
    end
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
    if #product_info.hasItemList >= #EFF_ITEM_IDS then
        return
    end
    local skin_id = sample_skin
    UIHelper.ShowView(UIViewDef.SpecialBagBuy,self.data,skin_id,EFF_ITEM_IDS[1],nil,true)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.desc.text = i18NStr.SPECIAL_PACK_BG_PRICE_TIPS
    uiElemsBinder.buyAldTxt.text = i18NStr.WHITELOVER_SPECIALPACK_BUY_ALD
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
