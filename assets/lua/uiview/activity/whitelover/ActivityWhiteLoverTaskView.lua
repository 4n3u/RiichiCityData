--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/2/17 14:27:00
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)
local TaskStatus = EnumDefine.TaskStatus

local TaskType = {
    Today = 0,  --今日委托
    Aim = 1     --重要目标
}

local tab_clolors = {
    Color.New(255/255, 255/255, 255/255, 1),
    Color.New(209/255, 225/255, 246/255, 1),
}
local cache_vec3 = Vector3.New(0, 0, 0)

local get_num_by_k = function(num)
    if num >= 10000 then
        return math.floor(num / 1000).."K"
    end
    return num
end

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.whiteLoverModel = GameModules.ModelMgr:GetModel(EModelType.WhiteLoverModel)
    self.task_tab = MultiToggleComp.new(uiElemsBinder.tabs, 1, tab_clolors, self.OnTabChange, self)
    self.task_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.taskItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
    self.select_task_type = TaskType.Today
    self.activity_id = nil
    self.cur_click_time = 0
end

function M:OnShow(activity_data)
    if activity_data then
        self.activity_id = activity_data.activityId
    end
    self.whiteLoverModel:fantasyAdvTaskProgress(self.activity_id,TaskType.Today)
    self.whiteLoverModel:fantasyAdvTaskProgress(self.activity_id,TaskType.Aim)
    self:RefreshRedPoints()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)

    Event.AddSelfListener(self, NetEvt.fantasyAdvTaskProgress, self.OnFantasyAdvTaskProgress)
    Event.AddSelfListener(self, NetEvt.fantasyAdvReceiveTaskAward, self.OnFantasyAdvReceiveTaskAward)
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

function M:OnTabChange(idx,pre_idx)

    if idx == pre_idx then
        return
    end
    self.uiElemsBinder.scrollView.verticalNormalizedPosition = 1
    self.select_task_type = idx == 1 and TaskType.Today or TaskType.Aim
    local task_data = self.whiteLoverModel:GetTaskData(self.select_task_type)
    if task_data == nil then
        self.whiteLoverModel:fantasyAdvTaskProgress(self.activity_id,self.select_task_type)
    else
        task_data = self:SortTask(task_data)
        self.task_list_view:UpdateListData(task_data)
    end
end

function M:OnClickClose()
    self:Close()
end

function M:OnInitTaskItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.jumpBtn, self.OnClickTaskJump, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.recBtn, self.OnClickTaskRec, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.awardItem, self.OnClickGoodsItem, item_info)
end

function M:OnUpdateTaskItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local task_status = data.status
    local color_format = task_status == TaskStatus.Finish and "<color=#859ed1>%s/%s</color>" or "<color=#8b95b0>%s/%s</color>"
    local color_format2 = task_status == TaskStatus.Finish and "<color=#E2E9F8>%s</color>" or "<color=#7C7973>%s</color>"
    local task_name = string.format(i18NStr["ACTIVITY_ACTION_"..data.action], get_num_by_k(data.awardTimes)) 
    elemsBinder.taskName.text = string.format(color_format2,task_name or "")
    elemsBinder.finish:SetActive(task_status == TaskStatus.Finish)
    elemsBinder.received:SetActive(task_status == TaskStatus.Received)
    elemsBinder.recBtn:SetActive(task_status == TaskStatus.Finish)
    elemsBinder.jumpBtn:SetActive(task_status == TaskStatus.Todo and data.action ~= 2013)
    if task_status == TaskStatus.Received then
        FunctionUtil.SetCanvasGroupAlpha(elemsBinder.normal,0.6)
    else
        FunctionUtil.SetCanvasGroupAlpha(elemsBinder.normal,1)
    end
    if data.times / data.awardTimes > 0 then
        elemsBinder.slider.fillAmount = math.max(data.times / data.awardTimes,0.05)
    else
        elemsBinder.slider.fillAmount = 0
    end
    elemsBinder.progressTxt.text = string.format(color_format, get_num_by_k(data.times),get_num_by_k(data.awardTimes))
    local awards = data.award
    --奖励
    if elemsBinder.awardItem then
        local ele = CommonHelper.GetUIElemBinder(elemsBinder.awardItem)
        local award = awards[1]
        local itemId = award.itemId
        local item_cfg = Configuration.item_config[itemId]
        if item_cfg then
            ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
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
            elseif itemId == 10071 then
                ele.icon.transform.localScale = cache_vec3:Set(1, 1, 1)
            else
                ele.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
            end
        end
    end
