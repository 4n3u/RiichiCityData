local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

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
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type YouYouMahjongModel
    self.youYouMahjongModel = GameModules.ModelMgr:GetModel(EModelType.YouYouMahjongModel)

    local uiElemsBinder = self.uiElemsBinder
    self.taskListView = SimpleListView.new(uiElemsBinder.taskListView, uiElemsBinder.taskItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
end

function M:OnInitTaskItem(itemInfo)
    local elemsBinder = itemInfo.elemsBinder

    UITools.AddSelfClickHandleSafe(self, elemsBinder.goButton, self.OnTaskGoButtonClick, itemInfo)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.getButton, self.OnTaskGetButtonClick, itemInfo)

    UITools.AddSelfClickHandleSafe(self, elemsBinder.itemIcon, self.OnTaskAwardClick, itemInfo)
end

function M:OnTaskGoButtonClick(go, itemInfo)
    local data = itemInfo.data
    CommonHelper.ActivityTaskJump(data.action)
end

function M:OnTaskGetButtonClick(go, itemInfo)
    self.youYouMahjongModel:unoActivityReceiveTask()
end

function M:OnTaskAwardClick(go, itemInfo)
    local data = itemInfo.data
    local award = data.award[1]

    CommonHelper.ShowItemTips(go, award.itemId, award.category)
end

function M:OnUpdateTaskItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder

    local nameKey = "ACTIVITY_ACTION_" .. data.action
    if not i18NStr[nameKey] then
        logError("key not found:%s", nameKey)
        elemsBinder.taskText.text = nameKey
    else
        elemsBinder.taskText.text = string.format(i18NStr[nameKey], data.awardTimes)
    end
    elemsBinder.progressText.text = string.format("%s/%s", data.times, data.awardTimes)

    elemsBinder.progressSlider.value = data.times / data.awardTimes

    local award = data.award[1]
    elemsBinder.cntText.text = award.count

    local status = data.status
    elemsBinder.goButton:SetActive(status == TaskStatus.Todo or status == TaskStatus.Doing)
    elemsBinder.getButton:SetActive(status == TaskStatus.Finish)
    elemsBinder.done:SetActive(status == TaskStatus.Received)
end

function M:OnShow(data)
    self.youYouMahjongModel:unoActivityTaskInfo()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.closeButton, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.mask, self.OnClickClose)

    Event.AddSelfListener(self, NetEvt.unoActivityTaskInfo, self.OnUnoActivityTaskInfo)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnUnoActivityTaskInfo(data)
    table.sort(data, function(a, b)
        local sortA = TaskSortConfig[a.status]
        local sortB = TaskSortConfig[b.status]
        if sortA ~= sortB then
            return sortA > sortB
        else
            return a.id < b.id
        end
    end)

    self.taskListView:UpdateListData(data)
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

    self.uiElemsBinder.timeText.text = DateUtil.TransLocalTimeByStr(i18NStr.CHILL_MAHJONG_TASK_TIME)
end

return M