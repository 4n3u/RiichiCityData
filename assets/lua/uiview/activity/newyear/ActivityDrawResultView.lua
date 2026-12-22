--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/4/25 13:02:11
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local NewYearSignStatus = {
    NotSign = 1,        -- 未签到
    SignSmall = 2,      -- 抽到小吉
    SignMedium = 3,     -- 抽到中吉
    SignLarge = 4,      -- 抽到大吉
}

local status_to_resname = {
    [NewYearSignStatus.SignLarge] = "event_draw_title_result_01",
    [NewYearSignStatus.SignMedium] = "event_draw_title_result_02",
    [NewYearSignStatus.SignSmall] = "event_draw_title_result_03",
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

function M:OnShow(data, cb_fun)
    self.timerTable = TimerTable.new()
    self.draw_data = data
    self.cb_fun = cb_fun
    local uiElemsBinder = self.uiElemsBinder
    self.can_close = false
    --大吉
    if data.signStatus == NewYearSignStatus.SignLarge then
        uiElemsBinder.middle:SetActive(false)
        uiElemsBinder.big:SetActive(true)
        uiElemsBinder.small:SetActive(false)
    elseif data.signStatus == NewYearSignStatus.SignMedium then
        uiElemsBinder.middle:SetActive(true)
        uiElemsBinder.big:SetActive(false)
        uiElemsBinder.small:SetActive(false)
    elseif data.signStatus == NewYearSignStatus.SignSmall then
        --小吉
       uiElemsBinder.middle:SetActive(false)
       uiElemsBinder.big:SetActive(false)
       uiElemsBinder.small:SetActive(true)
    end
    
    uiElemsBinder.result1.text = i18NStr.AC_NEWYEAR_RESULT1
    uiElemsBinder.result2.text = i18NStr.AC_NEWYEAR_RESULT2
    uiElemsBinder.resultImg.sprite = LocalizationUtil.GetLanSprite(status_to_resname[data.signStatus], "ActivityNewYear", self.uiResLoaderCmptCache)
    uiElemsBinder.resultDes.text =  i18NStr["AC_NEWYEAR_2025_" .. data.signLang]
    uiElemsBinder.result1_1.text = i18NStr["CARD_NAME_" ..data.luckCard]
    local quan_feng_idx = GameHelper.GetQuanFengIdx(data.luckOrientation)
    local newKey = {
        "CARD_NAME_49",
        "CARD_NAME_65",
        "CARD_NAME_81",
        "CARD_NAME_97",
    }
    uiElemsBinder.result2_2.text = i18NStr[newKey[quan_feng_idx]]

    local close_t = data.close_t or 4
    self.timerTable:Append(function()
        self.can_close = true
    end,close_t,1)
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    local uiElemsBinder = self.uiElemsBinder 
    UITools.AddSelfClickHandle(self,uiElemsBinder.maskBtn,self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()

    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()

end

function M:OnClickClose()
    if self.can_close then
        self:Close()
        if self.cb_fun ~= nil then
            self.cb_fun()
            self.cb_fun = nil
        end
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder 
end
return M
