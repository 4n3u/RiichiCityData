--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/08/06 18:20:11
    Comment: 
]]
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local UIViewBase   = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local TimerTable   = require "Common/TimerTable"
local M            = class(UIViewBase)
local TaskStatus   = EnumDefine.TaskStatus
local BubbleTime   = 5

local BubbleCfgList = {
    [1] = {

        enter = {key = "sound_content_10069_7001",sound = "7001"},
        click = {
           {key = "sound_content_10069_8003",sound = "8003"},
           {key = "sound_content_10069_8004",sound = "8004"},
           {key = "sound_content_10069_8006",sound = "8006"},
        },
        showTime  = 5,
        role_id   = 10069,
        skin_id   = 0,
        model     = 0
    },
    [2] = {

        enter = {key = "sound_content_10070_7001",sound = "7001"},
        click = {
           {key = "sound_content_10070_8006",sound = "8006"},
           {key = "sound_content_10070_8003",sound = "8003"},
           {key = "sound_content_10070_8005",sound = "8005"},
        },
        showTime  = 5,
        role_id   = 10070,
        skin_id   = 0,
        model     = 0
    }, 
}

local BubbleCfg = nil

local TriggerType = {
    Enter = 0,
    Click = 1
}


function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.prefabLoader         = PrefabLoader.new()
    self.kdModel              = GameModules.ModelMgr:GetModel(EModelType.KDModel)
    self.activityModel        = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.bagpackModel         = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.timerTable           = nil
    self.bubbleTimer          = nil
    self.activity_id          = nil
    self.is_rec               = false
    self.role_idx             = 0
    self.task_list            = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.item1, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
    local idx = math.random(1,100)
    if idx <= 50 then
        BubbleCfg = BubbleCfgList[1]
        self.role_idx = 1
    else
        self.role_idx = 2
        BubbleCfg = BubbleCfgList[2]
    end
end

function M:OnShow(activity_id)
    local uiElemsBinder = self.uiElemsBinder
    self.activity_id = activity_id
    self.timerTable = TimerTable.new()
    self:OnKdzyTaskInfo()
    self.kdModel:kdzyTaskInfo(self.activity_id)
    self:ShowBubble(TriggerType.Enter)
    self:ShowSpine()
    self:OnCurrencyChange()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipBtn,self.OnClickTip)
    -- UITools.AddSelfClickHandle(self,uiElemsBinder.currencyTipBtn,self.OnClickCurrencyTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.currencyBtn,self.OnClickCurrency)
    UITools.AddSelfClickHandle(self,uiElemsBinder.roleClick,self.OnClickRole)
    uiElemsBinder.infoMaskEv.onPointEvent = function()
        uiElemsBinder.infoMask:SetActive(false)
    end
    Event.AddSelfListener(self, NetEvt.kdzyTaskInfo, self.OnKdzyTaskInfo)
    Event.AddSelfListener(self, NetEvt.kdzyReceiveTask, self.OnKdzyReceiveTask)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCurrencyChange)
    Event.AddSelfListener(self, NetEvt.cmd_activity_task_finish, self.OnCMDActivityTaskFinish)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.is_rec then
        self.kdModel:kdzyActivityInfo(self.activity_id)
    end
end

--界面销毁
function M:OnDestroy()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopBubbleTimer()
end

function M:StopBubbleTimer()
    if self.bubbleTimer then
        self.bubbleTimer:Stop()
        self.bubbleTimer = nil
    end
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickTip()
    UIHelper.ShowView(UIViewDef.MemoryMahjongRule)
end

function M:OnClickCurrencyTip()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.infoMask:SetActive(true)
end

function M:OnClickCurrency(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.KDActCoin], pos)
end

function M:OnClickRole()
    self:ShowBubble(TriggerType.Click)
end

function M:OnInitTaskItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.getBtn, self.OnClickTaskReceive, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.goBtn, self.OnClickTaskJump, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.icon.gameObject, self.OnClickGoods, item_info)
end

function M:OnUpdateTaskItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local award = data.award[1]
    elemsBinder.iconNum.text = award.count
    elemsBinder.processText.text = string.format("%s/%s",data.times,data.awardTimes)
    local key = nil
    if key == nil then
         key = "ACTIVITY_ACTION_"..data.action
    end
    local task_name = i18NStr[key] 
    if task_name == "" or task_name == nil then
        task_name = "ACTIVITY_ACTION_"..data.action
    else
        task_name = string.format(task_name,tostring(data.awardTimes))
    end
    elemsBinder.fillIlmg.fillAmount = data.times/data.awardTimes
    elemsBinder.taskNameText.text = task_name
    elemsBinder.mask:SetActive(data.status == TaskStatus.Received)
    elemsBinder.getBtn:SetActive(data.status == TaskStatus.Finish)
    if data.action == 2097 then
        elemsBinder.goBtn:SetActive(false)
    else
        elemsBinder.goBtn:SetActive(data.status == TaskStatus.Todo)
    end
