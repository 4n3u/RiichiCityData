local AnalyzePageBase = require "UIView/MahjongStudy/AnalyzePageBase"
local M = class(AnalyzePageBase)

function M:Init()
    
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    elemsBinder.handerName1.text = i18NStr.ai_study_mahjong_learning_explanation_pair
    elemsBinder.headerName2.text = i18NStr.ai_study_mahjong_learning_explanation_triplet
    elemsBinder.headerName3.text = i18NStr.ai_study_mahjong_learning_explanation_sequence
end

return M