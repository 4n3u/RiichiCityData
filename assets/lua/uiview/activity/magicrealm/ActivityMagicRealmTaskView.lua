--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/5/30 11:48:01
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local TaskStatus = EnumDefine.TaskStatus
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)

local TriggerType = {
    Enter = 1,
    Recward = 2,
}

local bubble_msg = {
    [TriggerType.Enter] = "act_xmas2023_talk_001",
    [TriggerType.Recward] = "act_xmas2023_talk_002"
}

function M:ctor()
    
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.task_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.taskItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
    self.magicRealmModel = GameModules.ModelMgr:GetModel(EModelType.MagicRealmModel)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.activity_id = nil
    self.timerTable = nil
    self.count_down_timer = nil
end

function M:OnShow(activityId)
    self.activity_id = activityId
    self.timerTable = TimerTable.new()
    --请求任务数据
    self:ShowBubble(TriggerType.Enter)
    self:OnXmasV2DailyTaskInfo()
    self.magicRealmModel:xmasV2DailyTaskInfo(self.activity_id)
    SoundManager.PlayWithPathByRole(EResType.Audios_minigame,"7012",SoundType.RoleAct,20005)
    self:OnXmasV2Info()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.homeBtn,self.OnClickHome)
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipBtn,self.OnClickTip)
    Event.AddSelfListener(self, NetEvt.cmd_activity_task_finish, self.OnCMDActivityTaskFinish)
    Event.AddSelfListener(self, InternalEvt.xmasV2DailyTaskInfo, self.OnXmasV2DailyTaskInfo)
    Event.AddSelfListener(self, InternalEvt.xmasV2ReceiveTaskAward, self.OnXmasV2ReceiveTaskAward)
    Event.AddSelfListener(self, InternalEvt.xmasV2Info,self.OnXmasV2Info)

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopCountDownTimer()
end

--界面销毁
function M:OnDestroy()

end

function M:OnInitTaskItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.recBtn, self.OnClickTaskRec, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.jumpBtn, self.OnClickTaskJump, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.goodsBg.gameObject, self.OnClickGoods, item_info)
end

function M:OnUpdateTaskItem(item_info, data, data_idx)
    local task_data = data
    local elemsBinder = item_info.elemsBinder
    local task_status = task_data.status
    elemsBinder.recBtn:SetActive(task_status == TaskStatus.Finish)
    elemsBinder.doneTxt.gameObject:SetActive(task_status == TaskStatus.Received)
    elemsBinder.mask:SetActive(task_status == TaskStatus.Received)
    elemsBinder.jumpBtn:SetActive(task_status == TaskStatus.Todo and task_data.action ~= 2013)
    elemsBinder.bg:SetActive(task_status ~= TaskStatus.Finish)
    elemsBinder.bg2:SetActive(task_status == TaskStatus.Finish)
    local sprite_name = task_status == TaskStatus.Finish and "center_item1_daojudi" or "center_item2_daojudi"
    local color_format = task_status == TaskStatus.Finish and "<color=#8B644C>(%s/%s)</color>" or "<color=#99CAE9>(%s/%s)</color>"
    local color_title = task_status == TaskStatus.Finish and "<color=#8B644C>%s</color>" or "<color=#FFFFFF>%s</color>"
    local format_content = i18NStr["ACTIVITY_ACTION_"..task_data.action]
    if format_content then
        local fm = string.format(color_title,format_content)
        elemsBinder.taskName.text = string.format(fm,task_data.awardTimes)
    end
    elemsBinder.progressVal.text = string.format(color_format,task_data.times,task_data.awardTimes)
    elemsBinder.goodsBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityMagicRealmTask",sprite_name)
    elemsBinder.recTxt.text = i18NStr.SUMMER_REC_NOW
    elemsBinder.jumpTxt.text = i18NStr.TASK_JUMP_TO
    elemsBinder.doneTxt.text = i18NStr.ACT_SAKURA_CLAIMED
    local pce = math.min(task_data.times/task_data.awardTimes,1)
    elemsBinder.progressRtf.sizeDelta = cache_vec3:Set(pce * 399,11,0)
    elemsBinder.progress1:SetActive(task_status ~= TaskStatus.Finish)
    elemsBinder.progress2:SetActive(task_status == TaskStatus.Finish)
    elemsBinder.mask:SetActive(task_status == TaskStatus.Received)
    --奖励设置
    local awards = task_data.award
    local award = awards[1]
    local itemId = award.itemId
    local item_cfg = Configuration.item_config[itemId]
    elemsBinder.num.text = "x"..award.count
    if item_cfg then
        local item_type =item_cfg.type
        if item_type == EnumDefine.ItemType.Tablecloth or item_type == EnumDefine.ItemType.SpecialEffect or item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg  then
            elemsBinder.avatar:SetActive(false)
            elemsBinder.icon.gameObject:SetActive(true)
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            elemsBinder.icon:SetNativeSize()
        elseif item_type == EnumDefine.ItemType.AvatarFrame then
            --头像框
            elemsBinder.avatar:SetActive(true)
            elemsBinder.icon.gameObject:SetActive(false)
            CommonHelper.SetAvatarFrame(itemId,elemsBinder.avatar.transform)
        else
            elemsBinder.avatar:SetActive(false)
            elemsBinder.icon.gameObject:SetActive(true)
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            elemsBinder.icon:SetNativeSize()
        end
    end
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickHome()
    self.magicRealmModel:ComeHome()
