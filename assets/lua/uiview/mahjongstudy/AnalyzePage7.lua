local AnalyzePageBase = require "UIView/MahjongStudy/AnalyzePageBase"
local M = class(AnalyzePageBase)

function M:SetData(data)
    
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    LocalizationUtil.UpdateUILanguage(elemsBinder)
    elemsBinder.desc1.text = i18NStr.ai_study_mahjong_learning_explanation_fu_explain
    elemsBinder.desc2.text = ""
    elemsBinder.desc3.text = ""
end

return M