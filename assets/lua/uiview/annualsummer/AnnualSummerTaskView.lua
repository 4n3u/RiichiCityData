--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local UIListView = require "UIView/Common/UIListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

local cache_vec2 = Vector2.New(0, 0)

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class AnnualSummerTaskViewBinder
---@field role UnityEngine.GameObject
---@field item1 UnityEngine.GameObject
---@field ruleBtn UnityEngine.GameObject
---@field homeBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field chatText UnityEngine.UI.Text
---@field text1 UnityEngine.UI.Text
---@field text2 UnityEngine.UI.Text
---@field listView UnityEngine.UI.ListView

function M:OnBindVariable()
    ---@type AnnualSummerTaskViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type AnnualSummerModel
    self.annualSummerModel = GameModules.ModelMgr:GetModel(EModelType.AnnualSummer)
    ---@type TaskProgress[]
    self.annualSummerTaskInfoData = {}

    self.listView = UIListView.new(self.uiElemsBinder.listView, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.annualSummerModel:anniversary25TaskInfo()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.anniversary25TaskInfo, self.OnAnnualSummerTaskInfo)
    Event.AddSelfListener(self, NetEvt.anniversary25ReceiveTask, self.OnAnnualSummerTaskAward)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnAnnualSummerTaskAward()
    self.annualSummerModel:anniversary25TaskInfo()
end

function M:OnAnnualSummerTaskInfo(data,req_data)
    self.annualSummerTaskInfoData = self.annualSummerModel:GetCurAnnualSummeTaskInfoData()
    self:OnRefreshView()
end

function M:PlayActBgMusic(bg_name)
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath("storyBgm", bg_name, SoundType.back, true)
    end
end

function M:OnRefreshView()
    --任务列表刷新
    local sortTaskData = self:SortTask(self.annualSummerTaskInfoData)
    self.listView:UpdateListData(sortTaskData)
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
    table.sort(task_list_data,function(a,b)
        if a.status ~= b.status then
            return task_status_sort_num[a.status] < task_status_sort_num[b.status]
        else
            return a.id < b.id
        end
    end)
    return task_list_data
end


function M:ClickItem(go,item_info,idx)
    local award = item_info.data.award[idx];
    local pos = go.transform.position;
    pos.y = pos.y - 0.05;
    UIHelper.ShowView(UIViewDef.ItemTips, award,pos)
end

function M:OnInitTaskItem(itemGo, data)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    for idx,v in pairs(elemsBinder.rewardList) do
        local itemBinder = CommonHelper.GetUIElemBinder(v)
        UITools.AddSelfClickHandleSafe(self, itemBinder.rewardItemClick, self.ClickItem, item_info,idx)
    end
    UITools.AddSelfClickHandleSafe(self, elemsBinder.goToBtn, self.OnClickGoToBtn, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.drawBtn, self.OnClickDrawBtn, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.finishedFlag, self.OnClickReceivedBtn, item_info)
    return item_info
end

---@param data TaskProgress
function M:OnUpdateTaskItem(item_info, data, data_idx)
    ---@type TaskProgress
    local taskData = data
    local elemsBinder = item_info.elemsBinder;
    local task_name
    if i18NStr["ACTIVITY_ACTION_"..taskData.action] then
        task_name = string.format(i18NStr["ACTIVITY_ACTION_"..taskData.action], taskData.awardTimes)
    end
    if task_name == nil then
        task_name = taskData.action.." 配置任务次数错误数量 "..taskData.awardTimes
    end
    elemsBinder.progressText.text = string.format("%s/%s", taskData.times, taskData.awardTimes)
    elemsBinder.taskNameText.text = task_name
    elemsBinder.sliderImg.sizeDelta = cache_vec2:Set(457 * (taskData.times / taskData.awardTimes), 17)
    if data.status == EnumDefine.TaskStatus.Finish then
        elemsBinder.finishedFlag.gameObject:SetActive(false)
        elemsBinder.goToBtn.gameObject:SetActive(false)
        elemsBinder.drawBtn.gameObject:SetActive(true)
    elseif data.status == EnumDefine.TaskStatus.Received then
        elemsBinder.finishedFlag.gameObject:SetActive(true)
        elemsBinder.goToBtn.gameObject:SetActive(false)
        elemsBinder.drawBtn.gameObject:SetActive(false)
    else
        elemsBinder.finishedFlag.gameObject:SetActive(false)
        elemsBinder.goToBtn.gameObject:SetActive(true)
        elemsBinder.drawBtn.gameObject:SetActive(false)
    end
    --奖励
    for idx,rewardItem in pairs(elemsBinder.rewardList) do
        if taskData.award[idx] then
            rewardItem:SetActive(true)
            local itemBinder = CommonHelper.GetUIElemBinder(rewardItem)
            ItemHelper.UpdateItemData(itemBinder, taskData.award[idx], self.uiResLoaderCmptCache)
        else
            rewardItem:SetActive(false)
        end
    end
    elemsBinder.drawText.text = i18NStr.act_mor_diary_button1
    elemsBinder.goToText.text = i18NStr.act_mor_diary_button2
    if item_info.data.action == 2000 then
        elemsBinder.goToBtn:SetActive(false)
    end

end

function M:OnClickGoToBtn(go,item_info)
    local data = item_info.data
    ---@type ActivityModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.AnnualSummer)
    local serverTime = CommonHelper.GetCurrSrvTime()
    if not activity_data or serverTime >= activity_data.endTime then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    if item_info.data.action == 2090 then
        UIHelper.ShowView(UIViewDef.DropMjGameActivity)
        self:Close()
        return
    end

    local task_jump_config = Configuration.activity_task_jump_config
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
            UIHelper.HideView(UIViewDef.AnnualSummerMain)
            self:Close()
            --self:CheckClosePanel(cfg_item.jumpReturnParam)
        else
            local param
            if cfg_item.jump_param ~= nil and cfg_item.jump_param ~= "" then
                param = tonumber(cfg_item.jump_param)
            end
            UIHelper.ShowView(UIViewDef[cfg_item.jump], param)
            self:CheckClosePanel(cfg_item.jumpReturnParam)
        end
    end
end

--由于需求某些跳转不需要关闭本任务界面，所以不关闭
--jumpReturnParam为1就是不关闭
function M:CheckClosePanel(jumpReturnParam)
    if jumpReturnParam == 0 then
        self:Close()
    end
end

function M:OnClickDrawBtn(go,item_info)
    self.annualSummerModel:anniversary25ReceiveTask(item_info.data.award)
end

function M:OnClickReceivedBtn(item_info)
    CommonHelper.ShowTips(i18NStr.TASK_STATUS_RECEIVED)
end


function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClose()
    self.annualSummerModel:HideTipsPanel()
    --Event.Brocast(InternalEvt.replay_mainAnimator)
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
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
    self.uiElemsBinder.timeRefershText.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_2_5anniv_tip_006)
end

return M
