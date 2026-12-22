--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/7/17 10:26:33
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)
local TaskStatus = EnumDefine.TaskStatus

local progress_vals = {
    {point = 5,  val = 0.108},
    {point = 10, val = 0.329},
    {point = 17, val = 0.550},
    {point = 25, val = 0.771},
    {point = 35, val = 1}
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.comeBackModel =  GameModules.ModelMgr:GetModel(EModelType.ComeBackModel)
    self.day_list_view = SimpleListView.new(uiElemsBinder.dayContent, uiElemsBinder.dayItem, self.OnInitDayItem, self.OnUpdateDayItem, self)
    self.task_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.taskItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.cur_select_day = 0 --未知
    self.good_eles = {}
    for k,go in pairs(uiElemsBinder.rewards or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.good_eles,ele)
    end
end

function M:OnShow()
    self:OnReturnTaskPage()
    self.comeBackModel:returnTaskPage()
    self.day_list_view:UpdateListData({1,2,3,4,5,6,7})
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.oneKeyBtn, self.OnClickOneKeyRec)
    for idx,go in pairs(uiElemsBinder.rewards or {}) do
        UITools.AddSelfClickHandle(self, go, self.OnClickGoods,idx)
    end
    Event.AddSelfListener(self, InternalEvt.returnTaskPage, self.OnReturnTaskPage)
    Event.AddSelfListener(self, InternalEvt.receiveReturnAward, self.OnReceiveReturnAward)
    Event.AddSelfListener(self, NetEvt.cmd_return_task_finish, self.OnCmdReturnTaskFinish)
    Event.AddSelfListener(self, NetEvt.cmd_cross_day_auto_login, self.OnCmdCrossDayAutoLogin)

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if not self.comeBackModel:GetIsActEnd() then
        self.comeBackModel:returnPage()
    end 
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickOneKeyRec()
    self.comeBackModel:receiveReturnAward(EnumDefine.AwardType.All,nil)
end

function M:OnClickGoods(go,idx)
    local task_data = self.comeBackModel:GetTaskData()
    if task_data == nil or task_data.stageAward == nil then
        return
    end
    local data = task_data.stageAward[idx]
    if data == nil then
        return
    end
    if data.status == EnumDefine.TaskStatus.Finish then
        --领取
        self.comeBackModel:receiveReturnAward(EnumDefine.AwardType.Accumulate,idx)
        return 
    end
    local award = data.awards[1]
    if award then
        local id = award.itemId
        local num = 1
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num,category = award.category}, go.transform.position)
    end
end
--------------------------------
function M:OnInitDayItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.dayItem, self.OnClickDayItem, item_info)
end

function M:OnUpdateDayItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.name.text = string.format(i18NStr.NEWER_TASK_DAY,data_idx) 
    elemsBinder.select:SetActive(self.cur_select_day == data_idx)
    elemsBinder.line:SetActive(data_idx ~= 7)
    local day_red_point = self.comeBackModel:GetCanRecByDay(data_idx)
    elemsBinder.redPoint:SetActive(day_red_point)
    local lock = false
    local cur_time = self:GetCurTime() 
    local datas = self.comeBackModel:GetTaskDataByDay(data_idx)
    if datas then
        local open_at = datas[1].startAt
        if cur_time >= open_at then
            lock = false
        else
            lock = true
        end
    end
    elemsBinder.locked:SetActive(lock)
end

function M:OnClickDayItem(go,item_info)
    local data = item_info.data
    if self.cur_select_day ~= data then
        self.cur_select_day = data
        self:RefreshCurrentDay(true)
    end
end

function M:RefreshCurrentDay(scroll)
    local uiElemsBinder = self.uiElemsBinder
    self.day_list_view:ReloadDatas()
    local task_list = self.comeBackModel:GetTaskDataByDay(self.cur_select_day)
    task_list = self:SortTask(task_list)
    self.task_list_view:UpdateListData(task_list or {})
    --判断有没有锁定
    if task_list and #task_list > 0 then
        local data = task_list[1]
        local open_at = data.startAt
        local cur_time = self:GetCurTime()
        if cur_time >= open_at then
            uiElemsBinder.locked:SetActive(false)
        else
            uiElemsBinder.locked:SetActive(true)
            local less_time = open_at - cur_time
            local hour = math.floor(less_time / (60 * 60))
            local min = math.max(1,hour)
            uiElemsBinder.lockedTxt.text = string.format(i18NStr.back_task_tip_unlock,min)
        end
    end
    if scroll then
        self.task_list_view:ScrollTo(1)
    end
end

-------------------------------
function M:OnInitTaskItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.jumpBtn, self.OnClickTaskJump, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.goodsItem, self.OnClickGoodsItem, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.receiveBtn, self.OnClickTaskRec, item_info)
end

