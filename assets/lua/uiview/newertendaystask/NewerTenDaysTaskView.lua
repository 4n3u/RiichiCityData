--[[
    Copyright(c) HappyWoods
    Creator     : chase
    Date        : 2022/9/16 12:46:28
    Comment: 
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIListView = require "UIView/Common/UIListView";
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local Json = require "cjson"
local taskActionDesc= {
	[1051]="D2",
	[1052]="D1",
	[1054]="C1",
	[1055]="B2",
	[1056]="B1",
	[1057]="A2",
	[1058]="A1",
}

function M:ctor()
	self.curSelectIndex = 1;
	self.taskModelData = GameModules.ModelMgr:GetModel(EModelType.NewerTenDaysTask);
	self.remainTime = 0;
end

function M:OnInit(viewGo)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

	self.totalProgressBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.totalProgress);
	self.listView = UIListView.new(self.uiElemsBinder.taskList, self.OnInitRankItem, self.OnUpdateRankItem, self);
	self.toolListUIBinder = {};
	self.tagListUIBinder = {};
	for i,v in ipairs(self.totalProgressBinder.toolList) do
		self.toolListUIBinder[i] = CommonHelper.GetUIElemBinder(v);
		UITools.AddSelfClickHandle(self, v, self.ClickTool,i);
	end
end

function M:OnCollectTask( gameobject,data)
	self.taskModelData:collectNewerTasks({data.data.id});
end

function M:OnGoToTask(go, item_info)
    local task_jump_config = Configuration.task_jump_config
    local cfg_item = task_jump_config[item_info.data.action]
    print("item_info.data.action ",item_info.data.action,cfg_item);
    if cfg_item ~= nil and cfg_item.jump ~= "" then
    	print("item_info.data.action111  ",item_info.data.action);
        local player_count
        if cfg_item.jump == "Matching" then
            if cfg_item.jump_param ~= "" then
                player_count = tonumber(cfg_item.jump_param)
            else
                local last_join_stage = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetLastJoinStageInfo()
                if last_join_stage == nil then
                    player_count = 4
                else
                    player_count = last_join_stage.player_count
                end
            end
            UIHelper.ShowView(UIViewDef[cfg_item.jump], false, player_count)
            self:Close()
        elseif cfg_item.jump == "Role" then
            local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
            local role_list = playerModel:GetRoleListData()
            local cur_use_role_id = playerModel:GetCurRoleID()
            --第一个可以养成的id
            local first_cultivate_role_id
            local is_use_role_cultivate = false
            if role_list ~= nil and cur_use_role_id ~= nil then
                for k, v in ipairs(role_list) do
                    if v.isOwn and v.cultivateStatus == EnumDefine.CultivateStatus.AbleCultivate then
                        if first_cultivate_role_id == nil then
                            first_cultivate_role_id = v.roleID
                        end
                        if v.roleID == cur_use_role_id then
                            is_use_role_cultivate = true
                            break
                        end
                    end
                end
            end
            if is_use_role_cultivate then
                first_cultivate_role_id = cur_use_role_id
            end

            UIHelper.ShowView(UIViewDef[cfg_item.jump], first_cultivate_role_id)
            self:Close()
        else
            local param
            if cfg_item.jump_param ~= nil and cfg_item.jump_param ~= "" then
                param = tonumber(cfg_item.jump_param)
            end
            UIHelper.ShowView(UIViewDef[cfg_item.jump], param)
            self:Close()
        end
    end
end

function M:RefreshTagsRedPoint( ... )
	local states = self.taskModelData:getDaysRedPointState();
	for i,v in ipairs(self.tagListUIBinder) do
		if states[i] == true then
			v.redPoint:SetActive(true);
		else
			v.redPoint:SetActive(false);
		end
	end
end

function M:ClickReward( go,data )
	local awards = data.item_info.data.awards;
	local awardData = awards[data.index];
	local pos = go.transform.position;
	pos.y = pos.y - 0.05;
    UIHelper.ShowView(UIViewDef.ItemTips, awardData, pos)
end

function M:OnInitRankItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    item_info.rewardListBinder = {};
    for i,v in ipairs(elemsBinder.rewardList) do
    	local clickData = {item_info=item_info,index=i};
    	item_info.rewardListBinder[i] = CommonHelper.GetUIElemBinder(v);
    	UITools.AddSelfClickHandle(self, v, self.ClickReward,clickData);
    end
    UITools.AddSelfClickHandle(self, elemsBinder.collect, self.OnCollectTask, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.goTo, self.OnGoToTask, item_info)
    return item_info
end

--[[
NewerTask_State = {
	TaskLock = 0,--锁定
	TaskDoing = 1,--正在进行
	TaskFinish = 2,--已完成
	TaskCollected = 3,--已领取
}
]]
function M:OnUpdateRankItem(item_info, data, data_idx)
    item_info.data = data
    item_info.data_idx = data_idx
    local elemsBinder = item_info.elemsBinder;
    local desc = i18NStr[string.format("task_%s_%s", data.action, data.targetCount)];
    -- print("OnUpdateRankItem ",Json.encode(data));
    if data.action == 1051 or data.action == 1052 or data.action == 1054
     or data.action == 1055 or data.action == 1056
     or data.action == 1057 or data.action == 1058 then
    	local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player);
    	local maxStage = playerModel:GetMaxStageLevel();
    	if maxStage > -1 then
    		local selfStage = i18NStr["STAGE_NAME_"..maxStage];
    		if data.status == NewerTask_State.TaskFinish then
	    	 	 desc = desc.." <color=#44b94c>("..selfStage.."/"..taskActionDesc[data.action]..")</color>";
		    else
		    	 desc = desc.." <color=#ff5151>("..selfStage.."/"..taskActionDesc[data.action]..")</color>";
		    end
    	end
    else
    	if data.status == NewerTask_State.TaskFinish then
    	 	 desc = desc.." <color=#44b94c>("..data.currentCount.."/"..data.targetCount..")</color>";
	    else
	    	 desc = desc.." <color=#ff5151>("..data.currentCount.."/"..data.targetCount..")</color>";
	    end
    end
    LocalizationUtil.UpdateUILanguage(elemsBinder);
   
    elemsBinder.desc.text = desc;
    if elemsBinder.desc.text == "" then
    	print(data.action,data.targetCount);
    end
    for i,v in ipairs(item_info.rewardListBinder) do
    	local _data = item_info.data.awards[i];
    	if _data == nil then
    		elemsBinder.rewardList[i]:SetActive(false);
    	else
    		elemsBinder.rewardList[i]:SetActive(true);
    		ItemHelper.UpdateItemData(v, _data, self.uiResLoaderCmptCache)
    	end
    	if data.status == NewerTask_State.TaskCollected then
    		UITools.GrayGraphics(v.icon.gameObject);
    		UITools.GrayGraphics(v.bg.gameObject);
    		v.collected:SetActive(true);
    	else
    		UITools.DisableAllGrays(v.icon.gameObject);
    		UITools.DisableAllGrays(v.bg.gameObject);
    		v.collected:SetActive(false);
    	end
    end
    elemsBinder.collected:SetActive(false);
	elemsBinder.collect:SetActive(false);
	elemsBinder.goTo:SetActive(false);
	elemsBinder.unStart:SetActive(false);
    local bgRes = "sevendays_tabbar_tiao1";
	if data.status == NewerTask_State.TaskFinish then
		bgRes = "sevendays_tabbar_tiao2";
		elemsBinder.collect:SetActive(true);
	elseif data.status == NewerTask_State.TaskLock then
		elemsBinder.unStart:SetActive(true);
	elseif  data.status == NewerTask_State.TaskDoing then
		elemsBinder.goTo:SetActive(true);
	elseif  data.status == NewerTask_State.TaskCollected then
		elemsBinder.collected:SetActive(true);
    end
    elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivityNewerSevenDays, bgRes);
