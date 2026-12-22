--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local task_txt_colors = {
    [1] = Color.New(89 / 255, 61 / 255, 60 / 255,  1),
    [2] = Color.New(89 / 255, 61 / 255, 60 / 255,  1),
}

local get_num_by_k = function(num)
    if num >= 10000 then
        return math.floor(num / 1000).."K"
    end
    return num
end

local role_id_radom_map = {
    [1] = 10052,
    [2] = 10053,
    [3] = 10054,
    [4] = 10055,
    [5] = 10056,
}

local role_click_map = {
    [10052] = {
        contentKey = "sound_content_10052_8005",
        soundId = 8005,
    },
    [10053] = {
        contentKey = "sound_content_10053_8004",
        soundId = 8004,
    },
    [10054] = {
        contentKey = "sound_content_10054_8001",
        soundId = 8001,
    },
    [10055] = {
        contentKey = "sound_content_10055_8001",
        soundId = 8001,
    },
    [10056] = {
        contentKey = "sound_content_10056_8001",
        soundId = 8001,
    },
}

local role_enter_map = {
    [10052] = {
        contentKey = "sound_content_10052_7001",
        soundId = 7001,
    },
    [10053] = {
        contentKey = "sound_content_10053_7001",
        soundId = 7001,
    },
    [10054] = {
        contentKey = "sound_content_10054_6012",
        soundId = 6012,
    },
    [10055] = {
        contentKey = "sound_content_10055_7001",
        soundId = 7001,
    },
    [10056] = {
        contentKey = "sound_content_10056_7001",
        soundId = 7001,
    },
}

local role_getReward_map = {
    [10052] = {
        contentKey = "sound_content_10052_8006",
        soundId = 8006,
    },
    [10053] = {
        contentKey = "sound_content_10053_5009",
        soundId = 5009,
    },
    [10054] = {
        contentKey = "sound_content_10054_8004",
        soundId = 8004,
    },
    [10055] = {
        contentKey = "sound_content_10055_8011",
        soundId = 8011,
    },
    [10056] = {
        contentKey = "sound_content_10056_8011",
        soundId = 8011,
    },
}

local M = class(UIViewBase)

function M:ctor()
end


--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class GHLycorisTaskViewBinder
---@field ruleBtn UnityEngine.GameObject
---@field tipBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field homeBtn UnityEngine.GameObject
---@field currencyBtn UnityEngine.GameObject
---@field addBtn UnityEngine.GameObject
---@field item UnityEngine.GameObject
---@field msgBg UnityEngine.GameObject
---@field roleClick UnityEngine.GameObject
---@field currencyNum UnityEngine.UI.Text
---@field msgContent UnityEngine.UI.Text
---@field currencyViewIcon UnityEngine.UI.Image
---@field refershText UnityEngine.UI.Text
---@field closeBtnImg UnityEngine.UI.Image
---@field content UnityEngine.RectTransform

function M:OnBindVariable()
    ---@type GHLycorisTaskViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type GHLycorisModel
    self.GHLycorisModel = GameModules.ModelMgr:GetModel(EModelType.GHLycorisModel)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)

    self.listView = SimpleListView.new(self.uiElemsBinder.content,self.uiElemsBinder.item, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.GHLycorisModel:ghTaskInfo()
    self:RefreshCurrency()
    local radomRoleIndex = math.random(1,5)
    self.showRoleId = role_id_radom_map[radomRoleIndex]
    self:PlayEnterMsg(radomRoleIndex)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.homeBtn, self.OnClickHomeBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBtn, self.OnClickCurrencyBtn)
    --UITools.AddSelfClickHandle(self, uiElemsBinder.addBtn, self.OnClickAddBtn)homeBtn
    UITools.AddSelfClickHandle(self, uiElemsBinder.roleClick, self.OnClickRole)

    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
    Event.AddSelfListener(self, NetEvt.ghTaskInfo, self.OnActivityTasks)
    Event.AddSelfListener(self, NetEvt.secretNightReceiveTask, self.OnWorkplaceReceiveTask)
    Event.AddSelfListener(self, NetEvt.ghReceiveTask, self.PlayRewardGetMsg)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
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

