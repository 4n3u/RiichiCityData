local ActivitySurveyView = require "UIView/Activity/Survey/ActivitySurveyView"

local M = class(ActivitySurveyView)

-- 派生类重写配置表读取方式
function M:GetQuestionConfig()
    return Configuration.newbie_question_config
end

-- 派生类重写订阅事件
function M:OverrideInitEvent()
    Event.AddSelfListener(self, NetEvt.newerSurveySubmit, self.OnSubmitSurvey)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.close,self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.bg,self.OnClickClose)
end

function M:OnClickClose()
    self:Close()
end

-- 派生类重写Key
function M:GetSurveyCacheDataKey()
    local userID = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
    return Configuration.const_config.NewbieSurveyCachePrefix.str_value .. self.activity_data.activityId .. "_" .. userID
end

-- 派生类重写提交
function M:SurveySubmit(answers)
    GameModules.ModelMgr:GetModel(EModelType.Activity):newerSurveySubmit(self.activity_data.activityId, answers)
end

-- 派生类重写问题
function M:GetQuestionTitleText(questionId)
    return i18NStr[string.format(Configuration.const_config.NewbieSurveyTitleLan.str_value, questionId)]
end

-- 派生类重写选项
function M:GetQuestionOptionText(questionId, optionId)
    return i18NStr[string.format(Configuration.const_config.NewbieSurveyOptionLan.str_value, questionId, optionId)]
end

-- 派生类重写声明
function M:GetDeclearText()
    return i18NStr[Configuration.const_config.NewbieSurveyDeclearLan.str_value]
end

function M:UpdateHomePage()
    self.super.UpdateHomePage(self)

    self.homePageBinder.timeTxt.text = string.format(i18NStr.question_newplayer_endtime, DateUtil.Date("%m/%d %H:%M", self.activity_data.endTime))
end

return M