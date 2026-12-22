local UIViewBase = require "Modules/UIView/UIViewBase"
local UIListView = require "UIView/Common/UIListView";
local TimerTable = require "Common/TimerTable"
local Json = require "cjson"
local M = class(UIViewBase);
local LEADERBOARD_TYPE = EnumDefine.LeaderBoardServerType.FourPlayers_SegmentRank;
local MAX_PLAYER_COUNT=100;
local selfColor = {
    Color.New(42 / 255, 57 / 255, 141/255, 1),
    Color.New(3 / 255, 6 / 255, 24 / 255, 1),
}
local otherColor = {
	Color.New(42 / 255, 255 / 255, 235/255, 1),
    Color.New(1, 1, 1, 1),
}
local cache_vec3 = Vector3.New(0, 0, 0)
function M:ctor( ... )
	self.listView = nil;
	self.leaderBoardModel = nil;
	self.selfBinderPlayer = nil;
	self.titleInitPos = nil;
	self.firstShow = true;
	self.timerTable = TimerTable.new();
end

function M:OnInit(viewGo)
   self.listView = UIListView.new(self.uiElemsBinder.listView, self.OnInitRankItem, self.OnUpdateRankItem, self);
   self.leaderBoardModel = GameModules.ModelMgr:GetModel(EModelType.LeaderBoard);
   self.selfBinderPlayer =  CommonHelper.GetUIElemBinder(self.uiElemsBinder.selfPlayer);
   self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader);
   self.titleInitPos = self.uiElemsBinder.title.localPosition;
end

function M:OnClickItemInfo(go,item_info)
	local userID = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID();
	if item_info.data.userID == userID then
		--return;
	end
	UIHelper.ShowView(UIViewDef.PersonalPopup, item_info.data.userID,4,nil,self.leaderBoardModel:GetNormalRankDataUserIds(EnumDefine.LeaderBoardMainType.RankPlayers,EnumDefine.LeaderBoardSubType.RankType1));
end

function M:OnInitRankItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.body, self.OnClickItemInfo, item_info)
    return item_info
end

function M:PlayItemAnima( ... )
	local list = self.uiElemsBinder.listView.usedItems;
	local count = list.Count;
	print("PlayItemAnima",count);
	for i=0,count-1 do
		local item = list[i].data.item.gameObject.transform;
		local effect = item:Find("Animation").gameObject;
		effect:SetActive(false);
		self.timerTable:Append(function()
			effect:SetActive(true);
		end,i*0.05,1);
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
		elemsBinder.headImg.sprite = UIHelper.LoadCustomHead(user_base_data.headID,user_base_data.roleID, user_base_data.skinID,user_base_data.model, self.uiResLoaderCmptCache);
	else
		local show_nick_name = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,selfRank)
		UIHelper.SetCommNameTagShow(elemsBinder.commNameShow,self.uiResLoaderCmptCache,show_nick_name,selfRank.userTag,EnumDefine.NameTagLayoutType.Left)
		--elemsBinder.name_txt.text = csharp.Util.GetLimitText(elemsBinder.name_txt,show_nick_name,321, "...")
		elemsBinder.headImg.sprite = UIHelper.LoadCustomHead(selfRank.headID,selfRank.roleID, selfRank.skinID,selfRank.model, self.uiResLoaderCmptCache);
		elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.LeaderBoard, "rankings_di_tongyong_"..(data_idx % 2 + 1) % 2 + 1);
		elemsBinder.self:SetActive(false);
		local frame_id = selfRank.profileFrameID
   		CommonHelper.SetAvatarFrame(frame_id,elemsBinder.frame,nil,Vector3.New(0.7,0.7,0.7));
	end
	elemsBinder.bg:SetNativeSize();
	CommonHelper.LoadTitle(elemsBinder.title, selfRank.titleID, self.uiResLoaderCmptCache)
	UIHelper.LoadRankedIcon(elemsBinder.segment,selfRank.level,4,self.uiResLoaderCmptCache)
	if selfRank.value > selfRank.alphaValue then
		elemsBinder.segmentVal.text = "<color=#304379>"..selfRank.value.."</color>";
	else
		elemsBinder.segmentVal.text = "<color=#304379>"..selfRank.value.."</color><color=#868686>/"..selfRank.alphaValue.."</color>";
	end
	if selfRank.alphaValue > 0 then
		elemsBinder.progressVal.fillAmount = selfRank.value/selfRank.alphaValue;
	else
		elemsBinder.progressVal.fillAmount = 1;
	end
	
