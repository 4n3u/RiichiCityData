--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/10/11 14:31:59
    Comment: 
]]
local UIViewBase     = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local TaskStatus     = EnumDefine.TaskStatus
local M              = class(UIViewBase)


local get_time_desc = function(timestamp)
    return os.date("%Y/%m/%d  %H:%M", timestamp)
end

local get_time_desc2 = function(timestamp)
    return os.date("%Y/%m/%d", timestamp)
end



function M:ctor()
    
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.activityModel  = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.bleedMahjongModel = GameModules.ModelMgr:GetModel(EModelType.BleedMahjongModel)
    self.activity_data = nil
    self.activity_id = nil
    self.task_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.taskItemX, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
end

function M:OnShow(activity_data)
   
    local uiElemsBinder = self.uiElemsBinder
    self.activity_data =activity_data
    self.activity_id =  activity_data.activityId
    self.bleedMahjongModel:bleedingGameTaskProgress(self.activity_id)
    uiElemsBinder.actDesc.text = DateUtil.TransLocalTimeByStr(i18NStr.Fury_Waves_Activity_Time)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.goBtn, self.OnClickGo)
    Event.AddSelfListener(self, NetEvt.bleedingGameTaskProgress, self.OnBleedingGameTaskProgress)
    Event.AddSelfListener(self, NetEvt.bleedingGameReceiveTaskAward, self.OnBleedingGameReceiveTaskAward)
    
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

function M:OnBleedingGameTaskProgress(data,req_data)
    local task_data = self.bleedMahjongModel:GetTaskData()
    if task_data == nil then
        return
    end
    task_data = self:SortTask(task_data)
    self.task_list_view:UpdateListData(task_data)
end

function M:SortTask(task_list_data)
    if task_list_data == nil then
        return 
    end

    local finish = {}
    local todos = {}
    local recives = {}
    local lockeds = {}
    for k,v in pairs(task_list_data or  {}) do
    
        if v.status == TaskStatus.Finish then
            table.insert(finish,v)
        end
        if v.status == TaskStatus.Todo then
            table.insert(todos,v)
        end

        if v.status == TaskStatus.Lock then
            table.insert(lockeds,v)
        end

        if v.status == TaskStatus.Received then
            table.insert(recives,v)
        end
    end

    for k,v in ipairs(todos or {}) do
        table.insert(finish,v)
    end

    for k,v in ipairs(lockeds or {}) do
        table.insert(finish,v)
    end

    for k,v in ipairs(recives or {}) do
        table.insert(finish,v)
    end
    
    return finish
end

function M:OnBleedingGameReceiveTaskAward(data,rq_data,rewards)
    if rewards and #rewards > 0 then
        CommonHelper.ShowReward(rewards)
    end
    self.activityModel:activityList()
    self.bleedMahjongModel:bleedingGameTaskProgress(self.activity_id)
end

function M:OnInitTaskItem(itemInfo, params, index)
    local elemsBinder = itemInfo.elemsBinder
    UITools.AddSelfClickHandleSafe(self, elemsBinder.rewardBtn, self.OnClickReward, itemInfo)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.frame, self.OnClickGoods, itemInfo)
end

function M:OnUpdateTaskItem(itemInfo, data, index)
    local elemsBinder = itemInfo.elemsBinder
    local nameKey = "ACTIVITY_ACTION_" .. data.action
    if not i18NStr[nameKey] then
        elemsBinder.title.text = nameKey
    else
        elemsBinder.title.text = string.format(i18NStr[nameKey], data.awardTimes)
    end
    elemsBinder.progress.text = string.format("%s/%s", data.times, data.awardTimes)
    local award = data.award[1]
    elemsBinder.num.text = string.format("x%s",award.count) 
    local status = data.status
    elemsBinder.notDone:SetActive(status ~= TaskStatus.Finish and status ~= TaskStatus.Received)
    elemsBinder.pg1:SetActive(status ~= TaskStatus.Finish and status ~= TaskStatus.Received)
    elemsBinder.pg2:SetActive(status == TaskStatus.Finish or status == TaskStatus.Received)
    elemsBinder.rewardBtn:SetActive(status == TaskStatus.Finish)
    elemsBinder.mask:SetActive(status == TaskStatus.Received)

    if status == TaskStatus.Lock then
        elemsBinder.notDoneTxt.text = i18NStr.Fury_Waves_Activity_Task_2_Tips
    else
        elemsBinder.notDoneTxt.text = i18NStr.sg_activity_text_task_undo
    end

    local award = data.award[1]
    if award then
        local item_id = award.itemId
        local cfg = Configuration.item_config[item_id]
        if cfg then
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(cfg.icon)
            elemsBinder.icon:SetNativeSize()
            elemsBinder.icon.transform.localScale = Vector3.New(0.6,0.6,0.6)
        end
    end
end

function M:OnClickGo()
    UIHelper.ShowView(UIViewDef.LeisureBleed)
end

function M:OnClickGoods(go,item_info)
    local data = item_info.data 
    if data then
        local award = data.award[1]
        if award then
            UIHelper.ShowView(UIViewDef.ItemTips, {itemID = award.itemId, num = 1}, go.transform.position)
        end
    end
end

function M:OnClickReward(go,item_info)

    local data = item_info.data
    if data then
        self.bleedMahjongModel:bleedingGameReceiveTaskAward(self.activity_id,data.id,0)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.goTxt.text = i18NStr.TASK_STATUS_GOTO
    uiElemsBinder.infoDesc.text = i18NStr.Fury_Waves_Activity_Slogan
    local itemGo = uiElemsBinder.taskItemX
    local ele = CommonHelper.GetUIElemBinder(itemGo)
    ele.rewardTxt.text = i18NStr.TASK_STATUS_RECEIVE
    if LocalizationUtil.GetLanguage() == LanguageType.English then
        ele.title.fontSize = 25
    elseif LocalizationUtil.GetLanguage() == LanguageType.Japanese then
        ele.title.fontSize = 29
    else
        ele.title.fontSize = 32
    end
end

return M
