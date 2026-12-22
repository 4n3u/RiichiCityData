local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M          = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.activityModel   = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.bagpackModel    = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.anni35rdModel   = GameModules.ModelMgr:GetModel(EModelType.Anniversary35rdModel)
    self.activity_id     = 0
    self.curTime         = 0
    self.activity_data   = nil
    self.is_activity_end = false
    self.refresh_ex_show = false
    self.timerTable      = nil
    self.cur_spine_state = nil
end

function M:OnShow(activity_data)
    local uiElemsBinder    = self.uiElemsBinder

    if activity_data == nil then
        activity_data = self.activityModel:GetActivityData(EnumDefine.ActivityType.Anniversary35rd)
    end
    self.timerTable  = TimerTable.new()
    self.activity_id = activity_data.activityId
    self.activityModel:activityList()
    self.anni35rdModel:anniversary35Info(self.activity_id)
    self:OnCurrencyChange()
    self:OnAnniversaryInfo()
    self:PlayActBGM()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.backBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn,   self.OnClickTip)
    UITools.AddSelfClickHandle(self, uiElemsBinder.helpBtn,  self.OnClickHelp)
    UITools.AddSelfClickHandle(self, uiElemsBinder.gameBtn,  self.OnClickGame)
    UITools.AddSelfClickHandle(self, uiElemsBinder.taskBtn,  self.OnClickTask)
    UITools.AddSelfClickHandle(self, uiElemsBinder.storyBtn, self.OnClickStory)
    UITools.AddSelfClickHandle(self, uiElemsBinder.shopBtn,  self.OnClickShop)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBg, self.OnClickCurrency)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCurrencyChange)
    Event.AddSelfListener(self, NetEvt.anniversary35Info, self.OnAnniversaryInfo)
    Event.AddSelfListener(self,InternalEvt.anniversary35ChangeBg,self.OnAnniversary35ChangeBg)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickTip()
    UIHelper.ShowView(UIViewDef.Anniversary35rdAct,0)
    CommonHelper.GameFlowLog("activity_35rd_rule_display")
    
end

function M:OnClickHelp()
    UIHelper.ShowView(UIViewDef.Anniversary35rdGuide)
    CommonHelper.GameFlowLog("activity_35rd_info_display")
end

function M:OnClickGame()
    UIHelper.ShowView(UIViewDef.Anniversary35rdGame,self.activity_id)
    CommonHelper.GameFlowLog("activity_35rd_game_display")
end

function M:OnClickTask()
    UIHelper.ShowView(UIViewDef.Anniversary35rdTask,self.activity_id)
    CommonHelper.GameFlowLog("activity_35rd_task_display")
end

function M:OnClickStory()
    UIHelper.ShowView(UIViewDef.Anniversary35rdStory,self.activity_id)
    CommonHelper.GameFlowLog("activity_35rd_story_display")
end

function M:OnClickShop()
    UIHelper.ShowView(UIViewDef.Anniversary35rdShop,self.activity_id)
    CommonHelper.GameFlowLog("activity_35rd_store_display")
end

function M:OnClickCurrency(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    pos.x = pos.x - 0.15
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.item_des_10090, pos)
end

--刷新货币数量
function M:OnCurrencyChange()
    local uiElemsBinder = self.uiElemsBinder
    local cnt = self.bagpackModel:GetItemNum(EnumDefine.ItemID.Anni35rdAct)
    uiElemsBinder.currencyNum.text = FormatUtil.FormatThreeNum(cnt)
end

function M:OnAnniversaryInfo()
    local main_page_data = self.anni35rdModel:GetMainPageData()
    if main_page_data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.shopRed:SetActive(main_page_data.redPointShop)
    uiElemsBinder.taskRed:SetActive(main_page_data.redPointTask)
    uiElemsBinder.storyRed:SetActive(main_page_data.redPointLevel)
    uiElemsBinder.gameRed:SetActive(main_page_data.redPointGame)

    local new_state = 1
    local animation_name = "IDLE1"
    if main_page_data.IsFinishLevel then
        animation_name = "IDLE2"
        new_state = 2
    end
    if self.cur_spine_state ~= new_state then
        self.cur_spine_state = new_state
        if new_state == 2 then
            uiElemsBinder.spine2:SetActive(true)
            uiElemsBinder.spine1:SetActive(false)
        else
            uiElemsBinder.spine2:SetActive(false)
            uiElemsBinder.spine1:SetActive(true)
        end
    end
end

function M:OnAnniversary35ChangeBg()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.spine2:SetActive(true)
    uiElemsBinder.spine1:SetActive(false)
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
    self.anni35rdModel:ComeHome()
end

function M:PlayActBGM()
    local bg_name = "bgm_event_35rd_main"
    if not SoundManager.IsPlayBgMusic(bg_name) then
        SoundManager.PlayBgMusic(bg_name)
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
    uiElemsBinder.actTime.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_3_5anniv_time)
end

return M
