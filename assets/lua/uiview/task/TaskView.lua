--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/6/24 12:22:23
    Comment: 任务
]]
local TimerTable = require "Common/TimerTable"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local SimpleListView = require "UIView.Common.SimpleListView"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local tab_clolors = {
    Color.New(1, 1, 1, 1),
    Color.New(210 / 255, 224 / 255, 245 / 255),
}

local task_txt_colors = {
    [1] = Color.New(107 / 255, 74 / 255, 34 / 255, 1),
    [2] = Color.New(46 / 255, 69 / 255, 100 / 255, 1),
    [3] = Color.New(102 / 255, 120 / 255, 145 / 255, 1),
}

local TaskAwardType = {
    Daily = 1,     --每日任务
    Growth = 2,    --成长任务
    Box = 3,       --每日任务宝箱
    Weekly = 4,    --每周任务
    WeeklyBox = 5, --每周任务宝箱
    Special = 6,   --特殊任务
}

local get_next_refresh_time_stamp = function(cur_time)
    local time_start = 1691352000
    local time_less = 1691956800 - time_start --一个周期的时间
    local bei = math.floor((cur_time - time_start) / time_less)  + 1
    local next_update_time =  bei * time_less + time_start
    return next_update_time
end

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.prefabLoader = PrefabLoader.new()
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    for _, go in ipairs(uiElemsBinder.nodes) do
        go:SetActive(false)
    end
    self.tab_comp = MultiToggleComp.new(uiElemsBinder.tab_list, 1, tab_clolors, self.OnTabChange, self)
    self.dayBinder =  CommonHelper.GetUIElemBinder(uiElemsBinder.nodes[1])
    self.weeklyBinder =  CommonHelper.GetUIElemBinder(uiElemsBinder.nodes[2])
    self.specialBinder =  CommonHelper.GetUIElemBinder(uiElemsBinder.nodes[3])
    self.day_list_view = SimpleListView.new(self.dayBinder.content, self.dayBinder.dayTaskItem, self.InitTaskItem, self.OnUpdateTaskItem, self, EnumDefine.TaskType.Daily)
    self.weekly_list_view = SimpleListView.new(self.weeklyBinder.content, self.weeklyBinder.weeklyTaskItem, self.InitTaskItem, self.OnUpdateTaskItem, self, EnumDefine.TaskType.Weekly)
    self.special_list_view = SimpleListView.new(self.specialBinder.content, self.specialBinder.specialTaskItem, self.InitTaskItem, self.OnUpdateTaskItem, self, EnumDefine.TaskType.Special)
    ---@type RedTreeModel
    self.redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
end

function M:OnShow(tab_idx)
    self.timerTable = TimerTable.new()
    self.taskModel = GameModules.ModelMgr:GetModel(EModelType.Task)
    self.taskModel:userTask()
    if tab_idx == nil then
        tab_idx = 1
        --查看是否有任务奖励领取
        local has_award, has_daily_finish, has_weekly_finish,has_special_finish, isHaveDailyActiveReward,isHaveWeeklyActiveReward = GameModules.ModelMgr:GetModel(EModelType.Task):HasFinishTask()
        if has_award then
            if has_daily_finish or isHaveDailyActiveReward then
                tab_idx = 1
            elseif has_weekly_finish or isHaveWeeklyActiveReward then
                tab_idx = 2
            elseif has_special_finish then
                tab_idx = 3
            end
        end
    end

    self.tab_comp:SetSelect(tab_idx)
    self:OnTabChange(tab_idx, 1)
    self:UpdateTaskData()
    self:OnChangeRoleTimer()
    self.conentIndexs = {9,10,11}
    self.curConentIndex = 1
    self.isFirstOpenPanel = true
    self:ShowMsgConent(self:GetMsgConentIdxOnEnter())
    CommonHelper.GameFlowLog("mission_visit")
    CommonHelper.SetTaskViewAction(EnumDefine.TaskAction.ViewMission)

    --GH联动的new红点要特殊处理
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.GHLycoris)
    if activity_data == nil or CommonHelper.GetCurrSrvTime() >= activity_data.endTime then
        self.redTreeModel:TryClearRedByName(RedEnumDefine.RedName.HallTaskSpecialNewCheck)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.close_btn, self.OnClickClose)

    local dayBinder = self.dayBinder
    local dayActBinder = CommonHelper.GetUIElemBinder(dayBinder.activeNode)
    for idx = 1,4 do
        local awardGo = dayActBinder.day_award_list[idx]
        UITools.AddSelfClickHandle(self, awardGo, self.OnClickActiveItem, idx,EnumDefine.TaskType.Daily)
    end

    local weeklyBinder = self.weeklyBinder
    local weeklyActBinder = CommonHelper.GetUIElemBinder(weeklyBinder.activeNode)
    for idx = 1,4 do
        local awardGo = weeklyActBinder.day_award_list[idx]
        UITools.AddSelfClickHandle(self, awardGo, self.OnClickActiveItem, idx,EnumDefine.TaskType.Weekly)
    end

    UITools.AddSelfButtonClick(self, uiElemsBinder.oneKeyBtn, self.OnClickOneKeyBtn)
    Event.AddSelfListener(self, NetEvt.userTask, self.OnUserTask)
    Event.AddSelfListener(self, NetEvt.userTaskAward, self.OnUserTaskAward)
    Event.AddSelfListener(self, NetEvt.taskBoxAward, self.OnTaskBoxAward)
    Event.AddSelfListener(self, NetEvt.collectTaskAward, self.OnCollectTaskAward)
