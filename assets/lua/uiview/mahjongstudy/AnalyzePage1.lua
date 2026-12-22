local AnalyzePageBase = require "UIView/MahjongStudy/AnalyzePageBase"
local M = class(AnalyzePageBase)

function M:Init()
    
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    elemsBinder.handerName.text = i18NStr.ai_study_mahjong_learning_mahjong_number
    elemsBinder.wanName.text = i18NStr.ai_study_mahjong_learning_mahjong_m
    elemsBinder.suoName.text = i18NStr.ai_study_mahjong_learning_mahjong_s
    elemsBinder.tongName.text = i18NStr.ai_study_mahjong_learning_mahjong_p
    elemsBinder.fengName.text = i18NStr.ai_study_mahjong_learning_mahjong_wind
    elemsBinder.handerName2.text = i18NStr.ai_study_mahjong_learning_mahjong_z
    elemsBinder.sanYuanName.text = i18NStr.ai_study_mahjong_learning_mahjong_dragon   
    
end

return M