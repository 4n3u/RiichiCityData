local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local colors = {
    Color.New(0, 1, 1, 1),
    Color.New(1, 240 / 255, 152 / 255, 1),
}

---@class ActivityCyberpunkTaskView:UIViewBase
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityCyberpunkTaskViewBinder
---@field closeBtn UnityEngine.GameObject
---@field mask UnityEngine.GameObject
---@field listView UnityEngine.UI.ListView
---@field animator UnityEngine.Animator

function M:OnBindVariable()
    ---@type ActivityCyberpunkTaskViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type CyberpunkModel
    self.cyberpunkModel = GameModules.ModelMgr:GetModel(EModelType.CyberpunkModel)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.listView = SimpleListView.new(self.uiElemsBinder.content, self.uiElemsBinder.taskItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
end

function M:OnShow()
    self:OnRefreshView()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)

    Event.AddSelfListener(self, NetEvt.cyberTaskInfo, self.OnCyberTaskInfo)
    Event.AddSelfListener(self, NetEvt.cyberReceiveTask, self.OnRefreshView)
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

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

--region 注册事件

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnInitTaskItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandleSafe(self, elemsBinder.itemGo, self.ClickItem, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.goToBtn, self.OnClickGoToBtn, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.drawBtn, self.OnClickDrawBtn, item_info)
end

---@param data TaskProgress
function M:OnUpdateTaskItem(item_info, data, data_idx)
    ---@type TaskProgress
    local taskData = data
    local elemsBinder = item_info.elemsBinder
    local task_name
    if i18NStr["ACTIVITY_ACTION_" .. taskData.action] then
        task_name = string.format(i18NStr["ACTIVITY_ACTION_" .. taskData.action], taskData.awardTimes)
    else
        task_name = taskData.action .. " 配置任务次数错误数量 " .. taskData.awardTimes
    end
    elemsBinder.progressText.text = string.format("%s/%s", taskData.times, taskData.awardTimes)
    elemsBinder.slider.value = taskData.times / taskData.awardTimes
    elemsBinder.taskNameText.text = task_name

    local isFinish = data.status == EnumDefine.TaskStatus.Finish or data.status == EnumDefine.TaskStatus.Received
    elemsBinder.background1.gameObject:SetActive(isFinish)
    elemsBinder.background2.gameObject:SetActive(not isFinish)
    elemsBinder.fill1.gameObject:SetActive(isFinish)
    elemsBinder.fill2.gameObject:SetActive(not isFinish)

    elemsBinder.finishedBg.gameObject:SetActive(data.status == EnumDefine.TaskStatus.Received)
    elemsBinder.finishedState.gameObject:SetActive(data.status == EnumDefine.TaskStatus.Received)
    elemsBinder.drawBtn.gameObject:SetActive(data.status == EnumDefine.TaskStatus.Finish)
    elemsBinder.goToBtn.gameObject:SetActive(not isFinish)
    elemsBinder.progressText.color = colors[isFinish and 2 or 1]

    elemsBinder.itemNum.text = taskData.award[1].count

    LocalizationUtil.UpdateUILanguage(elemsBinder)
end

function M:ClickItem(go, item_info)
    local award = item_info.data.award[1]
    local pos = go.transform.position
    pos.y = pos.y - 0.05

    UIHelper.ShowView(UIViewDef.ItemTips, award, pos)
end

function M:OnClickGoToBtn(go, item_info)
    local activity_data = self.activityModel:GetActivityData(EnumDefine.ActivityType.Cyberpunk)
    local serverTime = CommonHelper.GetCurrSrvTime()
    if not activity_data or serverTime >= activity_data.endTime then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end

    if item_info.data.action == 2013 then
        self:Close()
        return
    elseif item_info.data.action == 2091 then
        UIHelper.ShowView(UIViewDef.ActivityCyberpunkGameEnter)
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
            UIHelper.HideView(UIViewDef.ActivityCyberpunkMain)
            self:Close()
        else
            local param
            if cfg_item.jump_param ~= nil and cfg_item.jump_param ~= "" then
                param = tonumber(cfg_item.jump_param)
            end
            UIHelper.ShowView(UIViewDef[cfg_item.jump], param)
            if cfg_item.jumpReturnParam == 0 then
                self:Close()
            end
        end
    end
end

function M:OnClickDrawBtn(go, item_info)
    self.cyberpunkModel:cyberReceiveTask(item_info.data.award)
end

--endregion

--region 网络事件

function M:OnCyberTaskInfo()
    ---@type CyberpunkTaskInfo[]
    self.cyberpunkTaskDatas = self.cyberpunkModel:GetCyberpunkTaskDatas()
    local sortTaskData = self:SortTask(self.cyberpunkTaskDatas)
    self.listView:UpdateListData(sortTaskData)
end

function M:OnRefreshView()
    self.cyberpunkModel:cyberTaskInfo()
end

--endregion

function M:SortTask(task_list_data)
    local task_status_sort_num = {
        [EnumDefine.TaskStatus.Finish] = 1,
        [EnumDefine.TaskStatus.Doing] = 2,
        [EnumDefine.TaskStatus.Todo] = 3,
        [EnumDefine.TaskStatus.Lock] = 4,
        [EnumDefine.TaskStatus.Received] = 5,
    }
    ---@param a CyberpunkTaskInfo
    ---@param b CyberpunkTaskInfo
    table.sort(task_list_data, function(a, b)
        if a.status ~= b.status then
            return task_status_sort_num[a.status] < task_status_sort_num[b.status]
        else
            return a.id < b.id
        end
    end)
    return task_list_data
end

return M