end



--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.is_play_click_role_sound = nil
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.hide_msg_timer ~= nil then
        self.hide_msg_timer:Stop()
        self.hide_msg_timer = nil
    end
    if self.show_msg_timer ~= nil then
        self.show_msg_timer:Stop()
        self.show_msg_timer = nil
    end
    if self.roleGo ~= nil then
        UITools.RemoveSelfClickHandle(self, self.roleGo)
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
    end
    GameModules.ModelMgr:GetModel(EModelType.Room):ClearInGameData()
    self.taskModel:userTask(true)
end

--界面销毁
function M:OnDestroy()
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
end

function M:OnClickClose()
    CommonHelper.GameFlowLog("mission_back")
    self:Close()
end

function M:OnClickActiveItem(go, idx,task_type)
    local data = self.taskModel:GetUserTaskData()
    if data == nil then
        return 
    end
    local view_log = ""
    local reward_log = ""
    local params1 = ""
    local params2 = ""
    local box = nil
    if task_type == EnumDefine.TaskType.Daily then
        local dailyDetail = data.dailyDetail
        if dailyDetail and dailyDetail.boxs then
            box = dailyDetail.boxs[idx]
        end
       params1 = i18NStr["TASK_ACTIVE_DAY_TIPS_TITLE_" .. idx]
       params2 = i18NStr["TASK_ACTIVE_DAY_TIPS_" .. idx]
       view_log = "mission_daily_pack_check_click"
       reward_log = "mission_daily_pack_claim_click"

  
    elseif task_type == EnumDefine.TaskType.Weekly then
        local weeklyDetail = data.weeklyDetail
        if weeklyDetail and weeklyDetail.boxs then
            box = weeklyDetail.boxs[idx]
        end
        params1 = i18NStr["TASK_ACTIVE_WEEK_TIPS_TITLE_" .. idx]
        params2 = i18NStr["TASK_ACTIVE_WEEK_TIPS_" .. idx]
        view_log = "mission_week_pack_check_click"
        reward_log = "mission_week_pack_claim_click"
    end

    if box == nil then
        return 
    end
    if box.status ~= EnumDefine.TaskStatus.Finish then
        UIHelper.ShowView(UIViewDef.UpDirectTips,params1,params2, go.transform.position, idx,task_type)
        CommonHelper.GameFlowLog(view_log)
        return
    end

    CommonHelper.GameFlowLog(reward_log)
    self.taskModel:taskBoxAward(box.boxId,task_type)
    CommonHelper.SetTaskViewAction(EnumDefine.TaskAction.ViewMissionAward)
end

function M:OnLongPressDayAward(go, idx)
    UIHelper.ShowView(UIViewDef.UpDirectTips,i18NStr["TASK_ACTIVE_DAY_TIPS_TITLE_" .. idx], i18NStr["TASK_ACTIVE_DAY_TIPS_" .. idx], go.transform.position, idx)
end

function M:OnClickReceiveBtn(go, item_info, type)
    local data = item_info.data
    self.taskModel:userTaskAward(data.taskId, type)
    CommonHelper.SetTaskViewAction(EnumDefine.TaskAction.ViewMissionAward)
    if type == EnumDefine.TaskType.Daily then
        CommonHelper.GameFlowLog("mission_daily_task_claim_click")
    elseif type ==  EnumDefine.TaskType.Weekly then
        CommonHelper.GameFlowLog("mission_week_task_claim_click")
    end
