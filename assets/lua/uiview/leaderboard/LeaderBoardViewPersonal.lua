local LeaderBoardOneFanView = require "UIView/LeaderBoard/LeaderBoardOneFanView";
local M = class(LeaderBoardOneFanView)
local MAX_PLAYER_COUNT=100;
function M:OnInit(viewGo)
   self.super.OnInit(self,viewGo);
   self.curSortType = 1;
   self.tagData = nil;
   self.targetChallenges = {};
   self.curFixIndex = 0;
   self.uiElemsBinder.listView.onScrolling = function ( ... )
   		self:CheckSpecialBtnPos();
   end
   --self.listView:SetCenterOnFun(self.uiElemsBinder.swipehandle);
   self.specialInitPos = self.uiElemsBinder.target.transform.localPosition;
   UITools.AddSelfClickHandle(self, self.uiElemsBinder.target, self.FixToTarget)
   UITools.AddSelfClickHandle(self, self.uiElemsBinder.help, self.OnHelp)
   LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
   
end

function M:OnHelp( ... )
	UIHelper.ShowView(UIViewDef.CommonDes, nil, self.tagData.detail)
end

function M:CheckSpecialBtnPos( ... )
	local offset = self.uiElemsBinder.listView.scrollOffset;
	local pos = self.uiElemsBinder.targetTran.position;
	if offset <= -128.26 then
		self.uiElemsBinder.targetTran.position = Vector3.New(pos.x, 0.6317, pos.z);
		self.uiElemsBinder.targetTran:SetParent(self.uiElemsBinder.selfTran);
	else
		self.uiElemsBinder.targetTran:SetParent(self.uiElemsBinder.title);
		self.uiElemsBinder.targetTran.localPosition = self.specialInitPos;
	end
end

--过滤挑战的目标
function M:FilterChallenges( list )
	self.targetChallenges = {};
	for k,v in pairs(list) do
		if v.isTarget then
			table.insert(self.targetChallenges,k);
		end
	end
	if #self.targetChallenges > 0 then
		self.uiElemsBinder.target:SetActive(true);
	else
		self.uiElemsBinder.target:SetActive(false);
	end
end

function M:SetTagData(data)
	self.tagData = data;
end

function M:ChangeLeaderBoardType( ... )
	
end

function M:OnShow()
	self.super.OnShow(self);
	if self.tagData.titleBg ~= "" then
		self.uiElemsBinder.titleImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.LeaderBoard, self.tagData.titleBg);
	end
end

function M:OnClickItemInfo(go,item_info)
	--[[local userID = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID();
	if item_info.data.userID == userID or (item_info.data.isTarget and item_info.data.userID < 0 ) then
		if item_info.data.isTarget and item_info.data.userID ~= userID then
			UIHelper.ShowView(UIViewDef.TxtTips, i18NStr.RANK_PROFILER_HIDE);
		end
		return;
	end]]
	UIHelper.ShowView(UIViewDef.PersonalPopup, item_info.data.userID,4,nil,self.playerIdsList);
end

function M:FixToTarget( ... )
	--self.listView:ScrollTo(20);
	if self.curFixIndex == 0 or self.curFixIndex > #self.targetChallenges then
		self.curFixIndex = 1;
	end
	local index = self.targetChallenges[self.curFixIndex];
	if index - 2 > 0 then
		self.listView:ScrollTo(index-2);
		self.curFixIndex = self.curFixIndex + 1;
	end
end

function M:RefreshData( ... )
	self.leaderBoardModel:readRankInstanceItems(self.tagData.rankID,0,100);
end

