local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

-- 绑定复用的通用确认预设。
function M:OnBindVariable()
    self.uiElemsBinder = self.uiElemsBinder
end

-- 显示购买确认，复选框每次默认未勾选。
function M:OnShow(content, callback)
    self.callback = callback
    self.uiElemsBinder.content_txt.text = content
    self.uiElemsBinder.toggle.isOn = false
    self.uiElemsBinder.toggle_txt.text = i18NStr.Kj_Game_Shop_Remind_Check
end

-- 注册确认、取消和关闭。
function M:OnInitEvent()
    local ui = self.uiElemsBinder
    UITools.AddSelfClickHandleSafe(self, ui.confirmBtn, self.OnClickConfirm)
    UITools.AddSelfClickHandleSafe(self, ui.cancleBtn, self.OnClickCancel)
    UITools.AddSelfClickHandleSafe(self, ui.closeBtn, self.OnClickCancel)
    UITools.AddSelfClickHandleSafe(self, ui.mask, self.OnClickCancel)
end

-- 解除点击事件。
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

-- 确认时传回勾选状态，取消不会保存勾选。
function M:OnClickConfirm()
    local callback = self.callback
    local skip = self.uiElemsBinder.toggle.isOn
    self:Close()
    callback(skip)
end

-- 关闭购买确认，不修改本场提示设置。
function M:OnClickCancel()
    self:Close()
end

return M
