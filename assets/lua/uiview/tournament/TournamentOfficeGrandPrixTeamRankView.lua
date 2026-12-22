local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local M = class(UIViewBase);
local StageList = {"BEST 128","BEST 64","BEST 32","BEST 16","GRAND_PRIX_MATCHING_SemiFinals","GRAND_PRIX_MATCHING_Final"};
local json = require 'cjson'
local tabColor = {
    Color.New(1, 1, 1, 1),
    Color.New(56 / 255, 78 / 255, 139 / 255, 1),
}
function M:ctor( ... )
	
end

function M:OnInit(viewGo)
   self.curShowIndex = 1;--界面索引
   self.room_over = nil;
   self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
   local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
   local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
   self.matchModel = matchModel
   self.replayModel = replayModel
   self.orinRankData = nil;
   self.orinPaiPuData = nil;
   self.rankData = nil;
   self.paiPuData = nil;
   self.curShowStage=1;--阶段索引
   self.curShowTeam=1;--队伍索引
   self.curMaxStage = 1;
   self.rank_list_view = SimpleListView.new(self.uiElemsBinder.rankContent, self.uiElemsBinder.rankItem, self.OnInitRankItem, self.OnUpdateRankItem, self)
   self.watch_list_view = SimpleListView.new(self.uiElemsBinder.watchContent, self.uiElemsBinder.watchItem, self.OnInitWatchItem, self.OnUpdateWatchItem, self)
   self.tab_list_8 = MultiToggleComp.new(self.uiElemsBinder.tab_list_8, 1, tabColor, self.OnSelectTab, self)
   self.tab_list_4 = MultiToggleComp.new(self.uiElemsBinder.tab_list_4, 1, tabColor, self.OnSelectTab, self)
   self.tab_list_2 = MultiToggleComp.new(self.uiElemsBinder.tab_list_2, 1, tabColor, self.OnSelectTab, self)
   self.tab_list_1 = MultiToggleComp.new(self.uiElemsBinder.tab_list_1, 1, tabColor, self.OnSelectTab, self)
end

function M:GetTagCount( ... )
	if EnumDefine.GrandPrix.GroupCount[self.curShowStage+1] == nil then
		return EnumDefine.GrandPrix.GroupCount[2];
	end
	return EnumDefine.GrandPrix.GroupCount[self.curShowStage+1];
end

function M:ShowTagStyle( ... )
	local styles = EnumDefine.GrandPrix.GroupCount;
	for k,v in pairs(styles) do
		self.uiElemsBinder["tab_"..v]:SetActive(false);
	end
	local count = self:GetTagCount();
	self.uiElemsBinder["tab_"..count]:SetActive(true);
	self["tab_list_"..count]:SetSelect(self.curShowTeam);
end

function M:OnShow(index,room_over)
	self.curShowIndex = index;
	self.room_over = room_over;
	self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID();
	for k,v in pairs(self.uiElemsBinder.viewList) do
		if k == self.curShowIndex then
			v:SetActive(true);
		else
			v:SetActive(false);
		end
	end
	self:ShowTagStyle();
	self.uiElemsBinder.roundText.text = self:GetTagName(self.curShowStage);
 	if self.curShowIndex == 1 then
 		self:ShowRankView();
 	else
 		self:ShowPaiPuView();
 	end
end

function M:OnSelectTab(idx)
	if self.curShowIndex == 1 then
   		self:ShowTeamRank(idx);
   	else
   		self:ShowPaiPuList(idx);
   	end
end

function M:FilterRankData( ... )
	self.rankData = {};
	local userId = self.my_user_id;
	self.selfPlayer = nil;
	for stage,stageData in pairs(self.orinRankData) do
		if stageData.stage > 1 then
			if self.rankData[stageData.stage-1] == nil then
				self.rankData[stageData.stage-1] = {};
			end
			local userList = {};
			local curStageTotalPlayers = self.room_over.matchJoinNum/math.pow(2,stage-1);
			local groupPlayers = curStageTotalPlayers/EnumDefine.GrandPrix.GroupCount[stage];
			for k,player in pairs(stageData.stageRank) do
				local teamId = math.ceil(player.serial/(self.room_over.matchJoinNum/EnumDefine.GrandPrix.GroupCount[stage]));
				if userList[teamId] == nil then
					userList[teamId] = {};
				end
				table.insert(userList[teamId],player);
				if userId == player.userID then
					self.selfPlayer = player;
					self.selfPlayer.maxStage = stageData.stage;
					self.selfPlayer.teamId = teamId;
				end
			end
			for k,v in pairs(userList) do
				local emptyCount = groupPlayers - #v;
				for i=1,emptyCount do
					table.insert(v,{empty=true});
				end
			end
			self.rankData[stageData.stage-1] = userList;
		end
		self.curMaxStage = stage;
	end
