--[[
    Copyright(c) LanwuGame
    Creator     : yinzhuo
    Date        : 2020/9/3 20:42:17
    Comment: 文本提示界面， 点后后展示在对应的地方，在次点击后消失
]]
local TimerTable = require "Common/TimerTable"
local DoTweenTable = require "Common/DOTweenTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local Input = csharp.Input
local Util = csharp.Util
local M = class(UIViewBase)
local close_timer

function M:ctor()
    if close_timer == nil then
        close_timer = Timer.New(self.OnCloseTimer, 2, 1, false, self)
    end
end

function M:OnInit(viewGo)
    self.showing_content = nil
    self.delay_timer = nil
end

function M:OnShow(content, t)
    self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    if t == nil then
        t = 1.5
    end
    self.showing_content = content
    uiElemsBinder.contentTxt.text = content
    close_timer:Reset(self.OnCloseTimer, t, 1, false, self)
    close_timer:Start()
    uiElemsBinder.animator:Update(0)
end

function M:OnRefresh(content, t)
    --同一条
    if self.showing_content == content then
        return 
    end

    if t == nil then
        t = 1.5
    end
    self:StopDelayTimer()
    self.uiElemsBinder.animator:Play("TxtTipsPanel_into")
    self.ViewGo:SetActive(false)
    self.ViewGo:SetActive(true)
    self.showing_content = content
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.contentTxt.text = content
    close_timer:Stop()
    close_timer:Reset(self.OnCloseTimer, t, 1, false, self)
    close_timer:Start()
end

--订阅事件
function M:OnInitEvent()
end

--取消订阅时间
function M:OnUnInitEvent()
end

function M:OnClose()
    if close_timer ~= nil then
        close_timer:Stop()
    end
    self:StopDelayTimer()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()

end

function M:StopDelayTimer()
    if self.delay_timer then
        self.delay_timer:Stop()
        self.delay_timer = nil
    end
end


function M:OnCloseTimer()
    self.uiElemsBinder.animator:Play("TxtTipsPanel_out")
    self:StopDelayTimer()
    self.delay_timer = self.timerTable:Append(function()
        self:Close()
    end,0.22,1)

end

return M
