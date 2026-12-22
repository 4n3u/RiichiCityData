local UIViewBase = require "Modules/UIView/UIViewBase"

---@class KJGamePopView:UIViewBase
local M = class(UIViewBase)

-- 绑定玩法提示弹窗。
function M:OnBindVariable()
    self.uiElemsBinder = self.uiElemsBinder
end

-- 显示提示内容，按钮标签可传入已解析的多语言文本。
---@param content string
---@param onConfirm function|nil
---@param onCancel function|nil
---@param showConfirm boolean|nil 默认显示确定
---@param showCancel boolean|nil 默认显示取消
---@param confirmText string|nil
---@param cancelText string|nil
---@param showToggle boolean|nil 默认不显示购买提示复选框
function M:OnShow(content, onConfirm, onCancel, showConfirm, showCancel, confirmText, cancelText, showToggle)
    self.onConfirm = onConfirm
    self.onCancel = onCancel
    self.uiElemsBinder.descText.text = content
    self.uiElemsBinder.sureBtn:SetActive(showConfirm ~= false)
    self.uiElemsBinder.cancleBtn:SetActive(showCancel ~= false)
    self.uiElemsBinder.btnGroupObj:SetActive(showConfirm ~= false or showCancel ~= false)
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.toggleGo:SetActive(showToggle == true)
    self.uiElemsBinder.toggle.isOn = false
    if showToggle then
        self.uiElemsBinder.toggle_txt.text = i18NStr.Kj_Game_Shop_Remind_Check
    end
    if confirmText then
        self.uiElemsBinder.lanText[1].text = confirmText
    end
    if cancelText then
        self.uiElemsBinder.lanText[2].text = cancelText
    end
end

-- 注册确定、取消和背景关闭。
function M:OnInitEvent()
    local ui = self.uiElemsBinder
    UITools.AddSelfClickHandleSafe(self, ui.sureBtn, self.OnClickConfirm)
    UITools.AddSelfClickHandleSafe(self, ui.cancleBtn, self.OnClickCancel)
    UITools.AddSelfClickHandleSafe(self, ui.closeBtn, self.OnClickCancel)
    UITools.AddSelfClickHandleSafe(self, ui.mask, self.OnClickCancel)
end

-- 移除事件监听。
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

-- 确定后关闭并执行回调。
function M:OnClickConfirm()
    local callback = self.onConfirm
    local checked = self.uiElemsBinder.toggle.isOn
    self.onConfirm = nil
    self.onCancel = nil
    self:Close()
    if callback then
        callback(checked)
    end
end

-- 取消、关闭按钮和遮罩使用同一取消回调。
function M:OnClickCancel()
    local callback = self.onCancel
    self.onConfirm = nil
    self.onCancel = nil
    self:Close()
    if callback then
        callback()
    end
end

return M