end


function M:OnClickOneKeyBtn(go)
    local has_award, has_daily_finish, has_weekly_finish,isHaveDailyActiveReward,isHaveWeeklyActiveReward = self.taskModel:HasFinishTask()
    local typeList
    if self.cur_select_tab_idx == 1 then
        typeList = {TaskAwardType.Daily,TaskAwardType.Box}
        CommonHelper.GameFlowLog("mission_daily_claimall_click")
    elseif self.cur_select_tab_idx == 2 then
        CommonHelper.GameFlowLog("mission_week_claimall_click")
        typeList = {TaskAwardType.Weekly,TaskAwardType.WeeklyBox}
    elseif self.cur_select_tab_idx == 3 then
        CommonHelper.GameFlowLog("mission_week_claimall_click")
        typeList = {TaskAwardType.Special}
    end
    self.taskModel:collectTaskAward(typeList)
    CommonHelper.SetTaskViewAction(EnumDefine.TaskAction.ViewMissionAward)
end

function M:OnClickGoToBtn(go, item_info,type)
    local task_jump_config = Configuration.task_jump_config
    local cfg_item = task_jump_config[item_info.data.action]
    if cfg_item ~= nil and cfg_item.jump ~= "" then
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
            self:CheckClosePanel(cfg_item.jumpReturnParam)
        elseif cfg_item.jump == "Role" then
            local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
            local cur_use_role_id = playerModel:GetCurRoleID()
            UIHelper.ShowView(UIViewDef[cfg_item.jump], cur_use_role_id)
            self:CheckClosePanel(cfg_item.jumpReturnParam)
        elseif cfg_item.jump == "Activity" then
            local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
            local param
            if cfg_item.jump_param ~= nil then
                if cfg_item.jump_param ~= "" then
                    param = tonumber(cfg_item.jump_param)
                    local aim_act = activityModel:GetActivityData(param)
                    if aim_act then
                        UIHelper.ShowView(UIViewDef[cfg_item.jump], aim_act)
                    end
                else
                    UIHelper.ShowView(UIViewDef[cfg_item.jump])
                end
            end
        elseif cfg_item.jump == "GHPool" then
            UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.GHFemalePool)
            self:Close()
        else
            local param
            if cfg_item.jump_param ~= nil and cfg_item.jump_param ~= "" then
                param = tonumber(cfg_item.jump_param)
            end
            UIHelper.ShowView(UIViewDef[cfg_item.jump], param)
            self:CheckClosePanel(cfg_item.jumpReturnParam)
        end
    end
    if type == EnumDefine.TaskType.Daily then
        CommonHelper.GameFlowLog("mission_daily_task_to_click")
    elseif type == EnumDefine.TaskType.Weekly then
        CommonHelper.GameFlowLog("mission_week_task_to_click")
    end
end

--由于需求某些跳转不需要关闭本任务界面，所以不关闭
--jumpReturnParam为1就是不关闭
function M:CheckClosePanel(jumpReturnParam)
    if jumpReturnParam == 0 then
        self.timerTable:Append(function()
            self:Close()
        end,0.04,1)
    end
end

function M:OnClickAward(go, data)
    local category = data.category
    if category == nil or category == EnumDefine.Category.Item then
        UIHelper.ShowView(UIViewDef.ItemTips, data, go.transform.position)
    end
end

function M:InitTaskItem(item_info, type)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.receiveTxt.text = i18NStr.TASK_STATUS_RECEIVE
    elemsBinder.receivedTxt.text = i18NStr.TASK_STATUS_RECEIVED
    elemsBinder.goToTxt.text = i18NStr.TASK_STATUS_GOTO
    UITools.AddSelfButtonClick(self, elemsBinder.receiveBtn, self.OnClickReceiveBtn, item_info, type)
    UITools.AddSelfButtonClick(self, elemsBinder.goToBtn, self.OnClickGoToBtn, item_info, type)
end

