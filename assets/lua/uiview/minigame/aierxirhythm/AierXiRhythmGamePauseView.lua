--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/05/11 17:27:18
    Comment:      pause view
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M          = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.timerTable           = nil
end

function M:OnShow(callback)
    self.timerTable = TimerTable.new()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.keepBtn, self.OnClickKeep)
    UITools.AddSelfClickHandle(self, uiElemsBinder.reStartBtn, self.OnClickReStart)   
    UITools.AddSelfClickHandle(self, uiElemsBinder.exitBtn, self.OnClickExit)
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

function M:OnClickKeep()
    --继续
    Event.Brocast(InternalEvt.aierxi_music_game_ctrl,0)
    self:Close()
end

function M:OnClickReStart()
    --重开
    Event.Brocast(InternalEvt.aierxi_music_game_ctrl,1)
    self:Close()
end

function M:OnClickExit()
    --退出
    Event.Brocast(InternalEvt.aierxi_music_game_ctrl,2)
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.keepTxt.text    = i18NStr.modeling_game_btn_003
    uiElemsBinder.reStartTxt.text = i18NStr.modeling_game_btn_004
    uiElemsBinder.exitTxt.text    = i18NStr.modeling_game_btn_002
end

return M
