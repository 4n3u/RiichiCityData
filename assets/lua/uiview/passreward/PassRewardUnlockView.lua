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

local cache_vec3 = Vector3.New(0, 0, 0)

local greyColor = Color.New(154 / 255,144 / 255, 144 / 255, 1)
local lightColor = Color.New(1, 1, 1, 1)

local collectionLightColor = Color.New(255 / 255,251 / 255, 203 / 255, 1)
local advanceLightColor = Color.New(1, 1, 1, 1)

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class PassRewardUnlockViewBinder
---@field specialBuyBtn UnityEngine.GameObject
---@field advanceBuyBtn UnityEngine.GameObject
---@field specialBuyPriceText UnityEngine.UI.Text
---@field advanceBuyPriceText UnityEngine.UI.Text
---@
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


function M:OnBindVariable()
    ---@type PassRewardUnlockViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type PayModel
    self.payModel = GameModules.ModelMgr:GetModel(EModelType.Pay)
    ---@type PassRewardModel
    self.PassRewardModel = GameModules.ModelMgr:GetModel(EModelType.PassRewardModel)
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self.payModel:getExchangeRate()
    self.isSelectExtraGift = true
    self:OnRefershView()
    self.isAdvanceLock = self.PassRewardModel:IsAdvancePassRewardLock()
    self.isCollectLock = self.PassRewardModel:IsCollectionPassRewardLock()
end

function M:OnRefershView()
    local passRewardDatas = self.PassRewardModel:GetPassRewardShowData()
    for i,data in pairs(passRewardDatas) do
        self.uiElemsBinder.rewardItemList[i].gameObject:SetActive(true)
        self:SetRewardItemData(data,i)
    end

    self.uiElemsBinder.getImg:SetActive(self.isSelectExtraGift)

    local isAdvanceLock = self.PassRewardModel:IsAdvancePassRewardLock()
    local isCollectLock = self.PassRewardModel:IsCollectionPassRewardLock()
    local isExtraGiftLock = self.PassRewardModel:IsExtraGiftLock()

    local advanceLockData = self.PassRewardModel:GetPassRewardLockData(EnumDefine.BattlePassProductType.Advanced)
    local collectionLockData = self.PassRewardModel:GetPassRewardLockData(EnumDefine.BattlePassProductType.Collection)
    local upgradeLockData = self.PassRewardModel:GetPassRewardLockData(EnumDefine.BattlePassProductType.Upgrade)
    local collectionwithGiftData = self.PassRewardModel:GetPassRewardLockData(EnumDefine.BattlePassProductType.CollectionwithGift)
    local upgradewithGiftData = self.PassRewardModel:GetPassRewardLockData(EnumDefine.BattlePassProductType.UpgradewithGift)
    local extraGift = self.PassRewardModel:GetPassRewardLockData(EnumDefine.BattlePassProductType.ExtraGift)
    self.curSpecialSkuData = nil
    self.isNotAllowCancle = false
    self.uiElemsBinder.discountGo:SetActive(false)
    if isCollectLock then --没买过典藏
        if isAdvanceLock then  --也没买过进阶
            if isExtraGiftLock then --也没买过额外礼包
                if self.isSelectExtraGift then  --并且手动勾选上了额外礼包
                    self:SetPriceStr(collectionwithGiftData.productInfo.productSKU,self.uiElemsBinder.specialBuyPriceText)
                    self.curSpecialSkuData = collectionwithGiftData
                    --self.uiElemsBinder.discountPriceText.text = i18NStr.MANUSCRIPT_S3_listprice1
                else
                    self:SetPriceStr(collectionLockData.productInfo.productSKU,self.uiElemsBinder.specialBuyPriceText)
                    self.curSpecialSkuData = collectionLockData
                end
            else
                --没买过典藏，也没买过进阶，但是买过额外礼包，这种情况不存在
                logError("not buy Collect!! not buy Advance！！  but buy Extra")
            end
        else
            --买过进阶了
            if isExtraGiftLock then --没买过额外礼包
                if self.isSelectExtraGift then  --并且手动勾选上了额外礼包
                    self:SetPriceStr(upgradewithGiftData.productInfo.productSKU,self.uiElemsBinder.specialBuyPriceText)
                    self.curSpecialSkuData = upgradewithGiftData
                    --self.uiElemsBinder.discountPriceText.text = i18NStr.MANUSCRIPT_S3_listprice2
                else
                    self:SetPriceStr(upgradeLockData.productInfo.productSKU,self.uiElemsBinder.specialBuyPriceText)
                    self.curSpecialSkuData = upgradeLockData
                end
            else
                --没买过典藏，买过进阶，但是买过额外礼包，这种情况不存在
                logError("not buy Collect!! buy Advance！！  but buy Extra")
            end
        end
        self.uiElemsBinder.specialBuyBtnImage.color = lightColor
        self.uiElemsBinder.specialBuyPriceText.color = collectionLightColor
    else
        --已经买过典藏了，此时必定已经买了进阶，只是不确定是否买了额外礼包而已了
        if isExtraGiftLock then --没买过额外礼包
            self.isSelectExtraGift = true
            self.isNotAllowCancle = true
            self:SetPriceStr(extraGift.productInfo.productSKU,self.uiElemsBinder.specialBuyPriceText)
            self.curSpecialSkuData = extraGift
        else
            self.curSpecialSkuData = nil
            self.uiElemsBinder.specialBuyPriceText.text = i18NStr.SHOP_ALD_HAVE
            self.uiElemsBinder.advanceBuyBtnImage.color = greyColor
            self.uiElemsBinder.specialBuyPriceText.color = greyColor
        end
    end

    if isAdvanceLock then
        self:SetPriceStr(advanceLockData.productInfo.productSKU,self.uiElemsBinder.advanceBuyPriceText)
        self.uiElemsBinder.advanceBuyBtnImage.color = lightColor
        self.uiElemsBinder.advanceBuyPriceText.color = advanceLightColor
    else
        self.uiElemsBinder.advanceBuyPriceText.text = i18NStr.SHOP_ALD_HAVE
        self.uiElemsBinder.advanceBuyBtnImage.color = greyColor
        self.uiElemsBinder.advanceBuyPriceText.color = greyColor
    end


    if CommonHelper.IsShowKoreanBuyRule() then
        self.uiElemsBinder.koreanRuleNode:SetActive(true)
    end
