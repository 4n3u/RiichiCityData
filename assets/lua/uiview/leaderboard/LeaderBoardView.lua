--[[
    Copyright(c) HappyWoods
    Creator     : Chase.chen
    Date        : 2022/5/9 19:13:08
    Comment: 
]]
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local SubTogglle = require "UIView/Common/SubToggleCom"
local TimerTable = require "Common/TimerTable"
local Json = require "cjson"
--[[
	  LeaderBoardMainType={--排行榜主类型
        FourPlayers=1,--四人
        ThreePlayers=2,--三人
        OneFan=3,--一番
    },
    LeaderBoardSubType={--排行榜子类型
        SegmentRank=1,--段位
        RValueRank=2,--R值
    },
]]
local RankConfig = {--UISubViewDef 对应的KEY
	{
		"LeaderBoardFourSegmentView",
		"LeaderBoardThreeSegmentView",
	},
	--[[{
		"LeaderBoardThreeSegmentView",
		"LeaderBoardThreeRView",
	},]]
	{
		"LeaderBoardOneFanFourView",
		"LeaderBoardOneFanView",
	},
	{
		"RankWeekYimanView",
		"RankWeekYimanView",
	},
}

---@class LeaderBoardMenusParam
---@field tab_type number 排行榜主类型
---@field name number 排行榜主榜名字
---@field children LeaderBoardMenusParam[] 排行榜子榜
---@field redpoint boolean 是否显示红点
---@field isShow boolean 默认是否显示

---@type LeaderBoardMenusParam[]
local menus_configs = {}

local get_menu_config_by_idx = function(mainType, subType)
	for i,cfg in pairs(menus_configs)do
		if cfg.tab_type == mainType then
			if subType and cfg.children then
				for x,childrenCfg in pairs(cfg.children) do
					if childrenCfg.tab_type == subType then
						return childrenCfg
					end
				end
			end
			return cfg
		end
	end
	logError("未找到 mainType:"..mainType.."  subType:"..subType.." 的数据")
	return
end

--活动排行类型
local activityRankType = {
	normal=1,--一般排行
	team=2,--团队排行
	--challenge=3,--挑战排行
}

local preweekTagColor = {
	Color.New(29 / 255, 80 / 255, 123 / 255, 1),
    Color.New(206 / 255, 220 / 255, 239 / 255, 1),
}
local cache_vec3 = Vector3.New(0, 0, 0)
local refreshCD = 5;
local rewardsIds = {15013,16005,30104,14008,10007,10002};
local alwayShowRankCount = 4
InternalEvt.LEADER_SHOW_PREWEEK = "LEADER_SHOW_PREWEEK"
InternalEvt.LEADER_SHOW_LASTWEEK = "LEADER_SHOW_LASTWEEK"
---@class LeaderBoardView:UIViewBase
local M = class(UIViewBase)
function M:ctor()
	---@type LeaderBoardModel
	self.leaderBoardModel = GameModules.ModelMgr:GetModel(EModelType.LeaderBoard);
	self.select_root_idx = 1	--选中第一级菜单
	self.select_child_idx = 1	--选中第二级菜单
	self.select_nav_idx = 1   --选中筛选项
	self.is_select = false
	self.preWeekPlayers = nil;
	self.uiResLoaderCmptCache = nil;
	self.leaderBoardModel.preRefreshTime = 0;
	self.timerTable = TimerTable.new();
	self.ruleViewBinder = nil;
	self.preweekCurSelectTag = nil;
	self.preweekDataCache = nil;
end

function M:OnInit(viewGo)
	self:ResetMemuConfig()
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    --self.toggleCom = SubTogglle.new(self.uiElemsBinder.tabList,self.OnToggleTag,self,mainColor,subColor);
	self.menu_list_view = SimpleListView.new(self.uiElemsBinder.menuContent, self.uiElemsBinder.menuItem, self.OnInitMenuItem, self.OnUpdateMenuItem, self)
    self:HideActivityTags();
    self.preWeekPlayers = {};
    for k,v in pairs(self.uiElemsBinder.preWeekPlayers) do
    	self.preWeekPlayers[k] = CommonHelper.GetUIElemBinder(v);
    end
    if not self.handle then
		self.handle = UpdateBeat:CreateListener(self.OnUpdate, self);
	end
	self.ruleViewBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.ruleView);
	UpdateBeat:AddListener(self.handle)
	---@type RankWeekYimanModel
	self.rankWeekYimanModel = GameModules.ModelMgr:GetModel(EModelType.RankWeekYimanModel)
