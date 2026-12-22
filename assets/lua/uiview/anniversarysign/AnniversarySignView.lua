--[[
    Copyright(c) HappyWoods
    Creator     : chase.chen
    Date        : 2023/1/5 11:38:15
    Comment: 周年庆签到
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local RewardState = {
	NotReceive = 0,       -- 不可领取
    CanReceive = 1,       -- 可以领取
    DoneReceive = 2,      -- 已经领取
}

local DayState = {
	NoActive = 0,       -- 未激活
    Active = 1,       -- 已激活
    CanSign = 2,      -- 可签到
}

local InformationPos = 
{
	Vector3.New(28, 6, 0),--未签到
	Vector3.New(12, -28, 0),--已签到
}

local InformationScale = 0.735;--未解锁信封缩放

--336 -229
function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    local sign_binders = {}
    for _, go in ipairs(uiElemsBinder.days) do
        sign_binders[_] = CommonHelper.GetUIElemBinder(go)
        UITools.AddSelfClickHandle(self, sign_binders[_].self, self.OnClickDay,_)
    end
    self.sign_binders = sign_binders
    self.curShowDay = 0;
    self.startDragPos = nil;
end

function M:OnShow(activity_data)
    self.activity_data = activity_data
    local uiElemsBinder = self.uiElemsBinder
    self.timerTable = TimerTable.new()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.activityModel = activityModel
    if self.activity_data == nil then
    	self.activity_data = self.activityModel:GetActivityData(EnumDefine.ActivityType.AnniversarySign);
    end
    activityModel:getAnniversary(activity_data.activityId)
    self:RefreshdDayState();
    local day = self:GetDefaultDay();
    self:ShowDays(day);
 	self.timerTable:Append(self.OnMinuteTimer, 60, -1, self)
 	self:OnMinuteTimer();
end

function M:OnMinuteTimer()
	local aimActivty = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.AnniversarySign)
    if aimActivty == nil or  CommonHelper.GetRemainTime(aimActivty.endTime) <= 0 then
        self.uiElemsBinder.time.text = "";
        return
    end
    local d,h,m = DateUtil.TimeToDMS(aimActivty.endTime);
    if d > 0 then
    	self.uiElemsBinder.time.text = string.format(i18NStr.AnniversarySign_Day_End,d,h);
    elseif h > 0 then
    	self.uiElemsBinder.time.text = string.format(i18NStr.AnniversarySign_Hour_End,h,m);
    else
    	self.uiElemsBinder.time.text = string.format(i18NStr.AnniversarySign_Minute_End,m);
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.reward, self.OnCollectReward)
    UITools.AddSelfOnDrag(self, uiElemsBinder.envelope, self.OnDrag,self.OnBeginDrag,self.OnEndDrag)


    Event.AddSelfListener(self, NetEvt.getAnniversary, self.OnGetAnniversary)
    Event.AddSelfListener(self, NetEvt.anniversarySign, self.OnAnniversarySign)
    Event.AddSelfListener(self, NetEvt.receiveAnniversaryAward, self.OnReceiveAnniversaryAward)
    Event.AddSelfListener(self, InternalEvt.err_code_activity_end, self.OnErrCodeActivityEnd)
end

function M:OnDrag( eventData )
	local b, localPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.uiElemsBinder.envelope.transform, eventData.position)
	if self.startDragPos ~= nil then
		if localPos.y - self.startDragPos.y > 20 then--打开信封
			self.startDragPos = nil;
			local dayState = self.activityModel:GetAnniversarySignDaysState(self.curShowDay);
			if dayState == DayState.CanSign then
				self.activityModel:anniversarySign(self.activity_data.activityId);
			end
		end
	end
end
function M:OnBeginDrag(eventData )
	local b, localPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.uiElemsBinder.envelope.transform, eventData.position)
	self.startDragPos = localPos;
end
function M:OnEndDrag( eventData )
	local b, localPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.uiElemsBinder.envelope.transform, eventData.position)
	self.startDragPos = nil;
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
	if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:OnClickClose()
    self:Close()
end

