--KJ 麻雀破戒录-任务
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local TimerTable   = require "Common/TimerTable"
local TaskStatus   = EnumDefine.TaskStatus
local M          = class(UIViewBase)

local bubble_role_id = 20014
local enterBubbleCfg = {key = "sound_content_20014_5003",sound = "5003"}

local getRewardBubbleCfg = {key = "sound_content_20014_8004",sound = "8004"}

local clickBubbleCfg_List = {
    [1] = {key = "sound_content_20014_5007",sound = "5007"},
    [2] = {key = "sound_content_20014_8006",sound = "8006"},
}

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.task_list = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.item, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
    self.kjModel = GameModules.ModelMgr:GetModel(EModelType.KJModel)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
end

function M:OnShow(activity_id)
    self.activity_id = activity_id
    self.timerTable = TimerTable.new()
    self.kjModel:Request_KJTaskInfo(activity_id)

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.text_time.text = DateUtil.TransLocalTimeByStr(i18NStr.act_kj_event_task_text_refresh)

    self:ShowChatBubble(enterBubbleCfg)
    self:OnCurrencyChange()
end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.currencyBtn,self.OnClickCurrency)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.homeBtn, self.OnClickHome)
    UITools.AddSelfClickHandle(self,uiElemsBinder.role_btn, self.OnClickRole)

    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCurrencyChange)
    Event.AddSelfListener(self, NetEvt.kjTaskInfo, self.OnTaskInfoReply)
    Event.AddSelfListener(self, NetEvt.kjReceiveTask, self.OnGetTaskRewardReply)

    Event.AddSelfListener(self, InternalEvt.on_view_close, self.OnViewClose)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.is_gotReward then
        self.kjModel:Request_KJActivityInfo(self.activity_id)
    end
    self.is_gotReward = false
    self:ClearTimerTable()
    self:StopBubbleTimer()
end

function M:OnDestroy()
    self:ClearTimerTable()
    self:StopBubbleTimer()
end

function M:ClearTimerTable()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:StopBubbleTimer()
    if self.bubbleTimer then
        self.bubbleTimer:Stop()
        self.bubbleTimer = nil
    end
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

function M:OnClickClose()
    CommonHelper.GameFlowLog("activity_kj_task_btn_back_click")
    self:Close()
end

function M:OnCurrencyChange()
    local uiElemsBinder = self.uiElemsBinder
    local cnt = self.bagpackModel:GetItemNum(EnumDefine.ItemID.KJActCoin)
    uiElemsBinder.text_number.text = FormatUtil.FormatThreeNum(cnt)
end

function M:OnClickCurrency(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.KJActCoin], pos)
end

function M:OnClickHome()
    CommonHelper.GameFlowLog("activity_kj_task_btn_home_click")
    self:Close()
    local view = UIHelper.FindView(UIViewDef.KJActMain)
    if view then
        view:Close()
    end
end

function M:OnClickRole()
    CommonHelper.GameFlowLog("activity_kj_task_role_click")
    local index = math.random(1, #clickBubbleCfg_List)
    self:ShowChatBubble(clickBubbleCfg_List[index])
end

function M:OnTaskInfoReply(data)
    if not data then
        return
    end
    local task_data = self:SortTask(data)
    self.task_list:UpdateListData(task_data)
end

function M:OnGetTaskRewardReply(data)
    self.is_gotReward = true
    if data == nil then
        return
    end
    local awards = {}
    for _, award_data in ipairs(data) do
        awards[_] = {itemID = award_data.itemId, num = award_data.count, category = award_data.category}
    end
    CommonHelper.ShowReward(awards)
    self.kjModel:Request_KJTaskInfo(self.activity_id)
end

function M:OnViewClose(viewName,fullScreen)
    if viewName == "KJGameEnterView"  then
         self.kjModel:Request_KJTaskInfo(self.activity_id)
    end
end

function M:ShowChatBubble(BubbleCfg)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.chat:SetActive(true)

    local show_msg = BubbleCfg.key
    local sound_name = BubbleCfg.sound

    uiElemsBinder.text_chat.text = i18NStr[show_msg]
    self:StopBubbleTimer()
    SoundManager.StopAudioByType(SoundType.Voice)
    local len = SoundManager.PlayWithRole(bubble_role_id, 0, 0, sound_name, SoundType.Voice)
    self.bubbleTimer = self.timerTable:Append(function ()
        uiElemsBinder.chat:SetActive(false)
    end, len or 5, 1)
end

------------------任务列表-------------------------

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

function M:OnInitTaskItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.btn_go, self.OnClickTaskGo, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.btn_reward, self.OnClickTaskReward, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.iconBtn.gameObject, self.OnClickGoods, item_info)
end

function M:OnUpdateTaskItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    --任务名称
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
    elemsBinder.text_task.text = task_name
    --进度
    elemsBinder.fill.fillAmount = data.times / data.awardTimes
    elemsBinder.text_tasknumber.text = data.times.."/"..data.awardTimes
    --奖励数量
    local award = data.award[1]
    elemsBinder.text_number.text = award.count

    elemsBinder.bg_normal:SetActive(data.status == TaskStatus.Todo)
    elemsBinder.bg_reward:SetActive(data.status == TaskStatus.Finish)
    elemsBinder.bg_completed:SetActive(data.status == TaskStatus.Received)

    elemsBinder.image_claim_textframe:SetActive(data.status == TaskStatus.Todo or data.status == TaskStatus.Finish)
    if data.status == TaskStatus.Todo then
        elemsBinder.text_claim.text = i18NStr.act_kj_event_task_btn_go
    elseif data.status == TaskStatus.Finish then
        elemsBinder.text_claim.text = i18NStr.act_kj_event_task_btn_claim
    end
    
end

--点击奖励
function M:OnClickGoods(go,item_info)
    CommonHelper.GameFlowLog("activity_kj_task_btn_item_click", item_info.data.id)
    local award = item_info.data.award[1]
    local id = award.itemId
    local num = award.count
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
end

--点击领取奖励
function M:OnClickTaskReward(go, item_info)
    CommonHelper.GameFlowLog("activity_kj_task_btn_item_claim", item_info.data.id)
    self.kjModel:Request_KJReward(self.activity_id, item_info.data.id)
    self:ShowChatBubble(getRewardBubbleCfg)
end

--跳转
function M:OnClickTaskGo(go, item_info)
    local data = item_info.data
    local activity_data =  self.activityModel:GetActivityData(EnumDefine.ActivityType.KJ)
    local serverTime = CommonHelper.GetCurrSrvTime()
    if not activity_data or serverTime >= activity_data.endTime then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    local actionId = data.action
    if actionId == 2094 or actionId == 2103 then
        local view = UIHelper.FindView(UIViewDef.KJActMain)
        view:OnClickGame()
        return
    end

    CommonHelper.ActivityTaskJump(actionId)
end

------------------任务列表 End-------------------------


return M