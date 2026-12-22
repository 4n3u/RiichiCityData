--[[
--]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(obj)
end

function M:OnShow(content)
    UIHelper.HideView(UIViewDef.ReconnectConfirm)
    if content then
        self.uiElemsBinder.contentText.text = content
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

function M:OnClickClose()
    UIHelper.ShowView(UIViewDef.ReconnectConfirm,i18NStr.PC_CLOSE_DOUBLECHECK_TEXT, function()
        UnityEngine.Application.Quit()
    end)
end

function M:OnClose()
    UIHelper.HideView(UIViewDef.ReconnectConfirm)
end

function M:OnDestroy()
end

return M
