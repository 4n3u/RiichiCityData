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
local get_time_desc = function(timestamp)
    return os.date("%Y/%m/%d  %H:%M", timestamp)
end
local bubble_imgs = {
    [10002] = {src = "summer_bubble_tip2",format = "<color=#6299f3>%s</color>"},
    [10001] = {src = "summer_bubble_tip1",format = "<color=#ff6b87>%s</color>"},
    [10007] = {src = "summer_bubble_tip3",format = "<color=#ff6b87>%s</color>"},
    [10008] = {src = "summer_bubble_tip4",format = "<color=#e6a453>%s</color>"}
}
 
function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.task_list = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.taskItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
    self.summerLiveModel = GameModules.ModelMgr:GetModel(EModelType.SummerLiveModel)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.roleGo = nil
    self.showTimer = nil
end

function M:OnShow()

    self.activity_data = self.ParentView:GetActivityData()
    self.prefabLoader = self.ParentView:GetPrefabLoader()
    self.timerTable = TimerTable.new()
    --请求任务数据
    self:RefreshShow()
end

function M:RefreshShow()

    local uiElemsBinder = self.uiElemsBinder
    local cur_live_role_id = self.ParentView:GetShowRoleId()
    local role_prfab = self.prefabLoader:Load(EResType.Spine, cur_live_role_id)
    if self.roleGo ~= nil then
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
    end
    self.roleGo = FunctionUtil.newObject(role_prfab, uiElemsBinder.roleRtf.transform)
    self.summerLiveModel:liveTaskProgress(self.activity_data.activityId)
    self:RefreshLiveEndTime()
    self:ShowTaskWelcome()
    if self.task_list and self.task_list.list_data and #self.task_list.list_data > 1 then
        self.task_list:ScrollTo(1)
    end 
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipBtn,self.OnClickTip)
    ---
    Event.AddSelfListener(self, InternalEvt.liveGameAward, self.liveGameAward)
    Event.AddSelfListener(self, InternalEvt.liveTaskProgress, self.liveTaskProgress)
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
end

--界面销毁
function M:OnDestroy()

end

function M:ShowTaskWelcome()

    if self.showTimer ~= nil then
        self.showTimer:Stop()
        self.showTimer = nil
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.taskWelcomeContent.text = i18NStr.STAR_TASK_WELCOME
    uiElemsBinder.taskDescTip:SetActive(true)
    self.showTimer = self.timerTable:Append(function()
        uiElemsBinder.taskDescTip:SetActive(false)
    end,4,1)
end

function M:OnInitTaskItem(item_info)

    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.receiveBtn, self.OnClickTaskReceive, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.jumpBtn, self.OnClickTaskJump, item_info)
    for idx,item in pairs(elemsBinder.rewards or {}) do
        UITools.AddSelfClickHandle(self, item, self.OnClickGoods, item_info,idx)
    end
end

function M:OnUpdateTaskItem(item_info, data, data_idx)

    local task_data = data
    local elemsBinder = item_info.elemsBinder

    elemsBinder.received:SetActive(false)
    elemsBinder.receiveBtn:SetActive(false)
    elemsBinder.jumpBtn:SetActive(false)

    local color_format = task_data.status == TaskStatus.Finish and "<color=#d28b2f>%s</color>" or  "%s" 
    elemsBinder.taskName.text = string.format(color_format,string.format(i18NStr["ACTIVITY_ACTION_"..task_data.action] or "",data.awardTimes)) 
    elemsBinder.progressTxt.text = string.format("%s/%s", data.times,data.awardTimes)
    if task_data.status == TaskStatus.Finish then
        elemsBinder.receiveBtn:SetActive(true)
        elemsBinder.bgRight:SetActive(true)
    elseif task_data.status == TaskStatus.Received then
        elemsBinder.received:SetActive(true)
    elseif task_data.status == TaskStatus.Todo then
        if task_data.action ~= 2000 then
            elemsBinder.jumpBtn:SetActive(true)
        end
    end
    elemsBinder.btnMask:SetActive(task_data.status == TaskStatus.Received)
    elemsBinder.bgRight:SetActive(task_data.status == TaskStatus.Finish)
    elemsBinder.bgLeft:SetActive(task_data.status ~= TaskStatus.Finish) 
    local src =  task_data.status == TaskStatus.Finish and "activity_starlivesummer_frame_mission_done" or "activity_starlivesummer_frame_mission_01_normal"
    elemsBinder.progressBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivitySLTask", src)


    local awards = task_data.award
    for idx,item in pairs(elemsBinder.rewards) do

        if idx > #awards then
            item:SetActive(false)
        else
            item:SetActive(true)
            local ele = CommonHelper.GetUIElemBinder(item)
            local award = awards[idx]
            local itemId = award.itemId
            local item_cfg = Configuration.item_config[itemId]
            ele.done:SetActive(task_data.status == TaskStatus.Received)
            if item_cfg then
                ele.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg.frame)
                ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                ele.lockRoot.gameObject:SetActive(false)
                ele.use.gameObject:SetActive(false)
                ele.numTxt.text = award.count
                ele.icon:SetNativeSize()
                ele.avatarFrame:SetActive(false)
                ele.icon.gameObject:SetActive(true)
           
            
                local item_type = item_cfg.type
                if item_type == EnumDefine.ItemType.Tablecloth then
                    ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
                elseif item_type == EnumDefine.ItemType.SpecialEffect then
                    ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
                elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
                    ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
                elseif item_type == EnumDefine.ItemType.AvatarFrame then
                    --头像框
                    ele.avatarFrame:SetActive(true)
                    ele.icon.gameObject:SetActive(false)
                    CommonHelper.SetAvatarFrame(itemId,ele.avatarFrame.transform)
                else
                    ele.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
                end
            end
        end
    end
