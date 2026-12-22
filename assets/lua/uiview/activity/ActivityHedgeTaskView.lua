--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/4/19 10:46:08
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local TaskStatus = EnumDefine.TaskStatus
local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.task_list = SimpleListView.new(uiElemsBinder.task_content, uiElemsBinder.taskItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
end

function M:OnShow()

     self.activityModel =  GameModules.ModelMgr:GetModel(EModelType.Activity)
     self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
     self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
     self.activity_data =  self.ParentView:GetActivityData()
     self.game_progress_data = self.activityModel:GetGameProgressData()

    --是否有缓存数据
    self.role_info = self.playerModel:GetRoleInfo()
    if self.role_info == nil then
        --请求数据一次
        self.playerModel:getRoleInfo(0)
    end

    --if self.game_progress_data and self.game_progress_data.dailyProgress then
    --    local sort_task = self:SortTask()
    --    self.task_list:UpdateListData(sort_task)
    --end
    self.activityModel:userGameProgress(self.activity_data.activityId)
end

--订阅事件
function M:OnInitEvent()
 
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipsBtn,self.OnClickTaskTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.hallBtn,self.OnClickHall)
    Event.AddSelfListener(self, NetEvt.getRoleInfo, self.OnGetRoleInfo)
    Event.AddSelfListener(self, NetEvt.receiveGameAward, self.OnRecieveGameAward)
    Event.AddSelfListener(self, NetEvt.userGameProgress, self.OnUserGameProgress)
    Event.AddSelfListener(self, NetEvt.giveCultivateGift, self.OnGiveCultivateGift)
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

function M:OnGetRoleInfo(req_role_info, req_data)
    self.role_info = req_role_info
end

function M:OnInitTaskItem(item_info)

    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.receiveBtn, self.OnClickTaskReceive, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.jumpBtn, self.OnClickTaskJump, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.goodsItem, self.OnClickGoods, item_info)
end

function M:OnUpdateTaskItem(item_info, data, data_idx)

    local elemsBinder = item_info.elemsBinder
    local award = data.award[1]
    local item_cfg = Configuration.item_config[award.itemId]

    if self.game_progress_data == nil then
        return
    end
    local progress_data = data
    local goods = elemsBinder.goodsItem
    local ele = CommonHelper.GetUIElemBinder(goods)
    -- ele.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, item_cfg.frame)
    -- ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
    ele.lockRoot.gameObject:SetActive(false)
    ele.numTxt.text = award.count
    -- ele.icon:SetNativeSize()
    elemsBinder.taskProgress.text = string.format("%s/%s",progress_data.times,data.awardTimes)
    --特殊处理----
    --if data.action == 1000 or data.action == 1001 then
    --    elemsBinder.taskName.text = string.format(i18NStr["ACTIVITY_ACTION_"..data.action],tostring(data.awardTimes))
    --else
    --    elemsBinder.taskName.text = i18NStr["ACTIVITY_ACTION_"..data.action]
    --end
    elemsBinder.taskName.text = string.format(i18NStr["ACTIVITY_ACTION_"..data.action],tostring(data.awardTimes))
    elemsBinder.mask:SetActive(progress_data.status == TaskStatus.Received)
    elemsBinder.received:SetActive(progress_data.status == TaskStatus.Received)
    elemsBinder.receiveBtn:SetActive(progress_data.status == TaskStatus.Finish)
    elemsBinder.jumpBtn:SetActive(progress_data.status == TaskStatus.Todo)
end

--点击奖励物品
function M:OnClickGoods(go,item_info)
    local award = item_info.data.award[1]
    local id = award.itemId
    local num = award.count
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
end

function M:OnClickTaskReceive(go, item_info)
    log("the item info is %s",TableUtil.ToString(item_info))
    self.activityModel:receiveGameAward(self.activity_data.activityId, item_info.data.id, EnumDefine.AwardType.Daily)
end


function M:OnRecieveGameAward(data, req_data)
    --展示
    local tasks = self.game_progress_data.dailyProgress
    local aim_task = nil
    for k,v in pairs(tasks) do
        if v and v.id == req_data.stage then
            aim_task = v
            break
        end
    end

    if aim_task == nil then
        return 
    end

    local awards = {}
    for _, award_data in ipairs(aim_task.award) do
        awards[_] = {itemID = award_data.itemId, num = award_data.count, category = award_data.category}
    end
    CommonHelper.ShowReward(awards)
    self.activityModel:userGameProgress(self.activity_data.activityId)
    self.bagpackModel:userItemList()
    self.activityModel:gameActivityInfo(self.activity_data.activityId)
