--[[
    %@des
]]
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

---物品名字去掉前缀
local get_goods_short_name = function(origin_name, split_char)
    if origin_name == nil then
        return
    end
    local names = string.split(origin_name, split_char)
    if #names > 1 then
        local res = names[2]
        for i = 3, #names do
            res = res .. split_char .. names[i]
        end
        return FormatUtil.Trim(res)
    end
    return names[1]
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DesignSelectBoxViewBinder
---@field closeBtn ButtonAnimation
---@field titleTxt UnityEngine.UI.Text
---@field friendTxt UnityEngine.Component
---@field mask UnityEngine.GameObject
---@field animator UnityEngine.Animator
---@field animator UnityEngine.Animator

function M:OnBindVariable()
    ---@type DesignSelectBoxViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.shopItem, self.OnInitItem, self.OnUpdateItem, self)

    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
end

function M:OnShow()
    self.shopModel:getProductList(EnumDefine.storeFirst.ExchangeGift, 0)
    self:OnCurrencyChange()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.currencyNode,self.OnClickCurrencyBg)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCurrencyChange)
    Event.AddSelfListener(self, NetEvt.getProductList, self.OnGetProductList)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)
    Event.AddSelfListener(self, NetEvt.getTitleList, self.OnGetTitleList)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickCurrencyBg(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_10507"], pos)
end

function M:OnBuyProduct()
    self.shopModel:getProductList(EnumDefine.storeFirst.ExchangeGift, 0)
end

function M:OnGetTitleList()
    self.list_view:ReloadDatas()
end

function M:OnGetProductList(data)
    local productList = data.productList
    self.productList = productList
    self.list_view:UpdateListData(self.productList)
end

function M:OnCurrencyChange()
    local cnt = self.bagpackModel:GetItemNum(10507)
    self.uiElemsBinder.currencyText.text = FormatUtil.FormatThreeNum(cnt)
end


function M:OnInitItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.shopItem, self.OnClickShopItem, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.previewBtn, self.OnClickPreview, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.playBtn, self.OnClickPlay, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.iconPreview, self.OnClickPreview, item_info)
end

