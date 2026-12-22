local LeaderBoardOneFanView = require "UIView/LeaderBoard/LeaderBoardOneFanView";
local UIListView = require "UIView/Common/UIListView";
local M = class(LeaderBoardOneFanView)
local joinColor = {
    Color.New(27 / 255, 43 / 255, 104/255, 1),
    Color.New(131 / 255, 140 / 255, 192 / 255, 1),
}
local cache_vec3 = Vector3.New(0, 0, 0)
local MAX_PLAYER_COUNT=100;
function M:OnInit(viewGo)
   self.super.OnInit(self,viewGo);
   self.LEADERBOARD_TYPE = EnumDefine.LeaderBoardServerType.OneFan_Four;
   self.detailTeamView = nil;
   self.tagData = nil;
   self.curCheckGroupId = 0;
   self.curGroupName = "";
   self.teamDetailUIBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.teamDetailRankView);
   self.teamDetailUIBinder.listView.onScrolling = function ( ... )
   		self:CheckSpecialBtnPos();
   end
   self.selfDetailBinderPlayer = CommonHelper.GetUIElemBinder(self.teamDetailUIBinder.selfPlayer);
   self.detailListView = UIListView.new(self.teamDetailUIBinder.listView, self.OnInitDetailRankItem, self.OnUpdateDetailRankItem, self);
   self.specialInitPos = self.teamDetailUIBinder.back.transform.localPosition;
   UITools.AddSelfClickHandle(self, self.teamDetailUIBinder.back, self.BackToTeam)
   UITools.AddSelfClickHandle(self, self.uiElemsBinder.help, self.OnHelp)
   UITools.AddSelfClickHandle(self, self.teamDetailUIBinder.help, self.OnHelp)
   LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
   LocalizationUtil.UpdateUILanguage(self.teamDetailUIBinder)
end

function M:OnHelp()
	UIHelper.ShowView(UIViewDef.CommonDes, nil, self.tagData.detail)
end

function M:CheckSpecialBtnPos( ... )
	local offset = self.teamDetailUIBinder.listView.scrollOffset;
	local pos = self.teamDetailUIBinder.backTran.position;
	if offset <= -128.26 then
		self.teamDetailUIBinder.backTran.position = Vector3.New(pos.x, 0.6317, pos.z);
		self.teamDetailUIBinder.backTran:SetParent(self.teamDetailUIBinder.selfTran);
	else
		self.teamDetailUIBinder.backTran:SetParent(self.teamDetailUIBinder.title);
		self.teamDetailUIBinder.backTran.localPosition = self.specialInitPos;
	end
end

function M:SetTagData(data)
	self.tagData = data;
end

function M:ChangeLeaderBoardType( ... )
	
end

function M:OnClose()
	self.super.OnClose(self);
	self.uiElemsBinder.teamDetailRankView:SetActive(false);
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

	elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.LeaderBoard, "rankings_di_tongyong_"..(data_idx % 2 + 1) % 2 + 1);
	elemsBinder.self:SetActive(false);
	elemsBinder.name_txt.text = selfRank.groupName;
	elemsBinder.bg:SetNativeSize();
	
	
	local mainData = self.leaderBoardModel.autoSettingRankData[self.tagData.subRanks[1].rankID].data;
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
	if selfRank.groupID == mainData.selfItem.groupID then
		elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.LeaderBoard, "rankings_di_ziji_1");
		elemsBinder.self:SetActive(true);
	else
		elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.LeaderBoard, "rankings_di_tongyong_"..(data_idx % 2 + 1) % 2 + 1)
		elemsBinder.self:SetActive(false);
	end

end


function M:OnInitDetailRankItem(itemGo )
	local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.body, self.OnDetailClickItemInfo, item_info)
    return item_info
end

function M:OnUpdateDetailRankItem( item_info, data, data_idx )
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
		elemsBinder.headImg.sprite = UIHelper.LoadCustomHead(user_base_data.headID,user_base_data.roleID, user_base_data.skinID, user_base_data.model,self.uiResLoaderCmptCache);
	else
		local show_nick_name = csharp.Util.GetLimitText(elemsBinder.name_txt,selfRank.nickname,321, "...")
		UIHelper.SetCommNameTagShow(elemsBinder.commNameShow,self.uiResLoaderCmptCache,show_nick_name,selfRank.userTag,EnumDefine.NameTagLayoutType.Left)
		elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.LeaderBoard, "rankings_di_tongyong_"..(data_idx % 2 + 1) % 2 + 1)
		elemsBinder.self:SetActive(false);
		--elemsBinder.name_txt.text = csharp.Util.GetLimitText(elemsBinder.name_txt,selfRank.nickname,321, "...")
		elemsBinder.headImg.sprite = UIHelper.LoadCustomHead(selfRank.headID, selfRank.roleID, selfRank.skinID,selfRank.model, self.uiResLoaderCmptCache);
		local frame_id = selfRank.profileFrameID;
	    CommonHelper.SetAvatarFrame(frame_id,elemsBinder.frame,nil,Vector3.New(0.7,0.7,0.7));
	end
	elemsBinder.teamName.text = self.curGroupName;
	elemsBinder.bg:SetNativeSize();
	
	CommonHelper.LoadTitle(elemsBinder.title, selfRank.titleID, self.uiResLoaderCmptCache)
	
	local mainData = self.leaderBoardModel.autoSettingRankData[self.tagData.subRanks[1].rankID].data;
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

