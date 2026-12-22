local UIViewBase = require "UIView/Activity/Survey/ActivitySurveyView"
local M = class(UIViewBase)

-- 派生类重写配置表读取方式
function M:GetQuestionConfig()
    return Configuration.comeback_question_config
end

-- 派生类重写订阅事件
function M:OverrideInitEvent()
    UITools.AddSelfButtonClick(self, self.uiElemsBinder.closeBtn, self.OnClickClose)

    Event.AddSelfListener(self, InternalEvt.returnSurveySubmit, self.OnSubmitSurvey)
end

-- 派生类重写Key
function M:GetSurveyCacheDataKey()
    local userID = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
    return Configuration.const_config.ComeBackSirveyCachePrefix.str_value .. self.activity_data.returnAt .. "_" .. userID
end

-- 派生类重写完成判断条件
function M:IsFinish()
    return self.activity_data.is_finish
end

-- 派生类重写提交
function M:SurveySubmit(answers)
    GameModules.ModelMgr:GetModel(EModelType.ComeBackModel):returnSurveySubmit(answers)
end

-- 派生类重写问题
function M:GetQuestionTitleText(questionId)
    return i18NStr[string.format(Configuration.const_config.ComeBackSirveyTitleLan.str_value, questionId)]
end

-- 派生类重写选项
function M:GetQuestionOptionText(questionId, optionId)
    return i18NStr[string.format(Configuration.const_config.ComeBackSirveyOptionLan.str_value, questionId, optionId)]
end

-- 派生类重写声明
function M:GetDeclearText()
    return i18NStr[Configuration.const_config.ComeBackSirveyDeclearLan.str_value]
end

function M:OnClickClose()
    self:Close()
end

return M