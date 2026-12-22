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

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

end

function M:OnShow(data)
    self.timerTable = TimerTable.new()
    self.draw_data = data
    local uiElemsBinder = self.uiElemsBinder
    self.can_close = false
    --大吉
    if data.discount == 60 then

        uiElemsBinder.middle:SetActive(false)
        uiElemsBinder.big:SetActive(true)
        uiElemsBinder.small:SetActive(false)

    elseif data.discount == 80 or data.discount == 70 then

        uiElemsBinder.middle:SetActive(true)
        uiElemsBinder.big:SetActive(false)
        uiElemsBinder.small:SetActive(false)

    elseif data.discount == 90 then
    --小吉
       uiElemsBinder.middle:SetActive(false)
       uiElemsBinder.big:SetActive(false)
       uiElemsBinder.small:SetActive(true)
    end
    --修改描述
    if LocalizationUtil.GetLanguage() == LanguageType.English or LocalizationUtil.GetLanguage() == LanguageType.Japanese or LocalizationUtil.GetLanguage() == LanguageType.Korean then
        uiElemsBinder.cutTxt.text = string.format("%s",100 - self.draw_data.discount).."%"
    else
        uiElemsBinder.cutTxt.text = string.format("%s",tostring(math.floor(self.draw_data.discount / 10)))
    end
    self.timerTable:Append(function()
        self.can_close = true
    end,4,1)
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
        Event.Brocast(InternalEvt.activity_refresh_reward)
        self:Close()
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder 
    uiElemsBinder.desc.text = i18NStr.DISCOUNT_SINGLE_WORD
end
return M
