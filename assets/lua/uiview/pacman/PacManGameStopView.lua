local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

function M:OnShow(fnOnQuit, fnOnReplay, fnOnContinue)
    self.fnOnQuit = fnOnQuit
    self.fnOnReplay = fnOnReplay
    self.fnOnContinue = fnOnContinue
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.quitButton, self.OnQuitButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.replayButton, self.OnReplayButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.continueButton, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.ruleButton, self.OnRuleButtonClick)
end

function M:OnQuitButtonClick()
    if self.fnOnQuit then
        self.fnOnQuit()
    end
    self:Close()
end

function M:OnReplayButtonClick()
    if not csharp.networkMgr:IsConnected() then
        return
    end

    CommonHelper.GameFlowLog("activity_pixel_game_again_click")
    if self.fnOnReplay then
        self.fnOnReplay()
    end
    self:Close()
end

function M:OnClickClose()
    if not csharp.networkMgr:IsConnected() then
        return
    end

    if self.fnOnContinue then
        self.fnOnContinue()
    end
    self:Close()
end

function M:OnRuleButtonClick()
    UIHelper.ShowView(UIViewDef.ActivityCyberpunkGuide)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.fnOnQuit = nil
    self.fnOnReplay = nil
    self.fnOnContinue = nil
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M