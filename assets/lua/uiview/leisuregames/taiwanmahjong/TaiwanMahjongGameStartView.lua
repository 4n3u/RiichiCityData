--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/10/17 14:47:37
    Comment     : 台麻Start
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M          = class(UIViewBase)

function M:OnInit(viewGo)

    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.game_start_data      = nil
    self.timerTable           = nil    
end

function M:OnShow(game_start_data)

    self.game_start_data = game_start_data
    local uiElemsBinder  = self.uiElemsBinder
    local feng_name = i18NStr["TAI_MAHJONG_GAME_START_"..game_start_data.chang_ci]
    local zhuang_name =  string.format(i18NStr.TAI_MAHJONG_GAME_DEALER,game_start_data.ben_chang_num)
    local game_name = string.format("%s %s",feng_name,zhuang_name) 
    uiElemsBinder.gameName.text = game_name
    self.timerTable = TimerTable.new()
    self.timerTable:Append(function ( ... )
        self:Close()
    end,1.6,1)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:UpdateLanguage()

end

return M