function M:OnUpdateItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local item_cfg_item = Configuration.item_config[data.itemID]
    local item_type = item_cfg_item.type

    local split_char = LocalizationUtil.GetLanguage() == LanguageType.English and "-" or "・"
    local short_name = item_cfg_item.name
    if CommonHelper.IsEquip(item_type) or CommonHelper.IsAnyGiftBag(item_type) then
        short_name = get_goods_short_name(item_cfg_item.name, split_char)
        if LocalizationUtil.GetLanguage() ~= LanguageType.English then
            --那些多语言配得乱七八糟，要这种需求为什么要配前缀呢！！！！！
            short_name = get_goods_short_name(short_name, " · ")
        end
    end
    elemsBinder.iconBg:SetActive(false)
    if data.secondLabel == EnumDefine.storeSecond.title then
        local title_name = i18NStr["title_name_"..data.itemID]
        if title_name and title_name ~= "" then
            local key_str = "称号・"
            if LocalizationUtil.GetLanguage() == LanguageType.ChineseTraditional then
                key_str = "稱號·"
            elseif LocalizationUtil.GetLanguage() == LanguageType.English then
                key_str = "Title -"
            elseif LocalizationUtil.GetLanguage() == LanguageType.Korean then
                key_str = "칭호・"
            elseif LocalizationUtil.GetLanguage() == LanguageType.ChineseSimplified then
                key_str = "称号·"
            end
            local res_name = string.gsub(title_name,key_str,"")
            if LocalizationUtil.GetLanguage() == LanguageType.English then
                res_name = string.gsub(res_name,"-","",1)
            end
            elemsBinder.name.text = res_name
        else
            elemsBinder.name.text = ""
        end
    else
        elemsBinder.name.text = short_name
    end
    if elemsBinder.priceSizeFilter then
        elemsBinder.priceSizeFilter:SetLayoutHorizontal()
    end
    if data.secondLabel == EnumDefine.storeSecond.title then
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadTitle(data.itemID)
    else
        if item_type == EnumDefine.ItemType.LiZhiEffect or item_type == EnumDefine.ItemType.SpecialEffect or item_type == EnumDefine.ItemType.Tablecloth or item_type == EnumDefine.ItemType.SceneEffect then
            --特殊处理
            elemsBinder.iconBg:SetActive(true)
            elemsBinder.avatar:SetActive(false)
            elemsBinder.icon.gameObject:SetActive(true)
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg_item.icon)
        elseif item_type == EnumDefine.ItemType.AvatarFrame then
            elemsBinder.avatar:SetActive(true)
            elemsBinder.icon.gameObject:SetActive(false)
            local frame_id = data.itemID
            CommonHelper.SetAvatarFrame(frame_id, elemsBinder.avatar.transform)
        else
            elemsBinder.avatar:SetActive(false)
            elemsBinder.icon.gameObject:SetActive(true)
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg_item.icon)
        end
    end
    elemsBinder.icon:SetNativeSize()
    if item_type == EnumDefine.ItemType.Currency then
        elemsBinder.ownBtn:SetActive(false)
        elemsBinder.buyBtn.gameObject:SetActive(true)
        elemsBinder.priceIcon.sprite = UIHelper.LoadCostIcon(data.currencyID, self.uiResLoaderCmptCache)
        elemsBinder.price.text = data.currencyNum
    else
        --判定是否拥有
        local ownNum
        if data.secondLabel == EnumDefine.storeSecond.title then
            ownNum = self.playerModel:IsTileHave(data.itemID) and 1 or 0
        else
            ownNum = self.bagpackModel:GetItemNum(data.itemID)
        end
        if ownNum <= 0 then
            elemsBinder.ownBtn:SetActive(false)
            elemsBinder.buyBtn.gameObject:SetActive(true)
            elemsBinder.priceIcon.sprite = UIHelper.LoadCostIcon(data.currencyID, self.uiResLoaderCmptCache)
            elemsBinder.price.text = data.currencyNum
        else
            elemsBinder.ownBtn:SetActive(true)
            elemsBinder.buyBtn.gameObject:SetActive(false)
            elemsBinder.ownTxt.text = i18NStr.SHOP_ALD_HAVE
        end
    end

    --是否需要预览按钮
    local preview_type = CommonHelper.CheckPreviewType(item_type)
    elemsBinder.playBtn:SetActive(preview_type == 1)
    elemsBinder.previewBtn:SetActive(preview_type == 2)
    elemsBinder.iconPreview:SetActive(preview_type == 2 or preview_type == 1)
end


function M:OnClickPreview(go, item_info)
    local data = item_info.data
    local id = data.itemID
    if data.secondLabel == EnumDefine.storeSecond.title then
        CommonHelper.ShowEquiPreview(30000,nil,nil,id)
    else
        CommonHelper.ShowEquiPreview(id, data)
    end

end

function M:OnClickPlay(go, item_info)
    local data = item_info.data
    local id = data.itemID
    CommonHelper.ShowEquiPreview(id, data)
end


function M:OnClickShopItem(go, item_info)
    local data = item_info.data
    local item_cfg_item = Configuration.item_config[data.itemID]
    local item_type = item_cfg_item.type
    if item_type ~= EnumDefine.ItemType.Currency then
        local ownNum
        if data.secondLabel == EnumDefine.storeSecond.title then
            ownNum = self.playerModel:IsTileHave(data.itemID) and 1 or 0
        else
            ownNum = self.bagpackModel:GetItemNum(data.itemID)
        end
        if ownNum > 0 then
            return
        end
    end

    if data.secondLabel == EnumDefine.storeSecond.title then
        UIHelper.ShowView(UIViewDef.DrawExchange, item_info.data, true, EnumDefine.storeFirst.ExchangeGift)
    else
        local id = item_info.data.itemID
        local item_cfg_item = Configuration.item_config[id]

        if CommonHelper.IsAnyBGM(item_cfg_item.type) then
            CommonHelper.ShowEquiPreview(id, item_info.data);
            --UIHelper.ShowView(UIViewDef.BgmPreview, id, item_info.data)
            return
        end

        if item_cfg_item then
            UIHelper.ShowView(UIViewDef.DrawExchange, item_info.data, true, EnumDefine.storeFirst.ExchangeGift)
        end
    end
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
