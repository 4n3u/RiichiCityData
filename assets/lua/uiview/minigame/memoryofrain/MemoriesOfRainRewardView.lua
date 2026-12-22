--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2024/01/02 10:48:42
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)
local TaskStatus = EnumDefine.TaskStatus
local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.moGameModel = GameModules.ModelMgr:GetModel(EModelType.MOGameModel)
    self.reward_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.rewardItem, self.OnInitRewardItem, self.OnUpdateRewardItem, self)
    self.activityId = nil
end

function M:OnShow(activityId)
    self.activityId = activityId
    self.moGameModel:rainMemRewardProgress(self.activityId,1)
    self:OnRainMemRewardProgress()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    Event.AddSelfListener(self, InternalEvt.rainMemRewardProgress,self.OnRainMemRewardProgress)
    Event.AddSelfListener(self, InternalEvt.rainMemReceiveRewardAward,self.OnRainMemReceiveRewardAward)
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

function M:OnInitRewardItem(item_info)
    local elemsBinder = item_info.elemsBinder
    for idx,go in pairs(elemsBinder.goods or {}) do
        UITools.AddSelfClickHandle(self, go, self.OnClickGoods, item_info,idx)
    end
    UITools.AddSelfClickHandle(self, elemsBinder.recBtn, self.OnClickTaskRec, item_info)
end

function M:OnUpdateRewardItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    if elemsBinder.animator then
        elemsBinder.animator:Update(-0.05 * data_idx)
    end
    for idx, go in pairs(elemsBinder.goods or {}) do
        local award = data.award[idx]
        if award then
            go:SetActive(true)
            local item_cfg = Configuration.item_config[award.itemId]
            if item_cfg then
                local ele = CommonHelper.GetUIElemBinder(go)
                ele.num.text = award.count
                ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                ele.icon.transform.localScale = cache_vec3:Set(0.5,0.5,0.5)
                ele.icon:SetNativeSize()
            end
        else
            go:SetActive(false)
        end
    end
    elemsBinder.name.text = string.format(i18NStr["ACTIVITY_ACTION_"..data.action],data.awardTimes)
    elemsBinder.done:SetActive(data.status == TaskStatus.Received)
    elemsBinder.recBtn:SetActive(data.status == TaskStatus.Finish)
    elemsBinder.lockedBtn:SetActive(data.status ~= TaskStatus.Received and data.status ~= TaskStatus.Finish)
end

function M:OnClickGoods(go,item_info,idx)
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
    local data = item_info.data
    if data == nil then
        return
    end
    log("the data is %s",TableUtil.ToString(data))
    local award = data.award[idx]
    if award then
        local id = award.itemId
        local num = award.count
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position) 
    end
end

function M:OnClickTaskRec(go,item_info)
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
    local data = item_info.data
    if data == nil then
        return
    end
    self.moGameModel:rainMemReceiveRewardAward(self.activityId,data.id,1)
end

function M:OnClickClose()
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
    local uiElemsBinder = self.uiElemsBinder
    if uiElemsBinder.animator then
        uiElemsBinder.animator:Play("close_common")
        self:DelayClose(GameParam.NormalPopDelayTime)
    else
        self:Close()
    end
end

function M:OnRainMemRewardProgress(data,req_data)
    local reward_data = self.moGameModel:GetRewardData()
    if reward_data == nil then
        return
    end
    reward_data = self:SortList(reward_data)
    self.reward_list_view:UpdateListData(reward_data)
end


function M:OnRainMemReceiveRewardAward(data,req_data,reward_data)
    if reward_data and  #reward_data > 0 then
        CommonHelper.ShowReward(reward_data)
    end
    local task_list = self.moGameModel:GetRewardData()
    if task_list == nil then
        return
    end
    task_list = self:SortList(task_list)
    self.reward_list_view:ReloadDatas(task_list)
end

function M:SortList(task_list_data)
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


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title.text = i18NStr.act_mor_sugoroku_story_bonus
    local reward_ele = CommonHelper.GetUIElemBinder(uiElemsBinder.rewardItem)
    reward_ele.recTxt.text = i18NStr.act_mor_diary_button1
    LocalizationUtil.UpdateUILanguage(reward_ele)
end

return M
