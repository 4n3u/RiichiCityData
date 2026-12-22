local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase);
local VIP_ITEM_ID = 33001;
local VIP_ITEM_SKU = "com.riichicity.happywoods_3300101";
function M:ctor( ... )
	self.packData = nil;
  self.waitShowType = 1;
end

function M:OnInit(viewGo)
   self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader);
   self.RewardTipsBinder = {};
   self.AwardList = {};
   for k,v in pairs(self.uiElemsBinder.rewardTipsList) do
   		self.RewardTipsBinder[k] = CommonHelper.GetUIElemBinder(v); 
   end
   for k,v in pairs(self.uiElemsBinder.award_list) do
   		self.AwardList[k] = CommonHelper.GetUIElemBinder(v);
      UITools.AddSelfClickHandle(self,v,self.OnClickItem,k); 
   end
   self.timerTable = TimerTable.new();
   self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
   self.payModel = GameModules.ModelMgr:GetModel(EModelType.Pay);

end

function M:OnClickItem(go,index )
    if index == 3 then
        UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr.MONTHLY_PASS_CHECKIN_TIPS, go.transform.position)
        return
    elseif index == 4 then
        UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr.MONTHLY_PASS_MISSION_TIPS, go.transform.position)
        return
    elseif index == 5 then
        UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr.ai_study_monthlycard_tips, go.transform.position)
        return
    end
    local item = self.packData.vipBagAward.extraAwards[index];
    if item.category ~= EnumDefine.Category.Title then
        UIHelper.ShowView(UIViewDef.ItemTips, item, go.transform.position,true)
    else
        UIHelper.ShowView(UIViewDef.TitleTipsPanel, item.itemID, go.transform.position)
    end
end

function M:SetPackData( data )
	self.packData = data;
end

--[[
{"code":0,"data":[{"bagType":2,"expiredAt":0,"itemList":[{"itemID":33001,"itemType":0,"num":1}],"state":1,"vipBagAward":{"daily":{"category":0,"itemID":10002,"limitDays":0,"num":80},"extraAwards":[{"category":0,"itemID":30110,"limitDays":0,"num":1},{"category":4,"itemID":30206,"limitDays":0,"num":1}],"purchase":{"category":0,"itemID":10002,"limitDays":0,"num":300}}}],"message":"ok"}
]]
function M:RefreshView( ... )

    self.packData = self.activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.VipPay);
	local dailyReward = self.packData.vipBagAward.daily;
	local vipReward = self.packData.vipBagAward.purchase;
	local extraAwards = self.packData.vipBagAward.extraAwards;
	self.RewardTipsBinder[1].rewardCount.text = vipReward.num;
    self.RewardTipsBinder[2].rewardCount.text = dailyReward.num;
    local serverTime = CommonHelper.GetCurrSrvTime();
    for k,v in pairs(self.AwardList) do
      local config = extraAwards[k];
      if config == nil then
          if k == 3 then
              v.nameTxt.text = i18NStr.MONTHLY_PASS_ITEM_CHECKIN
          elseif k == 4 then
              v.nameTxt.text = i18NStr.MONTHLY_PASS_ITEM_MISSIONS
          elseif k == 5 then
              v.nameTxt.text = i18NStr.item_name_10501
          end
      elseif config.category == EnumDefine.Category.Title then
          v.icon.sprite = self.uiResLoaderCmptCache:LoadTitle(config.itemID);
          v.icon:SetNativeSize();
          v.nameTxt.text = i18NStr.MONTHLY_PASS_ITEM_TITLE
      else
          local item_cfg_item = Configuration.item_config[config.itemID];
          if item_cfg_item ~= nil then
              v.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg_item.icon);
              v.icon:SetNativeSize();
              if k == 5 then
                  v.nameTxt.text = i18NStr.item_name_10501
              else
                  v.nameTxt.text = i18NStr.MONTHLY_PASS_ITEM_FRAME
              end
          end
      end
    end
    if self.packData.expiredAt > 0 and serverTime < self.packData.expiredAt then--已拥有
        self.uiElemsBinder.titleBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("VIPNew", "center_mascot-privilege_bottom-plate_yjh")
        self.uiElemsBinder.titleBtnText1.text = i18NStr.MONTHLY_PASS_ACTIVATED
        self.uiElemsBinder.titleBtnImg2.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("VIPNew", "center_mascot-privilege_bottom-plate_yjh")
        self.uiElemsBinder.titleBtnText2.text = i18NStr.MONTHLY_PASS_ACTIVATED
        self.uiElemsBinder.effect1:SetActive(true)
        self.uiElemsBinder.effect2:SetActive(true)
    else
        self.uiElemsBinder.titleBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("VIPNew", "center_coupon-supply_bottom-plate_wjh")
        self.uiElemsBinder.titleBtnText1.text = i18NStr.MONTHLY_PASS_NOT_ACTIVATED
        self.uiElemsBinder.titleBtnImg2.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("VIPNew", "center_coupon-supply_bottom-plate_wjh")
        self.uiElemsBinder.titleBtnText2.text = i18NStr.MONTHLY_PASS_NOT_ACTIVATED
        self.uiElemsBinder.effect1:SetActive(false)
        self.uiElemsBinder.effect2:SetActive(false)
    end
  if self.packData.state == 1 then
     UITools.GrayGraphics(self.uiElemsBinder.bGGray)
      self.uiElemsBinder.effect:SetActive(false)
  else
     UITools.DisableAllGrays(self.uiElemsBinder.bGGray)
      self.uiElemsBinder.effect:SetActive(true)
  end
    self:OnMinuteTimer()
    self:RefreshLanguageImg()
    self.uiElemsBinder.timeTipsText.text = DateUtil.TransLocalTimeByStr(i18NStr.special_page_remind_1)

    self.uiElemsBinder.koreanRuleNode:SetActive(false)
    if CommonHelper.IsShowKoreanBuyRule() then
        self.uiElemsBinder.koreanRuleNode:SetActive(true)
    end
