--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/08/06 18:20:11
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M          = class(UIViewBase)

local BgmCfg = {
    HavePeople = "BGM_SG_HumamCommunity",
    NoPeople = "BGM_SG_GateOfSteiner",
}

local act_item_id = 10074

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.sgProwlerModel  = GameModules.ModelMgr:GetModel(EModelType.SgProwlerModel)
    self.activityModel   = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.bagpackModel    = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.tipBinder       = CommonHelper.GetUIElemBinder(uiElemsBinder.ruleTipPanel)
    self.activity_id     = 0
    self.activity_data   = nil
    self.is_activity_end = false
    self.curTime         = 0
    self.refresh_ex_show = false
    self.timerTable      = nil
end

function M:OnShow(activity_data)
    local uiElemsBinder = self.uiElemsBinder
    self.timerTable = TimerTable.new()
    self.activity_id = activity_data.activityId
    self.activityModel:activityList()
    self.sgProwlerModel:sgInfo(self.activity_id,true)
    self:OnItemUpdate()
    self:PlayActBGM()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipBtn,self.OnClickTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.watchBtn,self.OnClickWatch)
    UITools.AddSelfClickHandle(self,uiElemsBinder.helpBtn,self.OnClickHelp)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.walkBtn,self.OnClickWalk)
    UITools.AddSelfClickHandle(self,uiElemsBinder.gameBtn,self.OnClickGame)
    UITools.AddSelfClickHandle(self,uiElemsBinder.currencyTipBtn,self.OnClickCurrencyTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.currencyBg,self.OnClickCurrencyBg)

    local tipBinder = self.tipBinder
    tipBinder.trigger.onPointEvent = function()
        tipBinder.go:SetActive(false)
    end

    --网络事件
    Event.AddSelfListener(self, NetEvt.activityList, self.OnActivityList)
    Event.AddSelfListener(self, NetEvt.activity_main_page_info, self.OnActivityMainPageInfo)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnItemUpdate)
    Event.AddSelfListener(self, NetEvt.sgReceiveTaskAward, self.OnSgReceiveTaskAward)
    Event.AddSelfListener(self, NetEvt.sgDoneStory, self.OnSgDoneStory)

    --内部事件
    Event.AddSelfListener(self, InternalEvt.on_sg_trigger_display, self.OnSgTriggerDisplay)
    Event.AddSelfListener(self, InternalEvt.on_sg_page_router, self.OnSgPageRouter)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickTip()
    CommonHelper.GameFlowLog("activity_sg_home_btn_rule_click")
    UIHelper.ShowView(UIViewDef.ActivitySgTip,1)
end

function M:OnClickWatch()
    CommonHelper.GameFlowLog("activity_sg_home_btn_story_click")
    UIHelper.ShowView(UIViewDef.ActivitySgWatch,self.activity_id)
end

function M:OnClickHelp()
    CommonHelper.GameFlowLog("activity_sg_home_btn_info_click")
    UIHelper.ShowView(UIViewDef.ActivitySgGuide,1)
end

function M:OnClickClose()
    
    CommonHelper.GameFlowLog("activity_sg_home_btn_back_click")
    self:Close()
end

function M:OnClickWalk()
    CommonHelper.GameFlowLog("activity_sg_home_btn_grid_click")
    UIHelper.ShowView(UIViewDef.ActivitySgWalking,self.activity_id)
end

function M:OnClickGame()
    CommonHelper.GameFlowLog("activity_sg_home_btn_game_click")
    UIHelper.ShowView(UIViewDef.ActivitySgGameEnter,self.activity_id)
end

function M:OnClickCurrencyTip(go)

    local tipBinder = self.tipBinder
    tipBinder.go:SetActive(true)
end

function M:OnClickCurrencyBg(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..act_item_id], pos)
    CommonHelper.GameFlowLog("activity_sg_home_btn_token_info_click")
end

function M:OnActivityList()

    local data = self.activityModel:GetAimActivity(self.activity_id)
    if data then
        self.activity_data = data
        self:StartCountDown()
    else
        self:ShowActEndNotice()
    end
