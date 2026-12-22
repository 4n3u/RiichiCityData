local ActionBox = require "UIView/Replay/ActionBox"
local M = class(ActionBox)

function M:Init()

end

function M:InitEvent()
    local elemsBinder = self.elemsBinder

end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local elemsBinder = self.elemsBinder
    elemsBinder.name.text = i18NStr.ai_study_review_ai_choice
end

return M