function M:OnWorkplaceReceiveTask()
    self.GHLycorisModel:secretNightTaskInfo()
end

function M:OnActivityTasks()
    ---@type TaskProgressData[]
    self.taskInfoData = self.GHLycorisModel:GetTaskDatas()
    --任务列表刷新
    local sortTaskData = self:SortTask(self.taskInfoData)
    self.listView:UpdateListData(sortTaskData)
end

function M:ClickItem(go,item_info)
    CommonHelper.GameFlowLog("activity_gh_task_btn_item_click",item_info.data.action)
    local award = {itemId = item_info.data.award[1].itemId,count = item_info.data.award[1].count}
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.ItemTips, award,pos)
end

function M:OnInitTaskItem(item_info)
    local elemsBinder = item_info.elemsBinder
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandleSafe(self, elemsBinder.iconBg.gameObject, self.ClickItem, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.goToBtn, self.OnClickGoToBtn, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.drawBtn, self.OnClickDrawBtn, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.finishedFlag, self.OnClickReceivedBtn, item_info)
end

---@param data TaskProgress
function M:OnUpdateTaskItem(item_info, data, data_idx)
    ---@type TaskProgress
    local taskData = data
    local elemsBinder = item_info.elemsBinder;
    local desc
    if i18NStr["ACTIVITY_ACTION_"..data.action] then
        desc = string.format(i18NStr["ACTIVITY_ACTION_"..data.action], get_num_by_k(data.awardTimes))
    else
        desc = "error: action:"..data.action.."  is nil !"
    end
    if desc == nil then
        desc = taskData.action.." 配置任务次数错误数量 "..taskData.awardTimes
    end

    elemsBinder.taskProcessText.text = string.format("%s/%s", data.times, data.awardTimes)
    local progress =  (data.times / data.awardTimes)
    if progress > 1 then
        progress = 1
    end
    local txt_color
    elemsBinder.fillIlmg.fillAmount = progress

    elemsBinder.taskNameText.text = desc
    local bgStr
    if data.status <= EnumDefine.TaskStatus.Todo then
        bgStr = "center_piyolist_item2_image_frame_go"
    elseif data.status <= EnumDefine.TaskStatus.Finish then
        bgStr = "center_piyolist_item1_image_frame_claim"
    elseif data.status <= EnumDefine.TaskStatus.Received then
        bgStr = "center_piyolist_item4_image"
    end
    elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("GHLycorisTask", bgStr)
    if data.status == EnumDefine.TaskStatus.Finish then
        elemsBinder.finishedFlag.gameObject:SetActive(false)
        elemsBinder.goToBtn.gameObject:SetActive(false)
        elemsBinder.drawBtn.gameObject:SetActive(true)
        txt_color = task_txt_colors[2]
    elseif data.status == EnumDefine.TaskStatus.Received then
        elemsBinder.finishedFlag.gameObject:SetActive(true)
        elemsBinder.goToBtn.gameObject:SetActive(false)
        elemsBinder.drawBtn.gameObject:SetActive(false)
        txt_color = task_txt_colors[1]
    else
        elemsBinder.finishedFlag.gameObject:SetActive(false)
        elemsBinder.goToBtn.gameObject:SetActive(true)
        elemsBinder.drawBtn.gameObject:SetActive(false)
        txt_color = task_txt_colors[1]
    end
    elemsBinder.taskProcessText.color = txt_color
    --奖励
    elemsBinder.iconNum.text = taskData.award[1].count
    elemsBinder.drawText.text = i18NStr.act_gh_btn_claim
    elemsBinder.goToText.text = i18NStr.act_gh_btn_go
    --[[if item_info.data.action == 2013 then
        elemsBinder.goToBtn:SetActive(false)
    end]]