function M:RefreshSelfInfo( ... )
	local data = self.leaderBoardModel.autoSettingRankData[self.tagData.rankID];
	if data ~= nil and data.selfItem ~= nil then
		local selfRank = data.selfItem;
		--self.uiElemsBinder.selfPlayer:SetActive(true);
		if selfRank.rank > 0 then
			if selfRank.rank <= 3 then
				self.selfBinderPlayer.specialRankObj:SetActive(true);
				self.selfBinderPlayer.rankObj:SetActive(false);
				self.selfBinderPlayer.realRank:SetActive(false);
				--self.selfBinderPlayer.rank.text = selfRank.rank;
				self.selfBinderPlayer.specialRank.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.LeaderBoard, "rankings_icon_rank"..selfRank.rank);
				self.selfBinderPlayer.specialRank:SetNativeSize();
			else
				self.selfBinderPlayer.realRank:SetActive(true);
				self.selfBinderPlayer.specialRankObj:SetActive(false);
				self.selfBinderPlayer.rankObj:SetActive(false);

				--log("selfRank.rank %s",TableUtil.ToString(selfRank))

				self.selfBinderPlayer.realRank_txt.text = selfRank.rank;
				if selfRank.rank > self.tagData.showCount then
					self.selfBinderPlayer.realRank_txt.text = self.tagData.showCount.."+";
				end
			end
		else--未上榜
			self.selfBinderPlayer.realRank:SetActive(false);
			self.selfBinderPlayer.specialRankObj:SetActive(false);
			self.selfBinderPlayer.rankObj:SetActive(true);
			self.selfBinderPlayer.rank.text = i18NStr.RANK_UNRANKING;
		end



		self.selfBinderPlayer.valIconObj:SetActive(data.settlementKind == EnumDefine.LeaderBoardActivitySortType.AttackDefensePoint);
		if data.settlementKind == EnumDefine.LeaderBoardActivitySortType.First_TIMES then
			self.selfBinderPlayer.fix.text = i18NStr.RANK_ROUND;
			self.selfBinderPlayer.val.text = selfRank.value;
		elseif data.settlementKind == EnumDefine.LeaderBoardActivitySortType.AttackDefensePoint or data.settlementKind == EnumDefine.LeaderBoardActivitySortType.HighestPoint then
			self.selfBinderPlayer.fix.text = "";
			self.selfBinderPlayer.val.text = selfRank.value;
			self.selfBinderPlayer.val.color = Color.New(0.1254902, 0.4156863, 0.6078432, 1);
		else
			self.selfBinderPlayer.fix.text = "PT";
			self.selfBinderPlayer.val.text = selfRank.value/10;
		end 
		
    	local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
		local user_base_data = playerModel:GetHomeUserBaseData(4)
		local playerName = csharp.Util.GetLimitText(self.selfBinderPlayer.name_txt,user_base_data.nickname,321, "...")
		UIHelper.SetCommNameTagShow(self.selfBinderPlayer.commNameShow,self.uiResLoaderCmptCache,playerName,user_base_data.userTag,EnumDefine.NameTagLayoutType.Left)
		--self.selfBinderPlayer.name_txt.text = csharp.Util.GetLimitText(self.selfBinderPlayer.name_txt,user_base_data.nickname,321, "...")
		CommonHelper.LoadTitle(self.selfBinderPlayer.title, user_base_data.titleID, self.uiResLoaderCmptCache)
		local frame_id = user_base_data.profileFrameID;
        CommonHelper.SetAvatarFrame(frame_id,self.selfBinderPlayer.frame,nil,Vector3.New(0.7,0.7,0.7));
		self.selfBinderPlayer.headImg.sprite = UIHelper.LoadCustomHead(user_base_data.headID, user_base_data.roleID, user_base_data.skinID,user_base_data.model, self.uiResLoaderCmptCache);
	end
	local titleKey = self.tagData.titleBg.."Desc";
	local titleDesc = self.uiElemsBinder[titleKey];
	if titleDesc ~= nil then
		titleDesc.gameObject:SetActive(true);
		titleDesc.text = i18NStr[self.tagData.title];
	end
end

