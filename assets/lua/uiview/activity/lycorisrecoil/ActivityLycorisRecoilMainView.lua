--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/8/1 10:28:38
    Comment:    
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local act_bgm_music = "lycori_bgm"

local Lv2SpriteName = {
    [1] = "center_detection_level_detection_c",
    [2] = "center_detection_level_detection_b",
    [3] = "center_detection_level_detection_a",
    [4] = "center_detection_level_detection_s"
}

local get_time_str1 = function(timestamp)

    return os.date("%m.%d", timestamp)
end

local get_time_str2 = function(time_stamp)
    return os.date("%m.%d %H:%M", timestamp)
end

function M:ctor()
    
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.lycorisRecoilModel = GameModules.ModelMgr:GetModel(EModelType.LycorisRecoilModel)
    self.count_down_timer = nil
    self.is_activity_end = false
    self.refresh_ex_show = false
    self.cur_time = 0 
    self.activity_data = nil
    self.activity_id = nil
end

function M:OnShow(activity_data,is_open_game)
    if activity_data == nil then
       self:Close()
       return
    end

    local imgTran = self.uiElemsBinder.gameBtn.transform:Find("Image")
    local imgMaskTran = self.uiElemsBinder.gameBtn.transform:Find("ImageMask")
    imgTran:GetComponent("Image"):SetNativeSize()
    imgMaskTran:GetComponent("Image"):SetNativeSize()

    
    --第一次进入
    if not self.lycorisRecoilModel:GetIsPlayOpenAim() then
        UIHelper.ShowView(UIViewDef.ActivityLycorisRecoilStart,function()
            self.uiElemsBinder.animRoot:Play("")
            self.uiElemsBinder.animRoot:Play("ActivityLycorisRecoilMainPanel")
        end)
        self.lycorisRecoilModel:SetPlayOpenAimDone()
    end
    self.cur_time = activity_data.currentTime
    self.timerTable = TimerTable.new()
    self.activity_data = activity_data
    self.activity_id = activity_data.activityId
    self:PlayActBGM()
    if activity_data.currentTime >= activity_data.endTime then
        self.refresh_ex_show = true
        self.lycorisRecoilModel:SetIsExTime(true)
    end
    self.activityModel:activityList()
    self.lycorisRecoilModel:tenHouInfo(self.activity_id)
    self:OnTenHouInfo()
    if is_open_game then
        self:OnClickGame()
    end



end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTip)
    UITools.AddSelfClickHandle(self, uiElemsBinder.taskBtn, self.OnClickTask)
    UITools.AddSelfClickHandle(self, uiElemsBinder.gameBtn, self.OnClickGame)
    UITools.AddSelfClickHandle(self, uiElemsBinder.interBtn, self.OnClickIntelligence)
    UITools.AddSelfClickHandle(self, uiElemsBinder.supplyBtn, self.OnClickScore)
    UITools.AddSelfClickHandle(self, uiElemsBinder.addCurrencyBtn, self.OnClickAddCurrency)
    UITools.AddSelfClickHandle(self, uiElemsBinder.infoMask, self.OnClickInfoMask)

    ---------------------------------------------------------------------
    Event.AddSelfListener(self, NetEvt.activityList, self.OnActivityList)
    Event.AddSelfListener(self, InternalEvt.tenHouInfo, self.OnTenHouInfo)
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
        SoundManager.PlayWithPath(EResType.Audios_lycorisrecoil, bg_name, SoundType.back, true)
    end     
end

-------------------------------------------------------

function M:OnClickClose()
    self:Close()
end

function M:OnClickTask()

    CommonHelper.GameFlowLog("activity_lycoris_quests_click")
    UIHelper.ShowView(UIViewDef.ActivityLycorisRecoilTask,self.activity_data)
end

function M:OnClickScore()
    CommonHelper.GameFlowLog("activity_lycoris_rewards_click")
    UIHelper.ShowView(UIViewDef.ActivityLycorisRecoilSupply,self.activity_data)
end

function M:OnClickGame()
    CommonHelper.GameFlowLog("activity_lycoris_game_click")
    UIHelper.ShowView(UIViewDef.ActivityLycorisRecoilGame,self.activity_data)
    self.lycorisRecoilModel:SetIsViewGame()
    self:OnTenHouInfo()
