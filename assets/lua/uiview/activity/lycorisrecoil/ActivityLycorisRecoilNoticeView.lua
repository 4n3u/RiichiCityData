--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/8/1 10:28:38
    Comment:    
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local get_day_show = function (timestamp)

    return math.ceil(timestamp / 3600 / 24)
end

function M:ctor()

end

function M:OnInit(viewGo)

end

function M:OnShow(less_time)
    local uiElemsBinder = self.uiElemsBinder
    if less_time == nil then
        self:Close()
        return
    end
    local d = math.max(1,get_day_show(less_time))
    local show_day = math.min(d,7)
    for idx,go in pairs(uiElemsBinder.days or {} ) do
        go:SetActive(idx == show_day)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()

end

---------------------------------------------------------------------
function M:OnClickClose()
   
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.act_lycoris_countdown_1
end

return M