end

function M:RefreshLanguageImg()
    local curLanguage = LocalizationUtil.GetLanguage()
    self.uiElemsBinder.jpIcon:SetActive(curLanguage == LanguageType.Japanese)
    self.uiElemsBinder.enIcon:SetActive(curLanguage == LanguageType.English)
    self.uiElemsBinder.chsIcon:SetActive(curLanguage == LanguageType.ChineseTraditional)
    self.uiElemsBinder.cnIcon:SetActive(curLanguage == LanguageType.ChineseSimplified)
    self.uiElemsBinder.koIcon:SetActive(curLanguage == LanguageType.Korean)
end

function M:OnRefresh( ... )
    self:RefreshView();
end

function M:RefreshPrice( ... )
	local product = self.payModel:GetProductWithID(VIP_ITEM_SKU)
  self.uiElemsBinder.orinPrice:SetActive(false);
	if product ~= nil and CommonHelper.IsOtherPay() == false then
        --elemsBinder.costName.text = product.metadata.isoCurrencyCode
        --elemsBinder.priceTxt.text = product.metadata.localizedPriceString
        self.uiElemsBinder.btnGetTxt.text = product.metadata.isoCurrencyCode.." "..LuaUtil.NumToStr(product.metadata.localizedPrice)
    else
        -- log("product is nil %s", data.productSKU)
        --local price = self:GetConfigPrice(data.productID)
        local currency, price,orinPrice = self.payModel:GetCurCurrency(VIP_ITEM_SKU)
        print("RefreshPrice ",currency,price);
        --elemsBinder.costName.text = currency
        local serverTime = CommonHelper.GetCurrSrvTime()
        local priceStr
        if self.packData and self.packData.expiredAt > 0 and serverTime < self.packData.expiredAt then--已拥有
            priceStr = i18NStr.MONTHLY_PASS_BTN_RENEW
        else
            priceStr = i18NStr.MONTHLY_PASS_BTN_BUY
        end
        if currency == EnumDefine.PayCurrency.USD then
            self.uiElemsBinder.btnGetTxt.text =priceStr.." "..currency.." "..string.format("%.2f", price)
        else
            self.uiElemsBinder.btnGetTxt.text =priceStr.." "..currency.." "..math.floor(price)
        end

         -- if CommonHelper.Is95Discount() then
         --    if orinPrice ~= 0 then
         --        self.uiElemsBinder.orinPrice:SetActive(true)
         --        if currency == EnumDefine.PayCurrency.USD then
         --            self.uiElemsBinder.priceDesc.text = string.format("%s  %.2f", currency,orinPrice)
         --        else
         --            self.uiElemsBinder.priceDesc.text = string.format("%s  %s",currency,math.floor(orinPrice))    
         --        end
         --    end
         -- end
    end