end

function M:FilterPaiPuData( ... )
	self.paiPuData = {};
	for k,v in pairs(self.orinPaiPuData) do
		if v.matchStage > 1 then
			local showIndex = v.matchStage - 1;
			if self.paiPuData[showIndex] == nil then
				self.paiPuData[showIndex] = {};
			end
			local serial = v.players[1].serial;
			local teamId = math.ceil(serial/(self.room_over.matchJoinNum/EnumDefine.GrandPrix.GroupCount[v.matchStage]));
			if self.paiPuData[showIndex][teamId] == nil then
				self.paiPuData[showIndex][teamId] = {};
			end
			table.insert(self.paiPuData[showIndex][teamId],v);
		end
	end
end

function M:OnClickItem(go, item_info)
    local userID = self.my_user_id;
    if item_info.data.userID == userID or item_info.data.empty == true then
        return;
    end
    UIHelper.ShowView(UIViewDef.PersonalPopup, item_info.data.userID,4);
end

function M:OnInitRankItem( item_info )
	local elemsBinder = item_info.elemsBinder;
    UITools.AddSelfClickHandle(self, elemsBinder.item, self.OnClickItem, item_info)
end

local rank_to_icon = {
    [1] = "grand_icon_first",
    [2] = "grand_icon_second",
    [3] = "grand_icon_third"
}

local paipu_to_icon = {
    "log_text_1st",
    "log_text_2nd",
    "log_text_3rd",
    "log_text_4th"
}

function M:OnUpdateRankItem( item_info, data, data_idx )
	local elemsBinder = item_info.elemsBinder;
	if data_idx <= 3 then
	    elemsBinder.rankImg.gameObject:SetActive(true)
	    elemsBinder.rankBg:SetActive(false)
	    elemsBinder.rankImg.sprite =  self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentGrandPrix", rank_to_icon[data_idx])
	else
	    elemsBinder.rankImg.gameObject:SetActive(false)
	    elemsBinder.rankBg:SetActive(true)
	    elemsBinder.rankTxt.text = data_idx
	end
	if data.empty == true then
		item_info.elemsBinder.head:SetActive(false);
		item_info.elemsBinder.nickName.gameObject:SetActive(false);
		item_info.elemsBinder.pt.gameObject:SetActive(false);
		item_info.elemsBinder.empty.gameObject:SetActive(true);
		item_info.elemsBinder.fX_EdgeShine:SetActive(false);
		item_info.elemsBinder.empty.text = i18NStr.RANK_EMPTY;
	else
		item_info.elemsBinder.head:SetActive(true);
		item_info.elemsBinder.nickName.gameObject:SetActive(true);
		item_info.elemsBinder.pt.gameObject:SetActive(true);
		item_info.elemsBinder.empty.gameObject:SetActive(false);
		item_info.elemsBinder.nickName.text = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,data)
	    item_info.elemsBinder.pt.text = data.points.." PT";
	    item_info.elemsBinder.headImg.sprite = UIHelper.LoadHeadSimple(data.roleID, data.skinID,data.roleModule, self.uiResLoaderCmptCache);
	    if data.userID == self.my_user_id then
	    	item_info.elemsBinder.fX_EdgeShine:SetActive(true);
	    else
	    	item_info.elemsBinder.fX_EdgeShine:SetActive(false);
	    end
	    local frame_id = data.profileFrameId;
	    CommonHelper.SetAvatarFrame(frame_id,item_info.elemsBinder.frame,nil,Vector3.New(0.7,0.7,0.7));
	end
end

function M:OnInitWatchItem(item_info)
    item_info.elemsBinder.player_binders = {}
    for _, nodeGo in ipairs(item_info.elemsBinder.nodes) do
        item_info.elemsBinder.player_binders[_] = CommonHelper.GetUIElemBinder(nodeGo)
    end
    UITools.AddSelfClickHandle(self, item_info.elemsBinder.check_btn, self.OnClickCheckBtn, item_info)

end

function M:GetPaiPuID(data)
    if data.paiPuId == nil or data.paiPuId == "" then
        return data.paiPuNotId
    end
    return data.paiPuId