function M:OnUpdateTaskItem(item_info, data, data_idx, type)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.taskTxt.text = i18NStr[string.format("task_%s_%s", data.action, data.taskTimes)]
    elemsBinder.progressTxt.text = string.format("%s/%s", data.usetTimes, data.taskTimes)
    local progress =  (data.usetTimes / data.taskTimes)
    if progress > 1 then
        progress = 1
    end
    local bg_sprite_name = "mission_frame_list_a01"
    local bg_progress_name = "mission_bar_img01_barbg"
    local progress_name = "mission_bar_img02_pt"
    local txt_color
    if data.status == EnumDefine.TaskStatus.Finish then
        bg_sprite_name = "mission_frame_list_a02"
        bg_progress_name = "mission_bar_img01_barbg"
        progress_name = "mission_bar_img02_pt"
        elemsBinder.receiveBtn.gameObject:SetActive(true)
        elemsBinder.receivedBtn.gameObject:SetActive(false)
        elemsBinder.goToBtn.gameObject:SetActive(false)
        txt_color = task_txt_colors[1]
        UITools.DisableAllGrays(elemsBinder.vipTask);
    elseif data.status == EnumDefine.TaskStatus.Received then
        bg_sprite_name = "mission_frame_list_a01"
        bg_progress_name = "mission_bar_img02_barbg"
        progress_name = "mission_bar_img04_pt"
        elemsBinder.receiveBtn.gameObject:SetActive(false)
        elemsBinder.receivedBtn.gameObject:SetActive(true)
        elemsBinder.goToBtn.gameObject:SetActive(false)
        txt_color = task_txt_colors[3]
        UITools.GrayGraphics(elemsBinder.vipTask);
    else
        bg_sprite_name = "mission_frame_list_a01"
        bg_progress_name = "mission_bar_img01_barbg"
        progress_name = "mission_bar_img02_pt"
        elemsBinder.goToBtn.gameObject:SetActive(true)
        elemsBinder.receiveBtn.gameObject:SetActive(false)
        elemsBinder.receivedBtn.gameObject:SetActive(false)
        txt_color = task_txt_colors[2]
        UITools.DisableAllGrays(elemsBinder.vipTask);
    end
    if self.cur_select_tab_idx == 3 then
        txt_color = task_txt_colors[1]
    end
    if data.isVip == true then
        elemsBinder.vipTask:SetActive(true);
    else
        elemsBinder.vipTask:SetActive(false);
    end
    if elemsBinder.bg then
        elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Task, bg_sprite_name)
    end
    elemsBinder.progress_bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Task, bg_progress_name)
    elemsBinder.progress.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Task, progress_name)
    elemsBinder.taskTxt.color = txt_color
    elemsBinder.progressTxt.color = txt_color

    elemsBinder.progress.rectTransform.sizeDelta = Vector2.New(471.3 * progress,13.1)
    local award_len = #data.award
    for idx = 1, award_len do
        local awardGo = UIHelper.GetChildObj(elemsBinder.awardContent, elemsBinder.goodsItem, idx)
        local awardBinder = CommonHelper.GetUIElemBinder(awardGo)
        ItemHelper.UpdateItemData(awardBinder, data.award[idx], self.uiResLoaderCmptCache)
        awardBinder.receivedMask:SetActive(data.status == EnumDefine.TaskStatus.Received)
        UITools.RemoveSelfClickHandle(self, awardGo)
        UITools.AddSelfClickHandle(self, awardGo, self.OnClickAward, data.award[idx])
    end
    UIHelper.HideLeftObj(elemsBinder.awardContent, award_len)
end

function M:OnTabChange(idx, pre_select_idx)
    self.uiElemsBinder.tab_list[idx].transform:SetAsLastSibling()
    local uiElemsBinder = self.uiElemsBinder
    if pre_select_idx ~= nil then
        uiElemsBinder.nodes[pre_select_idx]:SetActive(false)
    end
    uiElemsBinder.nodes[idx]:SetActive(true)
    self.cur_select_tab_idx = idx
    self:UpdateTaskData()
    --self:UpdateTaskLayout()
    if self.cur_select_tab_idx == 1 then
        uiElemsBinder.upate_tips.text = DateUtil.TransLocalTimeByStr(i18NStr.TASK_UPDATE_TIPS)
        CommonHelper.GameFlowLog("mission_daily_display")
    elseif self.cur_select_tab_idx == 2 then
        local timestamp = get_next_refresh_time_stamp(CommonHelper.GetCurrSrvTime())
        local show_time = string.format("%s",os.date("%m/%d %H:%M", timestamp))  
        local show_str = string.format(i18NStr.TASK_UPDATE_TIPS_WEEK,show_time)
        uiElemsBinder.upate_tips.text = show_str
        CommonHelper.GameFlowLog("mission_week_display")
    elseif self.cur_select_tab_idx == 3 then
        uiElemsBinder.upate_tips.text = DateUtil.TransLocalTimeByStr(i18NStr.TASK_UPDATE_TIPS_GH_LIMITED)
        self.redTreeModel:TryClearRedByName(RedEnumDefine.RedName.HallTaskSpecialNewCheck)
    end