end

function M:HideActivityTags( ... )

	--[[for i,v in ipairs(self.toggleCom.tabList) do
		if i > fixRankTagCount then
			v.mainBinder.main:SetActive(false);
		end
	end]]
end

function M:InsertActivityRank( data )
	local tagCount = #self.child_views+1
	local ruleParam = {}
	ruleParam.titleName = data.tabName
	if i18NStr[data.tabName.."_1"] ~= nil then
		ruleParam.titleName = data.tabName.."_1"
	end
	ruleParam.detailRule = data.detail
	table.insert(self.activityRuleParam,ruleParam)
	local subViewDef = {viewName = "LeaderBoardViewPersonal", viewPath = "UIView/LeaderBoard"};
	local prefab = "";
	if data.scope == activityRankType.normal then
		subViewDef.viewName = "LeaderBoardViewPersonal"..data.rankID;
		subViewDef.viewScriptName = "LeaderBoardViewPersonal";
		local temTran = self.uiElemsBinder.personalRankView.transform.parent;
		prefab = FunctionUtil.newObject(self.uiElemsBinder.personalRankView,temTran);
		prefab.transform.position = self.uiElemsBinder.personalRankView.transform.position;
	    prefab.transform.localEulerAngles = Vector3.zero
	    prefab.transform.localScale = Vector3.one
		self.uiElemsBinder.personalRankView:SetActive(false);
		prefab:SetActive(true);
		self.child_views[tagCount] = self:CreateChildView(
			self.ViewGo.transform,
			subViewDef,
			prefab
		)
		self.child_views[tagCount]:SetTagData(data)
		--插入特殊动态排行榜配置
		---@type LeaderBoardMenusParam
		local specialMumuCfg = {}
		specialMumuCfg.tab_type = tagCount
		specialMumuCfg.name = data.tabName
		specialMumuCfg.isShow = true
		specialMumuCfg.redpoint = false
		table.insert(menus_configs,specialMumuCfg)
	else
		self.child_views[tagCount] = {};
		--团体榜
		subViewDef.viewName = "LeaderBoardViewTeam"..data.subRanks[1].rankID;
		subViewDef.viewScriptName = "LeaderBoardViewTeam";
		self.uiElemsBinder.teamRankView:SetActive(false);
		local temTran = self.uiElemsBinder.teamRankView.transform.parent;
		prefab = FunctionUtil.newObject(self.uiElemsBinder.teamRankView,temTran);
		prefab.transform.position = self.uiElemsBinder.teamRankView.transform.position;
	    prefab.transform.localEulerAngles = Vector3.zero
	    prefab.transform.localScale = Vector3.one
		prefab:SetActive(true);
		local luaScript  = self:CreateChildView(
			self.ViewGo.transform,
			subViewDef,
			prefab
		);
		self.child_views[tagCount][1] = luaScript;
		luaScript:SetTagData(data);
		--个人榜
		local subViewDef2 = {viewName = "LeaderBoardViewTeamPersonal", viewPath = "UIView/LeaderBoard"};
		subViewDef2.viewName = "LeaderBoardViewTeamPersonal"..data.rankID;
		subViewDef2.viewScriptName = "LeaderBoardViewTeamPersonal";
		self.uiElemsBinder.teamDetailRankView:SetActive(false);
		local temTran = self.uiElemsBinder.teamDetailRankView.transform.parent;
		prefab = FunctionUtil.newObject(self.uiElemsBinder.teamDetailRankView,temTran);
		prefab.transform.position = self.uiElemsBinder.teamDetailRankView.transform.position;
	    prefab.transform.localEulerAngles = Vector3.zero
	    prefab.transform.localScale = Vector3.one
		prefab:SetActive(true);
		luaScript = self:CreateChildView(
			self.ViewGo.transform,
			subViewDef2,
			prefab
		);
		self.child_views[tagCount][2] = luaScript;
		luaScript:SetTagData(data);

		--插入特殊动态排行榜配置
		---@type LeaderBoardMenusParam
		local specialMumuCfg = {}
		specialMumuCfg.tab_type = tagCount
		specialMumuCfg.name = data.tabName
		specialMumuCfg.isShow = true
		specialMumuCfg.redpoint = false
		specialMumuCfg.children = {
			{
				name = "RANK_TEAM",
				tab_type = EnumDefine.LeaderBoardSubType.RankType1,
				redpoint = false,
				isShow = true,
			},
			{
				name = "RANK_PERSONAL",
				tab_type = EnumDefine.LeaderBoardSubType.RankType2,
				redpoint = false,
				isShow = true,
			},
		}
		table.insert(menus_configs,specialMumuCfg)
	end
	--[[if self.toggleCom.tabList[tagCount] ~= nil then
		if data.scope == activityRankType.normal then
			self.toggleCom:HideAllSubTag(tagCount);
		else
			self.toggleCom:UpdateTagDesc(tagCount,1,i18NStr.RANK_TEAM);
			self.toggleCom:UpdateTagDesc(tagCount,2,i18NStr.RANK_PERSONAL);
		end
		local tagBinder = self.toggleCom.tabList[tagCount];
		tagBinder.mainBinder.main:SetActive(true);
		tagBinder.main.name_txt.text = i18NStr[data.tabName];
		local tag_s = data.tabIcon.."_s";
		local tag_n = data.tabIcon.."_n";
		tagBinder.main.selectTagIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.LeaderBoard, tag_s);
		tagBinder.main.unSelectTagIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.LeaderBoard, tag_n);
	end]]