end


function M:RefershRightPrice()
    self.uiElemsBinder.getImg:SetActive(self.isSelectExtraGift)


end

function M:SetPriceStr(productSKU,priceTextComponent)
    local product = self.payModel:GetProductWithID(productSKU)
    self.uiElemsBinder.discountGo:SetActive(false)
    if not (CommonHelper.IsOtherPay() and AppInfo.Channel == ChannelName.steam) then
        if productSKU == "com.riichicity.happywoods_31073" or productSKU == "com.riichicity.happywoods_31074" then
            local currencyCode
            if product ~= nil and CommonHelper.IsOtherPay() == false then
                currencyCode = product.metadata.isoCurrencyCode
            else
                local currency = self.payModel:GetCurCurrency(productSKU)
                currencyCode = currency
            end
            local orinPrice
            if productSKU == "com.riichicity.happywoods_31073" then
                if currencyCode == EnumDefine.PayCurrency.USD then
                    orinPrice = 31.98
                elseif currencyCode == EnumDefine.PayCurrency.JPY then
                    orinPrice = 5000
                elseif currencyCode == EnumDefine.PayCurrency.KRW then
                    orinPrice = 45000
                elseif currencyCode == EnumDefine.PayCurrency.TWD then
                    orinPrice = 1050
                end
            elseif productSKU == "com.riichicity.happywoods_31074" then
                if currencyCode == EnumDefine.PayCurrency.USD then
                    orinPrice = 22.98
                elseif currencyCode == EnumDefine.PayCurrency.JPY then
                    orinPrice = 3700
                elseif currencyCode == EnumDefine.PayCurrency.KRW then
                    orinPrice = 32000
                elseif currencyCode == EnumDefine.PayCurrency.TWD then
                    orinPrice = 720
                end
            end
            if currencyCode ~= nil and orinPrice ~= nil then
                self.uiElemsBinder.discountGo:SetActive(true)
                self.uiElemsBinder.discountPriceText.text = string.format("%s  %s", currencyCode, orinPrice)
            end
        end
    end

    if product ~= nil and CommonHelper.IsOtherPay() == false then
        priceTextComponent.text = string.format("%s  %s",product.metadata.isoCurrencyCode,LuaUtil.NumToStr(product.metadata.localizedPrice))
    else
        local currency, price,orinPrice = self.payModel:GetCurCurrency(productSKU)
        if currency == EnumDefine.PayCurrency.USD then
            priceTextComponent.text = string.format("%s  %.2f", currency,price)
        else
            priceTextComponent.text = string.format("%s  %s",currency,math.floor(price))
        end
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.advanceBuyBtn, self.OnClickAdvanceLockBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.specialBuyBtn, self.OnClickCollectLockBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.help, self.OnClickHelpBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.exraGiftBuyBtn, self.OnClickExraGiftBuyBtn)

    UITools.AddSelfClickHandle(self, uiElemsBinder.rewardItemList[11].gameObject, self.OnClickSkinJump)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rewardItemList[12].gameObject, self.OnClickPreview,15218)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rewardItemList[13].gameObject, self.OnClickPreview,14352)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rewardItemList[15].gameObject, self.OnClickPreview,17022)

    Event.AddSelfListener(self, NetEvt.cmd_pay_success, self.OnPayCallback)
    Event.AddSelfListener(self, NetEvt.payCallback, self.OnPayCallback)
    Event.AddSelfListener(self, NetEvt.battlePassActivityInfo, self.OnRefershView)
    Event.AddSelfListener(self, NetEvt.getExchangeRate, self.OnGetExchangeRate)

    uiElemsBinder.koreanRuleText.fnOnHrefClick = function(funName,paramStr)
        CommonHelper.ShowStoveRuleAlert();
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickExraGiftBuyBtn()
    if self.isNotAllowCancle then
        return
    end
    self.isSelectExtraGift = not self.isSelectExtraGift
    self:OnRefershView()