end

function M:UpdateActiveNode(activeNode, detail,task_type)
    local elemsBinder = CommonHelper.GetUIElemBinder(activeNode)
    local day_boxs = {}

    local dailyActiveNum = 0
    if task_type == EnumDefine.TaskType.Daily then
        for _, v in ipairs(detail.boxs) do
            if v.boxType == 1 then
                table.insert(day_boxs, v)
            end
        end
        dailyActiveNum = detail.dailyActiveNum
    else
        for _, v in ipairs(detail.boxs) do
            if v.boxType == 3 then
                table.insert(day_boxs, v)
            end
        end
        dailyActiveNum = detail.weekActiveNum
    end
    --活跃
    elemsBinder.curr_active.text = dailyActiveNum
    local fullWeight = 746
    local curWeight
    if dailyActiveNum <= day_boxs[1].activeNum then
        curWeight = (dailyActiveNum/day_boxs[1].activeNum) * 165
    elseif dailyActiveNum > day_boxs[1].activeNum and dailyActiveNum <= day_boxs[2].activeNum then
        curWeight = ((dailyActiveNum - day_boxs[1].activeNum)/(day_boxs[2].activeNum - day_boxs[1].activeNum)) * (fullWeight/4) + 165
    elseif dailyActiveNum > day_boxs[2].activeNum and dailyActiveNum <= day_boxs[3].activeNum then
        curWeight = ((dailyActiveNum - day_boxs[2].activeNum)/(day_boxs[3].activeNum - day_boxs[2].activeNum)) * (fullWeight/4) + 360
    else
        curWeight = ((dailyActiveNum - day_boxs[3].activeNum)/(day_boxs[4].activeNum - day_boxs[3].activeNum)) * (fullWeight/4) + 555
    end

    if curWeight > fullWeight or dailyActiveNum >= day_boxs[4].activeNum then
        curWeight = fullWeight
    end

    for idx = 1, 4 do
        local txt = elemsBinder.active_num_list[idx]
        local txt2 = elemsBinder.active_num_list2[idx]
        local awardGo = elemsBinder.day_award_list[idx]
        local awardBinder = CommonHelper.GetUIElemBinder(awardGo)
        local box = day_boxs[idx]
        txt.text = box.activeNum
        txt2.text = box.activeNum
        awardBinder.receivedMask:SetActive(box.status == EnumDefine.TaskStatus.Received)
        awardBinder.recievingEffect:SetActive(box.status == EnumDefine.TaskStatus.Finish)
        if box.status == EnumDefine.TaskStatus.Finish then
            awardBinder.animator:Play("GoodsItem")
            awardBinder.animator.enabled = true
        else
            awardBinder.animator:Play("GoodsItem")
            awardBinder.animator:Update(0)
            awardBinder.animator.enabled = false
        end
    end
    elemsBinder.progress.rectTransform.sizeDelta = Vector2.New(curWeight,10.98)
end

function M:UpdateDay(dailyDetail)
    local elemsBinder = self.dayBinder
    self:UpdateActiveNode(elemsBinder.activeNode, dailyDetail,EnumDefine.TaskType.Daily)
    self.day_list_view:UpdateListData(dailyDetail.tasks)
end

function M:UpdateWeekly(weeklyDetail)
    local elemsBinder = self.weeklyBinder
    self:UpdateActiveNode(elemsBinder.activeNode, weeklyDetail,EnumDefine.TaskType.Weekly)
    local list_data = self:SortTask(weeklyDetail.tasks)
    self.weekly_list_view:UpdateListData(list_data)
end

function M:UpdateSpecial(specialDetail)
    local isHaveSpecial = specialDetail and specialDetail.tasks and #specialDetail.tasks > 1
    if isHaveSpecial then
        self.uiElemsBinder.upateTipsRect.sizeDelta = Vector2.New(375.13,74)
        self.uiElemsBinder.upateTipsRect.anchoredPosition = Vector2.New(121.66,0)
        self.uiElemsBinder.tab_list[3]:SetActive(true)
        local list_data = self:SortTask(specialDetail.tasks)
        self.special_list_view:UpdateListData(list_data)
    else
        self.uiElemsBinder.upateTipsRect.sizeDelta = Vector2.New(618.4602,74)
        self.uiElemsBinder.upateTipsRect.anchoredPosition = Vector2.New(0,0)
        self.uiElemsBinder.tab_list[3]:SetActive(false)
    end