function M:OnUpdateRankItem(item_info, data, data_idx)
    item_info.data = data
    item_info.data_idx = data_idx
    local selfRank = data;
    local elemsBinder = item_info.elemsBinder
    if selfRank.rank == -999 then
    	elemsBinder.body:SetActive(false);
    	elemsBinder.empty:SetActive(false);
    	return;
    end
    if selfRank.rank == -1000 then
    	elemsBinder.emptyDesc.text = i18NStr.RANK_EMPTY;
    	elemsBinder.body:SetActive(false);
    	elemsBinder.empty:SetActive(true);
    	return;
    end
    elemsBinder.body:SetActive(true);
    elemsBinder.empty:SetActive(false);
	if selfRank.rank > 0 then
		if selfRank.rank <= 3 then
			elemsBinder.specialRankObj:SetActive(true);
			elemsBinder.rankObj:SetActive(false);
			--self.selfBinderPlayer.rank.text = selfRank.rank;
			elemsBinder.specialRank.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.LeaderBoard, "rankings_icon_rank"..selfRank.rank);
			elemsBinder.specialRank:SetNativeSize();
		else
			elemsBinder.specialRankObj:SetActive(false);
			elemsBinder.rankObj:SetActive(true);
			elemsBinder.rank.text = selfRank.rank;
		end
	else--未上榜
		elemsBinder.specialRankObj:SetActive(false);
		elemsBinder.rankObj:SetActive(true);
		elemsBinder.rank.text = i18NStr.RANK_UNRANKING;
	end
	local userID = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID();
	if selfRank.userID == userID then
		elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.LeaderBoard, "rankings_di_ziji_1");
		elemsBinder.self:SetActive(true);
		local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
		local user_base_data = playerModel:GetHomeUserBaseData(4)
		local playerName = csharp.Util.GetLimitText(elemsBinder.name_txt,user_base_data.nickname,321, "...")
		UIHelper.SetCommNameTagShow(elemsBinder.commNameShow,self.uiResLoaderCmptCache,playerName,user_base_data.userTag,EnumDefine.NameTagLayoutType.Left)
		--elemsBinder.name_txt.text = csharp.Util.GetLimitText(elemsBinder.name_txt,user_base_data.nickname,321, "...")
		local frame_id = user_base_data.profileFrameID;
        CommonHelper.SetAvatarFrame(frame_id,elemsBinder.frame,nil,Vector3.New(0.7,0.7,0.7));
		elemsBinder.headImg.sprite = UIHelper.LoadCustomHead(user_base_data.headID, user_base_data.roleID, user_base_data.skinID,user_base_data.model, self.uiResLoaderCmptCache);
	else
		local show_nick_name = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,selfRank)
		if selfRank.isTarget then
			elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.LeaderBoard, "rankings_frame_list_npc");
		else
			elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.LeaderBoard, "rankings_di_tongyong_"..(data_idx % 2 + 1) % 2 + 1)
		end
		elemsBinder.self:SetActive(false);
		UIHelper.SetCommNameTagShow(elemsBinder.commNameShow,self.uiResLoaderCmptCache,show_nick_name,selfRank.userTag,EnumDefine.NameTagLayoutType.Left)
		--elemsBinder.name_txt.text = csharp.Util.GetLimitText(elemsBinder.name_txt,show_nick_name,321, "...")
		elemsBinder.headImg.sprite = UIHelper.LoadCustomHead(selfRank.headID ,selfRank.roleID, selfRank.skinID,selfRank.model, self.uiResLoaderCmptCache);
		local frame_id = selfRank.profileFrameID;
	    CommonHelper.SetAvatarFrame(frame_id,elemsBinder.frame,nil,Vector3.New(0.7,0.7,0.7));
	end
	if selfRank.isTarget then
		elemsBinder.tag:SetActive(true);
		elemsBinder.name_txt.color = Color.New(0.972549, 1, 0.2705882, 1);
	else
		elemsBinder.tag:SetActive(false);
		elemsBinder.name_txt.color = Color.New(0.07058824, 0.1215686, 0.2666667, 1);
	end
	elemsBinder.bg:SetNativeSize();
	
	CommonHelper.LoadTitle(elemsBinder.title, selfRank.titleID, self.uiResLoaderCmptCache)
	local mainData = self.leaderBoardModel.autoSettingRankData[self.tagData.rankID];
	if mainData.settlementKind == EnumDefine.LeaderBoardActivitySortType.First_TIMES then
		elemsBinder.fix.text = i18NStr.RANK_ROUND;
		elemsBinder.val.text = selfRank.value;
	elseif mainData.settlementKind == EnumDefine.LeaderBoardActivitySortType.AttackDefensePoint or mainData.settlementKind == EnumDefine.LeaderBoardActivitySortType.HighestPoint then
		elemsBinder.fix.text = "";
		elemsBinder.val.text = selfRank.value;
		elemsBinder.val.color = Color.New(0.1254902, 0.4156863, 0.6078432, 1);
	else
		elemsBinder.fix.text = "PT";
		elemsBinder.val.text = selfRank.value/10;
	end
	elemsBinder.valIconObj:SetActive(mainData.settlementKind == EnumDefine.LeaderBoardActivitySortType.AttackDefensePoint);

end

function M:SetIsEmpty(isEmpty)
	if isEmpty then
		self.uiElemsBinder.empty:SetActive(true)
		self.uiElemsBinder.scrollbarVertical:SetActive(false)
		self.uiElemsBinder.viewBg:SetActive(false)
		self.uiElemsBinder.selfPlayer:SetActive(false)
	else
		self.uiElemsBinder.empty:SetActive(false)
		self.uiElemsBinder.scrollbarVertical:SetActive(true)
		self.uiElemsBinder.viewBg:SetActive(true)
		self.uiElemsBinder.selfPlayer:SetActive(true)
	end
end

function M:OnRespRankData(data, req_data)
	self.playerIdsList = {}
	for i,v in pairs(data.items) do
		table.insert(self.playerIdsList,v.userID)
	end
	if req_data.rankID == self.tagData.rankID then
		if #data.items > 0 then
			--[[if #data.items < self.tagData.showCount then
				self:InsertLastPlayer(data.items,2);
			end]]
			--self:InsertEmptyPlayer(data.items,2);
			self:SetIsEmpty(false)
		else
			self:SetIsEmpty(true)
		end
		self.listView:UpdateListData(data.items,true);
		self:FilterChallenges(data.items);
		self:RefreshSelfInfo();
		if self.firstShow == false then
			self.timerTable:Append(function()
				self:PlayItemAnima();
			end,0.03,1);
		end
		self.firstShow = false;
	end
end


--订阅事件
function M:OnInitEvent()
	self.super.OnInitEvent(self);
    Event.AddSelfListener(self, NetEvt.respRankInstanceItems, self.OnRespRankData)
    
end

function M:OnUpdate( ... )
	self.super.OnUpdate(self);
	if self.IsShow and self.uiElemsBinder.remainTime ~= nil and self.tagData.endAt ~= nil then
		local remainTime = CommonHelper.GetRemainTime(self.tagData.endAt);
		local date = DateUtil.Sec2DHMS(remainTime);--{day = day, hour = hour, min = min, sec = sec}
		if date.day > 0 then
			self.uiElemsBinder.remainTime.text = string.format(i18NStr.RANK_TIME_REMAIN_DAY,date.day,date.hour,date.min);
		else
			self.uiElemsBinder.remainTime.text = string.format(i18NStr.RANK_TIME_REMAIN_HOUR,date.hour,date.min);
		end
	end
end


return M;