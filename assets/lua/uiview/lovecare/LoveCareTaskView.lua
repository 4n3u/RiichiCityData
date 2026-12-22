--[[
    Auto generated activity task view template.
]]
local SimpleListView = require "UIView/Common/SimpleListView"
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"

local task_txt_colors = {
    [1] = Color.New(222 / 255, 222 / 255, 222 / 255, 1),
    [2] = Color.New(222 / 255, 222 / 255, 222 / 255, 1),
}

local get_num_by_k = function(num)
    if num >= 10000 then
        return math.floor(num / 1000) .. "K"
    end
    return num
end

local M = class(UIViewBase)

local activity_currency_item_id = EnumDefine.ItemID.LoveCareCoin
local activity_role_id = 10067
local activity_first_voice_id = 8005
local activity_first_voice_i18n = "sound_content_10067_8005"
local task_atlas_name = "LoveCareTask"

local role_sound_map = {
    [1] = "sound_content_10067_7016",
    [2] = "sound_content_10067_8001",
    [3] = "sound_content_10067_8007",
}

local role_sound_id_map = {
    [1] = 7016,
    [2] = 8001,
    [3] = 8007,
}

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class LoveCareTaskViewBinder
---@field closeBtn UnityEngine.GameObject
---@field ruleBtn UnityEngine.GameObject
---@field currencyBtn UnityEngine.GameObject
---@field addBtn UnityEngine.GameObject
---@field roleClick UnityEngine.GameObject
---@field msgBg UnityEngine.GameObject
---@field item UnityEngine.GameObject
---@field content UnityEngine.RectTransform
---@field refreshText UnityEngine.UI.Text
---@field refershText UnityEngine.UI.Text
---@field currencyNum UnityEngine.UI.Text
---@field msgContent UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type LoveCareTaskViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type LoveCareModel
    self.loveCareModel = GameModules.ModelMgr:GetModel(EModelType.LoveCareModel)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    local uiElemsBinder = self.uiElemsBinder
    self.listView = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.item, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.loveCareModel:nurseMonthTaskInfo()
    self:RefreshCurrency()
    self.showRoleId = activity_role_id
    self.curConentIndex = math.random(1, 3)
    self:CheckPlayMsg()
end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBtn, self.OnClickCurrencyBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roleClick, self.OnClickRole)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
    Event.AddSelfListener(self, NetEvt.nurseMonthTaskInfo, self.OnTaskInfo)
    Event.AddSelfListener(self, NetEvt.nurseMonthReceiveTask, self.OnReceiveTask)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnTaskInfo()
    local taskInfoData = self.loveCareModel:GetTaskInfo() or {}
    self.listView:UpdateListData(self:SortTask(taskInfoData))
end

function M:OnReceiveTask()
    self.loveCareModel:nurseMonthTaskInfo()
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
    table.sort(task_list_data, function(a, b)
        if a.status ~= b.status then
            return (task_status_sort_num[a.status] or 99) < (task_status_sort_num[b.status] or 99)
        else
            return a.id < b.id
        end
    end)
    return task_list_data
end

function M:ClickItem(go, item_info)
    local awardData = item_info.data and item_info.data.award and item_info.data.award[1]
    if not awardData then
        return
    end
    local award = { itemId = awardData.itemId, count = awardData.count }
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.ItemTips, award, pos)
end

function M:OnInitTaskItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandleSafe(self, elemsBinder.iconBg and elemsBinder.iconBg.gameObject, self.ClickItem, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.goToBtn, self.OnClickGoToBtn, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.drawBtn, self.OnClickDrawBtn, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.finishedFlag, self.OnClickReceivedBtn, item_info)
end