end

function M:SortTask(task_list_data)
    
    local task_status_sort_num =
    {
        [EnumDefine.TaskStatus.Finish] = 1,
        [EnumDefine.TaskStatus.Doing] = 2,
        [EnumDefine.TaskStatus.Todo] = 3,
        [EnumDefine.TaskStatus.Lock] = 4,
        [EnumDefine.TaskStatus.Received] = 5,
    }

    local sort_task = {
        [3101] = 1,
        [4009] = 2,

        [1044] = 4,

    }

    table.sort(task_list_data,function(a,b)
        if a.status ~= b.status then
            return task_status_sort_num[a.status] < task_status_sort_num[b.status]
        else
           if a.action == 3101 and b.action ~= 3101 then
              return true
           elseif a.action ~= 3101 and b.action == 3101 then
              return false
           else

               if a.action == 4009 and b.action ~= 4009 then
                  return  true
               elseif  a.action ~= 4009 and b.action == 4009 then
                  return false
               else
                    if a.action == 2016 and b.action ~= 2016 then
                        return  true
                    elseif  a.action ~= 2016 and b.action == 2016 then
                        return false
                    else
                        if a.action == b.action then
                            if a.status == EnumDefine.TaskStatus.Received and b.status == EnumDefine.TaskStatus.Received then
                                return a.taskTimes > b.taskTimes
                            else
                                return a.taskTimes < b.taskTimes
                            end
                        else
                            return a.taskId < b.taskId
                        end
                    end
               end
           end
        end
    end)
    return task_list_data
end


function M:UpdateTaskData()
    local data = self.taskModel:GetUserTaskData()
    if data ~= nil then
--[[
        local has_award, has_daily_finish, has_weekly_finish,isHaveDailyActiveReward,isHaveWeeklyActiveReward = self.taskModel:HasFinishTask()
        self.tab_comp.elemsBinders[1].redPoint:SetActive(has_daily_finish or isHaveDailyActiveReward)
        self.tab_comp.elemsBinders[2].redPoint:SetActive(has_weekly_finish or isHaveWeeklyActiveReward)
]]
        self:RegisterRed(RedEnumDefine.RedName.HallTaskDaily,self.tab_comp.elemsBinders[1].redPoint)
        self:RegisterRed(RedEnumDefine.RedName.HallTaskWeek,self.tab_comp.elemsBinders[2].redPoint)
        self:RegisterRed(RedEnumDefine.RedName.HallTaskSpecial,self.tab_comp.elemsBinders[3].redPoint)
        self:UpdateDay(data.dailyDetail)
        self:UpdateWeekly(data.weeklyDetail)
        self:UpdateSpecial(data.specialDetail)
        self:UpdateTaskLayout()
    end
end

function M:UpdateTaskLayout()
    local has_award, has_daily_finish, has_weekly_finish,has_special_finish, isHaveDailyActiveReward,isHaveWeeklyActiveReward = self.taskModel:HasFinishTask()
    if self.cur_select_tab_idx == 1 then
        self.uiElemsBinder.dayrRewardShow:SetActive(has_daily_finish or isHaveDailyActiveReward)
        self.uiElemsBinder.rewardtext.text = i18NStr.task_tips_claim_All
    elseif self.cur_select_tab_idx == 2 then
        self.uiElemsBinder.dayrRewardShow:SetActive(has_weekly_finish or isHaveWeeklyActiveReward)
        self.uiElemsBinder.rewardtext.text = i18NStr.task_tips_claim_All
    elseif self.cur_select_tab_idx == 3 then
        self.uiElemsBinder.dayrRewardShow:SetActive(has_special_finish)
        self.uiElemsBinder.rewardtext.text = i18NStr.task_tips_claim_All
    end

    if has_award or isHaveDailyActiveReward or isHaveWeeklyActiveReward then
        if has_daily_finish or isHaveDailyActiveReward then
            self:SetDayTaskHaveReward()
        else
            self:SetDayTaskNormal()
        end
        if has_weekly_finish or isHaveWeeklyActiveReward then
            self:SetGrowHaveReward()
        else
            self:SetGrowNormal()
        end
        if has_special_finish then
            self:SetSpecialHaveReward()
        else
            self:SetSpecialNormal()
        end
    else
        self:SetDayTaskNormal()
        self:SetGrowNormal()
        self:SetSpecialNormal()
    end