end

function M:OnClickGoToBtn(go,item_info)
    local data = item_info.data
    local activity_data =  self.activityModel:GetActivityData(EnumDefine.ActivityType.GHLycoris)
    local serverTime = CommonHelper.GetCurrSrvTime()
    if not activity_data or serverTime >= activity_data.endTime then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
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
            --UIHelper.HideView(UIViewDef.MemoryRainMain)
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
    elseif item_info.data.action == 2093 then
        UIHelper.ShowView(UIViewDef.SuShiGameEnter)
        Event.Brocast(InternalEvt.ghActivityRefershRed)
        self:OnClickClose()
    end
end

function M:OnClickDrawBtn(go,item_info)
    CommonHelper.GameFlowLog("activity_gh_task_btn_item_claim",item_info.data.action)
    self.GHLycorisModel:ghReceiveTask(item_info.data.id)
end

function M:OnClickReceivedBtn(item_info)
    CommonHelper.ShowTips(i18NStr.TASK_STATUS_RECEIVED)
end

function M:RefreshCurrency()
    local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.GHLycorisCoin)
    self.uiElemsBinder.currencyNum.text=FormatUtil.FormatAmout7(currNum)
end

function M:PlayRewardGetMsg()
    local roleEnterData = role_getReward_map[self.showRoleId]
    self:ShowMsgConent(roleEnterData.soundId,roleEnterData.contentKey)
end

function M:PlayEnterMsg(radomRoleIndex)
    for i=1,5 do
        local roleGo = self.uiElemsBinder.roleGos[i]
        roleGo:SetActive(radomRoleIndex == i)
    end
    local roleEnterData = role_enter_map[self.showRoleId]
    self:ShowMsgConent(roleEnterData.soundId,roleEnterData.contentKey)
end

function M:ShowMsgConent(aimVoiceId,aimConentStrs)
    SoundManager.StopAudioByType(SoundType.Voice)
    local roleId = self.showRoleId
    local voiceId,strConent
    if aimVoiceId and aimConentStrs then
        voiceId = aimVoiceId
        strConent = aimConentStrs
    else
        local roleEnterData = role_click_map[self.showRoleId]
        voiceId = roleEnterData.soundId
        strConent = roleEnterData.contentKey
    end
    local len =  SoundManager.PlayWithRole(roleId,0,0, voiceId, SoundType.Voice)
    local conentStr = i18NStr[strConent]
    if self.hide_msg_timer ~= nil then
        self.hide_msg_timer:Stop()
        self.hide_msg_timer = nil
    end
    self.hide_msg_timer = self.timerTable:Append(function()
        self.uiElemsBinder.msgBg:SetActive(false)
    end, len, -1)
    local msg_content = conentStr
    if msg_content ~= nil then
        self.uiElemsBinder.msgBg:SetActive(true)
        self.uiElemsBinder.msgContent.text = msg_content
    else
        self.uiElemsBinder.msgContent.text = ""
    end
end


function M:OnClickRole()
    CommonHelper.GameFlowLog("activity_exotic_Shiraha Asuka_click")
    self:ShowMsgConent()
end

function M:OnClickAddBtn()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.fangCouponRecharge)
end

function M:OnClickCurrencyBtn(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.GHLycorisCoin], pos,"gh_frame_detail",Color.New(163/255,98/255,105/255,1))
end

function M:OnClickHomeBtn()
    CommonHelper.GameFlowLog("activity_gh_task_btn_home_click")
    self:Close()
    self.GHLycorisModel:CloseAllGHPanel()
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.GHLycorisRule)
end

function M:OnClickClose()
    CommonHelper.GameFlowLog("activity_gh_task_btn_back_click")
    self:Close()
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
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
    self.uiElemsBinder.refershText.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_gh_task_time)
end

return M