function M:OnUpdateTaskItem(item_info, data, data_idx)
    item_info.data = data
    local elemsBinder = item_info.elemsBinder
    local desc
    if i18NStr["ACTIVITY_ACTION_" .. data.action] then
        desc = string.format(i18NStr["ACTIVITY_ACTION_" .. data.action], get_num_by_k(data.awardTimes))
    else
        desc = "error: action:" .. data.action .. " is nil!"
    end

    if elemsBinder.taskProcessText then
        elemsBinder.taskProcessText.text = string.format("%s/%s", data.times, data.awardTimes)
    end
    if elemsBinder.fillIlmg then
        local progress = data.awardTimes and data.awardTimes > 0 and data.times / data.awardTimes or 0
        elemsBinder.fillIlmg.fillAmount = progress > 1 and 1 or progress
    end
    if elemsBinder.taskNameText then
        elemsBinder.taskNameText.text = desc
    end

    local txt_color = task_txt_colors[1]
    if data.status == EnumDefine.TaskStatus.Finish then
        if task_atlas_name and elemsBinder.bg then
            elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(task_atlas_name, "center_piyolist_item1_receiveframe")
        end
        if elemsBinder.finishedFlag then elemsBinder.finishedFlag.gameObject:SetActive(false) end
        if elemsBinder.goToBtn then elemsBinder.goToBtn.gameObject:SetActive(false) end
        if elemsBinder.drawBtn then elemsBinder.drawBtn.gameObject:SetActive(true) end
        txt_color = task_txt_colors[2]
    elseif data.status == EnumDefine.TaskStatus.Received then
        if task_atlas_name and elemsBinder.bg then
            elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(task_atlas_name, "center_piyolist_item2_goframe")
        end
        if elemsBinder.finishedFlag then elemsBinder.finishedFlag.gameObject:SetActive(true) end
        if elemsBinder.goToBtn then elemsBinder.goToBtn.gameObject:SetActive(false) end
        if elemsBinder.drawBtn then elemsBinder.drawBtn.gameObject:SetActive(false) end
    else
        if task_atlas_name and elemsBinder.bg then
            elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(task_atlas_name, "center_piyolist_item2_goframe")
        end
        if elemsBinder.finishedFlag then elemsBinder.finishedFlag.gameObject:SetActive(false) end
        if elemsBinder.goToBtn then elemsBinder.goToBtn.gameObject:SetActive(true) end
        if elemsBinder.drawBtn then elemsBinder.drawBtn.gameObject:SetActive(false) end
    end

    if elemsBinder.taskProcessText then
        elemsBinder.taskProcessText.color = txt_color
    end
    if elemsBinder.iconNum and data.award and data.award[1] then
        elemsBinder.iconNum.text = data.award[1].count
    end
    if elemsBinder.gotoText then
        elemsBinder.gotoText.text = i18NStr.activity_nurse_btn_004 or ""
    end
    if elemsBinder.drawText then
        elemsBinder.drawText.text = i18NStr.activity_nurse_btn_005 or ""
    end
end

function M:OnClickGoToBtn(go, item_info)
    local activity_data = self.activityModel:GetActivityData(EnumDefine.ActivityType.LoveCare)
    local serverTime = CommonHelper.GetCurrSrvTime()
    if not activity_data or serverTime >= activity_data.endTime then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    local task_jump_config = Configuration.activity_task_jump_config
    local cfg_item = task_jump_config[item_info.data.action]
    if cfg_item ~= nil and cfg_item.jump ~= "" then
        local param
        if cfg_item.jump_param ~= nil and cfg_item.jump_param ~= "" then
            param = tonumber(cfg_item.jump_param)
        end
        UIHelper.ShowView(UIViewDef[cfg_item.jump], param)
        self:CheckClosePanel(cfg_item.jumpReturnParam)
    end
end

--由于需求某些跳转不需要关闭本任务界面，所以不关闭
--jumpReturnParam为1就是不关闭
function M:CheckClosePanel(jumpReturnParam)
    if jumpReturnParam == 0 then
        self:Close()
    end
end

function M:OnClickDrawBtn(go, item_info)
    self.loveCareModel:nurseMonthReceiveTask(item_info.data and item_info.data.award and item_info.data.award[1])
end

function M:OnClickReceivedBtn(item_info)
    CommonHelper.ShowTips(i18NStr.TASK_STATUS_RECEIVED)
end

function M:RefreshCurrency()
    if not activity_currency_item_id then
        return
    end
    local currNum = self.bagpackModel:GetItemNum(activity_currency_item_id)
    self.uiElemsBinder.currencyNum.text = FormatUtil.FormatAmout7(currNum)
end

function M:CheckPlayMsg()
    self:ShowMsgConent(activity_first_voice_id, activity_first_voice_i18n)
end

function M:ShowMsgConent(voiceId, conentStrs)
    if not self.showRoleId then
        return
    end
    local roleId = self.showRoleId
    local voiceId = voiceId or role_sound_id_map[self.curConentIndex]
    SoundManager.StopAudioByType(SoundType.Voice)
    local len = 0
    if voiceId then
        len = SoundManager.PlayWithRole(roleId, 0, 0, voiceId, SoundType.Voice)
    end

    local strConent = conentStrs or role_sound_map[self.curConentIndex]
    local conentStr = strConent and i18NStr[strConent] or nil
    if self.hide_msg_timer ~= nil then
        self.hide_msg_timer:Stop()
        self.hide_msg_timer = nil
    end
    if self.timerTable and len > 0 then
        self.hide_msg_timer = self.timerTable:Append(function()
            self.uiElemsBinder.msgBg:SetActive(false)
        end, len, -1)
    end
    if conentStr ~= nil then
        self.uiElemsBinder.msgBg:SetActive(true)
        self.uiElemsBinder.msgContent.text = conentStr
    else
        self.uiElemsBinder.msgContent.text = ""
    end
end

function M:OnClickRole()
    CommonHelper.GameFlowLog("activity_Nurse_Yoo Sooeun_click_2")
    self.curConentIndex = self.curConentIndex and self.curConentIndex or 1
    self.curConentIndex = self.curConentIndex + 1
    local conentStr = role_sound_map[self.curConentIndex]
    if not conentStr then
        self.curConentIndex = 1
    end
    self:ShowMsgConent()
end

function M:OnClickCurrencyBtn(go)
    if not activity_currency_item_id then
        return
    end
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_" .. activity_currency_item_id], pos)
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.LoveCareRule)
end

function M:OnClickClose()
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

function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.refershText.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_nurse_tip_004)
end

return M