end

function M:OnClickTip()
    UIHelper.ShowView(UIViewDef.ActivityMagicRealmTip,2)
end

function M:ShowBubble(trigger_type)
    self:StopCountDownTimer()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.bubble:SetActive(true)
    local content = i18NStr[bubble_msg[trigger_type]]
    uiElemsBinder.bubbleContent.text = content
    self.count_down_timer = self.timerTable:Append(function()
        uiElemsBinder.bubble:SetActive(false)
    end,5,1)
end

function M:OnClickTaskRec(go,item_info)
    local data = item_info.data
    if data == nil then
        return 
    end
    self.magicRealmModel:xmasV2ReceiveTaskAward(self.activity_id,data.id,0)
end

function M:OnClickTaskJump(go,item_info)
    local data = item_info.data
    if data == nil then
        return 
    end
    local is_end = self.magicRealmModel:GetIsExTime()
    if is_end then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    local task_data = item_info.data
    local action = task_data.action
    if action == 2053 then
        UIHelper.ShowView(UIViewDef.MiniGameSimulatedEnter,self.activity_id)
    else
        CommonHelper.ActivityTaskJump(action)
    end
end

function M:StopCountDownTimer()
    if self.count_down_timer then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end
end

function M:SortTask(task_list_data)

    table.sort(task_list_data,function(a,b)
        local progress_a = a
        local progress_b = b
        if progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Finish then

            if a.action == b.action then
                return a.times < b.times
            else
                return a.action < b.action
            end
        elseif progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Todo then
            return true
        elseif progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Received then
            return true
        elseif progress_a.status == TaskStatus.Todo and  progress_b.status == TaskStatus.Finish then
            return false
        elseif progress_a.status ==  TaskStatus.Todo and progress_b.status == TaskStatus.Todo then           
            if a.action == b.action then
                return a.times < b.times
            else
                return a.action < b.action
            end
        elseif progress_a.status ==  TaskStatus.Todo and progress_b.status == TaskStatus.Received then
            return true
        elseif progress_a.status ==  TaskStatus.Received and progress_b.status == TaskStatus.Finish then
            return false
        elseif progress_a.status ==  TaskStatus.Received and  progress_b.status == TaskStatus.Todo then
            return false
        elseif progress_a.status ==  TaskStatus.Received and progress_b.status == TaskStatus.Received then
            if a.action == b.action then
                return a.times < b.times
            else
                return a.action < b.action
            end
        end
    end)
    return task_list_data
end

function M:OnClickGoods(go, item_info,idx)
    local data = item_info.data
    local id = data.award[1].itemId
    local num = data.award[1].count
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
end

function M:OnCMDActivityTaskFinish()
    self.magicRealmModel:xmasV2DailyTaskInfo(self.activity_id)
end

function M:OnXmasV2DailyTaskInfo(data,req_data)
    local task_list_data = self.magicRealmModel:GetTaskListData()
    if task_list_data == nil then
        return
    end
    local sort_list_data = self:SortTask(task_list_data)
    self.task_list_view:UpdateListData(sort_list_data)    
end

function M:OnXmasV2ReceiveTaskAward(data,req_data,rewards)
    if rewards then
        CommonHelper.ShowReward(rewards)
    end
    local task_list_data = self.magicRealmModel:GetTaskListData()
    if task_list_data == nil then
        return
    end
    local sort_task_data = self:SortTask(task_list_data)
    self.task_list_view:ReloadDatas(sort_task_data)
    self:ShowBubble(TriggerType.Recward)
    self.magicRealmModel:xmasV2Info(self.activity_id)
end

function M:OnXmasV2Info(data,req_data)
    local main_page_data = self.magicRealmModel:GetMainPageData()
    if main_page_data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.currencyNum.text = main_page_data.magicCoupon
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.timeDesc.text = DateUtil.TransLocalTimeByStr(i18NStr.act_xmas2023_tip_003)
end

return M
