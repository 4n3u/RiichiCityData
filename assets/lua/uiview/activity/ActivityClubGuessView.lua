local Json = require "cjson"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase);
local TimerTable = require "Common/TimerTable"
local GuessState = 
{
	Ready=1,--准备阶段，竞猜阶段
	GuessEnd=2,--竞猜结束，等待游戏开始阶段
	Doing=3,--游戏进行中阶段。还未结束（结果未出）
	GameEnd = 4,--游戏已结束。竞猜结果已出
}
local imgColor = {
	Color.New(1, 1, 1, 1),
    Color.New(1, 1, 1, 1),
}
local activityConfig = 
{
	[15004]={index=1,room_id=3220131,ruler="ACTIVITY_CUP_RULER"},

	[15005]={index=2,room_id=3220006,ruler="ACTIVITY_CUP_RULER_1"},

	[15006]={index=3,room_id=4301817,ruler="ACTIVITY_CUP_RULER_2"},

}
function M:ctor( ... )
	
end

function M:OnInit(viewGo)
   self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader);
   self.guessBinders = {};
   self.curSelect = 0;
   self.activity_data = nil;
   self.activityModel = nil;
   self.activtyDetail = nil;
   self.timerTable = nil
end

function M:OnShow(activity_data)
	self.timerTable = TimerTable.new()
 	self.activity_data = activity_data;
 	if self.activityModel == nil then
 		self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity);
 	end
 	for k,v in pairs(self.uiElemsBinder.GuessList) do
		v:SetActive(true)
	end
 	self.uiElemsBinder.title.gameObject:SetActive(true);
 	self.activityModel:readFangCups(self.activity_data.activityId);
end

function M:RefeshSelectState( ... )
	for i,v in ipairs(self.guessBinders) do
		if i == self.curSelect then
			v.select:SetActive(true);
		else
			v.select:SetActive(false);
		end
	end
end

