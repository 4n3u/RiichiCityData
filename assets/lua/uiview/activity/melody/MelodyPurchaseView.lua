--[[
    Copyright(c) HappyWoods
    Creator     : Jack
    Date        : 2024/1/3 18:42:43
    Comment: 乐队采购
]]
local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView.Common.SimpleListView"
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

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.melodyModel = GameModules.ModelMgr:GetModel(EModelType.MelodyModel)
    self.itemListView = SimpleListView.new(self.uiElemsBinder.itemContentRTran, self.uiElemsBinder.itemObj, self.OnInitItem, self.OnUpdateItem, self)
end

function M:OnShow()
    self.melodyModel:anniversary2ShopInfo()
    self.timerTable = TimerTable.new()
    self.timerTable:Append(self.HideMsg, 4, 1, self)
    self:RefreshCurrency()    
    SoundManager.PlayWithRole(10021,0,0, "5002", SoundType.Voice)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyObj, self.OnClickCurrency)
    UITools.AddSelfClickHandle(self, uiElemsBinder.backBtnObj, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtnObj, self.OnClickRule)
    UITools.AddSelfClickHandle(self, uiElemsBinder.desBtnObj, self.OnClickDes)
    
    Event.AddSelfListener(self, InternalEvt.anniversary2ShopInfo, self.RefreshData)
    Event.AddSelfListener(self, InternalEvt.anniversary2ShopBuy, self.BuySucess)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClose()
    self.shopData = nil
    SoundManager.StopAudioByType(SoundType.Voice)
    self.melodyModel:anniversary2Interface()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:HideMsg()
    self.uiElemsBinder.msgObj:SetActive(false)
end

function M:RefreshCurrency()
    self.currencyNum = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(EnumDefine.ItemID.MelodyNote)
    self.uiElemsBinder.currencyTxt.text = self.currencyNum
    if self.shopData then
        self:RefreshData()
    end
end

function M:RefreshData(data)
    self.shopData = self.shopData or data
    local sortList = {}
    local outList = {}
    for _, product in ipairs(self.shopData.products) do
        table.insert(product.leftNum==0 and outList or sortList, product)
    end
    TableUtil.Append(sortList, outList)
    self.itemListView:UpdateListData(sortList)
end

function M:BuySucess(req_data)    
    UIHelper.HideView(UIViewDef.ActivityShopBuy)
    for i, product in ipairs(self.shopData.products) do
        if product.id == req_data.id then
            product.leftNum = product.leftNum - req_data.num
            product.product.num = req_data.num * product.product.count
            CommonHelper.ShowReward({product.product})
            break
        end
    end
    self:RefreshData()
end

function M:OnInitItem(item_info)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickItem, item_info)
end

function M:OnUpdateItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local productItemCfg = Configuration.item_config[data.product.itemId]
    elemsBinder.nameTxt.text = productItemCfg.name
    if data.product.itemId == EnumDefine.ItemID.OwlCoin then
        local icon_name = self:GetCoinIcon(data.product.count)
        elemsBinder.itemIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ShopItems, icon_name)
    else
        elemsBinder.itemIcon.sprite = self.uiResLoaderCmptCache:LoadItem(productItemCfg.icon)
    end
    elemsBinder.itemIcon:SetNativeSize()
    elemsBinder.priceTxt.text = data.payment.count
    elemsBinder.priceTxt.color = data.payment.count > self.currencyNum and Color.red or Color.white
    elemsBinder.leftNumTxt.text = i18NStr.THE_REMAINDER..data.leftNum
    elemsBinder.soldOutObj:SetActive(data.leftNum == 0)
end

function M:GetCoinIcon(num)
    if num <= 1888 then
        return "common_icon_bi_1"
    elseif num <= 2888 then
        return "common_icon_bi_2"
    else
        return "common_icon_bi_3"
    end
end

function M:OnClickItem(go, item_info)
    if item_info.data.leftNum == 0 then
        return
    end
    UIHelper.ShowView(UIViewDef.ActivityShopBuy, item_info.data, function(num)
        self.melodyModel:anniversary2ShopBuy(item_info.data.id, num)
    end)
end

function M:OnClickCurrency(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.MelodyNote], pos)
end

function M:OnClickRule()
    UIHelper.ShowView(UIViewDef.MelodyRule, 3)
end

function M:OnClickDes()
    UIHelper.ShowView(UIViewDef.MelodyHelp)
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    local itemBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.itemObj)
    LocalizationUtil.UpdateUILanguage(itemBinder)
end

return M