end


function M:ClickTool(gameobject,index)
	print("ClickTool ",index);
	local step = self.taskModelData.taskData.steps[index];
	if step ~= nil then
		if step.status == NewerTask_State.TaskFinish then
			self.taskModelData:collectNewerStep(index-1);
		else
			if index < 3 then
				local data = {itemID=step.awards[1].itemId,num=0};
				local pos = gameobject.transform.position;
				pos.y = pos.y - 0.05;
	    		UIHelper.ShowView(UIViewDef.ItemTips, data, pos)
	    	else
	    		local id = step.awards[1].itemId;
	    		if index == 3 then
	    			CommonHelper.ShowEquiPreview(id);
	    		elseif index == 4 then
   					UIHelper.ShowView(UIViewDef.RoleDes, nil,0,10002,EnumDefine.RoleSubViewType.RoleDes,{isShowEmoji=true},0)
	    			 -- UIHelper.ShowView(UIViewDef.Role, 10002, EnumDefine.RoleSubViewType.RoleDes,{isShowEmoji=true});
	    		elseif index == 5 then 
	    			self:CheckRole();
	    		end
    		end
		end
	end
end

function M:OnUpdate( ... )
	if self.taskModelData ~= nil and self.taskModelData.taskData ~= nil then
		local nTime = self.taskModelData.taskData.endAt - self.taskModelData.taskData.currentAt;
		local passTime = os.time() - self.taskModelData.taskData.startTime;
		nTime = nTime - passTime;
		self.remainTime = nTime;
		if nTime < 0 then
			nTime = 0;
		end
		local d, h, m, s;
	    d = math.floor(nTime / 3600 / 24);
	    nTime = nTime - 3600 * 24 * d;
	    h = math.floor(nTime / 3600);
	    nTime = nTime - 3600 * h;
	    m = math.floor(nTime / 60);
	    s = nTime - 60 * m;
	    local desc = i18NStr["NEWER_TASK_TIME"];
	    self.uiElemsBinder.time.text = string.format(desc,d,h,m,s);
	    if self.remainTime <= 0 then
	    	CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
	    	local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity);
	    	activityModel:RemoveActivity(EnumDefine.ActivityType.NewerSevenDays);
 			self:Close()
	    end
	end
	
