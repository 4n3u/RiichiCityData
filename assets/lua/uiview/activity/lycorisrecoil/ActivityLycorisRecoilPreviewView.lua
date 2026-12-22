--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/8/1 14:31:59
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local goods = {"icon_10007","common_icon_lizhi_tuanzi","common_icon_zhuobu_43"}

local get_day_show = function (timestamp)
    return math.ceil(timestamp / 3600 / 24)
end

function M:ctor()
end

function M:OnInit(viewGo)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.cur_time = 0 
    self.count_down_timer = nil
    self.timerTable = nil
    self.is_act_start = false
    self.activity_data = nil
    self.cur_show_day = 0
end

function M:OnShow(activity_data)
    local uiElemsBinder = self.uiElemsBinder
    if activity_data == nil then
        self:Close()
        return
    end
    self.activity_data = activity_data
    local pass_time = Time.realtimeSinceStartup - activity_data.recv_time
    self.cur_time = activity_data.currentTime + pass_time 
    self.timerTable = TimerTable.new()
    local less_time = activity_data.receiveEndTime - self.cur_time
    if less_time >= 3600 * 6 then --超过一天
        local d = math.max(get_day_show(less_time),1)
        self.cur_show_day = math.min(d,7)
        uiElemsBinder.countDown:SetActive(true)
        uiElemsBinder.daySpr.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityLycorisRecoilNotice","center_countdown_"..self.cur_show_day)
    else
        uiElemsBinder.countDown:SetActive(false)
    end
    self:StartCountDown()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.goBtn, self.OnClickGo)
    UITools.AddSelfClickHandle(self, uiElemsBinder.bg, self.OnClickGo)
    
    for k,img in pairs(uiElemsBinder.rewards or {}) do
        local icon = goods[k]
        img.sprite = self.uiResLoaderCmptCache:LoadItem(icon)
        img:SetNativeSize()
    end
end

--取消订阅时间
function M:OnUnInitEvent()

end

function M:OnClose()
    if self.timerTable then
       self.timerTable:Clear()
       self.timerTable = nil
    end
    self:StopCountDownTimer()
end

--界面销毁
function M:OnDestroy()
end

function M:StopCountDownTimer()
    if self.count_down_timer then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end
end

function M:StartCountDown()
    self:StopCountDownTimer()
    self.count_down_timer = self.timerTable:Append(function()
        self.cur_time = self.cur_time + 1
        local aim_act = self.activity_data
        local less_time = aim_act.receiveEndTime - self.cur_time
        if self.cur_time >= aim_act.receiveEndTime and self.is_act_start == false then
            self.is_act_start = true
            self:StopCountDownTimer()
        end
        local d = get_day_show(less_time)
        local show_day = math.min(math.max(d,1),7)
        if less_time >= (3600 * 6) then
            --大于一天
            if self.cur_show_day ~= show_day then
                self.cur_show_day  = show_day
                self.uiElemsBinder.daySpr.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityLycorisRecoilNotice","center_countdown_"..self.cur_show_day)
            end
            self.uiElemsBinder.countDown:SetActive(true)
        else
            self.uiElemsBinder.countDown:SetActive(false)
        end
    end,1,-1)  
end

function M:OnClickGo()
    CommonHelper.ShowTips(i18NStr.MATCH_WORKING)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.goTxt.text = i18NStr.act_lycoris_btn_enter
    uiElemsBinder.rewardTitle.text = i18NStr.STAR_ACT_RW_PW
    uiElemsBinder.countDownTxt.text = i18NStr.act_lycoris_countdown_1
    uiElemsBinder.dayTxt.text = i18NStr.act_lycoris_countdown_day
    uiElemsBinder.actTime.text = DateUtil.TransLocalTimeByStr(i18NStr.act_lycoris_time)
    
    if LocalizationUtil.GetLanguage() == LanguageType.English then
        uiElemsBinder.small_logo.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityLycorisRecoilPoster","small_logo_en")
    else
        uiElemsBinder.small_logo.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityLycorisRecoilPoster","small_logo")
    end
end

return M
