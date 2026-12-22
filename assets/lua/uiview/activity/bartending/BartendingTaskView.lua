--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"

local cache_vec3 = Vector3.New(0, 0, 0)

local tab_clolors = {
    Color.New(0, 0, 0,1),
    Color.New(1, 1, 1, 1),
}

local task_txt_colors = {
    [1] = Color.New(59 / 255, 228 / 255, 230 / 255,  1), --蓝色
    [2] = Color.New(81 / 255, 81 / 255, 81 / 255,  1),  --灰色
    [3] = Color.New(251 / 255, 231 / 255, 157 / 255,  1), --完成
}

local get_num_by_k = function(num)
    if num >= 10000 then
        return math.floor(num / 1000).."K"
    end
    return num
end

local role_sound_map = {
    [1] = "sound_content_10034_8006",
    [2] = "sound_content_10034_8007",
    [3] = "sound_content_10034_8008",
}

local role_sound_id_map = {
    [1] = 8006,
    [2] = 8007,
    [3] = 8008,
}

local TaskType = {
    Normal = 0,
    Special = 1,
}


local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class BartendingTaskViewBinder
---@field ruleBtn UnityEngine.GameObject
---@field tipBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field currencyBtn UnityEngine.GameObject
---@field addBtn UnityEngine.GameObject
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
    ---@type BartendingTaskViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type BartendingModel
    self.BartendingModel = GameModules.ModelMgr:GetModel(EModelType.BartendingModel)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.curSelectTabType = 1
    self.curTaskType = TaskType.Normal
    self.tab_comp = MultiToggleComp.new(self.uiElemsBinder.tabList, self.curSelectTabType, tab_clolors, self.OnTabChange, self)
    self.task_list_view = SimpleListView.new(self.uiElemsBinder.content,self.uiElemsBinder.item, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    --self.BartendingModel:bunnyGirlTasks(self.curTaskType)
    self:OnTabChange(self.curSelectTabType)
    self:RefreshCurrency()
    self.showRoleId = 10034
    self.curConentIndex = math.random(1,3)
    self:CheckPlayMsg()
    self.BartendingModel:bunnyGirlActivity()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBtn, self.OnClickCurrencyBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTipBtn)
    --UITools.AddSelfClickHandle(self, uiElemsBinder.addBtn, self.OnClickAddBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roleClick, self.OnClickRole)

    Event.AddSelfListener(self, NetEvt.bunnyGirlActivity, self.CheckTabRed)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
    Event.AddSelfListener(self, NetEvt.bunnyGirlTasks, self.OnBunnyGirlTasks)
    Event.AddSelfListener(self, NetEvt.bunnyGirlReceiveTasks, self.OnBunnyGirlReceiveTasks)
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

function M:OnBunnyGirlReceiveTasks()
    self.BartendingModel:bunnyGirlTasks(self.curTaskType)
end

function M:OnBunnyGirlTasks()
    ---@type TaskProgressData[]
    self.taskInfoData = self.BartendingModel:GetTaskDatas()
    self:RefershTaskList()
end

function M:OnTabChange(idx, pre_select_idx)
    self.curSelectTabType = idx
    if idx == 1 then
        self.curTaskType = TaskType.Normal
    elseif idx == 2 then
        self.curTaskType = TaskType.Special
    end
    self:CheckTabRed()
    self.BartendingModel:bunnyGirlTasks(self.curTaskType)
    --self:RefershTaskList()
end

function M:CheckTabRed()
    self.mainInfo = self.BartendingModel:GetMainInfo()
    self.uiElemsBinder.normalBtnRed:SetActive(self.mainInfo.redPointTask)
    self.uiElemsBinder.specialBtnRed:SetActive(self.mainInfo.redPointSpecialTask)
end

function M:RefershTaskList()
    if self.taskInfoData then
        local task_list_data = self:SortTask(self.taskInfoData)
        self.task_list_view:UpdateListData(task_list_data)
        self.task_list_view:ScrollTo(1)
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

function M:OnInitTaskItem(item_info)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.drawBtnText.text = i18NStr.activity_bunny_btn_005
    elemsBinder.goToBtnText.text = i18NStr.activity_bunny_btn_004
    UITools.AddSelfClickHandleSafe(self, elemsBinder.receiveBtn.gameObject, self.OnClickReceiveBtn, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.goToBtn.gameObject, self.OnClickGoToBtn, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.receivedBtn.gameObject, self.OnClickReceivedBtn, item_info)
end

function M:OnClickReceiveBtn(go,item_info)
    ---@type TaskProgressData
    local data = item_info.data
    self.BartendingModel:bunnyGirlReceiveTasks(self.curTaskType,data.award)
    CommonHelper.GameFlowLog("activity_furinkazan_tasks_receive")