end

function M:OnClickTaskJump(go,item_info)

    local is_end = self.whiteLoverModel:GetIsExTime()
    if is_end then
        CommonHelper.ShowTips(i18NStr.activity_Marionette_tip_001)
        return 
    end
    local data = item_info.data
    if data == nil then
        return
    end
    local action = data.action
    if action == 2015 then --完成委托
        self:Close()
    elseif action == 2070 then
        self:Close()
    elseif action == 2071 then  --获得魔素
        self:Close()
    else
        CommonHelper.ActivityTaskJump(action)
    end
end

function M:OnClickTaskRec(go,item_info)
    
    if os.time() - self.cur_click_time <= 0 then
        return
    end
    self.cur_click_time = os.time()
    local data = item_info.data
    if data == nil then
        return
    end
    self.whiteLoverModel:fantasyAdvReceiveTaskAward(self.activity_id,data.id,self.select_task_type)
end

function M:OnClickGoodsItem(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    local id = data.award[1].itemId
    local num = 1
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
end

function M:RefreshRedPoints()
    local uiElemsBinder = self.uiElemsBinder

    local today_redpoint = false
    local aim_redpoint = false
    local task_data_dy = self.whiteLoverModel:GetTaskData(TaskType.Today) 
    local task_data_aim = self.whiteLoverModel:GetTaskData(TaskType.Aim) 
    for k,v in pairs(task_data_dy or {}) do
        if v.status == TaskStatus.Finish then
            today_redpoint = true
            break
        end
    end
    for k,v in pairs(task_data_aim or {}) do
        if v.status == TaskStatus.Finish then
            aim_redpoint = true
            break
        end
    end

    uiElemsBinder.todayRedPoint:SetActive(today_redpoint)
    uiElemsBinder.aimRedPoint:SetActive(aim_redpoint)
end

function M:OnFantasyAdvTaskProgress(data,req_data)
    local task_data = self.whiteLoverModel:GetTaskData(self.select_task_type)
    if task_data then
        task_data = self:SortTask(task_data)
        self.task_list_view:UpdateListData(task_data)
    end
    
    self:RefreshRedPoints()
end

function M:SortTask(task_list_data)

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

function M:OnFantasyAdvReceiveTaskAward(data,req_data)
    --展示奖励
    local get_aim_goods = false
    local awards = {}
    for idx,v in pairs(data or {}) do
        local item = {itemID = v.itemId, num = v.count, category = v.category}
        table.insert(awards,item)
        if  v.itemId == 10071 then
            get_aim_goods = true
        end
    end
    if #awards > 0 then
        CommonHelper.ShowReward(awards)
    end

    if get_aim_goods then
        self.whiteLoverModel:fantasyAdvTaskProgress(self.activity_id,TaskType.Aim)
    end
    local task_type = req_data.category
    self.whiteLoverModel:fantasyAdvTaskProgress(self.activity_id,task_type)

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.activity_Marionette_title_002
    uiElemsBinder.name_txt_normal_1.text = i18NStr.activity_Marionette_btn_008
    uiElemsBinder.name_txt_normal_2.text = i18NStr.activity_Marionette_btn_009
    local task_ele = CommonHelper.GetUIElemBinder(uiElemsBinder.taskItem)
    LocalizationUtil.UpdateUILanguage(task_ele)
    task_ele.recTxt.text = i18NStr.activity_Marionette_btn_0011
    task_ele.jumpTxt.text = i18NStr.activity_Marionette_btn_0010
    local names = {i18NStr.activity_Marionette_btn_008,i18NStr.activity_Marionette_btn_009}
    self.task_tab:UpdateName(names)
end

return M
