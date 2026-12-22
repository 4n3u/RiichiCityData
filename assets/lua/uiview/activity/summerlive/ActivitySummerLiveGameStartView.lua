--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/4/25 11:08:45
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local reward_progress = {
    [1] = "20%",
    [2] = "40%",
    [3] = "60%",
    [4] = "100%"
}

local keepDecimalTest = function(num, n)
    if type(num) ~= "number" then
        return num    
    end
    
    if num - math.ceil(num) == 0 then
        return math.ceil(num)..".00"
    end
    n = n or 2
    if num < 0 then
        return -(math.abs(num) - math.abs(num) % 0.1 ^ n)
    else
        return num - num % 0.1 ^ n
    end
end

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.summerLiveModel = GameModules.ModelMgr:GetModel(EModelType.SummerLiveModel)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.activity_id = nil
end

function M:OnShow(activity_id)
    self.activity_id = activity_id
    self.summerLiveModel:userLiveGame(self.activity_id)
    self:OnUserLiveGame()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.rankBtn,self.OnClickRank)
    UITools.AddSelfClickHandle(self,uiElemsBinder.startBtn,self.OnClickStart)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipBtn,self.OnClickTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeAllBtn,self.OnClickCloseAll)
    UITools.AddSelfClickHandle(self,uiElemsBinder.homeBtn,self.OnClickHome)
    for idx,go in pairs(uiElemsBinder.rewards or {}) do
        UITools.AddSelfClickHandle(self,go,self.OnClickReward,idx)
    end
    Event.AddSelfListener(self, InternalEvt.userLiveGame, self.OnUserLiveGame)
    Event.AddSelfListener(self, InternalEvt.pointTaskAward, self.OnPointTaskAward)
    
end


--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

function M:OnClickClose()
    self:Close()
    Event.Brocast(InternalEvt.summerLiveGameExit)
end

function M:OnClickCloseAll()
    Event.Brocast(InternalEvt.summerLiveGameExit)
    UIHelper.HideView(UIViewDef.ActivitySummerLiveMain)
    self:Close()
end

function M:OnClickRank()
    UIHelper.ShowView(UIViewDef.ActivitySummerLiveGameRank,self.activity_id)
end

function M:OnClickStart()
    self:Close()
    Event.Brocast(InternalEvt.summerLiveGameStart)
end

function M:OnClickTip()

    UIHelper.ShowView(UIViewDef.ActivitySummerTip,i18NStr.STAR_ACT_RULE_GAME)
end

function M:OnClickHome()
    UIHelper.ShowView(UIViewDef.ActivitySummerTip,i18NStr.STAR_ACT_RULE_GAME)
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickReward(go,idx)
    local data = self.summerLiveModel:GetUserLiveData()
    if data then
        local task_data = data.fullTaskResult.tasks[idx]
        if task_data then     
           if task_data.status == EnumDefine.TaskStatus.Finish then
               local index = idx
               local isFull = true
               self.summerLiveModel:pointTaskAward(self.activity_id,index,isFull,0,index)
           else
               local progress = reward_progress[idx]
               UIHelper.ShowView(UIViewDef.RewardPackagePreview,task_data,progress,go.transform.position)
           end
        end
    end
end

function M:OnUserLiveGame(_,req_data)
    local uiElemsBinder = self.uiElemsBinder
    local data = self.summerLiveModel:GetUserLiveData()
    if data then
        --刷新任务
        local full_data = data.fullTaskResult
        local task_list = full_data.tasks
        local precent =  full_data.curPoint / full_data.maxPoint
        uiElemsBinder.progress.fillAmount = precent
        
        precent = math.min(precent,1)
        uiElemsBinder.bestScore.text = data.point
        uiElemsBinder.rewardTipRtf.gameObject:SetActive(true)
        uiElemsBinder.rewardTipRtf.anchoredPosition = Vector2.New(1261 * precent,-190)
        uiElemsBinder.processTxt.text = keepDecimalTest(precent * 100).."%"

        for idx,go in pairs(uiElemsBinder.rewards or {}) do
            local task_data = task_list[idx]
            local ele = CommonHelper.GetUIElemBinder(go)
            if task_data.status == EnumDefine.TaskStatus.Finish then
                ele.normal:SetActive(true)
                ele.open:SetActive(false)
                ele.redPoint:SetActive(true)
            elseif task_data.status == EnumDefine.TaskStatus.Received then
                ele.normal:SetActive(false)
                ele.open:SetActive(true)
                ele.redPoint:SetActive(false)
            else
                ele.normal:SetActive(true)
                ele.open:SetActive(false)
                ele.redPoint:SetActive(false)
            end
        end
    end
end

function M:OnPointTaskAward(data,req_data)

    if req_data.isFull then
       local data = self.summerLiveModel:GetUserLiveData()
       if data then
            --刷新任务
            local full_data = data.fullTaskResult
            local task_list = full_data.tasks
            local task_data = task_list[req_data.awardIndex]
            if task_data then
                local awards = {}
                for k,v in pairs(task_data.awards or {}) do
                    local award = {itemID = v.itemId, num = v.count, category = v.category}
                    table.insert(awards,award)
                end
                CommonHelper.ShowReward(awards)        
            end
            self.summerLiveModel:userLiveGame(self.activity_id)
            self.summerLiveModel:liveRedPoint(self.activity_id)
       end
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.bestTitle.text = i18NStr.STAR_GAME_BEST_SCORE
    uiElemsBinder.startTxt.text = i18NStr.STAR_GAME_BEGIN
    uiElemsBinder.scoreTxt.text = i18NStr.STAR_ACT_THE_SCORE
    uiElemsBinder.rewardTxt.text = i18NStr.STAR_ALL_PRO
end

return M
