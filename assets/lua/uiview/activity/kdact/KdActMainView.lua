--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/07/31 18:20:11
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M          = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder  = self.uiElemsBinder
    self.kDModel         = GameModules.ModelMgr:GetModel(EModelType.KDModel)
    self.activityModel   = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.bagpackModel    = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.activity_id     = 0
    self.activity_data   = nil
    self.timerTable      = nil
end

function M:OnShow(activity_data)
    local uiElemsBinder = self.uiElemsBinder
    if activity_data == nil then
        activity_data = self.activityModel:GetActivityData(EnumDefine.ActivityType.MemoryMahjong)
    end
    self.timerTable = TimerTable.new()
    self.activity_id = activity_data.activityId
    self.kDModel:kdzyActivityInfo(self.activity_id)
    self:PlayActBGM()
    self:OnCurrencyChange()
    GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskAction.ViewKDMain)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipBtn,self.OnClickTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.helpBtn,self.OnClickHelp)
    UITools.AddSelfClickHandle(self,uiElemsBinder.shopBtn,self.OnClickShop)
    UITools.AddSelfClickHandle(self,uiElemsBinder.gameBtn,self.OnClickGame)
    UITools.AddSelfClickHandle(self,uiElemsBinder.taskBtn,self.OnClickTask)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.currencyBtn,self.OnClickCurrency)
    -- UITools.AddSelfClickHandle(self,uiElemsBinder.currencyTipBtn,self.OnClickCurrencyTip)
    uiElemsBinder.infoMaskEv.onPointEvent = function()
        uiElemsBinder.infoMask:SetActive(false)
    end
    --网络事件
    Event.AddSelfListener(self, NetEvt.cmd_activity_task_finish, self.OnCMDActivityTaskFinish)
    Event.AddSelfListener(self, NetEvt.kdzyActivityInfo, self.OnKdzyActivityInfo)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCurrencyChange)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickTip()
    
    UIHelper.ShowView(UIViewDef.MemoryMahjongRule)
end

function M:OnClickHelp()

    UIHelper.ShowView(UIViewDef.KdActGuide)
end

function M:OnClickShop()
    UIHelper.ShowView(UIViewDef.KdActShop,self.activity_id)
    CommonHelper.GameFlowLog("activity_kakegurui_store_click")
end

function M:OnClickTask()
    UIHelper.ShowView(UIViewDef.KdActTask,self.activity_id)
    CommonHelper.GameFlowLog("activity_kakegurui_quests_click")
end

function M:OnClickGame()
    CommonHelper.GameFlowLog("activity_kakegurui_entrance_click")
    UIHelper.ShowView(UIViewDef.MemoryMahjongEnter,self.activity_id) 
end

function M:PlayActBGM()
    local bg_name = "bgm_rank_KD"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayActBgMusic(bg_name)
        local as = SoundManager.getAudioSourceByAudioName(bg_name)
           local audio_volume = SoundManager.GetVolume(SoundCtrlType.BgMusic)
           csharp.soundMgr:SetSoundVolume(SoundType.back, 0)
           csharp.Util.DOTweenFloatTo(function(x)
            csharp.soundMgr:SetSoundVolume(SoundType.back, x)
        end,0,audio_volume,1.5)
        
    end
end

function M:OnClickClose()
    CommonHelper.GameFlowLog("activity_sg_home_btn_back_click")
    self:Close()
end

function M:OnClickCurrencyTip(go)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.infoMask:SetActive(true)
end

function M:OnClickCurrency(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.KDActCoin], pos)
    CommonHelper.GameFlowLog("activity_sg_home_btn_token_info_click")
end

function M:OnCurrencyChange()
    local uiElemsBinder = self.uiElemsBinder
    local cnt = self.bagpackModel:GetItemNum(EnumDefine.ItemID.KDActCoin)
    uiElemsBinder.currencyNum.text = FormatUtil.FormatThreeNum(cnt)
end

function M:OnKdzyActivityInfo()
    local main_data = self.kDModel:GetMainPageData()
    if main_data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.taskBtnRed:SetActive(main_data.redPointTask)
    uiElemsBinder.gameBtnRed:SetActive(main_data.redPointGame)
    uiElemsBinder.shopBtnRed:SetActive(main_data.redPointExchange)
end

function M:OnCMDActivityTaskFinish()
    self.kDModel:kdzyActivityInfo(self.activity_id)
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    local audio_volume = SoundManager.GetVolume(SoundCtrlType.BgMusic)
    csharp.soundMgr:SetSoundVolume(SoundType.back, audio_volume)
    self.activityModel:activityList()
    GameHelper.PlayDefaultBGM()
end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    local msg1 = i18NStr.act_kakegurui_event_rule_text_1 or ""
    local msg2 = i18NStr.act_kakegurui_event_rule_text_12 or ""
    uiElemsBinder.infoContent.text = msg1..msg2
end

return M
