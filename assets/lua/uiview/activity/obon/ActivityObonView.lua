--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/7/25 18:09:35
    Comment: 盂兰盆节
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local tab_clolors = {
    Color.New(118 / 255, 13 / 255, 13 / 255, 1),
    Color.New(149 / 255, 72 / 255, 16 / 255, 1),
}

local tab_log_flow_key = {
    "event_2022bon_tab_pray_click",
    "event_2022bon_tab_mission_click"
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
    self.tab_comp = MultiToggleComp.new(uiElemsBinder.tab_list, 1, tab_clolors, self.OnTabChange, self)
    for _, go in ipairs(uiElemsBinder.panels) do
        go:SetActive(false)
    end
end

function M:OnInitChildView()
    local uiElemsBinder = self.uiElemsBinder
    self.exchangeView = self:CreateChildView(nil, UISubViewDef.ActivityObonExchange, uiElemsBinder.panels[1])
    self.taskView = self:CreateChildView(nil, UISubViewDef.ActivityObonTask, uiElemsBinder.panels[2])
end

function M:OnShow(activity_data, tab_idx, sub_tab_idx)
    --self.timerTable = TimerTable.new()
    self.activity_data = activity_data
    if tab_idx == nil then
        --查看是否有任务奖励领取, 然后自动选择有奖励的tab
        self.is_auto_select_tab = false
        tab_idx = 1
    else
        self.is_auto_select_tab = true
    end

    self.tab_comp:SetSelect(tab_idx)
    self:OnTabChange(tab_idx, nil, sub_tab_idx, true)

    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:userObonProgress(activity_data.activityId)
    self.activityModel = activityModel
    self:RefreshRedDot()
    --每次重新打开请求后都在刷新一下tab 自动切换标签
    self.is_auto_select_tab = false
end

--[[
    子界面调用show 刷新tab
]]
function M:OnRefresh(activity_data, tab_idx, sub_tab_idx)
    if tab_idx ~= nil then
        local pre_select_idx = self.tab_comp:GetSelectIdx()
        self.tab_comp:SetSelect(tab_idx)
        self:OnTabChange(tab_idx, pre_select_idx, sub_tab_idx, true)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.retBtn, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.tipsBtn, self.OnClickTips)

    Event.AddSelfListener(self, NetEvt.userObonProgress, self.OnUserObonProgress)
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

function M:OnTabChange(idx, pre_select_idx, params, is_from_refresh)
    local uiElemsBinder = self.uiElemsBinder
    if pre_select_idx ~= nil then
        uiElemsBinder.panels[pre_select_idx]:SetActive(false)
    end
    uiElemsBinder.panels[idx]:SetActive(true)
    self.ChildViewList[idx]:Show(self.activity_data, params)
    if not is_from_refresh then
        CommonHelper.GameFlowLog(tab_log_flow_key[idx])
    end
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickTips()
    UIHelper.ShowView(UIViewDef.CommonDes, "ACTIVITY_DES_TITLE", "ACTIVITY_DES_CONTENT")
end

function M:RefreshRedDot()
    local progress_data = self.activityModel:GetProgressData(self.activity_data.activityId)
    if progress_data == nil then
        return
    end

    local has_task_reddot = false
    local dailyProgress = progress_data.dailyProgress
    local cumulativeProgress = progress_data.cumulativeProgress
    if dailyProgress ~= nil then
        for k, v in ipairs(dailyProgress) do
            if v.status == EnumDefine.TaskStatus.Finish then
                has_task_reddot = true
                break
            end
        end
    end
    if not has_task_reddot then
        if cumulativeProgress ~= nil then
            for k, v in ipairs(cumulativeProgress) do
                if v.status == EnumDefine.TaskStatus.Finish then
                    has_task_reddot = true
                    break
                end
            end
        end
    end
    self.tab_comp.elemsBinders[2].redDot:SetActive(has_task_reddot)

    local has_exchange_reddot = false
    local exchangeProgress = progress_data.exchangeProgress
    for k, v in ipairs(exchangeProgress) do
        if v.status == EnumDefine.TaskStatus.Finish then
            has_exchange_reddot = true
            break
        end
    end
    self.tab_comp.elemsBinders[1].redDot:SetActive(has_exchange_reddot)

    if not self.is_auto_select_tab then
        self.is_auto_select_tab = true
        local tab_idx = 1
        if has_exchange_reddot then
            tab_idx = 1
        else
            if has_task_reddot then
                tab_idx = 2
            end
        end
        if tab_idx ~= 1 then
            local pre_select_idx = self.tab_comp:GetSelectIdx()
            self.tab_comp:SetSelect(tab_idx)
            self:OnTabChange(tab_idx, pre_select_idx, nil, true)
        end
    end
end

function M:OnUserObonProgress()
    self:RefreshRedDot()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)

    self.tab_comp:UpdateName({i18NStr.ACTIVITY_OBON_TAB_1, i18NStr.ACTIVITY_OBON_TAB_2})
end

return M