end

function M:OnClickGridInfo(go,id)
	local data = {itemID=id,num=0};
    UIHelper.ShowView(UIViewDef.ItemTips, data, go.transform.position)
end

function M:OnInitChildView()
	self.child_views = {};
	local index=1;
	for k,v in pairs(RankConfig) do
		if k <= alwayShowRankCount then
			if type(v) == "table" then
				self.child_views[k] = {}
				for subIndex,subTypes in pairs(v) do
					self.child_views[k][subIndex] = self:CreateChildView(
				        self.ViewGo.transform,
				        UISubViewDef[subTypes],
				        self.uiElemsBinder.leaderBoardList[index]
				    );
					index = index +1;
				end
			else
				self.child_views[k] = self:CreateChildView(
			        self.ViewGo.transform,
			        UISubViewDef[v],
			        self.uiElemsBinder.leaderBoardList[index]
			    );
			    index = index +1;
			end
		end 
	end
	for k,v in pairs(self.ruleViewBinder.stamps) do
		UITools.AddSelfClickHandle(self, v, self.OnClickGridInfo, EnumDefine.ItemID.Stamp);
	end
	for k,v in pairs(self.ruleViewBinder.rewards) do
		UITools.AddSelfClickHandle(self, v, self.OnClickGridInfo, rewardsIds[k]);
	end
end

function M:CheckSubTypeValid(mainType,subType)
	local mainConfig = RankConfig[mainType];
	if mainConfig and type(mainConfig) == "table" then
		if #mainConfig >= subType and subType > 0 then
			return subType;
		else
			return 1;
		end
	end
	return 0;
end

function M:OnShow(mainType,subType,returnModule)
	self.timerTable = TimerTable.new()
	self.delayTable = TimerTable.new()
	self.soundTable = TimerTable.new()
    local curMainType = mainType;
    local curSubType = subType;
    if curMainType == nil then
    	curMainType = EnumDefine.LeaderBoardMainType.RankPlayers;
    end
    if curSubType == nil then
    	curSubType = EnumDefine.LeaderBoardSubType.RankType1;
    else
    	curSubType = self:CheckSubTypeValid(curMainType,curSubType);
    end
	self.menu_list_view:UpdateListData(menus_configs)
    self:SetSelectMenu(curMainType,curSubType);
	self.returnModule = returnModule;

    --[[local now = os.time();
	if now - self.leaderBoardModel.preRefreshTime < refreshCD then
		self:DisableRefresh();
	else
		self:EnableRefresh();
	end]]
	GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskAction.WatchRank)

	self.leaderBoardModel:readRankInstances()

	local curImgFillAmount = self.leaderBoardModel:GetCurImgFillAmount()
	self.uiElemsBinder.refreshBtn.fillAmount = curImgFillAmount
	self:RefreshCDTimer()
end

function M:ShowRuleView( ... )
	self.uiElemsBinder.ruleView:SetActive(true);
	if self.leaderBoardModel.isNewRank then
		self.uiElemsBinder.ruleDesc.text = DateUtil.TransLocalTimeByStr(i18NStr.RANK_RULER1)
	else
		self.uiElemsBinder.ruleDesc.text = i18NStr.RANK_RULER2;
	end
end

function M:CloseRuleView( ... )
	self.uiElemsBinder.ruleView:SetActive(false);
end