end

function M:OnShow(data)
    CommonHelper.GameFlowLog("monthlycard_display")
  self:RefreshPrice();
  self.payModel:getExchangeRate();
 	self:RefreshView();
 	self.timerTable:Append(self.OnMinuteTimer, 60, -1, self)
end

function M:OnMinuteTimer()
    if self.packData == nil or self.packData.expiredAt == nil or CommonHelper.GetRemainTime(self.packData.expiredAt) <= 0 then
       self.uiElemsBinder.remainTime.text = i18NStr.VIP_TIME_TIPS
        return
    end
    print(CommonHelper.GetCurrSrvTime(),self.packData.expiredAt);
    local d,h,m = DateUtil.TimeToDMS(self.packData.expiredAt);
    self.uiElemsBinder.remainTime.text = string.format(i18NStr.VIP_TOOL_TIME_REMAIN,d,h,m);
end

function M:OnClickBtnGet( ... )
    CommonHelper.GameFlowLog("monthlycard_buy_click")
    if self.packData.state == 1 then
      CommonHelper.ShowTips(i18NStr.VIP_ACTIVITY_CANNOT_BUY);
      return;
    end
    UIHelper.ShowView(UIViewDef.VIPExchange,self.packData);
end

function M:OnTips( ... )
    UIHelper.ShowView(UIViewDef.VIPRule)
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    --UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    --支付成功
    --Event.AddSelfListener(self, NetEvt.cmd_vip_award, self.OnBuyProduct)
    UITools.AddSelfButtonClick(self, self.uiElemsBinder.btnGet, self.OnClickBtnGet)
    UITools.AddSelfButtonClick(self, self.uiElemsBinder.helpTips, self.OnTips)
    Event.AddSelfListener(self, NetEvt.getExchangeRate, self.OnGetExchangeRate)
    self.uiElemsBinder.koreanRuleText.fnOnHrefClick = function(funName,paramStr)
        CommonHelper.ShowStoveRuleAlert();
    end
end

function M:OnBuyProduct( data,req_data )
	if data ~= nil and #data.itemList > 0 then
      CommonHelper.ShowReward(data.itemList)
    end
    self.activityModel:specialBag();
end

function M:OnGetExchangeRate( ... )
	print("OnGetExchangeRate");
	self:RefreshPrice();
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
    UITools.RemoveSelfClickHandle(self,self.uiElemsBinder.btnGet);
    UITools.RemoveSelfClickHandle(self,self.uiElemsBinder.helpTips);
end

function M:OnClose()
	if self.timerTable ~= nil then
        self.timerTable:Clear()
    end
   -- local rewards =  {itemList={{category=0,itemId=10001,count=400},{category=0,itemId=30206,count=1},{category=4,itemId=10108,count=1}}};
   -- CommonHelper.ShowReward(rewards.itemList);
   
   Event.Brocast(InternalEvt.ON_VIEW_CLOSE_ACTIVITY)
end

--界面销毁
function M:OnDestroy()
	if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

return M;