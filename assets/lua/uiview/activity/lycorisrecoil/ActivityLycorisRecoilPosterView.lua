--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/8/1 14:31:59
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local goods = {10007,13027,15044}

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
    self.activity_data = nil
    self.cur_show_day = 0
end

function M:OnShow(activity_data)
    if activity_data == nil then
        self:Close()
        return
    end
    self.activity_data = activity_data
    self:RefreshActStart()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.goBtn, self.OnClickGo)
    UITools.AddSelfClickHandle(self, uiElemsBinder.bg, self.OnClickGo)
    
    for k,img in pairs(uiElemsBinder.rewards or {}) do
        local itemId = goods[k]
        local item_cfg = Configuration.item_config[itemId]
        if item_cfg then
            img.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            img:SetNativeSize()
        end
        UITools.AddSelfClickHandle(self, img.gameObject, self.OnClickGoods,k) 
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

function M:RefreshActStart()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.goBtn:SetActive(true)
    uiElemsBinder.countDown:SetActive(false)
end

function M:OnClickGo()
    UIHelper.ShowView(UIViewDef.ActivityLycorisRecoilMain,self.activity_data)
    CommonHelper.GameFlowLog("activity_lycoris_activity_click")
end

function M:OnClickGoods(go,idx)
    local id = goods[idx]
    if id then
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = 1}, go.transform.position)
    end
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