end

function M:OnActivityMainPageInfo(data,req_data)
    local main_page_data = self.sgProwlerModel:GetMainPageData()
    if main_page_data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.gameRedPoint:SetActive(main_page_data.redPointGame)
    uiElemsBinder.walkRedPoint:SetActive(main_page_data.redPointTask)
    if main_page_data.isFirst then
        CommonHelper.GameFlowLog("activity_sg_home_frist_state_trigger")
        main_page_data.isFirst = false
        self.sgProwlerModel:sgDoneStory(self.activity_id,800801)
        UIHelper.ShowView(UIViewDef.ActivitySgGuide,1,function()
            self:TryPlayEndStory(req_data)
        end)
    else
        self:TryPlayEndStory(req_data)
    end
end

function M:TryPlayEndStory(req_data)
    local main_page_data = self.sgProwlerModel:GetMainPageData()
    if main_page_data == nil  then
        return
    end
    if  req_data == nil or ( not req_data.from_main) then
        return
    end
    --接着触发下一个
    if main_page_data.endStoryShow then
        main_page_data.endStoryShow = false
        self.sgProwlerModel:sgDoneStory(self.activity_id,800828)
        local story_name = "story_"..800828
        CommonHelper.PlayStoryByFileName(story_name,function (is_skip)

        end,true)
    end
end

function M:OnSgTriggerDisplay(eventId)
    local uiElemsBinder = self.uiElemsBinder
    if eventId == 5 then
        -- 活动主界面变更为【无人】
        uiElemsBinder.sgkv:SetActive(false)
    end
    if eventId == 6 then
        -- 活动主界面变更为【正常】
        uiElemsBinder.sgkv:SetActive(true)
    end
end

function M:OnSgPageRouter(router_idx)
    if router_idx == 1 then
        self:PlayActBGM()
    end
end

function M:OnSgReceiveTaskAward()
    self.sgProwlerModel:sgInfo(self.activity_id)
end

function M:OnSgDoneStory()
    
end

function M:OnItemUpdate(data)
    local uiElemsBinder = self.uiElemsBinder
    local num = self.bagpackModel:GetItemNum(act_item_id)
    uiElemsBinder.currencyNum.text = num
end

function M:StartCountDown()
    if not self.is_activity_end then
        local aim_act = self.activityModel:GetAimActivity(self.activity_id)
        if aim_act then
            self:StopCountDownTimer()
            self.curTime = aim_act.currentTime - 1
            self.count_down_timer = self.timerTable:Append(function()
                self.curTime = self.curTime + 1
                if self.curTime >= aim_act.endTime and self.refresh_ex_show == false then
                    self.refresh_ex_show = true
                    self.sgProwlerModel:SetIsExTime(true)
                end
                if self.curTime >= aim_act.receiveEndTime then
                    self.is_activity_end = true
                    self:StopCountDownTimer()
                    self:ShowActEndNotice()
                end
            end,1,-1)
        end
    end
end

function M:StopCountDownTimer()
    if self.count_down_timer then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end
end

function M:ShowActEndNotice()
    CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
    self.sgProwlerModel:ComeHome()
end

function M:PlayActBGM()
    local bg_name = BgmCfg.HavePeople
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath("storyBgm", bg_name, SoundType.back, true)
    end  
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.activityModel:activityList()
    self:StopCountDownTimer()
    GameHelper.PlayDefaultBGM()
end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    local tipBinder = self.tipBinder
    local content = (i18NStr.sg_activity_rule_102 or "").."\n"..(i18NStr.sg_activity_rule_103 or "").."\n"..(i18NStr.sg_activity_rule_104 or "")
    tipBinder.content.text = content
    local lan_type = LocalizationUtil.GetLanguage()
  
    if lan_type == LanguageType.English then
        tipBinder.content.fontSize = 22
    else
        tipBinder.content.fontSize = 26
    end
    uiElemsBinder.actTime.text = DateUtil.TransLocalTimeByStr(i18NStr.sg_activity_text_time)
end

return M