end

--点击奖励物品
function M:OnClickGoods(go,item_info)
    local award = item_info.data.award[1]
    local id = award.itemId
    local num = award.count
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
end

function M:OnClickTaskReceive(go, item_info)
    self.kdModel:kdzyReceiveTask(self.activity_id, item_info.data.id)
end

function M:OnClickTaskJump(go,item_info)
    local data = item_info.data
    local activity_data =  self.activityModel:GetActivityData(EnumDefine.ActivityType.MemoryMahjong)
    local serverTime = CommonHelper.GetCurrSrvTime()
    if not activity_data or serverTime >= activity_data.endTime then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    local actionId = data.action
    if actionId == 2097 then
        return
    end

    if actionId == 2098 then
        local view = UIHelper.FindView(UIViewDef.KdActMain)
        view:OnClickGame()
        return
    end
    CommonHelper.ActivityTaskJump(actionId)
end


function M:SortTask(task)

    table.sort(task,function(a,b)
        local progress_a = a
        local progress_b = b

        if progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Finish then
            return a.id < b.id
        elseif progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Todo then
            return true
        elseif progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Received then
            return true
        elseif progress_a.status == TaskStatus.Todo and  progress_b.status == TaskStatus.Finish then
            return false
        elseif progress_a.status ==  TaskStatus.Todo and progress_b.status == TaskStatus.Todo then
            return a.id < b.id
        elseif progress_a.status ==  TaskStatus.Todo and progress_b.status == TaskStatus.Received then
            return true
        elseif progress_a.status ==  TaskStatus.Received and progress_b.status == TaskStatus.Finish then
            return false
        elseif progress_a.status ==  TaskStatus.Received and  progress_b.status == TaskStatus.Todo then
            return false
        elseif progress_a.status ==  TaskStatus.Received and progress_b.status == TaskStatus.Received then
            return a.id < b.id
        end
    end)
    return task
end


function M:OnKdzyTaskInfo(data,req_data)
    local task_data = self.kdModel:GetTaskData()
    if task_data == nil then
        return
    end
    task_data = self:SortTask(task_data)
    self.task_list:UpdateListData(task_data)
end

function M:OnKdzyReceiveTask(data, req_data)
    --展示
    self.is_rec = true
    local tasks = self.kdModel:GetTaskData()
    if tasks == nil then
        return
    end
    local awards = {}
    for _, award_data in ipairs(data) do
        awards[_] = {itemID = award_data.itemId, num = award_data.count, category = award_data.category}
    end
    CommonHelper.ShowReward(awards)
    self.kdModel:kdzyTaskInfo(self.activity_id)
end

function M:OnCurrencyChange()
    local uiElemsBinder = self.uiElemsBinder
    local cnt = self.bagpackModel:GetItemNum(EnumDefine.ItemID.KDActCoin)
    uiElemsBinder.currencyNum.text = FormatUtil.FormatThreeNum(cnt)
     
end

function M:OnCMDActivityTaskFinish()
    self.is_rec = true
    self.kdModel:kdzyTaskInfo(self.activity_id)
end

function M:ShowBubble(trigger_type)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.msgBg:SetActive(true)
    local show_msg = BubbleCfg.enter.key
    local sound_name = BubbleCfg.enter.sound
    if trigger_type == TriggerType.Click then
        --点击
        local rdx = math.random(1,#BubbleCfg.click)
        show_msg = BubbleCfg.click[rdx].key
        sound_name = BubbleCfg.click[rdx].sound
    end
    uiElemsBinder.msgContent.text = i18NStr[show_msg]
    self:StopBubbleTimer()
    SoundManager.StopAudioByType(SoundType.Voice)
    local len = SoundManager.PlayWithRole(BubbleCfg.role_id,BubbleCfg.skin_id,BubbleCfg.model,sound_name,SoundType.Voice)
    self.bubbleTimer = self.timerTable:Append(function ()
        uiElemsBinder.msgBg:SetActive(false)
    end,len or BubbleCfg.showTime,1)
end

function M:ShowSpine()
    local uiElemsBinder = self.uiElemsBinder
    if self.role_idx == 1 then
        uiElemsBinder.spine2:SetActive(false)
        uiElemsBinder.spine1:SetActive(true)
    else
        uiElemsBinder.spine2:SetActive(true)
        uiElemsBinder.spine1:SetActive(false)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.refreshTime.text = DateUtil.TransLocalTimeByStr(i18NStr.act_kakegurui_event_task_text_refresh)
    local msg1 = i18NStr.act_kakegurui_event_rule_text_1 or ""
    local msg2 = i18NStr.act_kakegurui_event_rule_text_12 or ""
    uiElemsBinder.infoContent.text = msg1..msg2
end

return M
