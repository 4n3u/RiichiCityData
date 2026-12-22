--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/11/27 10:28:38
    Comment:    
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local act_bgm_music = "magic_realm_bgm"

function M:ctor()
    
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.magicRealmModel = GameModules.ModelMgr:GetModel(EModelType.MagicRealmModel)
    self.count_down_timer = nil
    self.is_activity_end = false
    self.refresh_ex_show = false
    self.cur_time = 0 
    self.activity_data = nil
    self.activity_id = nil
end

function M:OnShow(activity_data)
    if activity_data == nil then
       self:Close()
       return
    end
    self.cur_time = activity_data.currentTime
    self.timerTable = TimerTable.new()
    self.activity_data = activity_data
    self.activity_id = activity_data.activityId
    self:PlayActBGM()
    local uiElemsBinder = self.uiElemsBinder
    if activity_data.currentTime >= activity_data.endTime then
        self.refresh_ex_show = true
        self.magicRealmModel:SetIsExTime(true)
        uiElemsBinder.timeDesc.text = DateUtil.TransLocalTimeByStr(i18NStr.act_xmas2023_time_02)
    else
        uiElemsBinder.timeDesc.text = DateUtil.TransLocalTimeByStr(i18NStr.act_xmas2023_time_01)
    end

    if LocalizationUtil.GetLanguage() == LanguageType.Japanese then
        uiElemsBinder.timeDesc.transform.localPosition = Vector3.New(168.4047,-128,0)
    elseif LocalizationUtil.GetLanguage() == LanguageType.English then
        uiElemsBinder.timeDesc.transform.localPosition = Vector3.New(124,-128,0)
    elseif LocalizationUtil.GetLanguage() == LanguageType.Korean then
        uiElemsBinder.timeDesc.transform.localPosition = Vector3.New(161,-126.5,0)
    elseif LocalizationUtil.GetLanguage() == LanguageType.ChineseTraditional then
        uiElemsBinder.timeDesc.transform.localPosition = Vector3.New(168.4047,-130,0)
    end

    self.activityModel:activityList()
    --是否播放开场
    local is_play_open = self.magicRealmModel:GetFirstEnterAct()
    if is_play_open then
        UIHelper.ShowView(UIViewDef.ActivityMagicRealmStory)
        self.magicRealmModel:SetFirstEnterActDone()
    end
    self:OnXmasV2Info()
    self.magicRealmModel:xmasV2Info(self.activity_id)

    self:PlayActBGM()
end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTip)
    UITools.AddSelfClickHandle(self, uiElemsBinder.taskBtn, self.OnClickTask)
    UITools.AddSelfClickHandle(self, uiElemsBinder.gameBtn, self.OnClickGame)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBtn, self.OnClickCurrency)
    UITools.AddSelfClickHandle(self, uiElemsBinder.pocketBtn, self.OnClickPocket)
    UITools.AddSelfClickHandle(self, uiElemsBinder.helpMask, self.OnClickHelpMask)
    ---------------------------------------------------------------------
    Event.AddSelfListener(self, NetEvt.activityList, self.OnActivityList)
    Event.AddSelfListener(self, InternalEvt.xmasV2Info, self.OnXmasV2Info)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.activityModel:activityList()
    GameHelper.PlayDefaultBGM()
end

--界面销毁
function M:OnDestroy()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopCountDownTimer()
end
---------------------------------------------------------------------

function M:PlayActBGM()
    local bg_name = act_bgm_music
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath(EResType.Audios_minigame, bg_name, SoundType.back, true)
    end     
end

-------------------------------------------------------

function M:OnClickClose()
    self:Close()
end

function M:OnClickTask()
    UIHelper.ShowView(UIViewDef.ActivityMagicRealmTask,self.activity_id)
    CommonHelper.GameFlowLog("activity_Xmas2023_quests_click")
end

function M:OnClickGame()
    UIHelper.ShowView(UIViewDef.MiniGameSimulatedEnter,self.activity_id)
    CommonHelper.GameFlowLog("activity_Xmas2023_game_click")
end

function M:OnClickPocket()
    UIHelper.ShowView(UIViewDef.ActivityMagicRealmPocket,self.activity_id)
    CommonHelper.GameFlowLog("activity_Xmas2023_gift_click")
end

function M:OnClickHelpMask()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.helpMask:SetActive(false)
    uiElemsBinder.helpNode:SetActive(false)
end

function M:OnClickTip()
    UIHelper.ShowView(UIViewDef.ActivityMagicRealmTip)
end

function M:OnClickCurrency(go)
    local uiElemsBinder = self.uiElemsBinder
    local state = uiElemsBinder.helpMask.activeSelf
    uiElemsBinder.helpMask:SetActive(not state)
    uiElemsBinder.helpNode:SetActive(not state)
end

-------------------------------------------------------
function M:GetCurTime()
    return self.cur_time
end

function M:StopCountDownTimer()
    if self.count_down_timer then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end
end

function M:StartCountDown()
    if not self.is_activity_end then
        local aim_act = self.activityModel:GetAimActivity(self.activity_id)
        if aim_act then
            self:StopCountDownTimer()
            self.cur_time = aim_act.currentTime
            self.count_down_timer = self.timerTable:Append(function()
                self.cur_time = self.cur_time + 1
                if self.cur_time >= aim_act.endTime and self.refresh_ex_show == false then
                    self.refresh_ex_show = true
                    self.magicRealmModel:SetIsExTime(true)
                    self.uiElemsBinder.timeDesc.text = DateUtil.TransLocalTimeByStr(i18NStr.act_xmas2023_time_02)
                end
                if self.cur_time >= aim_act.receiveEndTime then
                    self.is_activity_end = true
                    self:StopCountDownTimer()
                    self:ShowActEndNotice()
                end
            end,1,-1)
        end
    end
end

function M:ShowActEndNotice()
    CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
    self.magicRealmModel:ComeHome()
end

function M:OnActivityList(data,req_data)
    local data = self.activityModel:GetAimActivity(self.activity_id)
    if data then
        self.activity_data = data
        self:StartCountDown()
    else
        self:ShowActEndNotice()
    end
end

function M:OnXmasV2Info(data,req_data)
    local main_page_data = self.magicRealmModel:GetMainPageData()
    if main_page_data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.currencyNum.text = main_page_data.magicCoupon
    uiElemsBinder.pocketRedPoint:SetActive(main_page_data.redPointPocket)
    uiElemsBinder.gameRedPoint:SetActive(main_page_data.redPointGame)
    uiElemsBinder.taskRedPoint:SetActive(main_page_data.redPointTask)
end

-------------------------------------------------------

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.helpContent.text = i18NStr.act_xmas2023_tip_002
    local lang_type = LocalizationUtil.GetLanguage()
    if lang_type == LanguageType.English then
        uiElemsBinder.helpContent.fontSize = 20
    else
        uiElemsBinder.helpContent.fontSize = 25
    end
end

return M