function M:RefreshDetailSelfInfo(groupID)
	local data = self.leaderBoardModel.autoSettingRankData[self.tagData.subRanks[1].rankID];
	if data ~= nil then
		data = data.groupData[groupID];
	end
	if data ~= nil and data.selfItem ~= nil then
		local selfRank = data.selfItem;
		self.uiElemsBinder.selfPlayer:SetActive(true);
		if selfRank.rank > 0 then
			if selfRank.rank <= 3 then
				self.selfDetailBinderPlayer.specialRankObj:SetActive(true);
				self.selfDetailBinderPlayer.rankObj:SetActive(false);
				self.selfDetailBinderPlayer.realRank:SetActive(false);
				self.selfDetailBinderPlayer.specialRank.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.LeaderBoard, "rankings_icon_rank"..selfRank.rank);
				self.selfDetailBinderPlayer.specialRank:SetNativeSize();
			else
				self.selfDetailBinderPlayer.realRank:SetActive(true);
				self.selfDetailBinderPlayer.specialRankObj:SetActive(false);
				self.selfDetailBinderPlayer.rankObj:SetActive(false);

				log("selfRank.rank %s",TableUtil.ToString(selfRank))

				self.selfDetailBinderPlayer.realRank_txt.text = selfRank.rank;
				if selfRank.rank > 999 then
					self.selfDetailBinderPlayer.realRank_txt.text = "999+";
				end
			end
		else--未上榜
			self.selfDetailBinderPlayer.realRank:SetActive(false);
			self.selfDetailBinderPlayer.specialRankObj:SetActive(false);
			self.selfDetailBinderPlayer.rankObj:SetActive(true);
			self.selfDetailBinderPlayer.rank.text = i18NStr.RANK_UNRANKING;
		end

		
		if data.settlementKind == EnumDefine.LeaderBoardActivitySortType.First_TIMES then
			self.selfDetailBinderPlayer.fix.text = i18NStr.RANK_ROUND;
			self.selfDetailBinderPlayer.val.text = selfRank.value;
		elseif data.settlementKind == EnumDefine.LeaderBoardActivitySortType.AttackDefensePoint or data.settlementKind == EnumDefine.LeaderBoardActivitySortType.HighestPoint then
			self.selfDetailBinderPlayer.fix.text = "";
			self.selfDetailBinderPlayer.val.text = selfRank.value;
			self.selfDetailBinderPlayer.val.color = Color.New(0.1254902, 0.4156863, 0.6078432, 1);
		else
			self.selfDetailBinderPlayer.fix.text = "PT";
			self.selfDetailBinderPlayer.val.text = selfRank.value/10;
		end
		self.selfDetailBinderPlayer.valIconObj:SetActive(data.settlementKind == EnumDefine.LeaderBoardActivitySortType.AttackDefensePoint);
		if selfRank.groupName ~= "" then
			self.selfDetailBinderPlayer.teamName.text = selfRank.groupName
		else
			self.selfDetailBinderPlayer.teamName.text = i18NStr.RANK_UNJOIN;
		end
    	local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
		local user_base_data = playerModel:GetHomeUserBaseData(4)
		local playerName = csharp.Util.GetLimitText(self.selfDetailBinderPlayer.name_txt,user_base_data.nickname,321, "...")
		UIHelper.SetCommNameTagShow(self.selfDetailBinderPlayer.commNameShow,self.uiResLoaderCmptCache,playerName,user_base_data.userTag,EnumDefine.NameTagLayoutType.Left)
		--self.selfDetailBinderPlayer.name_txt.text = csharp.Util.GetLimitText(self.selfDetailBinderPlayer.name_txt,user_base_data.nickname,321, "...")
		CommonHelper.LoadTitle(self.selfDetailBinderPlayer.title, user_base_data.titleID, self.uiResLoaderCmptCache)
		local frame_id = user_base_data.profileFrameID;
        CommonHelper.SetAvatarFrame(frame_id,self.selfDetailBinderPlayer.frame,nil,Vector3.New(0.7,0.7,0.7));
		self.selfDetailBinderPlayer.headImg.sprite = UIHelper.LoadCustomHead(user_base_data.headID,user_base_data.roleID, user_base_data.skinID,user_base_data.model, self.uiResLoaderCmptCache);
	end
	local titleKey = self.tagData.titleBg.."Desc";
	local titleDesc = self.teamDetailUIBinder[titleKey];
	if titleDesc ~= nil then
		titleDesc.gameObject:SetActive(true);
		titleDesc.text = i18NStr[self.tagData.title];
	end