function M:CheckPreweekTagState( ... )
	for i=6,7 do
		if i == self.preweekCurSelectTag then
			self.uiElemsBinder["weeklyselect_"..i]:SetActive(true);
			self.uiElemsBinder["weeklydesc_"..i].color = preweekTagColor[1];
		else
			self.uiElemsBinder["weeklyselect_"..i]:SetActive(false);
			self.uiElemsBinder["weeklydesc_"..i].color = preweekTagColor[2];
		end
	end
end

function M:ShowPreWeekView(data)
	local _type = data.kind;
	if self.preweekDataCache == nil then
		self.preweekDataCache = {};
	end
	self.preweekCurSelectTag = _type;
	self.preweekDataCache[_type] = data;
	self:CheckPreweekTagState();
	self.uiElemsBinder.lastWeekView:SetActive(true);
	local isempty = true;
	local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player);
	local userID = playerModel:GetUserID();
	local user_base_data = playerModel:GetHomeUserBaseData(4)
	for k,v in pairs(self.preWeekPlayers) do
		if data.items[k] ~= nil then
			v.info:SetActive(true);
			v.empty:SetActive(false);
			local playerdata = data.items[k];
			local scale = 1
			--[[if playerdata.rank == 1 then
				scale = 1;
			end]]
			if userID == data.userID then
				UIHelper.SetCommNameTagShow(v.commNameShow,self.uiResLoaderCmptCache,user_base_data.nickname,user_base_data.userTag,EnumDefine.NameTagLayoutType.Mid)
				--v.name.text =
				local frame_id = user_base_data.profileFrameID;
		        CommonHelper.SetAvatarFrame(frame_id,v.frame,nil,Vector3.New(scale,scale,scale));
				v.headImg.sprite = UIHelper.LoadCustomHead(user_base_data.headID,user_base_data.roleID, user_base_data.skinID, user_base_data.model,self.uiResLoaderCmptCache);
			else
				local playerName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,playerdata)
				UIHelper.SetCommNameTagShow(v.commNameShow,self.uiResLoaderCmptCache,playerName,playerdata.userTag,EnumDefine.NameTagLayoutType.Mid)
				--v.name.text = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,playerdata)
				v.headImg.sprite = UIHelper.LoadCustomHead(playerdata.headID,playerdata.roleID, playerdata.skinID,playerdata.model, self.uiResLoaderCmptCache);
				local frame_id = playerdata.profileFrameID;
	   			CommonHelper.SetAvatarFrame(frame_id,v.frame,nil,Vector3.New(scale,scale,scale));
			end
			if data.scopeValue > self.leaderBoardModel.newRankScopeValue then
				v.count.text = playerdata.value/2;
			else
				v.count.text = playerdata.value;
			end
			
			isempty = false;
			if self.leaderBoardModel.isNewRank == true then
				self.uiElemsBinder["lastWeekViewcountFix"..k].text = i18NStr.RANK_ROUND1;
			else
				self.uiElemsBinder["lastWeekViewcountFix"..k].text = i18NStr.RANK_ROUND;
			end

		else
			v.info:SetActive(false);
			v.empty:SetActive(true);
		end
	end
	if isempty then
		self.uiElemsBinder.fX_ranking_firework:SetActive(false);
	else
		self.uiElemsBinder.fX_ranking_firework:SetActive(true);
	end
end

function M:ClosePreWeekView()
	self.preweekCurSelectTag = nil;
	self.preweekDataCache = nil;
	self.uiElemsBinder.lastWeekViewAnimator:Play("close_common")
	self.timerTable:Append(function()
		self.uiElemsBinder.lastWeekView:SetActive(false)
	end,0.3,1)
end

function M:OnRespRankData(data, req_data)
	self:ShowPreWeekView(data);
end

function M:OnRankInstances(data, req_data)
	self.activityRuleParam = {}
	self.activityRuleMap = {}
	for k,v in pairs(data) do
		self:InsertActivityRank(v);
	end
	self.menu_list_view:UpdateListData(menus_configs)
end

function M:OnMainRankData(data)
	if self.leaderBoardModel.isNewRank == false and data.scopeValue > self.leaderBoardModel.newRankScopeValue then
		self.leaderBoardModel.isNewRank = true;
	end
	--self.child_views[EnumDefine.LeaderBoardMainType.OneFan][EnumDefine.LeaderBoardSubType.RankType2]:ChangeLeaderBoardType();
	self.child_views[EnumDefine.LeaderBoardMainType.OneFan][EnumDefine.LeaderBoardSubType.RankType2]:ChangeLeaderBoardType();
	--self.uiElemsBinder.onefan_fourname_txt.text = i18NStr.RANK_4Players2;