end

function M:ShowDay( day )
	self.curSelectIndex = day;
	for i,v in ipairs(self.tagListUIBinder) do
		if i == self.curSelectIndex then
			v.unSelect:SetActive(false);
			v.select:SetActive(true);
		else
			v.unSelect:SetActive(true);
			v.select:SetActive(false);
		end
	end
	self:RefreshTask(true);
end

function M:OnToggle( gameobject,index )
	if self.curSelectIndex == index then
		return;
	end
	self:ShowDay(index);
end

function M:CreateTags( ... )
	if self.tagListUIBinder == nil or #self.tagListUIBinder <= 0 then
		local totalDays = #self.taskModelData.taskData.days;
		local day_desc = i18NStr["NEWER_TASK_DAY"];
		for i=1,totalDays do
			local tagItem = FunctionUtil.newObject(self.uiElemsBinder.tab);
			FunctionUtil.setParent(tagItem,self.uiElemsBinder.tabList);
			UITools.AddSelfClickHandle(self,tagItem,self.OnToggle,i);
			self.tagListUIBinder[i] = CommonHelper.GetUIElemBinder(tagItem);
			self.tagListUIBinder[i].name_txt.text = string.format(day_desc,i);
			local binder = self.tagListUIBinder[i];
			if self.taskModelData.taskData.dayIndex + 1 < i then
				binder.lock:SetActive(true);
				binder.unSelectBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivityNewerSevenDays, "sevendays_tab_day03");
			else
				binder.lock:SetActive(false);
				binder.unSelectBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivityNewerSevenDays, "sevendays_tab_day01");
			end
		end
		self.uiElemsBinder.tab:SetActive(false);
		self:ShowDay(self.curSelectIndex);
	end
end

function M:RefreshTask(reset)
	local tasks = self.taskModelData.taskData.days[self.curSelectIndex].tasks;
	self.listView:UpdateListData(tasks,reset);
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self.taskModelData.taskData = nil;
    self.taskModelData:getNewerTask();
    if not self.handle then
		self.handle = UpdateBeat:CreateListener(self.OnUpdate, self);
	end
	UpdateBeat:AddListener(self.handle)
end

function M:OnClickClose( ... )
	self:Close();
	self.curSelectIndex = 1;
end

