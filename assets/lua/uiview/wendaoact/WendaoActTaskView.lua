local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local task_txt_colors = {
    [1] = Color.New(194 / 255, 182 / 255, 208 / 255,  1),
    [2] = Color.New(61 / 255, 60 / 255, 53 / 255,  1),
}

local task_txt_colors2 = {
    [1] = Color.New(57 / 255, 151 / 255, 162 / 255,  1),
    [2] = Color.New(139 / 255, 94 / 255, 101 / 255,  1),
}

local get_num_by_k = function(num)
    if num >= 10000 then
        return math.floor(num / 1000).."K"
    end
    return num
end

local role_sound_map = {
    [1] = "sound_content_20013_8005",
    [2] = "sound_content_20013_8006",
    [3] = "sound_content_20013_8007",
}

local role_sound_id_map = {
    [1] = 8005,
    [2] = 8006,
    [3] = 8007,
}

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class WendaoActTaskViewBinder
---@field ruleBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field currencyBtn UnityEngine.GameObject
---@field item UnityEngine.GameObject
---@field msgBg UnityEngine.GameObject
---@field roleClick UnityEngine.GameObject
---@field currencyNum UnityEngine.UI.Text
---@field msgContent UnityEngine.UI.Text
---@field currencyViewIcon UnityEngine.UI.Image
---@field refershText UnityEngine.UI.Text
---@field content UnityEngine.RectTransform
---@field logo UnityEngine.UI.Image
function M:OnBindVariable()
    ---@type WendaoActTaskViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type WenDaoActModel
    self.wenDaoActModel = GameModules.ModelMgr:GetModel(EModelType.WenDaoActModel)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)

    self.listView = SimpleListView.new(self.uiElemsBinder.content,self.uiElemsBinder.item, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.wenDaoActModel:wdhcTaskInfo()
    self:RefreshCurrency()
    self.showRoleId = 20013
    self.curConentIndex = math.random(1,3)
    self:CheckPlayMsg()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBtn, self.OnClickCurrencyBtn)
    --UITools.AddSelfClickHandle(self, uiElemsBinder.addBtn, self.OnClickAddBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roleClick, self.OnClickRole)

    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
    Event.AddSelfListener(self, NetEvt.wdhcTaskInfo, self.OnWorkplaceTasks)
    Event.AddSelfListener(self, NetEvt.wdhcReceiveTask, self.OnWorkplaceReceiveTask)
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
    self.wenDaoActModel:wdhcTaskInfo()
end

function M:OnWorkplaceTasks()
    ---@type TaskProgressData[]
    self.taskInfoData = self.wenDaoActModel:GetTaskInfo()
    --任务列表刷新
    local sortTaskData = self:SortTask(self.taskInfoData)
    self.listView:UpdateListData(sortTaskData)
end

function M:ClickItem(go,item_info)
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
    local txt_color,txt_color2
    elemsBinder.fillIlmg.fillAmount = progress

    elemsBinder.taskNameText.text = desc
    if data.status == EnumDefine.TaskStatus.Finish then
        elemsBinder.fillIlmg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("WendaoActTask", "center_piyolist_item1_slider_fill_1")
        elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("WendaoActTask", "center_piyolist_item1_image_claimframe")
        elemsBinder.finishedFlag.gameObject:SetActive(false)
        elemsBinder.goToBtn.gameObject:SetActive(false)
        elemsBinder.drawBtn.gameObject:SetActive(true)
        txt_color = task_txt_colors[2]
        txt_color2 = task_txt_colors2[1]
    elseif data.status == EnumDefine.TaskStatus.Received then
        elemsBinder.fillIlmg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("WendaoActTask", "center_piyolist_item2_slider_fill_1")
        elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("WendaoActTask", "center_piyolist_item2_image_goframe")
        elemsBinder.finishedFlag.gameObject:SetActive(true)
        elemsBinder.goToBtn.gameObject:SetActive(false)
        elemsBinder.drawBtn.gameObject:SetActive(false)
        txt_color = task_txt_colors[1]
        txt_color2 = task_txt_colors2[2]
    else
        elemsBinder.fillIlmg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("WendaoActTask", "center_piyolist_item2_slider_fill_1")
        elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("WendaoActTask", "center_piyolist_item2_image_goframe")
        elemsBinder.finishedFlag.gameObject:SetActive(false)
        elemsBinder.goToBtn.gameObject:SetActive(true)
        elemsBinder.drawBtn.gameObject:SetActive(false)
        txt_color = task_txt_colors[1]
        txt_color2 = task_txt_colors2[2]
    end
    elemsBinder.taskNameText.color = txt_color
    elemsBinder.taskProcessText.color = txt_color2
    --奖励
    elemsBinder.iconNum.text = taskData.award[1].count

    elemsBinder.gotoText.text = i18NStr.activity_immortal_btn_004
    elemsBinder.drawText.text = i18NStr.activity_immortal_btn_005

    --[[if item_info.data.action == 2013 then
        elemsBinder.goToBtn:SetActive(false)
    end]]
end

function M:OnClickGoToBtn(go,item_info)
    local data = item_info.data
    local activity_data =  self.activityModel:GetActivityData(EnumDefine.ActivityType.WenDaoAct)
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
    elseif item_info.data.action == 2059 then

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
    self.wenDaoActModel:wdhcReceiveTask(item_info.data.award[1])
end

function M:OnClickReceivedBtn(item_info)
    CommonHelper.ShowTips(i18NStr.TASK_STATUS_RECEIVED)
end

function M:RefreshCurrency()
    local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.WenDaoCoin)
    self.uiElemsBinder.currencyNum.text=FormatUtil.FormatAmout7(currNum)
end


function M:CheckPlayMsg()
    self:ShowMsgConent(8001,"sound_content_20013_8001")
end

function M:ShowMsgConent(voiceId,conentStrs)
    local roleId = self.showRoleId
    local voiceId = voiceId or role_sound_id_map[self.curConentIndex]
    SoundManager.StopAudioByType(SoundType.Voice)
    local len =  SoundManager.PlayWithRole(roleId,0,0, voiceId, SoundType.Voice)

    local strConent = conentStrs or role_sound_map[self.curConentIndex]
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
    CommonHelper.GameFlowLog("activity_MortalTrek_Mika Shuu_click")
    self.curConentIndex = self.curConentIndex and self.curConentIndex or 1
    self.curConentIndex = self.curConentIndex + 1
    local conentStr = role_sound_map[self.curConentIndex]
    if not conentStr then
        self.curConentIndex = 1
    end
    self:ShowMsgConent()
end

function M:OnClickAddBtn()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.fangCouponRecharge)
end

function M:OnClickCurrencyBtn(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.WenDaoCoin], pos)
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.WendaoActRule)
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

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.refershText.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_immortal_tip_004)
end

return M
