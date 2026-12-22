local UIViewBase = require "Modules/UIView/UIViewBase"

local PanelLogConfig = {
    [1] = "retention_newuser_noyaku_popup1_display",
    [2] = "retention_newuser_noyaku_popup2_display",
}

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.settingModel = GameModules.ModelMgr:GetModel(EModelType.SettingModel)

    local uiElemsBinder = self.uiElemsBinder
    self.panel1ElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.panel1)
    self.panel2ElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.panel2)

    self.panels = {
        uiElemsBinder.panel1,
        uiElemsBinder.panel2,
    }

    self.fnMatchCb = nil
end

function M:OnShow(fnMatchCb)
    self.fnMatchCb = fnMatchCb
    self:SwitchPanel(1)
end

function M:SwitchPanel(idx)
    for i, v in ipairs(self.panels) do
        v:SetActive(i == idx)
    end
    CommonHelper.GameFlowLog(PanelLogConfig[idx])
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.panel1ElemsBinder.closeBtn, self.OnTipsCloseClick)
    UITools.AddSelfClickHandleSafe(self, self.panel1ElemsBinder.openBtn, self.OnTipsOpenClick)

    UITools.AddSelfClickHandleSafe(self, self.panel2ElemsBinder.matchBtn, self.OnMatchBtnClick)
    UITools.AddSelfClickHandleSafe(self, self.panel2ElemsBinder.closeBtn, self.OnCloseBtnClick)
end

function M:OnTipsCloseClick()
    --self.settingModel:SetWuYiSetting(2)
    self:SwitchPanel(2)
end

function M:OnTipsOpenClick()
    self.settingModel:SetWuYiSetting(1)
    self:SwitchPanel(2)
    CommonHelper.GameFlowLog("retention_newuser_noyaku_popup1_ok")
end

function M:OnMatchBtnClick()
    if self.fnMatchCb then
        self.fnMatchCb()
    end
    CommonHelper.GameFlowLog("retention_newuser_noyaku_popup2_rank")
    self:Close()
end

function M:OnCloseBtnClick()
    self:Close()
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.fnMatchCb = nil
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M