end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.LEADER_SHOW_PREWEEK, self.ShowPreWeekView)
	Event.AddSelfListener(self, InternalEvt.LEADER_SHOW_LASTWEEK, self.OnLastWeek)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.refreshBtn.gameObject, self.OnRefreshData)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.lastWeek, self.OnLastWeek)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.ruleTipsBtn, self.OnClickRuleTipsBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeRule, self.CloseRuleView)

    for k,v in pairs(self.preWeekPlayers) do
    	UITools.AddSelfClickHandle(self, v.head, self.OnClickPreweekHead,k);
    end
    
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeWeek, self.OnCloseWeek)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.weeklytype_6, self.PreWeekViewToggle,EnumDefine.LeaderBoardServerType.OneFan_Four)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.weeklytype_7, self.PreWeekViewToggle,EnumDefine.LeaderBoardServerType.OneFan_Three)

    Event.AddSelfListener(self, NetEvt.respPreWeekRankData, self.OnRespRankData)
    Event.AddSelfListener(self, NetEvt.respRankData, self.OnMainRankData)
    Event.AddSelfListener(self, NetEvt.respRankInstances, self.OnRankInstances)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
	if self.fillTimerTable ~= nil then
		self.fillTimerTable:Clear()
		self.fillTimerTable = nil
	end
	for k,v in pairs(self.child_views) do
		if #v > 0 then
			for subIndex,subView in pairs(v) do
				subView:LeaveView();
			end
		else
			v:LeaveView();
		end
	end
	if self.returnModule ~= nil then
		UIHelper.ShowView(self.returnModule);
		self.returnModule = nil;
	end
	self.rankWeekYimanModel:ClearCurRankData()
end

function M:EnableRefresh( ... )
	if self.uiElemsBinder ~= nil then
		--self.uiElemsBinder.refreshBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.LeaderBoard,"rankings_btn_shuaxin")
		--self.uiElemsBinder.refreshDataBtn.interactable = true
	end
end

function M:DisableRefresh( ... )
	--self.uiElemsBinder.refreshBtnImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.LeaderBoard,"rankings_btn_shuaxin2")
	--self.uiElemsBinder.refreshDataBtn.interactable = false
	self.timerTable:Append(function()
		self:EnableRefresh()
	end, refreshCD,1)
end

function M:OnClickClose( ... )
	if self.uiElemsBinder.lastWeekView.gameObject.activeSelf then
		self:ClosePreWeekView()
		return
	end
	self:Close();
end


function M:OnRefreshData( ... )
	if self.select_root_idx == nil then
		return
	end
	local now = os.time();
	if now - self.leaderBoardModel.preRefreshTime < refreshCD then
		--cd时间
		CommonHelper.ShowTips(i18NStr.WATCH_VIEW_BUTTON_REFRESH_ERROR)
		return;
	end
	--[[--cd时间
	if self.imgFillAmount and self.imgFillAmount < 1 then
		CommonHelper.ShowTips(i18NStr.WATCH_VIEW_BUTTON_REFRESH_ERROR)
		return
	end]]


	local view = self.child_views[self.select_root_idx];
	if view then
		--刷新刷新按钮
		self.leaderBoardModel:SetCurImgFillAmount(0)
		self.uiElemsBinder.refreshBtn.fillAmount = 0
		self.leaderBoardModel:TyrStartRefreshCDTimer()
		self:RefreshCDTimer()

		self.leaderBoardModel.preRefreshTime = now;
		--self:DisableRefresh();
		if self.select_child_idx and view[self.select_child_idx] then
			view[self.select_child_idx]:RefreshData();
		else
			view:RefreshData()
		end
	end
end

function M:SetRefreshCDBtnPos(mainType)
	local isWeekYiman = mainType == EnumDefine.LeaderBoardMainType.YiManWeek
	if isWeekYiman then
		self.uiElemsBinder.refreshBtnRect.anchoredPosition = Vector2.New(893.8,475.9)
		self.uiElemsBinder.yimanweekNotShowBg:SetActive(false)
	else
		self.uiElemsBinder.refreshBtnRect.anchoredPosition = Vector2.New(824,341)
		self.uiElemsBinder.yimanweekNotShowBg:SetActive(true)
	end
end

function M:RefreshCDTimer()
	if self.fillTimerTable == nil then
		self.fillTimerTable = TimerTable.new()
	end
	self.fillTimerTable:Append(self.OnRefreshTimer, 0.1, -1, self)