end


function M:SortTask()

    local task = self.game_progress_data.dailyProgress
    local task_progress = self.game_progress_data.dailyProgress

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

function M:OnGiveCultivateGift(data,req_data)  
    self.activityModel:userGameProgress(self.activity_data.activityId)
end

function M:OnUserGameProgress(data, req_data)
    self.game_progress_data = self.activityModel:GetGameProgressData()
    local sort_task = self:SortTask()
    self.task_list:UpdateListData(sort_task)
end

--任务跳转
function M:OnClickTaskJump(go, item_info)

    local is_activity_end = self.ParentView:GetCurTime() >= self.activity_data.endTime
    if is_activity_end then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
    else
        local task_jump_config = Configuration.task_jump_config
        local action = item_info.data.action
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
            elseif cfg_item.jump == "Role" then
                local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
                local role_list = playerModel:GetRoleListData()
                local cur_use_role_id = playerModel:GetCurRoleID()
                --第一个可以养成的id
                local first_cultivate_role_id
                local is_use_role_cultivate = false
                if role_list ~= nil and cur_use_role_id ~= nil then
                    for k, v in ipairs(role_list) do
                        if v.isOwn and v.cultivateStatus == EnumDefine.CultivateStatus.AbleCultivate then
                            if first_cultivate_role_id == nil then
                                first_cultivate_role_id = v.roleID
                            end
                            if v.roleID == cur_use_role_id then
                                is_use_role_cultivate = true
                                break
                            end
                        end
                    end
                end
                if is_use_role_cultivate then
                    first_cultivate_role_id = cur_use_role_id
                end

                UIHelper.ShowView(UIViewDef[cfg_item.jump], first_cultivate_role_id)
            elseif cfg_item.jump == "Activity" then
                local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
                local param
                if cfg_item.jump_param ~= nil and cfg_item.jump_param ~= "" then
                    param = tonumber(cfg_item.jump_param)
                    local aim_act = activityModel:GetActivityData(param)
                    if aim_act then
                        UIHelper.ShowView(UIViewDef[cfg_item.jump], aim_act)
                    end
                end
            else
                local param
                if cfg_item.jump_param ~= nil and cfg_item.jump_param ~= "" then
                    param = tonumber(cfg_item.jump_param)
                end
                UIHelper.ShowView(UIViewDef[cfg_item.jump], param)
            end
        end
        if type == EnumDefine.TaskType.Daily then
            CommonHelper.GameFlowLog("mission_daily_task_to_click")
        elseif type == EnumDefine.TaskType.Weekly then
            CommonHelper.GameFlowLog("mission_week_task_to_click")
        end
    end
end

function M:CheckClosePanel(jumpReturnParam)
    if jumpReturnParam == 0 then
        self:Close()
    end
end

function M:GetMaxFavorabilityRoleId()
    if self.role_info == nil then
        return nil
    end
    local aim_roles = {}
    for k,role in pairs(self.role_info.roleList) do
        if role and (role.roleID == 10004 or role.roleID == 10005) then
            table.insert(aim_roles,role)
        end
    end
    
    local role_one = aim_roles[1]
    local role_two = aim_roles[2]


    if role_one.isOwn and role_two.isOwn then
        if role_one.FeelValue > role_two.FeelValue then
            return role_one.roleID
        elseif role_one.FeelValue < role_two.FeelValue then
            return role_two.roleID
        else
            local random_idx = math.random(1,#aim_roles)
            return aim_roles[random_idx].roleID
        end
    else
        if role_one.FeelValue >= role_two.FeelValue and role_one.isOwn then
            return role_one.roleID
        elseif role_one.FeelValue <= role_two.FeelValue and role_two.isOwn then
            return role_two.roleID
        else
            local random_idx = math.random(1,#aim_roles)
            return aim_roles[random_idx].roleID
        end
    end
end

function M:OnClickTaskTip()
   
    UIHelper.ShowView(UIViewDef.ActivityHedgeTip,self.activity_data)
end

function M:OnClickHall()
    --返回大厅
    self:Close()
end

function M:UpdateLanguage()

    local uiElemsBinder = self.uiElemsBinder
    local taskEle = CommonHelper.GetUIElemBinder(uiElemsBinder.taskItem)
    taskEle.jumpTxt.text = i18NStr.TASK_JUMP_TO
    taskEle.receiveTxt.text = i18NStr.WELFARE_RECEIVE_BTN
    uiElemsBinder.descTxt.text = i18NStr.TASK_FINISH_DONE_DESC
    LocalizationUtil.UpdateUILanguage(taskEle)
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