end

function M:SetDayTaskNormal()
    self.uiElemsBinder.dayTaskListRect.sizeDelta = Vector2.New(1166,644.6)
    self.uiElemsBinder.dayTaskListRect.anchoredPosition = Vector2.New(173,132.2)
end

function M:SetDayTaskHaveReward()
    self.uiElemsBinder.dayTaskListRect.sizeDelta = Vector2.New(1166,533.81)
    self.uiElemsBinder.dayTaskListRect.anchoredPosition = Vector2.New(173,76.861)
end

function M:SetGrowNormal()
    self.uiElemsBinder.weeklyTaskListRect.sizeDelta = Vector2.New(1166,644.6)
    self.uiElemsBinder.weeklyTaskListRect.anchoredPosition = Vector2.New(173,132.2)
end

function M:SetGrowHaveReward()
    self.uiElemsBinder.weeklyTaskListRect.sizeDelta = Vector2.New(1166,533.81)
    self.uiElemsBinder.weeklyTaskListRect.anchoredPosition = Vector2.New(173,76.861)
end

function M:SetSpecialNormal()
    self.uiElemsBinder.specialTaskListRect.sizeDelta = Vector2.New(1166,798.4918)
    self.uiElemsBinder.specialTaskListRect.anchoredPosition = Vector2.New(173,55.34549)
end

function M:SetSpecialHaveReward()
    self.uiElemsBinder.specialTaskListRect.sizeDelta = Vector2.New(1166,687.69)
    self.uiElemsBinder.specialTaskListRect.anchoredPosition = Vector2.New(173,0)
end

function M:OnChangeRoleTimer()
    if self.roleGo ~= nil then
        UITools.RemoveSelfClickHandle(self, self.roleGo)
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
    end
    local role_id,skin_id,model = 10001,0,0
    local resName = CommonHelper.GetSpineResName(role_id,skin_id,model)
    local role_prfab = self.prefabLoader:Load(EResType.Spine, resName,role_id,skin_id,model,self.uiResLoaderCmptCache)
    self.roleGo = FunctionUtil.newObject(role_prfab, self.uiElemsBinder.roleNode)
    self.initRoleScale = self.roleGo.transform.localScale
    self.initRolePos = self.roleGo.transform.localPosition
    if self.initMsgBgPos == nil then
        self.initMsgBgPos = self.uiElemsBinder.msgBg.transform.localPosition;
    end
    UITools.AddSelfClickHandle(self, self.roleGo, self.OnClickRole)
end

function M:UpdateRoleScaleAndPos( data )
    if self.roleGo == nil then
        return
    end
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local homeData = playerModel:GetHomeUserData();
    if data ~= nil then
        homeData = data;
    end
    local role_id,skin_id,model = 10001,0,0
    if homeData.skinSize ~= 0 and homeData.skinSize ~= nil then
        if homeData.skinID == skin_id and homeData.roleID == role_id then
            local curScale = homeData.skinSize/100;
            local curLocalPos = Vector3(homeData.skinX,homeData.skinY,1);
            self.roleGo.transform.localPosition = curLocalPos;
            local diff = curLocalPos - self.initRolePos;
            self.uiElemsBinder.msgBg.transform.localPosition = Vector3((self.initMsgBgPos + diff/curScale).x,self.initMsgBgPos.y,1);
            local nowScale = self.initRoleScale*curScale;
            self.roleGo.transform.localScale = nowScale;
        end
    elseif homeData.skinSize == 0 then--初始坐标
        self.roleGo.transform.localScale = self.initRoleScale;
        self.roleGo.transform.localPosition = self.initRolePos;
        self.uiElemsBinder.msgBg.transform.localPosition = self.initMsgBgPos;
    end
end

function M:OnClickRole(go, is_play_login_sound, is_toggle_hand)
    self.curConentIndex = self.curConentIndex and self.curConentIndex or 1
    self.curConentIndex = self.curConentIndex + 1
    if not self.conentIndexs[self.curConentIndex] then
        self.curConentIndex = 1
    end
    self:ShowMsgConent(self.conentIndexs[self.curConentIndex])
    CommonHelper.GameFlowLog("mission_character_click")
end

