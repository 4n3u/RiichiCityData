--[[
    %@des
]]
local UIListView = require "UIView/Common/UIListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DreamFoxTaskViewBinder
---@field roleClick UnityEngine.GameObject
---@field msgBg UnityEngine.GameObject
---@field ruleBtn UnityEngine.GameObject
---@field tipsBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field fireCurrency UnityEngine.GameObject
---@field listView UnityEngine.UI.ListView
---@field msgContent UnityEngine.UI.Text
---@field refershTimeText UnityEngine.UI.Text
---@field fireCurrencyCount UnityEngine.UI.Text
---@field activityTimeText UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type DreamFoxTaskViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

local role_sound_map = {
    [1] = "sound_content_10035_8005_limbo",
    [2] = "sound_content_10035_8006_limbo",
    [3] = "sound_content_10035_8007_limbo",
}

local role_sound_id_map = {
    [1] = "8005_limbo",
    [2] = "8006_limbo",
    [3] = "8007_limbo",
}

local cache_vec2 = Vector2.New(0, 0)

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type DreamFoxModel
    self.dreamFoxModel = GameModules.ModelMgr:GetModel(EModelType.DreamFoxModel)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)

    self.listView = UIListView.new(self.uiElemsBinder.listView, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
end

function M:OnShow()
    self.showRoleId = 10035
    self.curConentIndex = math.random(1,3)
    self.timerTable = TimerTable.new()
    self.dreamFoxModel:anniversary3TaskProgress(0)
    self:CheckPlayMsg()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipsBtn, self.OnClickTipsBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.fireCurrency, self.OnClickFireCurrency)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roleClick, self.OnClickRole)

    Event.AddSelfListener(self, NetEvt.anniversary3ReceiveTaskAward, self.OnDreamFoxReceiveTaskAward)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnFireNumChange)
    Event.AddSelfListener(self, NetEvt.anniversary3TaskProgress, self.OnDreamFoxTaskProgress)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnDreamFoxReceiveTaskAward()
    self.dreamFoxModel:anniversary3TaskProgress(0)
    self:ShowMsgConent("8002_limbo","sound_content_10035_8002_limbo")
end

function M:CheckPlayMsg()
    self:ShowMsgConent(7009,"sound_content_10037_7009")
end

function M:ShowMsgConent(voiceId,conentStrs)
    local roleId = self.showRoleId
    local voiceId = voiceId or role_sound_id_map[self.curConentIndex]
    SoundManager.StopAudioByType(SoundType.Voice)
    SoundManager.PlayWithRole(roleId,0,0, voiceId, SoundType.Voice)

    local strConent = conentStrs or role_sound_map[self.curConentIndex]
    local conentStr = i18NStr[strConent]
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
    local conentStr = role_sound_map[self.curConentIndex]
    if not conentStr then
        self.curConentIndex = 1
    end
    self:ShowMsgConent()
end

function M:OnDreamFoxTaskProgress()
    self:OnRefershView()

end

function M:OnRefershView()
    local dreamFoxTaskInfos = self.dreamFoxModel:GetDreamFoxTaskInfos()
    --任务列表刷新
    local sortTaskData = self:SortTask(dreamFoxTaskInfos)
    self.listView:UpdateListData(sortTaskData)
    self:OnFireNumChange()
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


function M:ClickItem(go,item_info)
    local award = item_info.data.award[1];
    local pos = go.transform.position;
    pos.y = pos.y - 0.05;
    UIHelper.ShowView(UIViewDef.ItemTips, award,pos)
end

function M:OnInitTaskItem(itemGo, data)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandleSafe(self, elemsBinder.icon.gameObject, self.ClickItem, item_info)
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
    local taskDesc = string.format("ACTIVITY_ACTION_%s", taskData.action)
    local desc = string.format(i18NStr[taskDesc], taskData.awardTimes)
    --  local desc = i18NStr[string.format("ACTIVITY_ACTION_%s_%s", taskData.action, taskData.awardTimes)];
    if desc == nil then
        desc = taskData.action.." 配置任务次数错误数量 "..taskData.awardTimes
    end
    elemsBinder.progressText.text = string.format("%s/%s", taskData.times, taskData.awardTimes)
    elemsBinder.progressImg.fillAmount = taskData.times / taskData.awardTimes
    elemsBinder.taskNameText.text = desc
    elemsBinder.rewardNumText.text = taskData.award[1].count
    elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DreamFoxTask",data.status == EnumDefine.TaskStatus.Finish and "center_you_1_di" or "center_you_2_di")
    elemsBinder.progressImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DreamFoxTask",data.status == EnumDefine.TaskStatus.Finish and "center_you_1_tiao" or "center_you_2_tiao1")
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
    --[[for idx,rewardItem in pairs(elemsBinder.rewardList) do
        if taskData.award[idx] then
            rewardItem:SetActive(true)
            local itemBinder = CommonHelper.GetUIElemBinder(rewardItem)
            ItemHelper.UpdateItemData(itemBinder, taskData.award[idx], self.uiResLoaderCmptCache)
        else
            rewardItem:SetActive(false)
        end
    end]]
    --[[elemsBinder.drawText.text = i18NStr.act_mor_diary_button1
    elemsBinder.goToText.text = i18NStr.act_mor_diary_button2]]

    --[[if item_info.data.action == 2000 then
        elemsBinder.goToBtn:SetActive(false)
    end]]
end

function M:OnClickGoToBtn(go,item_info)
    local data = item_info.data
    ---@type ActivityModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.DreamFox)
    local serverTime = CommonHelper.GetCurrSrvTime()
    if not activity_data or serverTime >= activity_data.endTime then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    local task_jump_config = Configuration.activity_task_jump_config
    local cfg_item = task_jump_config[data.action]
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
            self.dreamFoxModel:CloseAllPanel()
            --self:CheckClosePanel(cfg_item.jumpReturnParam)
        else
            local param
            if cfg_item.jump_param ~= nil and cfg_item.jump_param ~= "" then
                param = tonumber(cfg_item.jump_param)
            end
            UIHelper.ShowView(UIViewDef[cfg_item.jump], param)
            self.dreamFoxModel:CloseAllPanel()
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
    ---@type TaskProgressData
    local data = item_info.data
    self.dreamFoxModel:anniversary3ReceiveTaskAward(data.id,0,data.award)
end

function M:OnClickReceivedBtn(item_info)
    CommonHelper.ShowTips(i18NStr.TASK_STATUS_RECEIVED)
end

function M:OnFireNumChange()
    local expTextNum = self.bagpackModel:GetItemNum(EnumDefine.ItemID.DreamFoxFire)
    self.uiElemsBinder.fireCurrencyCount.text = expTextNum --self.dreamFoxModel:GetDreamFoxFireDesc(expTextNum)
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.RogueLikeGameGuide)
end

function M:OnClickTipsBtn()
    UIHelper.ShowView(UIViewDef.DreamFoxRule)
end

function M:OnClickFireCurrency(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.act_3anniv_help_001, pos)
end

function M:OnClickClose()
    self.dreamFoxModel:anniversary3Info()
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
    self.uiElemsBinder.activityTimeText.text = DateUtil.TransLocalTimeByStr(i18NStr.act_3anniv_time)
    self.uiElemsBinder.refershTimeText.text = DateUtil.TransLocalTimeByStr(i18NStr.act_3anniv_task_time)
end

return M
