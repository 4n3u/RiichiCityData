--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/02/17 10:28:38
    Comment:    
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local cache_vec2 = Vector2.New(0, 0)

local reward_progress = {
    [1] = "25%",
    [2] = "50%",
    [3] = "75%",
    [4] = "100%"
}

local Status2Icon = {
    [EnumDefine.TaskStatus.Todo] = "center_reward_progress_award_icon_1",
    [EnumDefine.TaskStatus.Finish] = "center_reward_progress_award_icon_selected",
    [EnumDefine.TaskStatus.Received] = "center_reward_progress_award_icon_received",
}
local get_time_show = function(time_stamp)

    if time_stamp == 0 then
        return "——"
    else
       return DateUtil.FormatTime2HMS(time_stamp)
    end
end

local keepDecimalTest = function(num, n)
    if type(num) ~= "number" then
        return num    
    end
    n = n or 2
    local nDeci = 10 ^ n
    local nTemp = math.floor(num * nDeci)
    local nRet = nTemp / nDeci
    return nRet
end

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.lycorisRecoilModel = GameModules.ModelMgr:GetModel(EModelType.LycorisRecoilModel)
    self.activity_id = nil
    self.activity_data = nil
    self.is_can_rec = false
end

function M:OnShow(activity_data)
    if activity_data == nil then
       self:Close()
       return
    end
    self.activity_data = activity_data
    self.activity_id = activity_data.activityId
    self.lycorisRecoilModel:tenHouGameInfo(self.activity_id)
    self:OnTenHouGameInfo()
end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.homeBtn, self.OnClickHome)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTip)
    UITools.AddSelfClickHandle(self, uiElemsBinder.startBtn, self.OnClickStart)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rankBtn, self.OnClickRank)

    for idx,sp in ipairs(uiElemsBinder.rewards or {}) do
        UITools.AddSelfClickHandle(self, sp.gameObject, self.OnClickGoods,idx)
    end
    ---------------------NET_EVENT--------------------
    Event.AddSelfListener(self, InternalEvt.tenHouGameInfo, self.OnTenHouGameInfo)
    Event.AddSelfListener(self, InternalEvt.tenHouReceiveTaskAward, self.OnTenHouReceiveTaskAward)
    Event.AddSelfListener(self, InternalEvt.twoPlayerSign, self.OnTwoPlayerSign)

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.is_can_rec and self.lycorisRecoilModel:GetIsActEnd() == false then
        self.lycorisRecoilModel:tenHouInfo(self.activity_id)
    end
    self.lycorisRecoilModel:SetCanSign(true)
end

--界面销毁
function M:OnDestroy()
  
end
--------------------------------------------------------------

function M:OnClickClose()
    self:Close()
end

function M:OnClickTip()
    UIHelper.ShowView(UIViewDef.ActivityLycorisRecoilGameTip,i18NStr.act_lycoris_help_005)
end

function M:OnClickHome()

    if UIHelper.IsViewShow(UIViewDef.ActivityLycorisRecoilMain) then
       UIHelper.HideView(UIViewDef.ActivityLycorisRecoilMain)
    end
    self:Close()
end

function M:OnClickRank()
    UIHelper.ShowView(UIViewDef.ActivityLycorisRecoilFriendRank,self.activity_data)
end

function M:OnClickStart()
    -- CommonHelper.ShowTips("特邀选手准备中，请稍后再试")
    CommonHelper.GameFlowLog("activity_lycoris_start_click")
    if self.lycorisRecoilModel:GetCanSign() then
        self.lycorisRecoilModel:twoPlayerSign()
    end
end

function M:OnClickGoods(go,idx)
    local game_data = self.lycorisRecoilModel:GetGameData()
    if game_data == nil then
        return
    end
    local task_data = game_data.progressList[idx]
    if task_data.status == EnumDefine.TaskStatus.Finish then
        self.lycorisRecoilModel:tenHouReceiveTaskAward(self.activity_id,task_data.id,4)
        return 
    end
    log("the task data is %s",TableUtil.ToString(task_data))
    local progress = reward_progress[idx]
    UIHelper.ShowView(UIViewDef.RewardPackagePreview,task_data,progress,go.transform.position)
end
--------------------------------------------------------------

function M:OnTenHouGameInfo(data,req_data)
    local game_data = self.lycorisRecoilModel:GetGameData()
    if game_data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    --最快通关时间
    local time_str = get_time_show(game_data.fastPlaySecs) 
    uiElemsBinder.passTime.text = string.format(i18NStr.act_lycoris_game_time,time_str)
    --修改进度显示
    local precent = math.min(game_data.times/game_data.progressList[4].awardTimes,1)
    if precent > 0 then
        uiElemsBinder.awardSlider.value = math.max(precent,0.01)
    else
        uiElemsBinder.awardSlider.value = precent
    end
    self:RefreshProgress(precent)
    self:RefreshRewards()
end

function M:RefreshRewards()
    local uiElemsBinder = self.uiElemsBinder
    local game_data = self.lycorisRecoilModel:GetGameData()
    if game_data == nil then
        return
    end
    for idx,img in pairs(uiElemsBinder.rewards or {}) do
        local task_data = game_data.progressList[idx]
        local spr_name = Status2Icon[task_data.status]
        img.sprite =  self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityLycorisRecoilGame",spr_name)
        img:SetNativeSize()
    end
end

function M:OnTenHouReceiveTaskAward(data,req_data,rewards)
    if rewards and #rewards > 0 then
        CommonHelper.ShowReward(rewards)
    end
    self.is_can_rec = true
    self:RefreshRewards()
end

function M:OnTwoPlayerSign()

end

function M:RefreshProgress(precent)
    local uiElemsBinder = self.uiElemsBinder
    local total_with = 732 
    local run_dis = total_with * precent 
    uiElemsBinder.dialog.gameObject:SetActive(true)
    uiElemsBinder.dialog.anchoredPosition = cache_vec2:Set(run_dis,67)
    uiElemsBinder.precent.text = keepDecimalTest(precent * 100).."%"
end

--------------------------------------------------------------

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.serverTxt.text = i18NStr.act_lycoris_game_tip_001
    uiElemsBinder.startTxt.text = i18NStr.act_lycoris_game_btn_001
end

return M
