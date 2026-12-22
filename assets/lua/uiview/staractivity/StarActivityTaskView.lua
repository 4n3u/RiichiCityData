--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/7/31 12:05:42
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
local UIListView = require "UIView.Common.UIListView"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
---@class StarActivityTaskView
local M = class(UIViewBase)

local tab_clolors = {
    Color.New(1, 1, 1, 1),
    Color.New(229 / 255, 229 / 255, 227 / 255),
}

local task_txt_colors = {
    [1] = Color.New(72 / 255, 66 / 255, 63 / 255, 1),
    [2] = Color.New(0, 186 / 255, 188 / 255, 1),
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type EXTeamTaskResultData
    self.eXTeamTaskResultData = nil

    self.curSelectTabType = 1
    self.curFLHSRankTaskType = EnumDefine.FLHSRankTaskType.Weekly
    self.tab_comp = MultiToggleComp.new(self.uiElemsBinder.tab_list, self.curSelectTabType, tab_clolors, self.OnTabChange, self)
    self.task_list_view = UIListView.new(self.uiElemsBinder.listView, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
    self.task_list_view:SetOnScrolling(self.OnScrolling);
    ---@type StarActivityModel
    self.starActivityModel = GameModules.ModelMgr:GetModel(EModelType.StarActivityModel)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.starActivityModel:eXTeamTask()
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.eXTeamTask, self.eXTeamTask)
    Event.AddSelfListener(self, NetEvt.receiveEXTeamTask, self.OnReceiveEXTeamTask)
end

---@param data EXTeamTaskResultData
function M:eXTeamTask(data,req_data)
    ---@type EXTeamTaskResultData
    self.eXTeamTaskResultData = data
    self:OnTabChange(self.curSelectTabType)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnReceiveEXTeamTask()
    self.starActivityModel:eXTeamTask()
end

function M:OnTabChange(idx, pre_select_idx)
    self.curSelectTabType = idx
    if idx == 1 then
        self.curFLHSRankTaskType = EnumDefine.FLHSRankTaskType.Weekly
        self.uiElemsBinder.tipsWeekText.gameObject:SetActive(true)
        self.uiElemsBinder.tipsMounthText.gameObject:SetActive(false)
    elseif idx == 2 then
        self.curFLHSRankTaskType = EnumDefine.FLHSRankTaskType.Mounth
        self.uiElemsBinder.tipsWeekText.gameObject:SetActive(false)
        self.uiElemsBinder.tipsMounthText.gameObject:SetActive(true)
    end
    self:CheckTabRed()
    self:RefershTaskList()
end

function M:CheckTabRed()
    if self.eXTeamTaskResultData then
        local isHaveWeekRed = false
        ---@param data TaskProgressData
        for i,data in pairs(self.eXTeamTaskResultData.week) do
            if data.status == EnumDefine.TaskStatus.Finish then
                isHaveWeekRed = true
                break
            end
        end
        local isHaveMonthRed = false
        ---@param data TaskProgressData
        for i,data in pairs(self.eXTeamTaskResultData.monthly) do
            if data.status == EnumDefine.TaskStatus.Finish then
                isHaveMonthRed = true
                break
            end
        end
        self.uiElemsBinder.weekRed:SetActive(isHaveWeekRed)
        self.uiElemsBinder.monthRed:SetActive(isHaveMonthRed)
    else
        self.uiElemsBinder.weekRed:SetActive(false)
        self.uiElemsBinder.monthRed:SetActive(false)
    end
end

function M:RefershTaskList()
    if self.eXTeamTaskResultData then
        self.uiElemsBinder.listViewGo:SetActive(true)
        FunctionUtil.SetCanvasGroupAlpha(self.uiElemsBinder.itenListCanvas,0)
        if self.curSelectTabType == 1 then
            local task_list_data = self:SortTask(self.eXTeamTaskResultData.week)
            self.task_list_view:UpdateListData(task_list_data)
        elseif self.curSelectTabType == 2 then
            local task_list_data = self:SortTask(self.eXTeamTaskResultData.monthly)
            self.task_list_view:UpdateListData(task_list_data)
        end
        self.task_list_view:ScrollTo(1)
        self.timerTable:Append(function()
            self:OnScrolling()
            FunctionUtil.SetCanvasGroupAlpha(self.uiElemsBinder.itenListCanvas,1)
        end,0.1,1)
    else
        self.uiElemsBinder.listViewGo:SetActive(false)
    end
end

function M:SortTask(task_list_data)
    table.sort(task_list_data,function(a,b)
        local progress_a = self:GetSortTaskValue(a)
        local progress_b = self:GetSortTaskValue(b)
        return progress_a > progress_b
    end)
    return task_list_data
end

--取得任务排序权重
---@param data TaskProgressData
function M:GetSortTaskValue(data)
    local value = -data.id
    if data.status == EnumDefine.TaskStatus.Finish then
        value = value + 10000
    end
    if data.status == EnumDefine.TaskStatus.Received then
        value = value - 10000
    end
    return value
end

function M:OnInitTaskItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    elemsBinder.receiveTxt.text = i18NStr.TASK_STATUS_RECEIVE
    elemsBinder.receivedTxt.text = i18NStr.TASK_STATUS_RECEIVED
    elemsBinder.goToTxt.text = i18NStr.TASK_STATUS_GOTO
    UITools.AddSelfClickHandleSafe(self, elemsBinder.receiveBtn.gameObject, self.OnClickReceiveBtn, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.goToBtn.gameObject, self.OnClickGoToBtn, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.receivedBtn.gameObject, self.OnClickReceivedBtn, item_info)
    return item_info
end

function M:OnClickReceiveBtn(go,item_info)
    ---@type TaskProgressData
    local data = item_info.data
    self.starActivityModel:receiveEXTeamTask(data.id,self.curFLHSRankTaskType,data.award)
    CommonHelper.GameFlowLog("activity_furinkazan_tasks_receive")
end

function M:OnClickGoToBtn(go,item_info)
    ---@type ActivityModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.StarActivity)
    local serverTime = CommonHelper.GetCurrSrvTime()
    if not activity_data or serverTime >= activity_data.endTime then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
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
            UIHelper.HideView(UIViewDef.StarActivity)
            self:Close()
            --self:CheckClosePanel(cfg_item.jumpReturnParam)
        elseif cfg_item.jump == "StarActivityTask" then
            local param
            if cfg_item.jump_param ~= nil and cfg_item.jump_param ~= "" then
                param = tonumber(cfg_item.jump_param)
            end
            self.tab_comp:SetSelect(1)
            self:OnTabChange(param)
        else
            local param
            if cfg_item.jump_param ~= nil and cfg_item.jump_param ~= "" then
                param = tonumber(cfg_item.jump_param)
            end
            if cfg_item.jump == "StarActivity" then
                ---@type EXTeamPageData
                local eXTeamPageData = self.starActivityModel:GetEXTeamPageData()
                if not eXTeamPageData.dailyAwardRed then
                    CommonHelper.ShowTips(i18NStr.FLKZ_SKIP_ERROE_CODE_1)
                    return
                end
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