function M:GetMsgConentIdxOnEnter()
    local has_award, has_daily_finish, has_weekly_finish,has_special_finish, isHaveDailyActiveReward,isHaveWeeklyActiveReward = self.taskModel:HasFinishTask()
    if has_daily_finish or has_weekly_finish or has_special_finish then
        return math.random(3,4)
    else
        return math.random(1,2)
    end
end

function M:ShowMsgConent(playId)
    local i18MsgStr = "task_character_say_"
    if self.hide_msg_timer ~= nil then
        self.hide_msg_timer:Stop()
        self.hide_msg_timer = nil
    end
    if self.show_msg_timer ~= nil then
        self.show_msg_timer:Stop()
        self.show_msg_timer = nil
    end

    self.show_msg_timer = self.timerTable:Append(function()
        self.uiElemsBinder.msgBg:SetActive(true)
        if not self.conentIndexs[self.curConentIndex] then
            self.curConentIndex = 1
        end
        self.uiElemsBinder.msgContent.text = i18NStr[i18MsgStr..self.conentIndexs[self.curConentIndex]]
        self.curConentIndex = self.curConentIndex + 1
    end, 12, -1)
    self.hide_msg_timer = self.timerTable:Append(function()
        self.uiElemsBinder.msgBg:SetActive(false)
    end, 5, -1)

    playId = playId and playId or (self.conentIndexs[self.curConentIndex] and self.conentIndexs[self.curConentIndex] or 1)
    local msg_content = i18NStr[i18MsgStr..playId]
    if msg_content ~= nil then
        self.uiElemsBinder.msgBg:SetActive(true)
        self.uiElemsBinder.msgContent.text = msg_content
    else
        self.uiElemsBinder.msgContent.text = ""
    end
end

function M:OnUserTask()
    self:UpdateTaskData()
    self:CheckPlayMsg()
end

function M:CheckPlayMsg()
    if self.isFirstOpenPanel then
        self.isFirstOpenPanel = false
        return
    end
    local data = self.taskModel:GetUserTaskData()
    if data ~= nil then
        local playId
        local num = data.dailyDetail.dailyActiveNum
        if num < 60 then
            playId = 5
        elseif num >= 60 and num < 150 then
            playId = 6
        elseif num >= 150 and num < 330 then
            playId = 7
        elseif num >= 330 then
            playId = 8
        end
        self:ShowMsgConent(playId)
    end
end

function M:OnUserTaskAward(data, req_data)
    if req_data.taskId ~= nil then
        local data = self.taskModel:GetUserTaskData()
        local tasks
        if req_data.type == EnumDefine.TaskType.Daily then
            tasks = data.dailyDetail.tasks
        elseif req_data.type == EnumDefine.TaskType.Weekly then
            tasks = data.weeklyDetail.tasks
        elseif req_data.type == EnumDefine.TaskType.Special then
            tasks = data.specialDetail.tasks
        end
        local find_task
        if tasks ~= nil then
            for k, v in ipairs(tasks) do
                if v.taskId == req_data.taskId then
                    find_task = v
                    break
                end
            end
        end
        if find_task ~= nil then
            CommonHelper.ShowReward(find_task.award)
        end
    end

    self.taskModel:userTask()
end

function M:OnTaskBoxAward(awards, req_data)
    if awards ~= nil and #awards > 0 then
        CommonHelper.ShowReward(awards)
    end
    self.isFirstOpenPanel = true
    self.taskModel:userTask()
end

function M:OnCollectTaskAward(data)
    if data.awards ~= nil and #data.awards > 0 then
        CommonHelper.ShowReward(data.awards)
    end
    --里程奖励
    if data.boxAwards ~= nil and #data.boxAwards > 0 then
        CommonHelper.ShowReward(data.boxAwards)
        self.isFirstOpenPanel = true
    end
    self.taskModel:userTask()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
    uiElemsBinder.onKeyBtnTxt.text = i18NStr.ACTIVITY_ONE_KEY
    uiElemsBinder.title.text = i18NStr.task_title
    local dayBinder = self.dayBinder
    local weeklyBinder = self.weeklyBinder
    LocalizationUtil.UpdateUILanguage(CommonHelper.GetUIElemBinder(dayBinder.activeNode), self.uiResLoaderCmptCache)
    LocalizationUtil.UpdateUILanguage(CommonHelper.GetUIElemBinder(weeklyBinder.activeNode), self.uiResLoaderCmptCache)
    self.tab_comp:UpdateName({i18NStr.TASK_TAB_1,i18NStr.TASK_TAB_3,i18NStr.TASK_TAB_4})
end

return M
