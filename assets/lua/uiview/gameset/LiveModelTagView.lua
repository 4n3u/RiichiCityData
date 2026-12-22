--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/11/9 14:47:38
    Comment:    
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
function M:ctor()
end

function M:OnInit(viewGo)
 
end

function M:OnShow(sub_wayshow,live_show)
    self:SetDisplay(sub_wayshow,live_show) 
end

function M:OnRefresh(sub_wayshow,live_show)
    self:SetDisplay(sub_wayshow,live_show) 
end

function M:SetDisplay(sub_wayshow,live_show)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.tag:SetActive(false)
    uiElemsBinder.tag2:SetActive(false)
    if sub_wayshow then
        uiElemsBinder.tag2:SetActive(true)
        return
    end
    if live_show then
        uiElemsBinder.tag:SetActive(true)
    end
end

--订阅事件
function M:OnInitEvent()
end

--取消订阅时间
function M:OnUnInitEvent()
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()

end
---------------------------------------------------------------------

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.tagName.text = i18NStr.SETTINGS_GENERAL_PRIVACY_STREAMER_MODE_SHOW
    uiElemsBinder.tagName2.text = i18NStr.SETTINGS_GENERAL_PRIVACY_METRO_MODE
end

return M
