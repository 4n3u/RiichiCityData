--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/7/25 18:15:42
    Comment: 
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local tab_clolors = {
    Color.New(1, 1, 1, 1),
    Color.New(229 / 255, 88 / 255, 82 / 255, 1),
}
local tab_log_flow_key = {
    "event_2022bon_tab_playgame_click",
    "event_2022bon_tab_checkin_click"
}

local TaskAwardType = {
    Daily = 0,
    Accumulate = 2,
}

local panel_idx_2_task_award_type = {
    [1] = TaskAwardType.Daily,
    [2] = TaskAwardType.Accumulate,
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")

    local uiElemsBinder = self.uiElemsBinder
    self.tab_comp = MultiToggleComp.new(uiElemsBinder.tab_list, 1, tab_clolors, self.OnTabChange, self)
    self.panels = {uiElemsBinder.dayTask, uiElemsBinder.signTask}
    for _, go in ipairs(self.panels) do
        go:SetActive(false)
    end

    self.dayBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.dayTask)
    self.signBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.signTask)

    self.day_list_view = SimpleListView.new(self.dayBinder.content, self.dayBinder.taskItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self, 1)
    self.sign_list_view = SimpleListView.new(self.signBinder.content, self.signBinder.taskItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self, 2)
end

function M:OnShow(activity_data, tab_idx)
    --self.timerTable = TimerTable.new()
    self.activity_data = activity_data
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.activityModel = activityModel
    if tab_idx == nil then
        self.is_auto_select_tab = false
        tab_idx = 1
    else
        self.is_auto_select_tab = true
    end
    
    self.tab_comp:SetSelect(tab_idx)
    self:OnTabChange(tab_idx, nil, true)
    self:UpdateTaskData()
end

function M:OnRefresh(activity_data, tab_idx)
    if tab_idx ~= nil then
        local pre_select_idx = self.tab_comp:GetSelectIdx()
        self.tab_comp:SetSelect(tab_idx)
        self:OnTabChange(tab_idx, pre_select_idx, true)
    end
end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.userObonProgress, self.OnUserObonProgress)
    Event.AddSelfListener(self, NetEvt.receiveObonAward, self.OnReceiveObonAward)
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

function M:OnTabChange(idx, pre_select_idx, is_from_refresh)
    local uiElemsBinder = self.uiElemsBinder
    if pre_select_idx ~= nil then
        self.panels[pre_select_idx]:SetActive(false)
    end
    self.panels[idx]:SetActive(true)

    if not is_from_refresh then
        CommonHelper.GameFlowLog(tab_log_flow_key[idx])
    end
end

function M:OnClickReceive(go, item_info, panel_idx)
    self.activityModel:receiveObonAward(self.activity_data.activityId, item_info.data.id, panel_idx_2_task_award_type[panel_idx])
    if panel_idx == 1 then
        CommonHelper.GameFlowLog("event_2022bon_playgame_collect_click",  item_info.data.id)
    else
        CommonHelper.GameFlowLog("event_2022bon_checkin_collect_click",  item_info.data.id)
    end
end

function M:OnClickGoTo(go, item_info, panel_idx)
    if CommonHelper.ActivityTaskJump(item_info.data.action) then
        --self:Close()
    end
    CommonHelper.GameFlowLog("event_2022bon_playgame_go_click",  item_info.data.id)
end

function M:OnClickAward(go, data)
    local category = data.category
    if category == nil or category == EnumDefine.Category.Item then
        UIHelper.ShowView(UIViewDef.ItemTips, data, go.transform.position)
    end
end

function M:OnInitTaskItem(item_info, panel_idx)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfButtonClick(self, elemsBinder.receiveBtn, self.OnClickReceive, item_info, panel_idx)
    UITools.AddSelfButtonClick(self, elemsBinder.goToBtn, self.OnClickGoTo, item_info, panel_idx)
end