end

function M:OnClickIntelligence()
    CommonHelper.GameFlowLog("activity_lycoris_gift_click")
    UIHelper.ShowView(UIViewDef.ActivityLycorisRecoilIntelligence,self.activity_data)
end

function M:OnClickTip()

    UIHelper.ShowView(UIViewDef.ActivityLycorisRecoilTip,i18NStr.act_lycoris_help_all)
end

function M:OnClickAddCurrency()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.infoMask:SetActive(true)
end

function M:OnClickInfoMask()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.infoMask:SetActive(false)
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
                    self.lycorisRecoilModel:SetIsExTime(true)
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

    if UIHelper.IsViewShow(UIViewDef.ActivityLycorisRecoilStart) then
        UIHelper.HideView(UIViewDef.ActivityLycorisRecoilStart)
    end
    if UIHelper.IsViewShow(UIViewDef.ActivityLycorisRecoilTask) then
        UIHelper.HideView(UIViewDef.ActivityLycorisRecoilTask)
    end
    if UIHelper.IsViewShow(UIViewDef.ActivityLycorisRecoilGame) then
        UIHelper.HideView(UIViewDef.ActivityLycorisRecoilGame)
    end
    if UIHelper.IsViewShow(UIViewDef.ActivityLycorisRecoilSupply) then
        UIHelper.HideView(UIViewDef.ActivityLycorisRecoilSupply)
    end
    if UIHelper.IsViewShow(UIViewDef.ActivityLycorisRecoilTip) then
        UIHelper.HideView(UIViewDef.ActivityLycorisRecoilTip)
    end
    if UIHelper.IsViewShow(UIViewDef.ActivityLycorisRecoilIntelligence) then
        UIHelper.HideView(UIViewDef.ActivityLycorisRecoilIntelligence)
    end
    if UIHelper.IsViewShow(UIViewDef.ActivityLycorisRecoilFriendRank) then
        UIHelper.HideView(UIViewDef.ActivityLycorisRecoilFriendRank)
    end
    if UIHelper.IsViewShow(UIViewDef.ActivityLycorisRecoilFriendRank) then
        UIHelper.HideView(UIViewDef.ActivityLycorisRecoilFriendRank)
    end
    CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
    self:Close()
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

function M:OnTenHouInfo(data,req_data)
    local main_page_data = self.lycorisRecoilModel:GetMainPageData()
    if main_page_data == nil then
        return 
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.infoTxt.text = i18NStr.act_lycoris_btn_grade
    uiElemsBinder.lvIcon.sprite =  self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityLycorisRecoilTask",Lv2SpriteName[main_page_data.level])
    uiElemsBinder.currencyNum.text = main_page_data.bullet
    --刷新红点
    local is_view_game = not self.lycorisRecoilModel:GetIsViewGame()
    uiElemsBinder.gameRedPoint:SetActive(main_page_data.gameRedPoint or is_view_game)
    uiElemsBinder.interRedPoint:SetActive(main_page_data.decodeRedPoint) 
    uiElemsBinder.supplyRedPoint:SetActive(main_page_data.supplyRedPoint) 
    uiElemsBinder.taskRedPoint:SetActive(main_page_data.taskRedPoint) 
end

-------------------------------------------------------

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.infoContent.text = i18NStr.act_lycoris_tip_001
    if LocalizationUtil.GetLanguage() == LanguageType.English then
        uiElemsBinder.infoContent.fontSize = 24
    end
    uiElemsBinder.taskTitle.text = i18NStr.act_lycoris_btn_001
    uiElemsBinder.timeTxt.text = DateUtil.TransLocalTimeByStr(i18NStr.act_lycoris_time)
    
    if LocalizationUtil.GetLanguage() == LanguageType.English then
        uiElemsBinder.logo_linkage.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityLycorisRecoilMain","lefttop_logo_linkage_en")
    else
        uiElemsBinder.logo_linkage.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityLycorisRecoilMain","lefttop_logo_linkage")
    end

end

return M
