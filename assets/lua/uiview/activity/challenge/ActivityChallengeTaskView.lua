--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/8/30 17:37:25
    Comment: 
]]
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local TaskStatus = EnumDefine.TaskStatus
local cache_vec3 = Vector3.New(0, 0, 0)
function M:ctor()
end

function M:OnInit(viewGo)

    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.task_list = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.taskItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
    self.role_go = nil
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.challengeModel = GameModules.ModelMgr:GetModel(EModelType.ChallengeModel)
    self.activity_id = nil
end

function M:OnShow()
    self.activity_id = self.ParentView:GetActivityId()
    self:RefreshEndAndUpdateTime()
    self.challengeModel:arenaTaskProgress(self.activity_id)
    SoundManager.PlayWithPathByRole(EResType.Audios_blazingsoul,"xiahai1",SoundType.RoleAct,10009)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipBtn,self.OnClickTip) 
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose) 
    UITools.AddSelfClickHandle(self,uiElemsBinder.homeBtn,self.OnClickHome) 
    Event.AddSelfListener(self, NetEvt.arenaReceiveTaskAward, self.OnArenaReceiveTaskAward)
    Event.AddSelfListener(self, NetEvt.arenaTaskProgress, self.OnArenaTaskProgress)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
 
end

--界面销毁
function M:OnDestroy()
  
end

-------------------------------------UI_EVENT-----------------------
function M:RefreshEndAndUpdateTime()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.endTime.text = self.ParentView:GetActEndTimeDesc()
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
    local task_status = task_data.status
    if task_data.action == 2008 then
        elemsBinder.taskName.text = string.format(i18NStr["ACTIVITY_ACTION_"..task_data.action],task_data.awardTimes)
    else
        elemsBinder.taskName.text = i18NStr["ACTIVITY_ACTION_"..task_data.action]
    end
    elemsBinder.taskProgress.text = string.format("%s/%s",task_data.times,data.awardTimes)
    elemsBinder.receiveBtn:SetActive(task_status == TaskStatus.Finish)
    elemsBinder.recivedTxt:SetActive(task_status == TaskStatus.Received)
    elemsBinder.received:SetActive(task_status == TaskStatus.Received)
    elemsBinder.mask:SetActive(task_status == TaskStatus.Received)
    elemsBinder.jumpBtn:SetActive(task_status == TaskStatus.Todo)
    elemsBinder.receiveTxt.text = i18NStr.SUMMER_REC_NOW
    elemsBinder.jumpTxt.text = i18NStr.TASK_JUMP_TO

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
            
            if item_cfg then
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

function M:SortTask(task_list_data)

    table.sort(task_list_data,function(a,b)
        local progress_a = a
        local progress_b = b
        if progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Finish then

            if a.action == b.action then
                return a.awardTimes < b.awardTimes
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
                return a.awardTimes < b.awardTimes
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
                return a.awardTimes < b.awardTimes
            else
                return a.action < b.action
            end
        end
    end)
    return task_list_data
end

function M:OnClickTip()
    UIHelper.ShowView(UIViewDef.ActivityChallengeTip,i18NStr.ACT_CL_TASK_TIP_TITLE,i18NStr.ACT_CL_TASK_TIP_CONTENT)
end

function M:OnClickClose()
    self.ParentView:ShowCurrencyBar()
    self:Close()
end

function M:OnClickHome()

    self.ParentView:OnClickClose()
end

function M:OnClickTaskReceive(go,item_info)
    local id = item_info.data.id
    self.challengeModel:arenaReceiveTaskAward(self.activity_id,id)
end

function M:OnClickTaskJump(go,item_info)

    local is_end = self.ParentView:IsExchangeTime()
    if is_end then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return 
    end
    local data = item_info.data
    if data then
        local action = data.action
        if action == 2001 then
            --段位战 4人
            UIHelper.ShowView(UIViewDef.Matching, false, 4)
        elseif action == 2002 then
            UIHelper.ShowView(UIViewDef.Matching, false, 3)
        elseif action == 2005 then
            UIHelper.ShowView(UIViewDef.Matching, false, 4)
        elseif action == 2008 then
            local last_type =  csharp.PlayerPrefs.GetInt(PrefsKey.challenge_view_type,0)
            if last_type == 1 then
                self.ParentView:OnClickGlory()
            else
                self.ParentView:OnClickArena()
            end          
        end
    end
end

function M:OnClickGoods(go,item_info,idx)

    local data = item_info.data
    local id = data.award[idx].itemId
    local num = data.award[idx].count
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
end

function M:OnArenaTaskProgress(data,req_data)
    local task_data = self.challengeModel:GetTaskData()
    if task_data then
        local task_list = self:SortTask(task_data)
        self.task_list:UpdateListData(task_list)
    end
end

function M:OnArenaReceiveTaskAward(data,req_data)
    local task_id = req_data.id
    local task_data = self.challengeModel:GetTaskData()
    if task_data then
        local aim_task = nil
        for k,v in pairs(task_data or {}) do
            if v and v.id == task_id then
                aim_task = v
                break
            end
        end
        if aim_task then
            local awards = {}
            for _, award_data in ipairs(aim_task.award) do
                awards[_] = {itemID = award_data.itemId, num = award_data.count, category = award_data.category}
            end
            CommonHelper.ShowReward(awards)
            --重新请求数据
            self.challengeModel:arenaTaskProgress(self.activity_id)
            self.challengeModel:arenaMainPageInfo(self.activity_id)
        end
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.bubbleContent.text = i18NStr.ACT_CL_TASK_BUBBLE
    uiElemsBinder.updateTime.text = string.format(i18NStr.ACT_CL_TASK_UPDATE,"5:00")
end

return M