function M:GetDefaultDay( ... )
	local data = self.activityModel:GetAnniversaryData();
	local canCollectDay = 0;
	local unreadDay = 0;
	local maxDay = 1;
	if data ~= nil then
		for k,v in pairs(self.sign_binders) do
			local awardData = data.awards[k];
			local dayState = self.activityModel:GetAnniversarySignDaysState(k);
			if dayState == DayState.NoActive then
				
			elseif dayState == DayState.Active then
				if awardData.status == RewardState.CanReceive then
					canCollectDay = k;
				end
				maxDay = k;
			elseif dayState == DayState.CanSign then
				unreadDay = k;
				maxDay = k;
			end
		end
		print("GetDefaultDay ",canCollectDay,unreadDay);
	end
	if unreadDay ~= 0 then
		return unreadDay,maxDay;
	elseif canCollectDay ~= 0 then
		return canCollectDay,maxDay;
	end
	return maxDay,maxDay;
end

--刷新日常状态
function M:RefreshdDayState( ... )
	local data = self.activityModel:GetAnniversaryData();
	if data ~= nil then
		for k,v in pairs(self.sign_binders) do
			local awardData = data.awards[k];
			if awardData ~= nil then
				v.self:SetActive(true);
				v.unRead:SetActive(false);
				v.unCollect:SetActive(false);
				v.finish:SetActive(false);
				v.unlock:SetActive(false);
				local dayState = self.activityModel:GetAnniversarySignDaysState(k);
				if dayState == DayState.NoActive then
					v.unlock:SetActive(true);
				elseif dayState == DayState.Active then
					if awardData.status == RewardState.CanReceive then
						v.unCollect:SetActive(true);
					elseif  awardData.status == RewardState.DoneReceive then
						v.finish:SetActive(true);
					end
				elseif dayState == DayState.CanSign then
					v.unRead:SetActive(true);
				end
			else
				v.self:SetActive(false);
			end
		end
		local maxDay = self:GetDefaultDay();
		local progress = (maxDay-1)/(#self.sign_binders-1);
		self.uiElemsBinder.progressValue.fillAmount = progress;
	end
end

function M:RefreshSelectState( ... )
	for k,v in pairs(self.sign_binders) do
		if k == self.curShowDay then
			v.select:SetActive(true);
			v.normalDay:SetActive(false);
			v.curDay:SetActive(true);
		else
			v.select:SetActive(false);
			v.normalDay:SetActive(true);
			v.curDay:SetActive(false);
		end
	end
end

function M:SetEnvelopeView( day )
	local data = self.activityModel:GetAnniversaryData();
	if data ~= nil then
		local awardData = data.awards[day];
		if awardData ~= nil then
			if awardData.status == RewardState.NotReceive then--可签到
				self.uiElemsBinder.information:SetActive(false);
				self.uiElemsBinder.giftReceived:SetActive(false);
				self.uiElemsBinder.canCollect:SetActive(false);
				self.uiElemsBinder.coverBg:SetActive(true);
				self.uiElemsBinder.cover:SetActive(true);
				self.uiElemsBinder.envelopOpenTitle:SetActive(false);
				self.uiElemsBinder.envelopCloseTitle:SetActive(true);
				self.uiElemsBinder.information.transform.localScale = Vector3.New(InformationScale,InformationScale,InformationScale);
				self.uiElemsBinder.information.transform.localPosition = Vector3.New(InformationPos[1].x,InformationPos[1].y,0);
			elseif awardData.status == RewardState.CanReceive then--可领取
				self.uiElemsBinder.information:SetActive(true);
				self.uiElemsBinder.coverBg:SetActive(false);
				self.uiElemsBinder.cover:SetActive(false);
				self.uiElemsBinder.envelopOpenTitle:SetActive(false);
				self.uiElemsBinder.envelopCloseTitle:SetActive(false);
				self.uiElemsBinder.canCollect:SetActive(true);

				self.uiElemsBinder.tag:SetActive(false);
				self.uiElemsBinder.giftReceived:SetActive(false);
				self.uiElemsBinder.information.transform.localScale = Vector3.New(1,1,1);
				self.uiElemsBinder.information.transform.localPosition = Vector3.New(InformationPos[2].x,InformationPos[2].y,0);
				self.uiElemsBinder.content.text = i18NStr["AnniversarySign_Information_"..day];
			elseif awardData.status == RewardState.DoneReceive then--已领取
				self.uiElemsBinder.information:SetActive(true);
				self.uiElemsBinder.coverBg:SetActive(false);
				self.uiElemsBinder.cover:SetActive(false);
				self.uiElemsBinder.envelopOpenTitle:SetActive(false);
				self.uiElemsBinder.envelopCloseTitle:SetActive(false);
				self.uiElemsBinder.tag:SetActive(true);
				self.uiElemsBinder.giftReceived:SetActive(true);
				self.uiElemsBinder.canCollect:SetActive(false);
				
				self.uiElemsBinder.information.transform.localScale = Vector3.New(1,1,1);
				self.uiElemsBinder.information.transform.localPosition = Vector3.New(InformationPos[2].x,InformationPos[2].y,0);
				self.uiElemsBinder.content.text = i18NStr["AnniversarySign_Information_"..day];
			end
		end
		self.uiElemsBinder.cover_tag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("AnniversarySign", "anniv_letter_tag_"..day);
		self.uiElemsBinder.cover_tag:SetNativeSize();
	end
end

function M:ShowDays(index)
	self.curShowDay = index;
	self:RefreshSelectState();
	self:SetEnvelopeView(self.curShowDay);
end

function M:OnClickDay(gameObject,index)
	if self.curShowDay == index then
		return;
	end
	local dayState = self.activityModel:GetAnniversarySignDaysState(index);
	if dayState == DayState.NoActive then
		return;
	end
	self:ShowDays(index);
end

function M:OnClickDraw()
    self.activityModel:anniversarySign(self.activity_data.activityId)
end

function M:OnCollectReward(go)
	local data = self.activityModel:GetAnniversaryData();
	local award = data.awards[self.curShowDay];
    if award.status == RewardState.CanReceive then
        self.activityModel:receiveAnniversaryAward(self.activity_data.activityId, {award.awardID})
    end
end


--[[
	{"code":0,
	"data":{
	"awards":
	[
	{"awardID":1,"awardInfo":{"itemID":0,"itemNum":0,"itemType":0},"status":0},
	{"awardID":2,"awardInfo":{"itemID":0,"itemNum":0,"itemType":0},"status":0},
	{"awardID":3,"awardInfo":{"itemID":0,"itemNum":0,"itemType":0},"status":0},
	{"awardID":4,"awardInfo":{"itemID":0,"itemNum":0,"itemType":0},"status":0},
	{"awardID":5,"awardInfo":{"itemID":0,"itemNum":0,"itemType":0},"status":0},
	{"awardID":6,"awardInfo":{"itemID":0,"itemNum":0,"itemType":0},"status":0},
	{"awardID":7,"awardInfo":{"itemID":0,"itemNum":0,"itemType":0},"status":0}],
	"isCanSign":true},"message":"ok"}
]]
function M:OnGetAnniversary(data, req_data)
	local day = self:GetDefaultDay();
    self:ShowDays(day);
    self:RefreshdDayState();
    self:SetEnvelopeView(self.curShowDay);
end

function M:OnAnniversarySign(data, req_data)
    --刷新下活动tab红点
    self.activityModel:activityList();
    self.activityModel:getAnniversary(self.activity_data.activityId)
    self.uiElemsBinder.envelopeAni:Play("Envelope",0,0);
end

function M:OnReceiveAnniversaryAward(data, req_data)
    local data = self.activityModel:GetAnniversaryData()
    if data ~= nil then
        for _, award in ipairs(data.awards) do
            if award.awardID == req_data.awardIDs[1] then
                CommonHelper.ShowReward(award.awardInfo);
                break
            end
        end
    end
    
    self.activityModel:getAnniversary(self.activity_data.activityId)
    --刷新下活动tab红点
    self.activityModel:activityList()
end

function M:OnErrCodeActivityEnd(req_data)
    if req_data.activityId == self.activity_data.activityId then
        self:Close()
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
end

return M
