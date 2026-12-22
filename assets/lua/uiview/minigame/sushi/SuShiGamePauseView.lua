--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/08/5 14:31:59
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
    UITools.AddSelfClickHandle(self, uiElemsBinder.gameEndBtn, self.OnClickEndGame)
    UITools.AddSelfClickHandle(self, uiElemsBinder.restartBtn, self.OnClickReStart)
    UITools.AddSelfClickHandle(self, uiElemsBinder.gameHelpBtn, self.OnClickGameHelp)
    UITools.AddSelfClickHandle(self, uiElemsBinder.keepGameBtn, self.OnClickKeepGame)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    Event.Brocast(InternalEvt.on_sushi_game_ctrl,2)
    self:Close()
end

function M:OnClose()

end

function M:OnClickEndGame()
    Event.Brocast(InternalEvt.on_sushi_game_ctrl,4)
    self:Close()
end

function M:OnClickReStart()
    Event.Brocast(InternalEvt.on_sushi_game_ctrl,3)
    self:Close()
end

function M:OnClickGameHelp()
    UIHelper.ShowView(UIViewDef.SuShiGameGuide)
end

function M:OnClickKeepGame()
    Event.Brocast(InternalEvt.on_sushi_game_ctrl,2)
    self:Close()
end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.gameEndTxt.text  = i18NStr.act_gh_cook_stop_01
    uiElemsBinder.restartTxt.text  = i18NStr.act_gh_cook_stop_02
    uiElemsBinder.gameHelpTxt.text = i18NStr.act_gh_cook_stop_03
    uiElemsBinder.keepGameTxt.text = i18NStr.act_gh_cook_stop_04
end


return M