end

function M:OnClickCheckBtn(go, item_info)
    
    local data = item_info.data
    local params = {
        game_play = data.gamePlay,
        round_type = data.round,
        player_count = #data.players,
        stage_type = data.stageType
    }
    CommonHelper.GameLogEvent(EnumDefine.LogEventID.ViewGameLogEVD,params)
    self.replayModel:getRoomData(false, self:GetPaiPuID(item_info.data))
    self.replayModel:SetViewPaiPuData(item_info.data)
end

function M:OnUpdateWatchItem( item_info, data, data_idx )
	item_info.data = data
    item_info.data_idx = data_idx
    local elemsBinder = item_info.elemsBinder

    elemsBinder.time_txt.text = DateUtil.FormatServerTime(data.endTime)
    
    if data.stageNum == data.matchStage then
    	elemsBinder.stage_txt.text = i18NStr.GRAND_PRIX_SCHEDULE_STATE_3
    elseif data.stageNum - data.matchStage == 1 then
    	elemsBinder.stage_txt.text = i18NStr.GRAND_PRIX_SCHEDULE_STATE_2
   	else 
   		elemsBinder.stage_txt.text = string.format(i18NStr.GRAND_PRIX_SCHEDULE_STATE_1,data.matchStage)
    end
    
    
    local is_hide_name = self.select_tab_idx == 5 and FunctionUtil.IsLuaNil(data.paiPuId)
    for _, player_data in ipairs(data.players) do
        elemsBinder.nodes[_]:SetActive(true)
        local binder = elemsBinder.player_binders[_]
        local is_my = player_data.userId == self.my_user_id
        binder.myNode:SetActive(is_my)
        binder.ohterNode:SetActive(not is_my)
        binder.rank.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Log, paipu_to_icon[_])
        binder.rank:SetNativeSize()
        local name_str
        if is_hide_name then
            name_str = string.format("%s%s", i18NStr.REPLAY_VIEW_HIDE_NAME, _)
        else
			name_str = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Log,player_data)
        end
        for __, name_txt in ipairs(binder.names) do
            name_txt.text = name_str
        end
        for __, score_txt in ipairs(binder.scores) do
            score_txt.text = player_data.points
        end
    end
    for i = #data.players + 1, 4 do
        elemsBinder.nodes[i]:SetActive(false)
    end
    elemsBinder.check_txt.text = i18NStr.LOG_CHECK_BTN
end

function M:FillEmptyRank( stage,team )
	local realStage = stage+1;
	local userList = {};
	local curStageTotalPlayers = self.room_over.matchJoinNum/math.pow(2,realStage-1);
	local groupPlayers = curStageTotalPlayers/EnumDefine.GrandPrix.GroupCount[realStage];
	for i=1,groupPlayers do
		table.insert(userList,{empty=true});
	end
	if self.rankData[stage] == nil then
		self.rankData[stage] = {};
	end
	self.rankData[stage][team] = userList;
	return userList;
end

function M:ShowTeamRank( teamIndex )
	self.curShowTeam = teamIndex;
	if self.rankData == nil then
		return;
	end
	if self.rankData[self.curShowStage] == nil or self.rankData[self.curShowStage][self.curShowTeam] == nil then
		local data = self:FillEmptyRank(self.curShowStage,self.curShowTeam);
		self.rank_list_view:UpdateListData(data);
	else
		local data = self.rankData[self.curShowStage][self.curShowTeam];
		self.rank_list_view:UpdateListData(data);
	end
end

function M:ShowPaiPuList( teamIndex )
	self.curShowTeam = teamIndex;
	if self.paiPuData == nil then
		return
	end
	if self.paiPuData[self.curShowStage] == nil or self.paiPuData[self.curShowStage][self.curShowTeam] == nil then
		self.uiElemsBinder.empty_node:SetActive(true);
		self.watch_list_view:UpdateListData({});
	else
		local data = self.paiPuData[self.curShowStage][self.curShowTeam];
		if #data > 0 then
			self.uiElemsBinder.empty_node:SetActive(false);
		else
			self.uiElemsBinder.empty_node:SetActive(true);
		end
		self.watch_list_view:UpdateListData(data);
	end
end

function M:ShowRankView( ... )
	if self.orinRankData == nil then
		self.matchModel:timingRank(self.room_over.timingID,self.room_over.matchID);
	end
end

