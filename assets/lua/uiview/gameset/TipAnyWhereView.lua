--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/11/9 14:47:38
    Comment:    
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase)
local show_time = 5

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.tipBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.tipBubble)
    self.timerTable = nil
end

function M:OnShow(type,pos)
    self.timerTable = TimerTable.new()
    self.timerTable:Append(function()
        self:Close()
    end,show_time,1)

    if type == EnumDefine.TipWhereType.RoomSet then
        local tipBinder = self.tipBinder
        tipBinder.go.transform.position = pos
    end
end

--订阅事件
function M:OnInitEvent()
    local tipBinder = self.tipBinder
    if tipBinder.go then
        UITools.AddSelfClickHandle(self,tipBinder.go,self.OnClickClose)
    end
end

--取消订阅时间
function M:OnUnInitEvent()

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

function M:OnClickClose()
    self:Close()
end
---------------------------------------------------------------------

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    local tipBinder = self.tipBinder
    if tipBinder.content then
        tipBinder.content.text = i18NStr.GAME_MUTE_TIPS
    end
end

return M
