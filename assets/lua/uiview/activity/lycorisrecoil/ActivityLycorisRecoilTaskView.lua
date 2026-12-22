--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/8/1 10:28:38
    Comment:    
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)
local TaskStatus = EnumDefine.TaskStatus

local Lv2SpriteName = {
    [1] = "center_detection_level_detection_c",
    [2] = "center_detection_level_detection_b",
    [3] = "center_detection_level_detection_a",
    [4] = "center_detection_level_detection_s"
}
function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.lycorisRecoilModel = GameModules.ModelMgr:GetModel(EModelType.LycorisRecoilModel)
    self.task_list_view = SimpleListView.new(uiElemsBinder.taskContent, uiElemsBinder.item, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
    self.activity_id = nil
    self.timerTable = nil
    self.count_down_timer = nil
    self.is_can_rec = false
    self.play_aim = true
end

function M:OnShow(activity_data)
    if activity_data == nil then
       self:Close()
       return
    end
    self.timerTable = TimerTable.new()
    self.activity_id = activity_data.activityId
    self.lycorisRecoilModel:tenHouLevelInfo(self.activity_id)
    self:OnTenHouLevelInfo()
    -- self:ShowWelcomeBubble()
end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.homeBtn, self.OnClickHome)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTip)

    ---------------------NET_EVENT---------------------
    Event.AddSelfListener(self, InternalEvt.tenHouLevelInfo, self.OnTenHouLevelInfo)    
    Event.AddSelfListener(self, InternalEvt.tenHouReceiveTaskAward, self.OnTenHouReceiveTaskAward)    
    Event.AddSelfListener(self, NetEvt.cmd_activity_task_finish, self.OnCmdActivityTaskFinish)    
    Event.AddSelfListener(self, InternalEvt.tenHouInfo, self.OnTenHouInfo)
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

    if self.is_can_rec and self.lycorisRecoilModel:GetIsActEnd() == false then
        self.lycorisRecoilModel:tenHouInfo(self.activity_id)
    end
end

--界面销毁
function M:OnDestroy()
  
end

function M:StopCountDownTimer()
    if self.count_down_timer then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end
end

function M:ShowWelcomeBubble()
    
    local uiElemsBinder = self.uiElemsBinder
    self:StopCountDownTimer()
    uiElemsBinder.sayContent.text = "目标,完成了吗？"
    uiElemsBinder.dialog:SetActive(true)
    self.count_down_timer = self.timerTable:Append(function()
        uiElemsBinder.sayContent.text = ""
        uiElemsBinder.dialog:SetActive(false)
    end,5,1)
end


-------------------------------------------------------

function M:OnClickClose()
    self:Close()
end

function M:OnClickTip()
    UIHelper.ShowView(UIViewDef.ActivityLycorisRecoilTip,i18NStr.act_lycoris_help_001)
end

function M:OnClickHome()
    if UIHelper.IsViewShow(UIViewDef.ActivityLycorisRecoilMain) then
       UIHelper.HideView(UIViewDef.ActivityLycorisRecoilMain)
    end
    self:Close()
end
-------------------------------------------------------
---
function M:SortTask(task_list_data)

    table.sort(task_list_data,function(a,b)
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
    return task_list_data
end

function M:OnInitTaskItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.jumpBtn, self.OnClickTaskJump, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.recBtn, self.OnClickTaskRec, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.frame, self.OnClickGoodsItem, item_info)
end