end

function M:OnClickClose()
   if self.showTimer ~= nil then
        self.showTimer:Stop()
        self.showTimer = nil
    end
    self.uiElemsBinder.taskDescTip:SetActive(false)
    self.ViewGo:SetActive(false)
    self.ParentView:ShowMainContent()
end

function M:OnClickTip()
    UIHelper.ShowView(UIViewDef.ActivitySummerTip,i18NStr.STAR_ACT_RULE_TASK)
end

function M:OnClickTaskReceive(go, item_info)
    --领取奖励
    local activity_id = self.activity_data.activityId
    local index = item_info.data.netIdx
    self.summerLiveModel:liveGameAward(activity_id,index)
end

function M:OnClickTaskJump(go, item_info)
    --活动是否结束
    local is_end = self.ParentView:IsExchangeTime()
    if is_end then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
    else
        local data = item_info.data
        local task_id = data.action
        if task_id == 2001 or task_id == 2003 or  task_id == 2004 or  task_id == 2005 or task_id == 203 then
           -- --段位战4人
           UIHelper.ShowView(UIViewDef.Matching, false, 4)
        elseif task_id == 2002 then
            --段位战3人
            UIHelper.ShowView(UIViewDef.Matching, false, 3)
        elseif task_id == 2006 then
            self:OnClickClose()
        elseif task_id == 2029 then
            self:OnClickClose()
            self.ParentView:OnClickDessert()
        elseif task_id == 2007 then
            self:OnClickClose()
            self.ParentView:OnClickDessert()
        end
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
    local id = data.award[idx].itemId
    local num = data.award[idx].count
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
end

function M:liveGameAward(data,req_data)

    local index = req_data.index
    local aim_task = nil
    local task_data = self.summerLiveModel:GetLiveTaskData()

    if task_data == nil then
        return 
    end
    for k,v in pairs(task_data.dailyProgress or {}) do
        if v.netIdx == index then
            aim_task = v
            break
        end
    end
    local awards = {}
    for _, award_data in ipairs(aim_task.award) do
        awards[_] = {itemID = award_data.itemId, num = award_data.count, category = award_data.category}
    end

    local cur_live_role_id = self.ParentView:GetCurLiveRoleId()
    CommonHelper.ShowReward(awards,function()
        local lang = LocalizationUtil.GetLanguageCode()
        local activity_id = self.activity_data.activityId
        self.summerLiveModel:liveDetail(activity_id,cur_live_role_id,lang,false)
    end)
    self.summerLiveModel:liveTaskProgress(self.activity_data.activityId)
    self.summerLiveModel:liveRedPoint(self.activity_data.activityId)
end

function M:liveTaskProgress(data,req_data)
    local task_data = self.summerLiveModel:GetLiveTaskData()
    if task_data then
        local task_list_data = task_data.dailyProgress
        --手动加入下标
        for idx,item in ipairs(task_list_data) do
            item.netIdx = idx
        end
        --排序
        task_list_data = self:SortTask(task_list_data)
        self.task_list:UpdateListData(task_list_data)
    end
end


function M:RefreshLiveEndTime()
    local uiElemsBinder = self.uiElemsBinder
    local currentTime = self.ParentView:GetCurTime()
    local is_exchange_time = currentTime >= self.activity_data.endTime
    local content = "" 
    local timestr = ""
    if is_exchange_time then
        timestr = get_time_desc(self.activity_data.receiveEndTime)
        content = i18NStr.STAR_LIVE_EX_TIME
    else
        timestr = get_time_desc(self.activity_data.endTime)
        content = i18NStr.STAR_LIVE_END_TIME
    end
    uiElemsBinder.liveEndTImeTxt.text = string.format("%s   %s",content,timestr)
    uiElemsBinder.liveEndTxt.text = content
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.timeTipTxt.text = i18NStr.STAR_TASK_REFRSH_TIME
    uiElemsBinder.jumpTxt.text = i18NStr.TASK_JUMP_TO
    uiElemsBinder.receiveTxt.text = i18NStr.STAR_REC_NOW
end

return M
