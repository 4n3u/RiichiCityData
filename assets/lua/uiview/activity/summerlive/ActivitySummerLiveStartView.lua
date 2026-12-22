--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/6/1 14:12:56
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder

    self.timerTable:Append(function()
        local lang_type = LocalizationUtil.GetLanguage()
        if lang_type == LanguageType.Korean then
            uiElemsBinder.kO:SetActive(true)
        elseif lang_type == LanguageType.ChineseSimplified then
            uiElemsBinder.cHS:SetActive(true)
        elseif lang_type ==  LanguageType.English then
            uiElemsBinder.eN:SetActive(true)
        elseif lang_type == LanguageType.ChineseTraditional then
            uiElemsBinder.cN:SetActive(true)
        else
            uiElemsBinder.jP:SetActive(true)
        end
    end,4.3,1)
    
    self.timerTable:Append(function()
        self:Close()
    end,7,1)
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
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end
return M