function M:RefreshProgress( ... )
	self.totalProgressBinder.totalToolCount.text = self.taskModelData.taskData.newerPoint;
	for i,v in ipairs(self.toolListUIBinder) do
		local step = self.taskModelData.taskData.steps[i];
		if step ~= nil then
			local award = step.awards[1];
			if i < 4 then
				ItemHelper.UpdateItemData(v, award, self.uiResLoaderCmptCache)
			end
			v.point.text = step.newerPoint;
			if self.taskModelData.taskData.newerPoint >= step.newerPoint then
				v.fill:SetActive(true);
			else
				v.fill:SetActive(false);
			end
			if step.status == NewerTask_State.TaskFinish then
				v.fX_edge_glow:SetActive(true);
			else
				v.fX_edge_glow:SetActive(false);
			end
			if step.status == NewerTask_State.TaskCollected then
				UITools.GrayGraphics(v.icon.gameObject);
	    		UITools.GrayGraphics(v.frame.gameObject);
	    		v.collected:SetActive(true);
	    		if v.preview ~= nil then
	    			v.preview:SetActive(false);
	    		end
			else
				UITools.DisableAllGrays(v.icon.gameObject);
	    		UITools.DisableAllGrays(v.frame.gameObject);
	    		v.collected:SetActive(false);
	    		if v.preview ~= nil then
	    			v.preview:SetActive(true);
	    		end
			end
		end
	end
	local lastStep = self.taskModelData.taskData.steps[#self.taskModelData.taskData.steps];
	self.totalProgressBinder.progressVal.fillAmount = self.taskModelData.taskData.newerPoint/lastStep.newerPoint;
end

function M:OnRespGetNewerTask( data,req_data )
	self.taskModelData = GameModules.ModelMgr:GetModel(EModelType.NewerTenDaysTask);
	self.curSelectIndex = self.taskModelData.taskData.dayIndex+1;
	local totalDays = #self.taskModelData.taskData.days;
	if totalDays <= 0 then
		self:Close();
		return;
	end
	local collectDay = self.taskModelData:getDayIndexCanCollect();
	if collectDay ~= -1 then
		self.curSelectIndex = collectDay;
	end
	if self.curSelectIndex > totalDays then
		self.curSelectIndex = totalDays;
	end
	self:CreateTags();
	self:RefreshProgress();
	self:RefreshTagsRedPoint();
end

function M:OnRespCollectNewerTasks( data,req_data )
	if data.incNewerPoint ~= nil and data.incNewerPoint > 0 then 
		local special = {category=0,count=data.incNewerPoint,itemId=self.taskModelData.specialToolId};
		table.insert(data.awards,1,special);
	end
	CommonHelper.ShowReward(data.awards);
	self.taskModelData:updateTaskData(data);
	self:RefreshTask(false);
	self:RefreshProgress();
	self:RefreshTagsRedPoint();
end

function M:OnRespCollectNewerStep( data,req_data )
	CommonHelper.ShowReward(data);
	self.taskModelData:updateStepState(req_data.stepIndex+1);
	self:RefreshProgress();
end

function M:CheckRole( ... )
	UIHelper.ShowView(UIViewDef.RoleSkin,1000202, 10002,0);
end

function M:CloseTips( ... )
	self.uiElemsBinder.newerSevenTaskTips:SetActive(false);
end

function M:ShowTips( ... )
	self.uiElemsBinder.newerSevenTaskTips:SetActive(true);
	--UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr.NEWER_TASK_TIPS2, self.uiElemsBinder.tipBtn.transform.position)
end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.respGetNewerTask, self.OnRespGetNewerTask)
    Event.AddSelfListener(self, NetEvt.respCollectNewerTasks, self.OnRespCollectNewerTasks)
    Event.AddSelfListener(self, NetEvt.respCollectNewerStep, self.OnRespCollectNewerStep)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.checkRole, self.CheckRole)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeTips, self.CloseTips)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.tipBtn, self.ShowTips)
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
    local day_desc = i18NStr["NEWER_TASK_DAY"];
    for i,v in ipairs(self.tagListUIBinder) do
    	v.name_txt.text = string.format(day_desc,i);
    end
	uiElemsBinder.timeDesc.text = DateUtil.TransLocalTimeByStr(i18NStr.NEWER_TASK_REFRESH)
end


--界面销毁
function M:OnDestroy()
	if self.handle then
		UpdateBeat:RemoveListener(self.handle)	
 	end
end

return M