end

function M:RefreshSelfInfo()
	local data = self.leaderBoardModel.rankData[LEADERBOARD_TYPE];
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
				self.selfBinderPlayer.realRank_txt.text = selfRank.rank;
				if selfRank.rank > 999 then
					self.selfBinderPlayer.realRank_txt.text = "999+";
				end
			end
		else--未上榜
			self.selfBinderPlayer.realRank:SetActive(false);
			self.selfBinderPlayer.specialRankObj:SetActive(false);
			self.selfBinderPlayer.rankObj:SetActive(true);
			self.selfBinderPlayer.rank.text = i18NStr.RANK_UNRANKING;
		end

		UIHelper.LoadRankedIcon(self.selfBinderPlayer.segment,selfRank.level,4,self.uiResLoaderCmptCache)
		if selfRank.value > selfRank.alphaValue then
			self.selfBinderPlayer.segmentVal.text = "<color=#304379>"..selfRank.value.."</color>";
		else
			self.selfBinderPlayer.segmentVal.text = "<color=#304379>"..selfRank.value.."</color><color=#868686>/"..selfRank.alphaValue.."</color>";
		end
		if selfRank.alphaValue > 0 then
			self.selfBinderPlayer.progressVal.fillAmount = selfRank.value/selfRank.alphaValue;
		else
			self.selfBinderPlayer.progressVal.fillAmount = 1;
		end


        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
		local user_base_data = playerModel:GetHomeUserBaseData(4)
		local playerName = csharp.Util.GetLimitText(self.selfBinderPlayer.name_txt,user_base_data.nickname,321, "...")
		UIHelper.SetCommNameTagShow(self.selfBinderPlayer.commNameShow,self.uiResLoaderCmptCache,playerName,user_base_data.userTag,EnumDefine.NameTagLayoutType.Left)
		--self.selfBinderPlayer.name_txt.text = csharp.Util.GetLimitText(self.selfBinderPlayer.name_txt,user_base_data.nickname,321, "...")
		local frame_id = user_base_data.profileFrameID;

		CommonHelper.LoadTitle(self.selfBinderPlayer.title, user_base_data.titleID, self.uiResLoaderCmptCache)
        CommonHelper.SetAvatarFrame(frame_id,self.selfBinderPlayer.frame,nil,Vector3.New(0.7,0.7,0.7));
		self.selfBinderPlayer.headImg.sprite = UIHelper.LoadCustomHead(user_base_data.headID,user_base_data.roleID, user_base_data.skinID,user_base_data.model, self.uiResLoaderCmptCache);
	end
end

function M:RefreshData( ... )
	self.leaderBoardModel:getRankList(LEADERBOARD_TYPE,1,0,0,100);
end

function M:OnShow()
	if self.firstShow then
	--	self.uiElemsBinder.selfPlayer:SetActive(false);
	 	self:RefreshData();
	else
		self.listView:ScrollTo(1);
		self:PlayItemAnima();
 	end
end

function M:InsertEmptyPlayer( list,count )
	for i=1,count do
		table.insert(list,i,{rank=-999});
	end
end

function M:InsertLastPlayer( list,count )
	table.insert(list,#list+1,{rank=-1000});
	table.insert(list,#list+1,{rank=-999});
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
	if req_data.kind == LEADERBOARD_TYPE then
		if #data.items > 0 then
			--[[if #data.items < MAX_PLAYER_COUNT then
				self:InsertLastPlayer(data.items,2);
			end]]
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

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.respRankData, self.OnRespRankData)
    --UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end
--scrollOffset
function M:OnUpdate()
	--[[if self.listView ~= nil then
		self.uiElemsBinder.title.localPosition = cache_vec3:Set(self.titleInitPos.x, self.titleInitPos.y-self.listView.list_view.scrollOffset, 0);
	end]]
end

function M:OnClose()

end

function M:LeaveView( ... )
	self.firstShow = true;
end

--界面销毁
function M:OnDestroy()

end

return M;