function M:OnUpdateTaskItem(item_info, data, data_idx, panel_idx)
    local elemsBinder = item_info.elemsBinder
    if panel_idx == 1 then
        elemsBinder.progress.text = string.format("(%s/%s) ", data.times, data.awardTimes)
    end
    
    elemsBinder.receiveTxt.text = i18NStr.ACTIVITY_GAME_BTN_RECIEVE
    elemsBinder.goToTxt.text = i18NStr.TASK_STATUS_GOTO
    if elemsBinder.unableTxt ~= nil then
        elemsBinder.unableTxt.text = i18NStr.ACTIVITY_GAME_BTN_UNTIME
    end
    
    if panel_idx == 2 and data.action == 2000 then
        elemsBinder.taskName.text = string.format(i18NStr.ACTIVITY_OBON_LOGIN_TIMES, data.awardTimes)
    else
        elemsBinder.taskName.text = string.format(i18NStr["ACTIVITY_ACTION_" .. data.action], data.awardTimes)
    end
    
    if data.status == EnumDefine.TaskStatus.Received then
        elemsBinder.receiveBtn.gameObject:SetActive(false)
        elemsBinder.receivedNode:SetActive(true)
        elemsBinder.goToBtn.gameObject:SetActive(false)
        if elemsBinder.unableBtn ~= nil then
            elemsBinder.unableBtn.gameObject:SetActive(false)
        end
    else
        elemsBinder.receivedNode:SetActive(false)
        if data.status == EnumDefine.TaskStatus.Finish then
            elemsBinder.receiveBtn.gameObject:SetActive(true)
            elemsBinder.goToBtn.gameObject:SetActive(false)
            if elemsBinder.unableBtn ~= nil then
                elemsBinder.unableBtn.gameObject:SetActive(false)
            end
        else
            elemsBinder.receiveBtn.gameObject:SetActive(false)
            if elemsBinder.unableBtn ~= nil then
                elemsBinder.unableBtn.gameObject:SetActive(true)
                elemsBinder.goToBtn.gameObject:SetActive(false)
            else
                elemsBinder.goToBtn.gameObject:SetActive(true)
            end
        end
    end

    --award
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

function M:UpdateTaskData()
    local progress_data = self.activityModel:GetProgressData(self.activity_data.activityId)
    if progress_data == nil then
        return
    end
    
    self.day_list_view:UpdateListData(progress_data.dailyProgress)
    self.sign_list_view:UpdateListData(progress_data.cumulativeProgress)
    self:RefreshRedDot()
end

function M:RefreshRedDot()
    local progress_data = self.activityModel:GetProgressData(self.activity_data.activityId)
    if progress_data == nil then
        return
    end
    local has_daily_reddot = false
    local dailyProgress = progress_data.dailyProgress
    if dailyProgress ~= nil then
        for k, v in ipairs(dailyProgress) do
            if v.status == EnumDefine.TaskStatus.Finish then
                has_daily_reddot = true
                break
            end
        end
    end
    self.tab_comp.elemsBinders[1].redDot:SetActive(has_daily_reddot)

    local has_sign_reddot = false
    local cumulativeProgress = progress_data.cumulativeProgress
    if cumulativeProgress ~= nil then
        for k, v in ipairs(cumulativeProgress) do
            if v.status == EnumDefine.TaskStatus.Finish then
                has_sign_reddot = true
                break
            end
        end
    end
    self.tab_comp.elemsBinders[2].redDot:SetActive(has_sign_reddot)

    if not self.is_auto_select_tab then
        self.is_auto_select_tab = true
        local tab_idx = 1
        if has_daily_reddot then
            tab_idx = 1
        else
            if has_sign_reddot then
                tab_idx = 2
            end
        end
        if tab_idx ~= 1 then
            local pre_select_idx = self.tab_comp:GetSelectIdx()
            self.tab_comp:SetSelect(tab_idx)
            self:OnTabChange(tab_idx, pre_select_idx)
        end
    end
end

function M:OnUserObonProgress()
    self:UpdateTaskData()
end

function M:OnReceiveObonAward(data, req_data)
    --显示奖励
    local progress_data = self.activityModel:GetProgressData(self.activity_data.activityId)
    if progress_data == nil then
        return
    end
    local task_data 
    if req_data.awardType == TaskAwardType.Daily then
        for _, v in ipairs(progress_data.dailyProgress) do
            if v.id == req_data.id then
                task_data = v
                break
            end
        end
    else
        for _, v in ipairs(progress_data.cumulativeProgress) do
            if v.id == req_data.id then
                task_data = v
                break
            end
        end
    end
    if task_data ~= nil then
        local award = task_data.award
        if award ~= nil and #award > 0 then
            CommonHelper.ShowReward(award)
        end
    end
    
    --刷新任务
    self.activityModel:userObonProgress(self.activity_data.activityId)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)

    self.tab_comp:UpdateName({i18NStr.ACTIVITY_OBON_TASK_TAB_1, i18NStr.ACTIVITY_OBON_TASK_TAB_2})
    uiElemsBinder.refresh_txt.text = i18NStr.OBON_TASK_REFRESH_TIPS_2
    uiElemsBinder.refresh_txt2.text = i18NStr.OBON_TASK_REFRESH_TIPS

    local dayBinder = self.dayBinder
    local signBinder = self.signBinder

    LocalizationUtil.UpdateUILanguage(CommonHelper.GetUIElemBinder(self.dayBinder.taskItem), self.uiResLoaderCmptCache)
    LocalizationUtil.UpdateUILanguage(CommonHelper.GetUIElemBinder(self.signBinder.taskItem), self.uiResLoaderCmptCache)
end

return M
