--[[
    Copyright(c) HappyWoods
    Creator     : chase.chen
    Date        : 2023/2/9 12:09:38
    Comment: VIP 礼包
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local MultiToggleComp =  require "UIView.Common.MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local txt_color_normal = Color.New(62 / 255, 29 / 255, 5 / 255, 1)
local txt_color_gray = Color.New(65 / 255, 65 / 255, 65 / 255, 1)
local vip_item_list = {
    {itemId=33001,sku="com.riichicity.happywoods_3300101",addTime = 2592000},
    {itemId=33002,sku="com.riichicity.happywoods_3300102",addTime = 7776000},
    {itemId=33003,sku="com.riichicity.happywoods_3300103",addTime = 15552000}
};
local vip_max_time = 18144000;--210*24*3600;--VIP最大时长
local vip_extra_time = 0;--VIP额外时长
function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.optional_gift_select = {}
    self.vipTogglesBinder = {};
    self.curSelect = 1;
    for i,v in ipairs(self.uiElemsBinder.item_list) do
        self.vipTogglesBinder[i] = CommonHelper.GetUIElemBinder(v);
    end
    self.vipToggleCom = MultiToggleComp.new(self.uiElemsBinder.item_list, 1, nil, self.OnItemSelect, self);
    self.timerTable = TimerTable.new();
end

function M:OnItemSelect(idx, pre_select_idx)
    self.curSelect = idx;
    self:RefreshSelectItem();
end

function M:RefreshSelectItem( ... )
    local data = vip_item_list[self.curSelect];
    local item_cfg = Configuration.item_config[data.itemId];
    if item_cfg ~= nil then
        self.uiElemsBinder.nameTxt.text = i18NStr["item_name_"..data.itemId];
        self.uiElemsBinder.itemDes.text = i18NStr["item_des_"..data.itemId];
    end
    local product = self.payModel:GetProductWithID(data.sku);
    if product ~= nil and CommonHelper.IsOtherPay() == false then
        self.uiElemsBinder.okTxt.text = product.metadata.isoCurrencyCode.." "..LuaUtil.NumToStr(product.metadata.localizedPrice)
    else
        local currency, price,orinPrice = self.payModel:GetCurCurrency(data.sku)
        if currency == EnumDefine.PayCurrency.USD then
            self.uiElemsBinder.okTxt.text = currency.." "..string.format("%.2f", price)
        else
            self.uiElemsBinder.okTxt.text = currency.." "..math.floor(price)
        end
    end 
    local remainTime = self.packData.expiredAt - CommonHelper.GetCurrSrvTime();
    local totalTime = remainTime + data.addTime;
    if totalTime > vip_max_time+vip_extra_time then
        UITools.GrayGraphics(self.uiElemsBinder.okbtn.gameObject);
    else
        UITools.DisableAllGrays(self.uiElemsBinder.okbtn.gameObject);
    end

end

function M:OnShow(packData)
    self.packData = packData;
    self.product_info = product_info
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.shopModel = shopModel
    local payModel = GameModules.ModelMgr:GetModel(EModelType.Pay)
    self.payModel = payModel
    self.buyNum = 1
    for k,v in pairs(self.vipTogglesBinder) do
        v.extraReward.text = i18NStr["VIP_PURCHASE_OPTION"..k];
    end
    self:RefreshSelectItem();
    self.timerTable:Append(self.OnMinuteTimer, 60, -1, self)
    self:OnMinuteTimer();
    -- local item_cfg = Configuration.item_config[product_info.itemID] 
    -- local uiElemsBinder = self.uiElemsBinder
    -- uiElemsBinder.nameTxt.text = item_cfg.name

    -- if product_info.productPrice ~= nil and product_info.productPrice ~= 0 then
    --     --RMB购买价格
    --     local product = self.payModel:GetProductWithID(product_info.productSKU)
    --     if product ~= nil and CommonHelper.IsOtherPay() == false then
    --         uiElemsBinder.currencyTxt.text = product.metadata.isoCurrencyCode
    --         --uiElemsBinder.okTxt.text = product.metadata.localizedPriceString
    --         uiElemsBinder.okTxt.text = tostring(product.metadata.localizedPrice)
    --     else
    --         -- log("product is nil %s", data.productSKU)
    --         --local price = self:GetConfigPrice(data.productID)
    --         local currency, price = self.payModel:GetCurCurrency(product_info.productSKU)
    --         uiElemsBinder.currencyTxt.text = currency
    --         if currency == EnumDefine.PayCurrency.USD then
    --             uiElemsBinder.okTxt.text = string.format("%.2f", price)
    --         else
    --             uiElemsBinder.okTxt.text = math.floor(price)
    --         end
    --     end
    -- else
    --     uiElemsBinder.okTxt.text = product_info.currencyNum
    --     uiElemsBinder.currencyTxt.text = ""
    -- end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.okbtn, self.OnClickOk)
    Event.AddSelfListener(self, NetEvt.cmd_vip_award, self.OnBuyProduct)
end

function M:OnBuyProduct( data,req_data )
    CommonHelper.GameFlowLog("monthlycard_buy_display")
    self:Close();
    --self.activityModel:specialBag();
end

function M:OnMinuteTimer()
    if self.packData == nil or self.packData.expiredAt == nil or CommonHelper.GetRemainTime(self.packData.expiredAt) <= 0 then
        self.uiElemsBinder.remainTime.text = i18NStr.VIP_PURCHASE_STATE2;
        return;
    end
    local d,h,m = DateUtil.TimeToDMS(self.packData.expiredAt);
    if d < 1 then
        d = 1;
    end
    self.uiElemsBinder.remainTime.text = string.format(i18NStr.VIP_PURCHASE_STATE1,d);
end


--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOk()
    local data = vip_item_list[self.curSelect];
    local remainTime = self.packData.expiredAt - CommonHelper.GetCurrSrvTime();
    local totalTime = remainTime + data.addTime;
    if totalTime > vip_max_time + vip_extra_time then
        local canBuyDay = math.floor(math.floor((vip_max_time+vip_extra_time - remainTime)/(24*3600))/30)*30;
        -- local count = #vip_item_list;
        -- for i=count,1,-1 do
        --     local time = vip_item_list[i].addTime;
        --     if remainTime + time <= vip_max_time then
        --         canBuyDay = math.floor(time/(24*3600));
        --         break;
        --     end 
        -- end
        local desc = string.format(i18NStr.VIP_PURCHASE_TOAST,canBuyDay);
        CommonHelper.ShowTips(desc);
        return;
    end
    CommonHelper.GameFlowLog("monthlycard_popup_buy",nil,self.curSelect - 1)
   --直接拉起支付
   local data = vip_item_list[self.curSelect];
    local itemInfo = {};
    itemInfo.itemID = data.itemId;
    itemInfo.productSKU = data.sku;
    itemInfo.num = 1;
    CommonHelper.AdjustTrackEvent(EnumDefine.AdjustEventToken.ChargeTryFirstDay)
    if CommonHelper.IsOtherPay() then
        if AppInfo.Channel == ChannelName.steam then
            GameModules.ModelMgr:GetModel(EModelType.Pay):createPaymentOrderByItemData(itemInfo, SteamManager.Instance:GetSteamUserId(), data.sku)
        else
            UIHelper.ShowView(UIViewDef.PcPay,itemInfo)
        end
        return
    else
        GameModules.ModelMgr:GetModel(EModelType.Pay):IAPPay(data.sku,nil,itemInfo)
    end
end

function M:GetCurOptionSelectItemId()
    local aim = nil
    for k,v in pairs(self.optional_gift_select or {}) do
        if v then
            aim = v
            break
        end
    end
    return aim
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
