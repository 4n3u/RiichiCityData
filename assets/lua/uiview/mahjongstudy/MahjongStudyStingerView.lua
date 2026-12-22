--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/3/21 14:31:59
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.mahjongStudyModel = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    self.guideID = nil
    self.moduleID = nil
end

function M:OnShow(guideID,moduleID)
    self.guideID = guideID
    self.moduleID = moduleID
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.endBtn, self.OnClickEnd)
    Event.AddSelfListener(self, NetEvt.mjPracticeGuideStart, self.OnMjPracticeGuideStart)
 
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()


end

--界面销毁
function M:OnDestroy()

end

function M:OnClickOk()
    --请求隐题目
    --先结束当前的测试
    self.mahjongStudyModel:mjPracticeGuideStart(2,2)
end

function M:OnMjPracticeGuideStart()
    self:Close()
end

function M:OnClickEnd()
    Event.Brocast(InternalEvt.mahjong_study_endkeep)
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.tipTxt.text = i18NStr.ai_study_academy_test_text1
    uiElemsBinder.endTxt.text = i18NStr.ai_study_academy_test_btn_no
    uiElemsBinder.okTxt.text = i18NStr.ai_study_academy_test_btn_yes
end

return M
