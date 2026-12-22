--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local MultiToggleComp =  require "UIView.Common.MultiToggleComp"
local UIListView = require "UIView/Common/UIListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DRLinkageTaskViewBinder
---@field role UnityEngine.GameObject
---@field roleClick UnityEngine.GameObject
---@field ruleBtn UnityEngine.GameObject
---@field tipsBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field msgBg UnityEngine.GameObject
---@field msgContent UnityEngine.UI.Text
---@field refershText UnityEngine.UI.Text
---@field taskText UnityEngine.UI.Text
---@field listView UnityEngine.UI.ListView

function M:OnBindVariable()
    ---@type DRLinkageTaskViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

local role_sound_map = {
    [1] =
    {
        [1] = "sound_content_10031_5002",
        [2] = "sound_content_10031_4004",
        [3] = "sound_content_10031_3006",
    },
    [2] =
    {
        [1] = "sound_content_20006_3002",
        [2] = "sound_content_20006_5002",
        [3] = "sound_content_20006_3001",
        [4] = "sound_content_20006_3004",
    },
}

local role_sound_id_map = {
    [1] =
    {
        [1] = 5002,
        [2] = 4004,
        [3] = 3006,
    },
    [2] =
    {
        [1] = 3002,
        [2] = 5002,
        [3] = 3001,
        [4] = 3004,
    },
}

local cache_vec2 = Vector2.New(0, 0)

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type DRLinkageModel
    self.DRLinkageModel = GameModules.ModelMgr:GetModel(EModelType.DRLinkageModel)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)

    self.listView = UIListView.new(self.uiElemsBinder.listView, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
end

function M:OnShow()
    self.radomRoleIndex = math.random(1,2)
    self.curConentIndex = math.random(1,3)
    self.timerTable = TimerTable.new()
    self.conentIndexs = {1}
    self.DRLinkageModel:drTaskProgress()
    for i,v in pairs(self.uiElemsBinder.roleList) do
        v:SetActive(i == self.radomRoleIndex)
    end
    self:CheckPlayMsg()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipsBtn, self.OnClickTipsBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyClick, self.OnClickCurrencyClick)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roleClick, self.OnClickRole)

    --drReceiveTaskAward
    Event.AddSelfListener(self, NetEvt.drReceiveTaskAward, self.OndrReceiveTaskAward)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnExpNumChange)
    Event.AddSelfListener(self, NetEvt.drTaskProgress, self.OndrTaskProgress)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OndrReceiveTaskAward()
    self.DRLinkageModel:drTaskProgress()
end

function M:CheckPlayMsg()
    self:ShowMsgConent(1)
end

function M:ShowMsgConent()
    local roleId = self.radomRoleIndex == 1 and 10031 or 20006
    local voiceId = role_sound_id_map[self.radomRoleIndex][self.curConentIndex]
    SoundManager.StopAudioByType(SoundType.Voice)
    SoundManager.PlayWithRole(roleId,0,0, voiceId, SoundType.Voice)

    local strConentMap = role_sound_map[self.radomRoleIndex]
    local conentStr = i18NStr[strConentMap[self.curConentIndex]]
    if self.hide_msg_timer ~= nil then
        self.hide_msg_timer:Stop()
        self.hide_msg_timer = nil
    end
    self.hide_msg_timer = self.timerTable:Append(function()
        self.uiElemsBinder.msgBg:SetActive(false)
    end, 5, -1)
    local msg_content = conentStr
    if msg_content ~= nil then
        self.uiElemsBinder.msgBg:SetActive(true)
        self.uiElemsBinder.msgContent.text = msg_content
    else
        self.uiElemsBinder.msgContent.text = ""
    end
end


function M:OnClickRole()
    self.curConentIndex = self.curConentIndex and self.curConentIndex or 1
    self.curConentIndex = self.curConentIndex + 1
    local map = role_sound_map[self.radomRoleIndex]
    if not map[self.curConentIndex] then
        self.curConentIndex = 1
    end
    self:ShowMsgConent()
end

function M:OndrTaskProgress()
    self:OnRefershView()

end