function M:OnUpdateTaskItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local task_status = data.status
    local task_key = string.format("task_%s_%s",data.action,data.awardTimes)
    local task_name = i18NStr[task_key]
    elemsBinder.taskName.text = task_name
    elemsBinder.received:SetActive(task_status == TaskStatus.Received)
    elemsBinder.receiveBtn:SetActive(task_status == TaskStatus.Finish)
    elemsBinder.jumpBtn:SetActive(task_status == TaskStatus.Todo)
    if data.times / data.awardTimes <= 0 then
        elemsBinder.slider.value = 0
    else
        elemsBinder.slider.value = math.max(data.times / data.awardTimes,0.04)
    end
    elemsBinder.progressTxt.text = string.format("%s/%s",data.times,data.awardTimes)
    local award = data.award[1]

    --奖励
    local go = elemsBinder.goodsItem
    if award then
        go:SetActive(true)
        local ele = CommonHelper.GetUIElemBinder(go)
        local itemId = award.itemId
        local item_cfg = nil
        if award.category == 4 then
            item_cfg = Configuration.title_config[itemId]
        else
            item_cfg = Configuration.item_config[itemId]
        end

        if item_cfg then
            if item_cfg.type == EnumDefine.ItemType.AvatarFrame then
                ele.avatarFrame:SetActive(true)
                ele.icon.gameObject:SetActive(false)
                CommonHelper.SetAvatarFrame(itemId,ele.avatarFrame.transform)
            else
                ele.icon.gameObject:SetActive(true)
                ele.avatarFrame:SetActive(false)
                ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            end
            ele.numTxt.text = award.count
        end
    else
        go:SetActive(false)
    end   
end

