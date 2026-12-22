local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

local TabConfig = {
    [1] = {
        dataKey = "dailyTasks",
        itemGo = "dailyTab",
    },
    [2] = {
        dataKey = "progressTasks",
        itemGo = "mainTab",
    },
}

local TaskStatus = EnumDefine.TaskStatus
local TaskSortConfig = {
    [TaskStatus.Received] = 1,
    [TaskStatus.Lock] = 2,
    [TaskStatus.Todo] = 2,
    [TaskStatus.Doing] = 2,
    [TaskStatus.Finish] = 3,
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type OVModel
    self.ovModel = GameModules.ModelMgr:GetModel(EModelType.OVModel)

    local uiElemsBinder = self.uiElemsBinder

    self.taskListView = SimpleListView.new(uiElemsBinder.taskListView, uiElemsBinder.taskItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self)

    self.tabsElemsBinder = {}
    for i, v in ipairs(TabConfig) do
        self.tabsElemsBinder[i] = CommonHelper.GetUIElemBinder(uiElemsBinder[v.itemGo])
    end

    self.data = nil
    self.curPage = nil
end

function M:OnInitTaskItem(itemInfo, params, index)
    local elemsBinder = itemInfo.elemsBinder

    UITools.AddSelfClickHandleSafe(self, elemsBinder.goButton, self.OnGoButtonClick, itemInfo)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.getButton, self.OnGetButtonClick, itemInfo)

    UITools.AddSelfClickHandleSafe(self, elemsBinder.awardBg, self.OnAwardClick, itemInfo)
end

function M:OnUpdateTaskItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder

    local nameKey = "ACTIVITY_ACTION_" .. data.action
    if not i18NStr[nameKey] then
        logError("key not found:%s", nameKey)
        elemsBinder.nameText.text = nameKey
    else
        elemsBinder.nameText.text = string.format(i18NStr[nameKey], data.awardTimes)
    end
    elemsBinder.progressText.text = string.format("%s/%s", data.times, data.awardTimes)

    local award = data.award[1]
    local itemConfig = Configuration.item_config[award.itemId]
    if itemConfig then
        elemsBinder.itemIcon.sprite = self.uiResLoaderCmptCache:LoadItem(itemConfig.icon)
        elemsBinder.itemIcon:SetNativeSize()
    end
    elemsBinder.awardCntText.text = award.count

    local status = data.status

    elemsBinder.goButton:SetActive(status == TaskStatus.Todo or status == TaskStatus.Doing)
    elemsBinder.getButton:SetActive(status == TaskStatus.Finish)
    elemsBinder.done:SetActive(status == TaskStatus.Received)
end

function M:OnGoButtonClick(go, itemInfo)
    local data = itemInfo.data
    local isJump, isCloseSelf = CommonHelper.ActivityTaskJump(data.action)
    if isCloseSelf then
        self.ovModel:CloseAllPanel()
    end
end

function M:OnGetButtonClick(go, itemInfo)
    self.ovModel:ovReceiveTask(self.curPage - 1)
    CommonHelper.GameFlowLog("activity_ov_task_btn_item_claim", itemInfo.data.id)
end

function M:OnAwardClick(go, itemInfo)
    local data = itemInfo.data
    local award = data.award[1]

    CommonHelper.ShowItemTips(go, award.itemId, award.category)
    CommonHelper.GameFlowLog("activity_ov_task_btn_item_click", data.id)
end

function M:OnShow(data)
    self.ovModel:ovTaskInfo()
    self:SwitchPage(1)
end

function M:SwitchPage(index)
    if self.curPage == index then
        return
    end

    self.curPage = index

    local log = index == 1 and "activity_ov_task_btn_daily_click" or "activity_ov_task_btn_progress_click"
    CommonHelper.GameFlowLog(log)

    for i, v in pairs(self.tabsElemsBinder) do
        v.normal:SetActive(i ~= index)
        v.selected:SetActive(i == index)

        if self.data then
            local tasks = self.data[TabConfig[i].dataKey]

            local hasRedDot = false
            for i, v in pairs(tasks) do
                if v.status == TaskStatus.Finish then
                    hasRedDot = true
                    break
                end
            end

            v.redPoint:SetActive(hasRedDot)
        else
            v.redPoint:SetActive(false)
        end
    end

    if not self.data then
        return
    end

    local tasks = self:GetCurTasks()
    self.taskListView:UpdateListData(tasks)
end

function M:GetCurTasks()
    if not self.data then
        return {}
    end

    local index = self.curPage or 1
    local tasks = self.data[TabConfig[index].dataKey]
    return tasks or {}
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.dailyTab, self.OnTabClick, 1)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.mainTab, self.OnTabClick, 2)

    Event.AddSelfListener(self, NetEvt.ovTaskInfo, self.OnOVTaskInfo)
    Event.AddSelfListener(self, NetEvt.ovReceiveTask, self.OnOVReceiveTask)
end

function M:OnClickClose()
    self:Close()
    CommonHelper.GameFlowLog("activity_ov_task_btn_back_click")
end

function M:OnTabClick(go, index)
    self:SwitchPage(index)
end

function M:OnOVTaskInfo(data)
    self.data = data

    for i, v in ipairs(TabConfig) do
        local tasks = data[v.dataKey]
        table.sort(tasks, function(a, b)
            local sortA = TaskSortConfig[a.status]
            local sortB = TaskSortConfig[b.status]
            if sortA ~= sortB then
                return sortA > sortB
            else
                return a.id < b.id
            end
        end)
    end

    local index = self.curPage or 1
    self.curPage = nil
    self:SwitchPage(index)
end

function M:OnOVReceiveTask(data)
    self.ovModel:ovTaskInfo()
    self.ovModel:ovActivityInfo()
    CommonHelper.ShowReward(data)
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

return M