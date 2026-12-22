local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase);
function M:ctor( ... )
	
end

function M:OnInit(viewGo)
   
end

function M:OnShow(state)
	self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
 	local vipData = self.activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.VipPay);
 	local d = DateUtil.TimeToDMS(vipData.expiredAt,true);
 	local date = DateUtil.FormatUnixTime2Date(vipData.expiredAt);
 	if d <= 0 then
 		d = 1;
 	end
	self.state = state
 	if state == 1 then--即将到期
 		local desc = string.gsub(i18NStr.MONTHLY_PASS_REMIND_TEXT1,"%$Y",date.year);
 		desc = string.gsub(desc,"%$M",date.month);
 		desc = string.gsub(desc,"%$D",date.day);
 		desc = string.gsub(desc,"%$R",d);
 		self.uiElemsBinder.content.text = desc;
 		self.uiElemsBinder.remainTime.text = i18NStr.VIP_RENEWAL_REMINDER_TITLE
		self.uiElemsBinder.timeText1.text = i18NStr.MONTHLY_PASS_REMIND_TITLE1
		self.day = d
		CommonHelper.GameFlowLog("common_monthlycard_popup_1",self.day)
 	elseif state == 2 then--已经到期
 		local desc = string.gsub(i18NStr.MONTHLY_PASS_REMIND_TEXT2,"%$Y",date.year);
 		desc = string.gsub(desc,"%$M",date.month);
 		desc = string.gsub(desc,"%$D",date.day);
 		desc = string.gsub(desc,"%$R",d);
 		self.uiElemsBinder.content.text = desc;
 		self.uiElemsBinder.remainTime.text = i18NStr.VIP_EXPIRED_REMINDER_TITLE
		self.uiElemsBinder.timeText1.text = i18NStr.MONTHLY_PASS_REMIND_TITLE2
		self.day = d
		CommonHelper.GameFlowLog("common_monthlycard_popup_2",self.day)
 	end

end

function M:OnClickClose( ... )
	self:Close();
end

function M:OnBuy( ... )
	local state = self.state
	if state == 1 then--即将到期
		CommonHelper.GameFlowLog("common_monthlycard_click_1",self.day)
	elseif state == 2 then--已经到期
		CommonHelper.GameFlowLog("common_monthlycard_click_2",self.day)
	end
	self:Close();
	UIHelper.ShowView(UIViewDef.SpecialPack, false, EnumDefine.SpecialPackType.VipPay)
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.buyBtn, self.OnBuy)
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