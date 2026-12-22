local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    self.fnOnQuit = nil
    self.fnOnRestart = nil
    self.fnOnContinue = nil
end

function M:OnShow(fnOnQuit, fnOnRestart, fnOnContinue)
    self.fnOnQuit = fnOnQuit
    self.fnOnRestart = fnOnRestart
    self.fnOnContinue = fnOnContinue
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.quitButton, self.OnQuitButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.restartButton, self.OnRestartButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.helpButton, self.OnHelpButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.continueButton, self.OnClickClose)
end

function M:OnQuitButtonClick()
    if not csharp.networkMgr:IsConnected() then
        return
    end

    if self.fnOnQuit then
        self.fnOnQuit()
    end
    self:Close()

    CommonHelper.GameFlowLog("activity_ov_game_stop_btn_end_click")
end

function M:OnRestartButtonClick()
    if not csharp.networkMgr:IsConnected() then
        return
    end

    if self.fnOnRestart then
        self.fnOnRestart()
    end
    self:Close()

    CommonHelper.GameFlowLog("activity_ov_game_stop_btn_re_click")
end

function M:OnHelpButtonClick()
    UIHelper.ShowView(UIViewDef.OVFlappyBirdHelp)
    CommonHelper.GameFlowLog("activity_ov_game_stop_btn_info_click")
end

function M:OnClickClose()
    if not csharp.networkMgr:IsConnected() then
        return
    end

    if self.fnOnContinue then
        self.fnOnContinue()
    end
    self:Close()

    CommonHelper.GameFlowLog("activity_ov_game_stop_btn_continue_click")
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.fnOnQuit = nil
    self.fnOnRestart = nil
    self.fnOnContinue = nil
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M