end

function M:OnClickGoToBtn(go,item_info)
    ---@type ActivityModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.Bartending)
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
            UIHelper.HideView(UIViewDef.BartendingTask)
            UIHelper.HideView(UIViewDef.BartendingMain)
            self:Close()
            --self:CheckClosePanel(cfg_item.jumpReturnParam)
        else
            local param
            if cfg_item.jump_param ~= nil and cfg_item.jump_param ~= "" then
                param = tonumber(cfg_item.jump_param)
            end
            UIHelper.ShowView(UIViewDef[cfg_item.jump], param)
            self:OnClickClose()
            --self:CheckClosePanel(cfg_item.jumpReturnParam)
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
    local task_name
    if nil == i18NStr["ACTIVITY_ACTION_"..data.action] then
        task_name = "错误：找不到ACTIVITY_ACTION_"..data.action
    else
        task_name = string.format(i18NStr["ACTIVITY_ACTION_"..data.action],data.awardTimes)
    end
    elemsBinder.taskNameText.text = task_name
    elemsBinder.taskProcessText.text = string.format("%s/%s", data.times, data.awardTimes)
    local progress =  (data.times / data.awardTimes)
    if progress > 1 then
        progress = 1
    end
    local txt_color
    elemsBinder.progress.fillAmount = progress
    if data.status == EnumDefine.TaskStatus.Finish then
        elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BartendingTask","center_item_1_di")
        elemsBinder.progress.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BartendingTask","center_item_1_jindutiao")
        elemsBinder.receiveBtn.gameObject:SetActive(true)
        elemsBinder.goToBtn.gameObject:SetActive(false)
        elemsBinder.receivedBtn.gameObject:SetActive(false)
        txt_color = task_txt_colors[3]
    elseif data.status == EnumDefine.TaskStatus.Received then
        elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BartendingTask","center_item_4_di")
        elemsBinder.progress.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BartendingTask", "center_item_2_jindutiao2")
        elemsBinder.receivedBtn.gameObject:SetActive(true)
        elemsBinder.receiveBtn.gameObject:SetActive(false)
        elemsBinder.goToBtn.gameObject:SetActive(false)
        txt_color = task_txt_colors[2]
    else
        elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BartendingTask","center_item_2_di")
        elemsBinder.progress.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BartendingTask", "center_item_2_jindutiao1")
        elemsBinder.goToBtn.gameObject:SetActive(true)
        elemsBinder.receivedBtn.gameObject:SetActive(false)
        elemsBinder.receiveBtn.gameObject:SetActive(false)
        txt_color = task_txt_colors[1]
    end
    elemsBinder.progress:SetNativeSize()
    elemsBinder.taskProcessText.color = txt_color
    local data = data.award[1]
    if data.category == EnumDefine.Category.Title then
        elemsBinder.iconNum.text = ""
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.46, 0.46, 0.46)
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadTitle(data.itemId)
    else
        local cfg_item = Configuration.item_config[data.itemId]
        elemsBinder.iconNum.text = data.count
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.6, 0.6, 0.6)
        elemsBinder.icon.sprite = UIHelper.LoadItemIcon(cfg_item, data.count, self.uiResLoaderCmptCache)
    end
    elemsBinder.icon:SetNativeSize()
    UITools.RemoveSelfClickHandle(self, elemsBinder.icon.gameObject)
    UITools.AddSelfClickHandle(self, elemsBinder.icon.gameObject, self.OnClickAward, data)
end

function M:OnClickAward(go, data)
    local category = data.category
    if category == nil or category == EnumDefine.Category.Item then
        local postion = go.transform.position
        postion.y = postion.y - 0.09
        UIHelper.ShowView(UIViewDef.ItemTips, data, postion)
    elseif category == EnumDefine.Category.Title then
        UIHelper.ShowView(UIViewDef.TitleTipsPanel, data.itemId, go.transform.position)
    end
end

function M:RefreshCurrency()
    local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.BartendCoin)
    self.uiElemsBinder.currencyNum.text=FormatUtil.FormatAmout7(currNum)
end


function M:CheckPlayMsg()
    self:ShowMsgConent(8001,"sound_content_10034_8001")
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
    CommonHelper.GameFlowLog("activity_bunny_Elsie_click")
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
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.BartendCoin], pos)
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.BartendingRule)
end

function M:OnClickTipBtn()
    CommonHelper.GameFlowLog("activity_bunny_info_display")
    UIHelper.ShowView(UIViewDef.BartendingGuide)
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
    self.uiElemsBinder.refershText.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_exotic_tip_004)
    self.tab_comp:UpdateName({i18NStr.activity_bunny_btn_008,i18NStr.activity_bunny_btn_009})
end

return M