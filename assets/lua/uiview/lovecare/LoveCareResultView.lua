--[[
    Auto generated activity result view template.
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class LoveCareResultViewBinder
---@field maskBtn UnityEngine.GameObject
---@field clickArea UnityEngine.GameObject
---@field descText UnityEngine.UI.Text
---@field offsetText UnityEngine.UI.Text
---@field animator UnityEngine.Animator

function M:OnBindVariable()
    ---@type LoveCareResultViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

function M:OnShow(data)
    self.isOpening = false
    self.isOpen = false
    if self.uiElemsBinder.animator then
        self.uiElemsBinder.animator:Play("LoveCareResultPanel_Default", 0, 0)
    end
    self.timerTable = TimerTable.new()
    self.curState = 1
    self.draw_data = data
    self.can_close = false

    if self.draw_data and self.draw_data.discount and self.uiElemsBinder.offsetText then
        if LocalizationUtil.GetLanguage() == LanguageType.ChineseSimplified or LocalizationUtil.GetLanguage() == LanguageType.ChineseTraditional then
            self.uiElemsBinder.offsetText.text = string.format(i18NStr.DISCOUNT_TEMP, math.floor(self.draw_data.discount / 10))
        else
            self.uiElemsBinder.offsetText.text = string.format(i18NStr.DISCOUNT_TEMP, tostring(100 - self.draw_data.discount) .. "%")
        end
    end
end

function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.maskBtn, self.OnClickMask)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickMask()
    if self.isOpening then
        return
    end
    if not self.isOpen then
        self.isOpening = true
        if self.uiElemsBinder.animator then
            self.uiElemsBinder.animator:Play("LoveCareResultPanel_Open", 0, 0)
        end
        self.timerTable:Append(function()
            self.isOpen = true
            self.isOpening = false
        end, 2, 1)
    else
        self:OnClickClose()
    end
end

function M:OnClickClose()
    Event.Brocast(InternalEvt.activity_refresh_reward)
    self:Close()
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