function M:ShowPaiPuView( ... )
	if self.orinPaiPuData == nil then
		
		local params = {
			startTime  = 0,
			endTime    = 0,
			gamePlay   = EnumDefine.GamePlayType.Match,
			classifyID = self.room_over.timingID,
			skip       = 0,
			limit      = 0,
			isSelf     = true,
			matchID    = self.room_over.matchID,
			classType  = EnumDefine.GamePlayType.Match,
		}
    	self.replayModel:readPaiPuList(params)
	end
end

function M:GetTagName( tagIndex )
	local desc = StageList[tagIndex];
	if i18NStr[desc] == nil then
		return desc;
	else
		return i18NStr[desc];
	end
end

function M:CheckCurShowTeam( ... )
	local count = self:GetTagCount();

end

function M:OnLeft( ... )
	local preTagCount = self:GetTagCount();
	if self.curShowStage == 1 then
		self.curShowStage = 1;
	else
		self.curShowStage = self.curShowStage - 1;
	end
	local curTagCount = self:GetTagCount();
	if preTagCount ~= curTagCount then
		local radio = curTagCount/preTagCount;
		self.curShowTeam = math.ceil(self.curShowTeam*radio);
	end
	self:ShowTagStyle();
	self.uiElemsBinder.roundText.text = self:GetTagName(self.curShowStage);
	self:OnSelectTab(self.curShowTeam);
end

function M:OnRight( ... )
	local preTagCount = self:GetTagCount();
	self.curShowStage = self.curShowStage + 1;
	if self.curShowStage > #StageList then
		self.curShowStage = #StageList;
	end
	local curTagCount = self:GetTagCount();
	if preTagCount ~= curTagCount then
		local radio = preTagCount/curTagCount;
		self.curShowTeam = math.ceil(self.curShowTeam/radio);
	end
	self:ShowTagStyle();
	self.uiElemsBinder.roundText.text = self:GetTagName(self.curShowStage);
	self:OnSelectTab(self.curShowTeam);
end


--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.left, self.OnLeft)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.right, self.OnRight)
    Event.AddSelfListener(self, NetEvt.timingRank, self.OnTimingRank)
    Event.AddSelfListener(self, NetEvt.getRoomData, self.OnGetRoomData)
    Event.AddSelfListener(self, NetEvt.readPaiPuList, self.OnReadPaiPuList)
end

function M:OnClickClose( ... )
	self:Close();
end

function M:OnTimingRank( data )
	self.orinRankData = data;
	self:FilterRankData();
	local stage;
	local teamId;
	if self.selfPlayer ~= nil then
		stage = self.selfPlayer.maxStage-1;
		teamId = self.selfPlayer.teamId;
	end
	self.curShowStage = stage;
	self.curShowTeam = teamId;
	if stage == nil then
		self.curShowStage = 1;
	end
	if teamId == nil then
		self.curShowTeam = 1;
	end
	self:ShowTagStyle();
	self.uiElemsBinder.roundText.text = self:GetTagName(self.curShowStage);
	self:ShowTeamRank(self.curShowTeam);
end

function M:OnGetRoomData(data, req_data)
    local replayModel = self.replayModel
    if req_data.isObserve then
        --观战
        logError("OnGetRoomData req_data = %s", TableUtil.ToString(req_data))
    else
        --牌谱
        replayModel:SetIsWatching(false)
        local cur_room_data = replayModel:GetCurRoomData()
        cur_room_data.options.viewDef = UIViewDef.TournamentGrandPrixResult;
        GameModules.ProceMgr:ChangeProce(EProceStateType.ReplayRoom, false, cur_room_data.options)
    end
end

function M:OnReadPaiPuList( data )
	self.orinPaiPuData = data;
	self:FilterPaiPuData();
	local userID = self.my_user_id;
	local selfPlayer = self.room_over.allUserTable[tostring(userID)];
	if selfPlayer ~= nil then
		local stage = self.room_over.matchStage -1 ;
		if stage < 1 then
			stage = 1;
		end
		local teamId = math.ceil(selfPlayer.serial/(self.room_over.matchJoinNum/EnumDefine.GrandPrix.GroupCount[stage]));
		self.curShowStage = stage;
		self.curShowTeam = teamId;
		self:ShowTagStyle();
		self.uiElemsBinder.roundText.text = self:GetTagName(self.curShowStage);
		self:ShowPaiPuList(self.curShowTeam);
	else
		self:ShowPaiPuList(1);
	end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()

end

return M;