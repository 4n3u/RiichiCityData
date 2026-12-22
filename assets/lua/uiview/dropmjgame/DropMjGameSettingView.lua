local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:OnInit(viewGo)
end

function M:OnShow(fnOnClearing,fnOnClose,fnOnLeave)
    self.uiElemsBinder.animRoot:Update(0)

    self.fnOnClearing = fnOnClearing
    self.fnOnClose = fnOnClose
    self.fnOnLeave = fnOnLeave

    self.uiElemsBinder.leaveButton.gameObject:SetActive(fnOnLeave ~= nil)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfButtonClick(self, uiElemsBinder.closeButton, self.OnClearingBtnClick)
    UITools.AddSelfButtonClick(self, uiElemsBinder.playButton, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.ruleButton, self.OnRuleBtnClick)
    UITools.AddSelfButtonClick(self, uiElemsBinder.fanButton, self.OnFanBtnClick)
    UITools.AddSelfButtonClick(self, uiElemsBinder.leaveButton, self.OnLeaveBtnClick)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClearingBtnClick()
    if self.fnOnClearing then
        self.fnOnClearing()
        self.fnOnClearing = nil
    end
    self:Close()
end

function M:OnFanBtnClick()
    UIHelper.ShowView(UIViewDef.GameHelpDetail,EnumDefine.GameHelpType.DropMjGameFanType)
end

function M:OnRuleBtnClick()
    UIHelper.ShowView(UIViewDef.DropMjGameHelp)
end

function M:OnLeaveBtnClick()
    CommonHelper.ShowConfirm(i18NStr.Mahjong_Meldscape_tip_002,function()
        if self.fnOnLeave then
            self.fnOnLeave()
            self.fnOnLeave = nil
        end
        self:Close()
    end)
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

function M:OnClose()
    if self.fnOnClose then
        self.fnOnClose()
        self.fnOnClose = nil
    end
end

return M