--[[
	"data": [
        {
            "activityEndAt": 1659279600,
            "activityID": 15001,
            "gameAwards": [
                {
                    "category": 0,
                    "count": 9999,
                    "itemId": 10002
                }
            ],
            "gameStartAt": 1659081600,
            "matchID": 100000,
            "players": [
                {
                    "maxScore": 0,
                    "quizRatio": 0,
                    "rank": 0,
                    "totalScore": 0,
                    "userID": 1001
                },
                {
                    "maxScore": 0,
                    "quizRatio": 0,
                    "rank": 0,
                    "totalScore": 0,
                    "userID": 1002
                }
            ],
            "quizAwards": [
                {
                    "category": 0,
                    "count": 999,
                    "itemId": 10002
                }
            ],
            "quizEndAt": 1659063600,
            "quizUserID": 0,
            "status": 1
        }
    ],
]]
function M:FillViewInfo( data )
	print("FillViewInfo ",Json.encode(data));
	self.activtyDetail = data[1];
	self.uiElemsBinder.guess:SetActive(false);
	self.uiElemsBinder.state.gameObject:SetActive(false);
	self.uiElemsBinder.result.gameObject:SetActive(false);
	local winner = nil;
	
	for i,v in ipairs(self.activtyDetail.players) do
		-- self.uiElemsBinder.GuessList[i]:SetActive(true)
		self.guessBinders[i].win:SetActive(false);
		local avatorRes = "event_Cup_panel_"..activityConfig[self.activity_data.activityId].index.."_"..i;
		self.guessBinders[i].bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityCupGuess", avatorRes)
		self.guessBinders[i].bg:SetNativeSize()
		self.guessBinders[i].bg.color = imgColor[1];
		if self.guessBinders[i].nickName ~= nil then
			self.guessBinders[i].nickName.text = v.nickname;
		end
		if self.activtyDetail.status == GuessState.Ready and self.activtyDetail.quizUserID <= 0 then
			self.guessBinders[i].rateBg:SetActive(false);
		else
			if self.activtyDetail.status == GuessState.GameEnd then
				self.guessBinders[i].rateBg:SetActive(false);
				if v.rank == 1 then
					self.guessBinders[i].win:SetActive(true);
					winner = v;
				else
					self.guessBinders[i].bg.color = imgColor[2];
				end
			else
				self.guessBinders[i].rateBg:SetActive(true);
				self.guessBinders[i].rate.text = v.quizRatio.."%";
			end
		end
		if self.activtyDetail.quizUserID == v.userID then
			self.curSelect = i;
		end
	end
	if self.activtyDetail.status == GuessState.Ready or self:CanGuess() then
		if self.activtyDetail.quizUserID > 0 then--已竞猜
			self.uiElemsBinder.state.gameObject:SetActive(true);
			local sprite = LocalizationUtil.GetLanSprite("event_Cup_banner_text_jiangli", EnumDefine.AtlasName.ActivityCupGuess, self.uiResLoaderCmptCache)
	        if sprite then
	            self.uiElemsBinder.state.sprite = sprite;
	            self.uiElemsBinder.state:SetNativeSize();
	        end
	        sprite = LocalizationUtil.GetLanSprite("event_Cup_banner_text_kaishi"..activityConfig[self.activity_data.activityId].index, EnumDefine.AtlasName.ActivityCupGuess, self.uiResLoaderCmptCache)
	        if sprite then
	            self.uiElemsBinder.gameEnd.sprite = sprite;
	            self.uiElemsBinder.gameEnd:SetNativeSize();
	        end
		else--可竞猜
			self.uiElemsBinder.guess:SetActive(true);
			self.uiElemsBinder.disableGuessImage:SetActive(false);
			self.uiElemsBinder.guessImage:SetActive(true);
			sprite = LocalizationUtil.GetLanSprite("event_Cup_banner_text_jingcaiqian"..activityConfig[self.activity_data.activityId].index, EnumDefine.AtlasName.ActivityCupGuess, self.uiResLoaderCmptCache)
	        if sprite then
	            self.uiElemsBinder.gameEnd.sprite = sprite;
	            self.uiElemsBinder.gameEnd:SetNativeSize();
	        end
		end
	elseif  self.activtyDetail.status == GuessState.GuessEnd then
		if self.activtyDetail.quizUserID > 0 then
			self.uiElemsBinder.state.gameObject:SetActive(true);
			local sprite = LocalizationUtil.GetLanSprite("event_Cup_banner_text_jiangli", EnumDefine.AtlasName.ActivityCupGuess, self.uiResLoaderCmptCache)
	        if sprite then
	            self.uiElemsBinder.state.sprite = sprite;
	            self.uiElemsBinder.state:SetNativeSize();
	        end
	        sprite = LocalizationUtil.GetLanSprite("event_Cup_banner_text_kaishi"..activityConfig[self.activity_data.activityId].index, EnumDefine.AtlasName.ActivityCupGuess, self.uiResLoaderCmptCache)
	        if sprite then
	            self.uiElemsBinder.gameEnd.sprite = sprite;
	            self.uiElemsBinder.gameEnd:SetNativeSize();
	        end
		else
			self.uiElemsBinder.guess:SetActive(false);
			self.uiElemsBinder.disableGuessImage:SetActive(true);
			self.uiElemsBinder.guessImage:SetActive(false);
			sprite = LocalizationUtil.GetLanSprite("event_Cup_banner_text_jiezhi", EnumDefine.AtlasName.ActivityCupGuess, self.uiResLoaderCmptCache)
	        if sprite then
	            self.uiElemsBinder.gameEnd.sprite = sprite;
	            self.uiElemsBinder.gameEnd:SetNativeSize();
	        end
		end
	elseif  self.activtyDetail.status == GuessState.Doing then
		if self.activtyDetail.quizUserID > 0 then
			self.uiElemsBinder.state.gameObject:SetActive(true);
			local sprite = LocalizationUtil.GetLanSprite("event_Cup_banner_text_jiangli", EnumDefine.AtlasName.ActivityCupGuess, self.uiResLoaderCmptCache)
	        if sprite then--猜中
	            self.uiElemsBinder.state.sprite = sprite;
	            self.uiElemsBinder.state:SetNativeSize();
	        end
	        sprite = LocalizationUtil.GetLanSprite("event_Cup_banner_text_kaishi"..activityConfig[self.activity_data.activityId].index, EnumDefine.AtlasName.ActivityCupGuess, self.uiResLoaderCmptCache)
	        if sprite then
	            self.uiElemsBinder.gameEnd.sprite = sprite;
	            self.uiElemsBinder.gameEnd:SetNativeSize();
	        end
		else
			self.uiElemsBinder.guess:SetActive(false);
			self.uiElemsBinder.disableGuessImage:SetActive(true);
			self.uiElemsBinder.guessImage:SetActive(false);
			sprite = LocalizationUtil.GetLanSprite("event_Cup_banner_text_jiezhi", EnumDefine.AtlasName.ActivityCupGuess, self.uiResLoaderCmptCache)
	        if sprite then
	            self.uiElemsBinder.gameEnd.sprite = sprite;
	            self.uiElemsBinder.gameEnd:SetNativeSize();
	        end
		end
	elseif  self.activtyDetail.status == GuessState.GameEnd then
		self.uiElemsBinder.state.gameObject:SetActive(true);
		local sprite = nil;
		local resName = "";
		if winner ~= nil and winner.userID == self.activtyDetail.quizUserID then--猜中
			sprite = LocalizationUtil.GetLanSprite("event_Cup_banner_text_caizhong", EnumDefine.AtlasName.ActivityCupGuess, self.uiResLoaderCmptCache)
	        if sprite then
	            self.uiElemsBinder.state.sprite = sprite;
	            self.uiElemsBinder.state:SetNativeSize();
	        end
		else
			-- if self.activtyDetail.quizUserID > 0 then
				sprite = LocalizationUtil.GetLanSprite("event_Cup_banner_text_weicaizhong", EnumDefine.AtlasName.ActivityCupGuess, self.uiResLoaderCmptCache)
		        if sprite then
		            self.uiElemsBinder.state.sprite = sprite;
		            self.uiElemsBinder.state:SetNativeSize();
		        end
			-- else
			-- 	self.uiElemsBinder.state.gameObject:SetActive(false);
			-- 	self.uiElemsBinder.guess:SetActive(false);
			-- 	self.uiElemsBinder.disableGuessImage:SetActive(true);
			-- 	self.uiElemsBinder.guessImage:SetActive(false);
			-- end
		end
		sprite = LocalizationUtil.GetLanSprite("event_Cup_banner_text_over", EnumDefine.AtlasName.ActivityCupGuess, self.uiResLoaderCmptCache)
	    if sprite then
	       self.uiElemsBinder.gameEnd.sprite = sprite;
	       self.uiElemsBinder.gameEnd:SetNativeSize();
	    end
	end
	local titleRes = "event_Cup_banner_title1";
	if self.activtyDetail.status == GuessState.GameEnd then--结果
		titleRes = "event_Cup_banner_title2";
	end
	local sprite = LocalizationUtil.GetLanSprite(titleRes, EnumDefine.AtlasName.ActivityCupGuess, self.uiResLoaderCmptCache)
	if sprite then
		self.uiElemsBinder.title.gameObject:SetActive(true);
		self.uiElemsBinder.titleAnimator:Play("ActivityClubGuessPanel",0,0);
	    self.uiElemsBinder.title.sprite = sprite;
	    self.uiElemsBinder.title:SetNativeSize();
	else
		self.uiElemsBinder.title.gameObject:SetActive(false);
	end
	self:RefeshSelectState();