end

function M:OnDetailClickItemInfo(go,item_info)
	local userID = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID();
	if item_info.data.userID == userID then
		--return;
	end
	UIHelper.ShowView(UIViewDef.PersonalPopup, item_info.data.userID,4,nil,self.playerIdsList);
end

function M:OnClickItemInfo(go,item_info)
	
	self.curGroupName = item_info.data.groupName;
	self.curCheckGroupId = item_info.data.groupID;
	self:ShowTeamDetail(item_info.data.groupID);
end

function M:OnShow()
	self.super.OnShow(self);
	if self.tagData.titleBg ~= "" then
		self.uiElemsBinder.titleImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.LeaderBoard, self.tagData.titleBg);
	end
end

--显示队伍详细信息
function M:ShowTeamDetail(groupID)
	self.leaderBoardModel:readRankGroupUsers(self.tagData.subRanks[1].rankID,0,100,groupID);
end

function M:BackToTeam( ... )
	self.uiElemsBinder.teamDetailRankView:SetActive(false);
	self.ViewGo:SetActive(true);
end

function M:RefreshData( ... )
	self.leaderBoardModel:readRankGroupItems(self.tagData.subRanks[1].rankID,0,100);
end

function M:RefreshSelfInfo( ... )
	local subRankData = self.tagData.subRanks[1];
	local data = self.leaderBoardModel.autoSettingRankData[subRankData.rankID];
	if data ~= nil then
		data = data.data;
	end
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

				log("selfRank.rank %s",TableUtil.ToString(selfRank))

				self.selfBinderPlayer.realRank_txt.text = selfRank.rank;
				if selfRank.rank > subRankData.showCount then
					self.selfBinderPlayer.realRank_txt.text = subRankData.showCount.."+";
				end
			end
		else--未上榜
			self.selfBinderPlayer.realRank:SetActive(false);
			self.selfBinderPlayer.specialRankObj:SetActive(false);
			self.selfBinderPlayer.rankObj:SetActive(true);
			self.selfBinderPlayer.rank.text = i18NStr.RANK_UNRANKING;
		end

	
		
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
		self.selfBinderPlayer.valIconObj:SetActive(data.settlementKind == EnumDefine.LeaderBoardActivitySortType.AttackDefensePoint);
		if selfRank.groupName == "" then
			self.selfBinderPlayer.name_txt.text = i18NStr.RANK_UNJOIN;
		else
			self.selfBinderPlayer.name_txt.text = selfRank.groupName;
		end
	end
	local titleKey = self.tagData.titleBg.."Desc";
	local titleDesc = self.uiElemsBinder[titleKey];
	if titleDesc ~= nil then
		titleDesc.gameObject:SetActive(true);
		titleDesc.text = i18NStr[self.tagData.title];
	end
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
	if req_data.rankID == self.tagData.subRanks[1].rankID then
		if #data.items > 0 then
			-- if #data.items < MAX_PLAYER_COUNT then
			-- 	self:InsertLastPlayer(data.items,2);
			-- end
			--self:InsertEmptyPlayer(data.items,2);
			self:SetIsEmpty(false)
		else
			self:SetIsEmpty(true)
		end
		self.listView:UpdateListData(data.items,true);
		self:RefreshSelfInfo();
		if self.firstShow == false then
			self.timerTable:Append(function()
				self:PlayItemAnima();
			end,0.03,1);
		end
		self.firstShow = false;
	end
end

function M:OnRespGroupUser(data,req_data)
	if self.ViewGo.activeSelf then
		-- if #data.items < MAX_PLAYER_COUNT then
		-- 	self:InsertLastPlayer(data.items,2);
		-- end
		--self:InsertEmptyPlayer(data.items,2);
		self.playerIdsList = {}
		for i,v in pairs(data.items) do
			table.insert(self.playerIdsList,v.userID)
		end
		self.uiElemsBinder.teamDetailRankView:SetActive(true);
		self.detailListView:UpdateListData(data.items,true);
		self:RefreshDetailSelfInfo(req_data.groupID);
		self.ViewGo:SetActive(false);
	end
end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.respRankGroupItems, self.OnRespRankData)
    Event.AddSelfListener(self, NetEvt.respRankGroupUsers, self.OnRespGroupUser)
end

function M:OnUpdate()
	--[[if self.listView ~= nil then
		self.uiElemsBinder.title.localPosition = cache_vec3:Set(self.titleInitPos.x, self.titleInitPos.y-self.listView.list_view.scrollOffset, 0);
		self.teamDetailUIBinder.title.localPosition = cache_vec3:Set(self.titleInitPos.x, self.titleInitPos.y-self.detailListView.list_view.scrollOffset, 0);
	end]]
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