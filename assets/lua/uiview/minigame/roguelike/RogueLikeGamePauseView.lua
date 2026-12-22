--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2024/12/11 10:48:42
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)

end

function M:OnShow()
    
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.exitBtn, self.OnClickExit)
    UITools.AddSelfClickHandle(self, uiElemsBinder.startBtn, self.OnClickKeepGoing)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRule)
    UITools.AddSelfClickHandle(self, uiElemsBinder.reStartBtn, self.OnClickReStart)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickExit()
    Event.Brocast(InternalEvt.roguelike_game_ctrl,1)
end

function M:OnClickReStart()
    Event.Brocast(InternalEvt.roguelike_game_ctrl,2)
end

function M:OnClickRule()
    Event.Brocast(InternalEvt.roguelike_game_ctrl,4)  
end

function M:OnClickKeepGoing()
    Event.Brocast(InternalEvt.roguelike_game_ctrl,3)
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.exitTxt.text = i18NStr.activity_3anniv_game_btn_004
    uiElemsBinder.reStartTxt.text = i18NStr.activity_3anniv_game_btn_005
    uiElemsBinder.startTxt.text = i18NStr.activity_3anniv_game_btn_007
    uiElemsBinder.ruleTxt.text = i18NStr.activity_3anniv_game_btn_008
end

return M