function M:OnUpdateTaskItem(item_info, data, data_idx)
    
    local elemsBinder = item_info.elemsBinder
    local task_data = data.progress
    local task_status = task_data.status

    if self.play_aim then
        elemsBinder.root:SetActive(true)
        elemsBinder.itemAnim:Update(-data_idx * 0.1)
        if data_idx >= self.task_list_view.dataCount then
            self.play_aim = false
        end
    else
        elemsBinder.root:SetActive(true)
    end
    if data.level <= 0 or task_status == EnumDefine.TaskStatus.Received then
        elemsBinder.have:SetActive(false)
        elemsBinder.done:SetActive(true)
    else
        elemsBinder.have:SetActive(true)
        elemsBinder.done:SetActive(false)
        if i18NStr["ACTIVITY_ACTION_"..task_data.action] then
            local progress = string.format(" (<color=#00c0ff>%s</color>/%s)", math.min(task_data.times,task_data.awardTimes),task_data.awardTimes)
            local task_name = string.format(i18NStr["ACTIVITY_ACTION_"..task_data.action], task_data.awardTimes)
            elemsBinder.name.text = task_name..progress
        else
            elemsBinder.name.text = "activity_action_"..task_data.action
        end
        elemsBinder.scanline_FX_A:SetActive(data.level == 1)
        elemsBinder.scanline_FX_B:SetActive(data.level == 2)
        elemsBinder.scanline_FX_C:SetActive(data.level == 3)
        elemsBinder.scanline_FX_S:SetActive(data.level == 4)
        elemsBinder.levelIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityLycorisRecoilTask",Lv2SpriteName[data.level])
        elemsBinder.jumpBtn:SetActive(task_status == TaskStatus.Todo)
        elemsBinder.recBtn:SetActive(task_status == TaskStatus.Finish)
        local awards = task_data.award
        --奖励
        if awards and #awards > 0 then
            local award = awards[1]
            local itemId = award.itemId
            local item_cfg = Configuration.item_config[itemId]
            if item_cfg then
                elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                elemsBinder.numTxt.text = award.count
            end
        end
    end
end

function M:OnClickTaskJump(go,item_info)

    local is_end = self.lycorisRecoilModel:GetIsExTime()
    if is_end then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return 
    end
    local data = item_info.data
    if data == nil then
        return
    end
    local task_data = data.progress
    local action = task_data.action
    CommonHelper.ActivityTaskJump(action)
end

function M:OnClickTaskRec(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    local task_data = data.progress
    self.lycorisRecoilModel:tenHouReceiveTaskAward(self.activity_id,task_data.id,1)
end

function M:OnClickGoodsItem(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    data = data.progress
    local id = data.award[1].itemId
    local num = 1
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
end

function M:OnTenHouLevelInfo(data,req_data)
    local task_data = self.lycorisRecoilModel:GetTaskData()
    if task_data == nil then
        return 
    end
    if task_data.progressList then
        self.task_list_view:UpdateListData(task_data.progressList)
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.startNum.text = task_data.finishCnt
    uiElemsBinder.endNum.text = "/"..task_data.upNeedFinishCnt
    --当前的侦查等级
    self:OnTenHouInfo()
end

function M:OnTenHouInfo(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    local main_page_data = self.lycorisRecoilModel:GetMainPageData()
    if main_page_data == nil then
        return 
    end
    if main_page_data.level >= 4 then
        uiElemsBinder.doneTxt.text = i18NStr.act_lycoris_tip_003
        uiElemsBinder.infoContent.text = ""
    else
        uiElemsBinder.doneTxt.text = i18NStr.act_lycoris_tip_002
        uiElemsBinder.infoContent.text = i18NStr.act_lycoris_tip_007
    end
    for idx,go in pairs(uiElemsBinder.icons or {}) do
        uiElemsBinder.icons[idx]:SetActive(idx == main_page_data.level)
    end
end

function M:OnTenHouReceiveTaskAward(data,req_data,rewards)
    if rewards and #rewards > 0 then
        CommonHelper.ShowReward(rewards)
    end
    self.is_can_rec = true
    self:OnTenHouLevelInfo()
end

function M:OnCmdActivityTaskFinish()
    self.lycorisRecoilModel:tenHouLevelInfo(self.activity_id)
    self.lycorisRecoilModel:tenHouInfo(self.activity_id)
end

-------------------------------------------------------

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.name.text = i18NStr.act_lycoris_btn_grade
    uiElemsBinder.nextTxt.text = "Next"
    local task_ele = CommonHelper.GetUIElemBinder(uiElemsBinder.item)
    task_ele.doneTxt.text = i18NStr.act_lycoris_tip_009
    task_ele.jumpTxt.text = i18NStr.act_lycoris_btn_005
    task_ele.recTxt.text = i18NStr.act_lycoris_btn_007
    task_ele.title.text = i18NStr.act_lycoris_tip_008
end

return M