end

function M:OnClickHelpBtn()
    UIHelper.ShowView(UIViewDef.PassRewardRule)
end


function M:SetRewardItemData(data,index,icon,nameText,numText)
    local itemBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.rewardItemList[index])
    local category = data.category
    local itemID = data.itemID
    if itemID == nil then
        itemID = data.itemId
    end
    local nameStr = ""
    if category == nil or category == EnumDefine.Category.Item then
        local cfg_item = Configuration.item_config[itemID]
        if cfg_item == nil then
            logError("cfg_item not exist %s", itemID)
            return
        end
        local item_type = cfg_item.type
        if item_type == EnumDefine.ItemType.LiZhiEffect then
            nameStr = i18NStr.MANUSCRIPT_02_item_name_01
        elseif item_type == EnumDefine.ItemType.CardBack then
            nameStr = i18NStr.WHITELOVER_SPECIALPACK_TILES_TIPS
        elseif item_type == EnumDefine.ItemType.PersonalHead then
            nameStr = i18NStr.MANUSCRIPT_02_item_name_02
        elseif item_type == EnumDefine.ItemType.Tablecloth then
            nameStr = i18NStr.WHITELOVER_SPECIALPACK_TABLETOPS_TIPS
        else
            if itemID == 31071 then
                nameStr = i18NStr.MANUSCRIPT_Expup
            else
                local split_char = LocalizationUtil.GetLanguage() == LanguageType.English and "-" or "・"
                nameStr = get_goods_short_name(i18NStr["item_name_" .. itemID],split_char)
            end
        end
    elseif category == EnumDefine.Category.Skin then
        --local skin_cfg_item = Configuration.role_skin_config[itemID]
        nameStr = i18NStr.MANUSCRIPT_Limited_Outfit
    elseif category == EnumDefine.Category.Role then     
        nameStr = i18NStr["role_name_"..itemID]
    elseif category == EnumDefine.Category.Emotion then

    elseif category == EnumDefine.Category.Title then
        nameStr = i18NStr["title_name_"..itemID]
    elseif category == EnumDefine.Category.PersonalHead then
        nameStr = i18NStr.MANUSCRIPT_02_item_name_02
    end
    --icon:SetNativeSize()
    local num = data.num
    if num == nil then
        num = data.count
    end

    itemBinder.name.text = nameStr
    itemBinder.num.text = num
end

function M:OnClickSkinJump()
    UIHelper.ShowView(UIViewDef.RoleSkin, 1000706,10007,0)
