--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/1/20 17:13:14
    Comment: 图片类活动框
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local activity_type_to_config = {
    [EnumDefine.ActivityType.Game] = { res_name = "ActivityImgPlayGame", },
    [EnumDefine.ActivityType.SummerLive] = { res_name = "ActivityImgPlayGame", goToView = "ActivitySummerLiveMain", is_not_support_lan = true},
    [EnumDefine.ActivityType.Obon] = { res_name = "ActivityImgObon", goToView = "ActivityObon", displayLogKey = "event_2022bon_popup_display", clickLogKey = "event_2022bon_popup_button_click"},
    [EnumDefine.ActivityType.Challenge] = { res_name = "ActivityImgChallengePanel", goToView = "ActivityChallengeMain", is_not_support_lan = false},
    [EnumDefine.ActivityType.Halloween] = { res_name = "ActivityImgHalloweenPanel", goToView = "ActivityHalloweenMain", is_not_support_lan = false},
}

local function get_time_str(timestamp)
    return os.date("%m/%d", timestamp)
end

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(activity_data)
    --self.timerTable = TimerTable.new()
    self.activity_data = activity_data
    local activity_type = activity_data.activityType
    local activity_cfg_item = activity_type_to_config[activity_type]
    if activity_cfg_item ~= nil then

        local activity_go = UIViewHelper.LoadViewGo(activity_cfg_item.res_name, self.ViewGo.transform)
        local elemsBinder = CommonHelper.GetUIElemBinder(activity_go)
        UITools.AddSelfClickHandle(self, elemsBinder.go_btn, self.OnClickGoBtn)
        LocalizationUtil.UpdateUILanguage(elemsBinder)

        if activity_cfg_item.is_not_support_lan then
            if LocalizationUtil.GetLanguage() == LanguageType.ChineseTraditional then
                elemsBinder.titleImgCn:SetActive(true)
                elemsBinder.titleImgJp:SetActive(false)
                elemsBinder.titleImgEn:SetActive(false)
                elemsBinder.titleImgKo:SetActive(false)
            end
            if LocalizationUtil.GetLanguage() == LanguageType.English then
                elemsBinder.titleImgEn:SetActive(true)
                elemsBinder.titleImgJp:SetActive(false)
                elemsBinder.titleImgEn:SetActive(false)
                elemsBinder.titleImgKo:SetActive(false)
            end
            if LocalizationUtil.GetLanguage() == LanguageType.Japanese then
                elemsBinder.titleImgJp:SetActive(true)
                elemsBinder.titleImgEn:SetActive(false)
                elemsBinder.titleImgCn:SetActive(false)
                elemsBinder.titleImgKo:SetActive(false)
            end
    
            if LocalizationUtil.GetLanguage() == LanguageType.Korean then
                elemsBinder.titleImgKo:SetActive(true)
                elemsBinder.titleImgJp:SetActive(false)
                elemsBinder.titleImgEn:SetActive(false)
                elemsBinder.titleImgCn:SetActive(false)
            end
        end
       
        --判断是否在兑换期间--
        local curTime = self.activity_data.currentTime
        local endTime = self.activity_data.endTime
        local is_exchange_time = curTime >= endTime
        if is_exchange_time then
            if elemsBinder.goImg ~= nil then
                elemsBinder.goImg.gameObject:SetActive(false)
            end
            if elemsBinder.exImg ~= nil then
                elemsBinder.exImg.gameObject:SetActive(true)
            end
        else
            if elemsBinder.goImg ~= nil then
                elemsBinder.goImg.gameObject:SetActive(true)
            end
            if elemsBinder.exImg ~= nil then
                elemsBinder.exImg.gameObject:SetActive(false)
            end
        end
        if elemsBinder.timeDesc1 ~= nil then
            elemsBinder.timeDesc1.text = i18NStr.ACTIVITY_TIME_ROUND
        end
        if elemsBinder.timeDesc2 ~= nil then
            elemsBinder.timeDesc2.text = i18NStr.EXCHANGE_TIME_ROUND
        end
        
        -- body
        if elemsBinder.timeTxt ~= nil then
            elemsBinder.timeTxt.text = string.format("%s - %s", get_time_str(activity_data.startTime), get_time_str(activity_data.endTime))          
        end
        if elemsBinder.exTime ~= nil then
            elemsBinder.exTime.text = string.format("%s - %s",get_time_str(activity_data.receiveStartTime),get_time_str(activity_data.receiveEndTime))          
        end

        CommonHelper.GameFlowLog(activity_cfg_item.displayLogKey)
    else
        logError("ActivityImageView res_name is nil %s", activity_type)
    end
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickGoBtn()
    local activity_type = self.activity_data.activityType
    local activity_cfg_item = activity_type_to_config[activity_type]
    if activity_cfg_item ~= nil then
        UIHelper.ShowView(UIViewDef[activity_cfg_item.goToView], self.activity_data)
        CommonHelper.GameFlowLog(activity_cfg_item.clickLogKey)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