end

function M:OnRefreshTimer()
	local curImgFillAmount = self.leaderBoardModel:GetCurImgFillAmount()
	if curImgFillAmount >= 1 then
		self.uiElemsBinder.refreshBtn.fillAmount = curImgFillAmount
		self.fillTimerTable:Clear()
		self.fillTimerTable = nil
		return
	end
	self.uiElemsBinder.refreshBtn.fillAmount = curImgFillAmount
end

function M:OnClickPreweekHead(go,index)
	if self.preweekDataCache ~= nil and self.preweekDataCache[self.preweekCurSelectTag] then
		local data = self.preweekDataCache[self.preweekCurSelectTag].items;
		if data[index] ~= nil then
			local playerCount = 4;
			if self.preweekCurSelectTag == EnumDefine.LeaderBoardServerType.OneFan_Three then
				playerCount = 3;
			end
			UIHelper.ShowView(UIViewDef.PersonalPopup, data[index].userID,playerCount);
		end
	end
end

function M:OnLastWeek( ... )
	local type = EnumDefine.LeaderBoardServerType.OneFan_Four;
	if self.select_child_idx == EnumDefine.LeaderBoardSubType.RankType2 then
		type = EnumDefine.LeaderBoardServerType.OneFan_Three;
	end
	self.leaderBoardModel:getRankList(type,1,-1,0,3);
end

function M:PreWeekViewToggle(go,type)
	if self.preweekCurSelectTag == type then
		return;
	end
	self.preweekCurSelectTag = type;
	if self.preweekDataCache ~= nil and self.preweekDataCache[type] then
		self:ShowPreWeekView(self.preweekDataCache[type]);
	else
		self.leaderBoardModel:getRankList(type,1,-1,0,3);
	end
	
	
end

function M:OnCloseWeek()
	self:ClosePreWeekView()
end

