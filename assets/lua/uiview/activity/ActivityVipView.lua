local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase);
function M:ctor( ... )
	
end

function M:OnInit(viewGo)
   self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
   self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader);
   self.RewardTipsBinder = {};
   self.AwardList = {};
   for k,v in pairs(self.uiElemsBinder.rewardTipsList) do
   		self.RewardTipsBinder[k] = CommonHelper.GetUIElemBinder(v); 
   end
   for k,v in pairs(self.uiElemsBinder.awardList) do
   		self.AwardList[k] = CommonHelper.GetUIElemBinder(v);
      UITools.AddSelfClickHandle(self,v,self.OnClickItem,k);  
   end
end

function M:OnClickItem(go,index )
    local item = self.packData.vipBagAward.extraAwards[index];
    if item.category ~= EnumDefine.Category.Title then
      UIHelper.ShowView(UIViewDef.ItemTips, item, go.transform.position,true);
    end
end

function M:OnShow()
 	self.activityModel:specialBag();
end

function M:OnClickBuyMonth()
    UIHelper.ShowView(UIViewDef.SpecialPack, true,EnumDefine.SpecialPackType.VipPay);
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    --UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.btnGet, self.OnClickBuyMonth)
    Event.AddSelfListener(self, NetEvt.specialBag, self.OnSpecialBag)
end

function M:OnSpecialBag( ... )
	self.packData = self.activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.VipPay);
	self:RefreshView();
end

function M:RefreshView( ... )
	local dailyReward = self.packData.vipBagAward.daily;
	local vipReward = self.packData.vipBagAward.purchase;
	local extraAwards = self.packData.vipBagAward.extraAwards;
	self.RewardTipsBinder[1].rewardCount.text = vipReward.num;
  self.RewardTipsBinder[2].rewardCount.text = dailyReward.num;
  local serverTime = CommonHelper.GetCurrSrvTime();
  for k,v in pairs(self.AwardList) do
    local config = extraAwards[k];
    if config.category == EnumDefine.Category.Title then
       v.icon.sprite = self.uiResLoaderCmptCache:LoadTitle(config.itemID);
       v.icon:SetNativeSize();
       v.nameTxt.text = i18NStr["title_name_"..config.itemID];
    else
        local item_cfg_item = Configuration.item_config[config.itemID];
        if item_cfg_item ~= nil then
          v.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg_item.icon);
          v.icon:SetNativeSize();
          v.nameTxt.text = i18NStr.VIP_ITEM_AVATAR;
        end
    end
  end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

--界面销毁
function M:OnDestroy()

end

return M;