--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/6/26 10:28:47
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self:PlayActBgMusic("bgm_wave")
    self.timerTable:Append(function()
        self:Close()
    end,5,1)
end

--订阅事件
function M:OnInitEvent()

end

--取消订阅时间
function M:OnUnInitEvent()

end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:PlayActBgMusic("bgm_event_goldShip")
end

--界面销毁
function M:OnDestroy()
end

function M:PlayActBgMusic(bg_name)
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath(EResType.Audios_cruiseship, bg_name, SoundType.back, true)
    end  
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