end

function M:OnClickPreview(go,id)

    CommonHelper.ShowEquiPreview(id)
end


function M:OnPayCallback()
    --刷新所有信息
    self.PassRewardModel:battlePassActivityInfo()

    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
end

function M:OnClickAdvanceLockBtn()
    self.isAdvanceLock = self.PassRewardModel:IsAdvancePassRewardLock()
    self.isCollectLock = self.PassRewardModel:IsCollectionPassRewardLock()
    if self.isAdvanceLock and self.isCollectLock then
        self:OnClickLockBtn(EnumDefine.BattlePassProductType.Advanced)
    end
end

function M:OnClickCollectLockBtn()
    self:OnClickSpecialLockBtn(EnumDefine.BattlePassProductType.Collection)
end

function M:OnClickSpecialLockBtn()
    if self.PassRewardModel:CheckSelfActivityEnd() then
        return
    end
    ---@type BattlePassProductInfo
    local productData = self.curSpecialSkuData
    if not productData then
        return
    end
    --直接拉起支付
    CommonHelper.AdjustTrackEvent(EnumDefine.AdjustEventToken.ChargeTryFirstDay)
    if CommonHelper.IsOtherPay() then
        if AppInfo.Channel == ChannelName.steam then
            self.payModel:createPaymentOrderByItemData(productData.productInfo, SteamManager.Instance:GetSteamUserId(), productData.productInfo.productSKU)
        else
            UIHelper.ShowView(UIViewDef.PcPay,productData.productInfo)
        end
        return
    else
        self.payModel:IAPPay(productData.productInfo.productSKU,nil,productData.productInfo)
    end
end

function M:OnClickLockBtn(btnType)
    if self.PassRewardModel:CheckSelfActivityEnd() then
        return
    end
    ---@type BattlePassProductInfo
    local productData
    if btnType == EnumDefine.BattlePassProductType.Advanced then
        productData = self.PassRewardModel:GetPassRewardLockData(EnumDefine.BattlePassProductType.Advanced)
    elseif btnType == EnumDefine.BattlePassProductType.Collection then
        local isAdvanceLock = self.PassRewardModel:IsAdvancePassRewardLock()
        local buyType
        if isAdvanceLock then
            buyType = EnumDefine.BattlePassProductType.Collection
        else
            buyType = EnumDefine.BattlePassProductType.Upgrade
        end
        productData = self.PassRewardModel:GetPassRewardLockData(buyType)
    end
    --直接拉起支付
    CommonHelper.AdjustTrackEvent(EnumDefine.AdjustEventToken.ChargeTryFirstDay)
    if CommonHelper.IsOtherPay() then
        if AppInfo.Channel == ChannelName.steam then
            self.payModel:createPaymentOrderByItemData(productData.productInfo, SteamManager.Instance:GetSteamUserId(), productData.productInfo.productSKU)
        else
            UIHelper.ShowView(UIViewDef.PcPay,productData.productInfo)
        end
        return
    else
        self.payModel:IAPPay(productData.productInfo.productSKU,nil,productData.productInfo)
    end
end

function M:OnGetExchangeRate( ... )
    self:OnRefershView()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("PassRewardUnlockPanel_close")
    self:DelayClose(GameParam.NormalPopDelayTime)
    --self:Close()
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.tagTxt.text = i18NStr.MANUSCRIPT_Reward_get_ways_1
    uiElemsBinder.tagTxt1.text = i18NStr.MANUSCRIPT_Reward_get_ways_2
    uiElemsBinder.tagTxt2.text = i18NStr.MANUSCRIPT_Reward_get_ways_1
    uiElemsBinder.tagTxt3.text = i18NStr.MANUSCRIPT_Reward_get_ways_3
    uiElemsBinder.titleText.text = i18NStr.MANUSCRIPT_POLISHED_DESCRIPTION
    uiElemsBinder.title.text = i18NStr.MANUSCRIPT_UNLOCK
    uiElemsBinder.unLockTxt.text = i18NStr.MANUSCRIPT_POLISHED_REWARDS_1 --#E87383
    uiElemsBinder.koreanRuleText.text = i18NStr.STOVE_REFUND_STATEMENT_BUTTON
end

return M