end

function M:GuessResp(data)
	self.activityModel:readFangCups(self.activity_data.activityId);
	if data ~= nil and #data > 0 then
		CommonHelper.ShowReward(data);
	end
end
function M:ShowRulerView( ... )
	self.uiElemsBinder.ruleView:SetActive(true);
	self.uiElemsBinder.ruleViewAnimator:Play("open_common",0,0)
	local config = activityConfig[self.activity_data.activityId]
	self.uiElemsBinder.content.text = i18NStr[config.ruler]
end
function M:CloseRulerView( ... )
	self.uiElemsBinder.ruleViewAnimator:Play("close_common",0,0)
	self.timerTable:Append(function ( ... )
		self.uiElemsBinder.ruleView:SetActive(false);
	end,0.3,1)
end
--是否能猜
function M:CanGuess( ... )
	local endTime = self.activtyDetail.quizEndAt;
	local serverTime = os.time() - self.activityModel.clientStartTime + self.activity_data.currentTime;
	if serverTime > endTime then
		return false;
	end
	if self.activtyDetail.quizUserID ~= 0 then
		return false;
	end
	return true;
end

function M:OnGuess( go )
	if self:CanGuess() == false then
		CommonHelper.ShowTxtTips(i18NStr.ACTIVITY_CUP_GUESS_END);
		self.activtyDetail.status = GuessState.Doing;
		self:FillViewInfo({self.activtyDetail});
		return;
	end
	if self.curSelect <= 0 then
		CommonHelper.ShowConfirm1(i18NStr.ACTIVITY_CUP_ERROR, nil);
		return;
	end
	local player = self.activtyDetail.players[self.curSelect];
	if player ~= nil then
		self.activityModel:quizFangCup(self.activity_data.activityId,player.userID);
	end
end

function M:OnSelect(go,type)
	if self.activtyDetail == nil then
		return;
	end
	if self:CanGuess() == false then
		return;
	end
	if self.activtyDetail.quizUserID > 0 then
		return;
	end
	self.curSelect = type;
	self:RefeshSelectState();
end

function M:ReqEnterMatch()
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    matchModel:enterSelfBuild(activityConfig[self.activity_data.activityId].room_id)
end

function M:OnWatch( ... )
	self:ReqEnterMatch();
end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.readFangCups, self.FillViewInfo)
    Event.AddSelfListener(self, NetEvt.quizFangCup, self.GuessResp)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.guess, self.OnGuess)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.help, self.ShowRulerView)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeRule, self.CloseRulerView)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.ruleBlock, self.CloseRulerView)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.watch, self.OnWatch)
    Event.AddSelfListener(self, NetEvt.enterSelfBuild, self.OnEnterSelfBuild)
    for i,v in ipairs(self.uiElemsBinder.GuessList) do
    	self.guessBinders[i] = CommonHelper.GetUIElemBinder(v);
    	UITools.AddSelfClickHandle(self, v, self.OnSelect,i);
    end
end

function M:OnEnterSelfBuild()
	UIHelper.HideView(UIViewDef.Activity)
    UIHelper.ShowView(UIViewDef.TournamentBuild,2,UIViewDef.Activity,self.activity_data)
end


--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
	if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()

    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    for i,v in ipairs(self.guessBinders) do
    	LocalizationUtil.UpdateUILanguage(v);
    end
   -- uiElemsBinder.adTxt.text = i18NStr.SIGN_AD_TIP
end

return M;