function M:OnRefershView()
    local drTaskInfoData = self.DRLinkageModel:GetdrTaskInfoData()
    --任务列表刷新
    local sortTaskData = self:SortTask(drTaskInfoData)
    self.listView:UpdateListData(sortTaskData)
    self:OnExpNumChange()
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
    local desc = i18NStr[string.format("DR_ACTIVITY_TASK_%s_%s", taskData.action, taskData.awardTimes)];
    if desc == nil then
        desc = taskData.action.." 配置任务次数错误数量 "..taskData.awardTimes
    end
    elemsBinder.progressText.text = string.format("%s/%s", taskData.times, taskData.awardTimes)
    elemsBinder.sliderImg.sizeDelta = cache_vec2:Set(413 * (taskData.times / taskData.awardTimes), 10)
    elemsBinder.taskNameText.text = desc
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
    --[[elemsBinder.drawText.text = i18NStr.act_mor_diary_button1
    elemsBinder.goToText.text = i18NStr.act_mor_diary_button2]]
    LocalizationUtil.UpdateUILanguage(elemsBinder)
    --[[if item_info.data.action == 2000 then
        elemsBinder.goToBtn:SetActive(false)
    end]]
end

function M:OnClickGoToBtn(go,item_info)
    --self.DRLinkageModel:PlayClickAudio()
    local data = item_info.data
    ---@type ActivityModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.DRLinkage)
    local serverTime = CommonHelper.GetCurrSrvTime()
    if not activity_data or serverTime >= activity_data.endTime then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    local actionId = item_info.data.action
    if actionId == 30 or actionId == 2062 then
        UIHelper.ShowView(UIViewDef.Matching, false, 4)
        self.DRLinkageModel:CloseAllPanel()
        self:Close()
    elseif actionId == 2060 then
        UIHelper.ShowView(UIViewDef.DRLinkageSecretRoom)
        UIHelper.ShowView(UIViewDef.DRLinkageDraw)
        self:Close()
    elseif actionId == 2061 then
        UIHelper.ShowView(UIViewDef.DRLinkageSecretRoom)
        self:Close()
    end
    --[[local task_jump_config = Configuration.activity_task_jump_config
    local cfg_item = task_jump_config[item_info.data.action]
    if cfg_item ~= nil and cfg_item.jump ~= "" then
        local player_count
        if cfg_item.id == 30 or cfg_item.id == 2062 then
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
            UIHelper.HideView(UIViewDef.MemoryRainMain)
            self:Close()
            --self:CheckClosePanel(cfg_item.jumpReturnParam)
        elseif cfg_item.jump == "MemoriesOfRainGame" then


            self:Close()
        else
            local param
            if cfg_item.jump_param ~= nil and cfg_item.jump_param ~= "" then
                param = tonumber(cfg_item.jump_param)
            end
            UIHelper.ShowView(UIViewDef[cfg_item.jump], param)
            self:CheckClosePanel(cfg_item.jumpReturnParam)
        end
    end]]
end

--由于需求某些跳转不需要关闭本任务界面，所以不关闭
--jumpReturnParam为1就是不关闭
function M:CheckClosePanel(jumpReturnParam)
    if jumpReturnParam == 0 then
        self:Close()
    end
end

function M:OnClickDrawBtn(go,item_info)
    ---@type TaskProgressData
    local data = item_info.data
    self.DRLinkageModel:drReceiveTaskAward(data.id,0,data.award)
end

function M:OnClickReceivedBtn(item_info)
    CommonHelper.ShowTips(i18NStr.TASK_STATUS_RECEIVED)
end




function M:OnExpNumChange()
    local heiBaiXiongTextNum = self.bagpackModel:GetItemNum(EnumDefine.ItemID.HeiBaiXiongCoin)
    self.uiElemsBinder.currencyText.text = FormatUtil.FormatAmout7(heiBaiXiongTextNum)
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.DRLinkageGuide)
end

function M:OnClickTipsBtn()
    UIHelper.ShowView(UIViewDef.DRLinkageRule,2)
end

function M:OnClickCurrencyClick(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..10059], pos)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClose()
    if self.hide_msg_timer ~= nil then
        self.hide_msg_timer:Stop()
        self.hide_msg_timer = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.refershText.text = DateUtil.TransLocalTimeByStr(i18NStr.DR_ACTIVITY_TASK_TIME)
    self.uiElemsBinder.taskText.text = DateUtil.TransLocalTimeByStr(i18NStr.DR_ACTIVITY_TIME)
end

return M