function M:OnClickTaskRec(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    self.comeBackModel:receiveReturnAward(EnumDefine.AwardType.Daily,data.id)
end

function M:OnClickTaskJump(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    local action = data.action
    CommonHelper.TaskJump(action)
end

function M:OnClickTaskRec(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    local id = data.id
    self.comeBackModel:receiveReturnAward(EnumDefine.AwardType.Daily,id)
end

function M:OnClickGoodsItem(go,item_info)
    local data = item_info.data
    if data == nil then
       return 
    end
    local award = data.award[1]
    if award then
        local id = award.itemId
        local num = 1
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num,category = award.category}, go.transform.position) 
    end
end


function M:GetCurTime()
    local come_back_main = UIHelper.FindView(UIViewDef.ComeBackMain) 
    local cur_time = 0
    if come_back_main then
        cur_time = come_back_main:GetCurTime() 
    end
    return cur_time
end


function M:SortTask(task_list_data)
    if task_list_data == nil then
        return 
    end

    table.sort(task_list_data,function(a,b)
        local progress_a = a
        local progress_b = b
        if progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Finish then

            return a.netidx < b.netidx
        elseif progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Todo then
            return true
        elseif progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Received then
            return true
        elseif progress_a.status == TaskStatus.Todo and  progress_b.status == TaskStatus.Finish then
            return false
        elseif progress_a.status ==  TaskStatus.Todo and progress_b.status == TaskStatus.Todo then           
            return a.netidx < b.netidx
        elseif progress_a.status ==  TaskStatus.Todo and progress_b.status == TaskStatus.Received then
            return true
        elseif progress_a.status ==  TaskStatus.Received and progress_b.status == TaskStatus.Finish then
            return false
        elseif progress_a.status ==  TaskStatus.Received and  progress_b.status == TaskStatus.Todo then
            return false
        elseif progress_a.status ==  TaskStatus.Received and progress_b.status == TaskStatus.Received then
            return a.netidx < b.netidx
        end
    end)
    return task_list_data
end

-------------------------------

function M:GetHasCanRec()
    local task_data = self.comeBackModel:GetTaskData()
    if task_data == nil then
        return false
    end
    for _,v in pairs(task_data.returnTasks or {}) do
        if v.status == EnumDefine.TaskStatus.Finish then
            return true
        end
    end
    for _,v in pairs(task_data.stageAward or {}) do
        if v.status == EnumDefine.TaskStatus.Finish then
            return true
        end
    end
    return false
end

function M:RefreshReward(item_show)
    local task_data = self.comeBackModel:GetTaskData()
    if task_data == nil then
        return 
    end
    local stageAward = task_data.stageAward
    --阶段奖励
    for idx,ele in pairs(self.good_eles or {}) do
        local data = stageAward[idx]
        if data then
            local award = data.awards[1]
            if award and item_show then
                local itemId = award.itemId
                local item_cfg = Configuration.item_config[itemId]
                if item_cfg.type == EnumDefine.ItemType.AvatarFrame then
                    ele.icon.gameObject:SetActive(false)
                    ele.avatar:SetActive(true)
                    CommonHelper.SetAvatarFrame(itemId,ele.avatar.transform)
                else
                    ele.avatar:SetActive(false)
                    ele.icon.gameObject:SetActive(true)
                    ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                end
            end
            local spr_name = data.status == EnumDefine.TaskStatus.Finish and "regression_task_icon_di2_s" or "regression_task_icon_di2"
            ele.goods.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ComeBackTask",spr_name)
            ele.icon.color = data.status == TaskStatus.Received and Color.New(154 / 255,154/ 255,154/ 255) or Color.New(1,1,1)
            ele.goods.color = data.status == TaskStatus.Received and Color.New(154 / 255,154/ 255,154/ 255) or Color.New(1,1,1)
            ele.num.text = data.point
            ele.go:SetActive(true)
        end
    end
end

function M:RefreshPointAndBtn()
    local task_data = self.comeBackModel:GetTaskData()
    if task_data == nil then
        return 
    end
    local uiElemsBinder = self.uiElemsBinder
    --重新计算进度
    local start_point = progress_vals[#progress_vals]
    local next_point = 0
    if task_data.point < 5 then
        start_point = {
            val = 0,
            point = 0
        }
    else
        for k,v in pairs(progress_vals or {}) do
            if task_data.point >= v.point then
                start_point = v
            end
        end
    end

    for k,v in pairs(progress_vals or {}) do
        if v.point > start_point.point then
            next_point = v
            break
        end
    end
    local fill_val = 0
    if start_point.val >= 1 then
        fill_val = start_point.val
    else
        local offset = (task_data.point - start_point.point) * ((next_point.val - start_point.val) / (next_point.point - start_point.point))
        fill_val = start_point.val + offset
    end

    uiElemsBinder.progress.fillAmount = fill_val
    uiElemsBinder.doneNum.text = task_data.point
    --按钮
    local has_can_rec = self:GetHasCanRec()
    local btn_state = has_can_rec and EnumDefine.ButtonState.Normal or EnumDefine.ButtonState.Gray
    uiElemsBinder.oneKeyBtn:SetState(btn_state)
end

function M:OnReturnTaskPage(data,req_data)
   --任务列表
   local task_data = self.comeBackModel:GetTaskData()
   if task_data == nil then
      return 
   end
   local max_select_day,can_rec = self.comeBackModel:GetCanRecMaxDay()
   if can_rec then
      self.cur_select_day = max_select_day
   else
      self.cur_select_day = self.comeBackModel:GetMaxOpenDay(self:GetCurTime())
   end
   local task_list = self.comeBackModel:GetTaskDataByDay(self.cur_select_day)
   task_list = self:SortTask(task_list)
   self.task_list_view:UpdateListData(task_list or {})
   self:RefreshPointAndBtn()     
   self:RefreshReward(true)
   self.day_list_view:ReloadDatas()
end

function M:OnReceiveReturnAward(data,req_data,rewards)
    --2025.1 回归用户完成全部回归任务、并领取奖励后，弹出好评弹窗
    local my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    local task_data = self.comeBackModel:GetTaskData()
    local isFinish=true
    for idx,v in pairs(task_data.returnTasks or {}) do
        if v.status ~=TaskStatus.Received then
            isFinish=false
            break
        end
    end
    if isFinish then
        for idx,v in pairs(task_data.stageAward or {}) do
            if v.status ~=TaskStatus.Received then
                isFinish=false
                break
            end
        end
    end

    --领取奖励
    if rewards and #rewards > 0 then
        CommonHelper.ShowReward(rewards,function()
            if isFinish then
                local reviewKey=my_user_id..PrefsKey.review_back_task_finish
                local comBackCount = csharp.CryptoPrefs.GetInt(reviewKey, 0)
                if comBackCount ==0 then
                    csharp.CryptoPrefs.SetInt(reviewKey, 1)
                    log("引导弹窗打印：全部完成回归任务")
                    CommonHelper.OpenReview(EnumDefine.GreatEvaluateType.ComeBack)
                end
            end
        end)
    end
    self:RefreshReward()
    self:RefreshPointAndBtn()
    self:RefreshCurrentDay()
    self.day_list_view:ReloadDatas()


end

function M:OnCmdReturnTaskFinish(data)
    self:RefreshCurrentDay()
    self:RefreshReward()
    self:RefreshPointAndBtn()
    self.day_list_view:ReloadDatas()
end

function M:OnCmdCrossDayAutoLogin()
    --跨天
    self:RefreshCurrentDay()
    self.day_list_view:ReloadDatas()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.oneKeyTxt.text = i18NStr.ACTIVITY_ONE_KEY
    uiElemsBinder.doneTxt.text = i18NStr.back_task_title_completed
    uiElemsBinder.refreshTime.text = DateUtil.TransLocalTimeByStr(i18NStr.back_task_tip_time) 

    local task_ele = CommonHelper.GetUIElemBinder(uiElemsBinder.taskItem)
    task_ele.recTxt.text = i18NStr.ACTIVITY_GAME_BTN_RECIEVE
    task_ele.text.text = i18NStr.TASK_STATUS_GOTO
end

return M