function M:OnClickReceivedBtn(item_info)
    CommonHelper.ShowTips(i18NStr.TASK_STATUS_RECEIVED)
end

---@param itemData TaskProgressData
function M:OnUpdateTaskItem(item_info, itemData, data_idx)
    local elemsBinder = item_info.elemsBinder
    ---@type TaskProgressData
    local data = itemData
    elemsBinder.taskTxt.text = i18NStr[string.format("FLKZ_TASK_%s_%s", data.action, data.awardTimes)]
    elemsBinder.progressTxt.text = string.format("%s/%s", data.times, data.awardTimes)
    local progress =  (data.times / data.awardTimes)
    if progress > 1 then
        progress = 1
    end
    local txt_color
    elemsBinder.progress.fillAmount = progress
    if data.status == EnumDefine.TaskStatus.Finish then
        elemsBinder.receiveBtn.gameObject:SetActive(true)
        elemsBinder.goToBtn.gameObject:SetActive(false)
        elemsBinder.receivedBtn.gameObject:SetActive(false)
        txt_color = task_txt_colors[2]
    elseif data.status == EnumDefine.TaskStatus.Received then
        elemsBinder.receivedBtn.gameObject:SetActive(true)
        elemsBinder.receiveBtn.gameObject:SetActive(false)
        elemsBinder.goToBtn.gameObject:SetActive(false)
        txt_color = task_txt_colors[1]
    else
        elemsBinder.goToBtn.gameObject:SetActive(true)
        elemsBinder.receivedBtn.gameObject:SetActive(false)
        elemsBinder.receiveBtn.gameObject:SetActive(false)
        txt_color = task_txt_colors[1]
    end
    elemsBinder.progressTxt.color = txt_color
    for index,itemGo in pairs(elemsBinder.itemList) do
        local data = data.award[index]
        local itemBinder = CommonHelper.GetUIElemBinder(itemGo)
        local cfg_item = Configuration.item_config[data.itemId]
        itemBinder.icon.sprite = UIHelper.LoadItemIcon(cfg_item, data.count, self.uiResLoaderCmptCache)
        itemBinder.numTxt.text = data.count
        itemBinder.icon:SetNativeSize()
        UITools.RemoveSelfClickHandle(self, itemGo)
        UITools.AddSelfClickHandle(self, itemGo, self.OnClickAward, data)
    end

end

function M:OnClickAward(go, data)
    local category = data.category
    if category == nil or category == EnumDefine.Category.Item then
        local postion = go.transform.position
        postion.y = postion.y - 0.09
        UIHelper.ShowView(UIViewDef.ItemTips, data, postion)
    end
end

function M:OnScrolling()
    if self.task_list_view ~= nil and self.task_list_view.item_go_2_data ~= nil then
        local midDis = -592
        for obj,data in pairs(self.task_list_view.item_go_2_data) do
            if obj ~= nil then
                local rect = obj.transform
                local _dis = (rect.localPosition.y * 0.6 - midDis) * 0.20 - 140
                local posNewX = Mathf.Lerp(_dis, _dis, 0.01)
                data.elemsBinder.itemRootRect.localPosition = Vector3.New(posNewX, data.elemsBinder.itemRootRect.localPosition.y, data.elemsBinder.itemRootRect.localPosition.z)
            end
        end
    end
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("Close_TaskPanel")
    self:DelayClose(GameParam.NormalPopDelayTime)
end


--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
    self.tab_comp:UpdateName({i18NStr.FLKZ_TASK_LABEL_WEEKLY,i18NStr.FLKZ_TASK_LABEL_MONTHLY})
    self.uiElemsBinder.tipsWeekText.text = DateUtil.TransLocalTimeByStr(i18NStr.FLKZ_TASK_REFRESH_WEEKLY)
    self.uiElemsBinder.tipsMounthText.text = DateUtil.TransLocalTimeByStr(i18NStr.FLKZ_TASK_REFRESH_MONTHLY)
end

return M