function M:OnClickRuleTipsBtn()
	local activityRuleDetail = {}
	local tabNames = {i18NStr.RANK_RULE_SPECIAL_TAB,i18NStr.RANK_ONEFAN_WEEK,i18NStr.RNAK_YAKUMAN_TAB}
	if self.activityRuleParam ~= nil and #self.activityRuleParam > 0 then
		for i,param in pairs(self.activityRuleParam)do
			table.insert(tabNames,i18NStr[param.titleName])
			activityRuleDetail[#tabNames] = i18NStr[param.detailRule]
		end
	end
	local ruleTypeIndex = 1
	if self.select_root_idx >= 1 then
		ruleTypeIndex = self.select_root_idx
	end
	UIHelper.ShowView(UIViewDef.LeaderBoardRulel, ruleTypeIndex,tabNames,activityRuleDetail)

	--self:ShowRuleView()
end

function M:OnUpdate()
	for k,v in pairs(self.child_views) do
		if #v > 0 then
			for subIndex,subView in pairs(v) do
				if subView.IsShow then
					subView:OnUpdate();
				end
			end
		else
			if v.IsShow then
				v:OnUpdate();
			end
		end
	end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
	uiElemsBinder.lastWeekTips.text = DateUtil.TransLocalTimeByStr(i18NStr.RANK_REFRESH_WEEK)
    if LocalizationUtil.GetLanguage() == LanguageType.English then
    	uiElemsBinder.onefan_name_txt.fontSize = 34;
    else
    	uiElemsBinder.onefan_name_txt.fontSize = 38;
    end

end

--界面销毁
function M:OnDestroy()
	UpdateBeat:RemoveListener(self.handle);
	self.ruleViewBinder = nil;
end


function M:OnInitMenuItem(item_info)
	local elemsBinder = item_info.elemsBinder
	UITools.RemoveSelfClickHandle(self, elemsBinder.header)
	UITools.AddSelfClickHandle(self, elemsBinder.header, self.OnClickMenuHeaderItem, item_info)
	for k,go in pairs(elemsBinder.body_list or {}) do
		UITools.RemoveSelfClickHandle(self, go)
		UITools.AddSelfClickHandle(self, go, self.OnClickMenuBodyItem, item_info,k)
	end
end

---@param data LeaderBoardMenusParam
function M:OnUpdateMenuItem(item_info, data)
	if not data.isShow then
		item_info.itemGo:SetActive(false)
		return
	end
	item_info.itemGo:SetActive(true)
	local cur_idx = item_info.data_idx
	local elemsBinder = item_info.elemsBinder
	local color_format = "<color=#ffffff>%s</color>"
	local select = false
	if cur_idx == self.select_root_idx  then
		elemsBinder.select:SetActive(true)
		color_format = "<color=#274c75>%s</color>"
		elemsBinder.arrow.color = Color.New(14/255,84/255,134/255,1)
		select = true
	else
		elemsBinder.arrow.color = Color.New(1,1,1,1)
		elemsBinder.select:SetActive(false)
		elemsBinder.body:SetActive(false)
	end

	--是否进行了偏移
	if self.is_cut_out then
		elemsBinder.select_img.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CommonWidget2", "general_btn_tab_1")
	else
		elemsBinder.select_img.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CommonWidget2", "general_btn_tab_0")
	end

	elemsBinder.select_img:SetNativeSize()
	elemsBinder.arrow.gameObject:SetActive(data.children ~= nil )

	--排行榜暂时无红点和NEW标签逻辑
	elemsBinder.redPoint:SetActive(false)
	elemsBinder.newTag:SetActive(false)
	elemsBinder.discount:SetActive(false)

	elemsBinder.name_txt.text = string.format(color_format,i18NStr[data.name])
	for k,child_data in pairs( data.children or {}) do
		local item = elemsBinder.body_list[k]
		item:SetActive(true)
		local ele = CommonHelper.GetUIElemBinder(item)
		--排行榜暂时无红点
		ele.newTag:SetActive(false)
		ele.redPoint:SetActive(false)
		color_format = "<color=#eaf8fd>%s</color>"
		if self.select_child_idx == k then
			ele.select:SetActive(true)
		else
			ele.nameAin.enabled = false
			ele.select:SetActive(false)
		end
		ele.name_txt.text = string.format(color_format,i18NStr[child_data.name])
	end

	if self.is_select and select and data.children ~= nil  then
		self.is_select = false
		elemsBinder.body:SetActive(true)
		self.delayTable:Append(function()
			--self.uiElemsBinder.menuList.verticalNormalizedPosition = 0
			elemsBinder.arrow.transform.localEulerAngles = cache_vec3:Set(0,0,0)
		end,0.1,0)
	end

	local body_open = elemsBinder.body.activeSelf
	if body_open then
		elemsBinder.arrow.transform.localEulerAngles = cache_vec3:Set(0,0,0)
	else
		elemsBinder.arrow.transform.localEulerAngles = cache_vec3:Set(0,0,-90)
	end
end

function M:OnClickMenuHeaderItem(go,item_info)
	local idx = item_info.data_idx
	local data = item_info.data
	if item_info.data.tab_type == EnumDefine.LeaderBoardMainType.YiManWeek then
		self.rankWeekYimanModel:SetCurRankType(1)
	end
	local elemsBinder = item_info.elemsBinder
	if data.children ~= nil then
		self.select_root_idx = idx
		elemsBinder.nameAin.enabled = true
		elemsBinder.name_txt.gameObject:SetActive(false)
		elemsBinder.name_txt.gameObject:SetActive(true)

		if not elemsBinder.body.activeSelf then
			--展开
			self.select_child_idx = 1
			elemsBinder.body:SetActive(true)
			local child_type = data.children[self.select_child_idx].tab_type
			self:SelectMenu(data.tab_type,child_type)
			self.delayTable:Append(function()
				--self.uiElemsBinder.menuList.verticalNormalizedPosition = 0
			end,0.1,1)
		else
			--收起
			elemsBinder.body:SetActive(false)
			self.uiElemsBinder.menuList.verticalNormalizedPosition = 1
		end
	else
		if idx ~= self.select_root_idx then
			self.select_root_idx = idx
			elemsBinder.nameAin.enabled = true
			elemsBinder.name_txt.gameObject:SetActive(false)
			elemsBinder.name_txt.gameObject:SetActive(true)
			self.select_child_idx = nil
			self:SelectMenu(data.tab_type,nil)
		end
	end
	self.menu_list_view:ReloadDatas()
end

function M:OnClickMenuBodyItem(go,item_info,idx)
	if item_info.data.tab_type == EnumDefine.LeaderBoardMainType.YiManWeek then
		self.rankWeekYimanModel:SetCurRankType(idx)
	end
	if idx ~= self.select_child_idx  then
		self.select_root_idx = item_info.data_idx
		self.select_child_idx = idx

		local elemsBinder = item_info.elemsBinder
		local ele = CommonHelper.GetUIElemBinder(elemsBinder.body_list[idx])
		ele.nameAin.enabled = true
		ele.name_txt.gameObject:SetActive(false)
		ele.name_txt.gameObject:SetActive(true)
		self.menu_list_view:ReloadDatas()
		local data = item_info.data
		local child_type = data.children[idx].tab_type
		self:SelectMenu(data.tab_type,child_type)
	end
end

function M:SetSelectMenu(mainType, subType)
	self.is_select = true
	self.select_root_idx = mainType
	self.select_child_idx = subType
	--local menu_config = get_menu_config_by_idx(mainType, subType)
	self:SelectMenu(mainType, subType)
	self.menu_list_view:ReloadDatas()
end

function M:SelectMenu(mainType, subType)
	local curView = nil;
	for k,v in pairs(self.child_views) do
		if #v > 0 then
			for subIndex,subView in pairs(v) do
				if mainType == k and subType == subIndex then
					curView = subView;
				else
					subView:Close();
				end
			end
		else
			if mainType == k then
				curView = v;
			else
				v:Close();
			end
		end
	end
	if curView ~= nil then
		curView:Show();
	end
	self.select_root_idx = mainType;
	self.select_child_idx = subType;
	if self.select_root_idx == EnumDefine.LeaderBoardMainType.OneFan then
		self.uiElemsBinder.lastWeek:SetActive(true);
	else
		self.uiElemsBinder.lastWeek:SetActive(false);
	end
	self:SetRefreshCDBtnPos(mainType)
end

function M:ResetMemuConfig()
	menus_configs = {
		{
			tab_type = EnumDefine.LeaderBoardMainType.RankPlayers,
			name = "RANK_SEGMENT",
			children = {
				{
					name = "RANK_FOUR_PLAYERS",
					tab_type = EnumDefine.LeaderBoardSubType.RankType1,
					redpoint = false,
					isShow = true,
				},
				{
					name = "RANK_THREE_PLAYERS",
					tab_type = EnumDefine.LeaderBoardSubType.RankType2,
					redpoint = false,
					isShow = true,
				},
			},
			redpoint = false,
			isShow = true,--默认是否显示
		},
		--[[{
			tab_type = EnumDefine.LeaderBoardMainType.ThreePlayers,
			name = "RANK_THREE_PLAYERS",
			children = {
				{
					name = "RANK_SEGMENT",
					tab_type = EnumDefine.LeaderBoardSubType.RankType1,
					redpoint = false,
					isShow = true,
				},
				{
					name = "RANK_R",
					tab_type = EnumDefine.LeaderBoardSubType.RankType2,
					redpoint = false,
					isShow = true,
				},
			},
			redpoint = false,
			isShow = true,--默认是否显示
		},]]
		{
			tab_type = EnumDefine.LeaderBoardMainType.OneFan,
			name = "RANK_ONEFAN_WEEK",
			children = {
				{
					name = "RANK_4Players2",
					tab_type = EnumDefine.LeaderBoardSubType.RankType1,
					redpoint = false,
					isShow = true,
				},
				{
					name = "RANK_3Players2",
					tab_type = EnumDefine.LeaderBoardSubType.RankType2,
					redpoint = false,
					isShow = true,
				},
			},
			redpoint = false,
			isShow = true,--默认是否显示
		},
		{
			tab_type = EnumDefine.LeaderBoardMainType.YiManWeek,
			name = "RNAK_YAKUMAN_TAB",
			children = {
				{
					name = "MATCHING_VIEW_PLYAER_4",
					tab_type = EnumDefine.LeaderBoardSubType.RankType1,
					redpoint = false,
					isShow = true,
				},
				{
					name = "MATCHING_VIEW_PLYAER_3",
					tab_type = EnumDefine.LeaderBoardSubType.RankType2,
					redpoint = false,
					isShow = true,
				},
			},
			redpoint = false,
			isShow = true,--默认是否显示
		},
		--[[{
            tab_type = EnumDefine.LeaderBoardMainType.Activity,
            name = "RANK_TotalPlayers",
            children = {
                {
                    name = "RANK_TEAM",
                    tab_type = EnumDefine.LeaderBoardSubType.RankType1,
                    redpoint = false,
                    isShow = true,
                },
                {
                    name = "RANK_PERSONAL",
                    tab_type = EnumDefine.LeaderBoardSubType.RankType2,
                    redpoint = false,
                    isShow = true,
                },
            },
            redpoint = false,
            isShow = false,--默认是否显示
        },]]
	}
end

return M
