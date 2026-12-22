--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/8/9 14:39:53
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    self.aim_timer = nil
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    local guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    self.guideModel = guideModel
    self:RefreshGuideStep()
    CommonHelper.GameFlowLog("tutorial_choose")
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.chooseBtnOne, self.OnClickChooseBtnOne)
    UITools.AddSelfClickHandle(self, uiElemsBinder.chooseBtnTwo, self.OnClickChooseBtnTwo)
    UITools.AddSelfClickHandle(self, uiElemsBinder.chooseBtnThree, self.OnClickChooseBtnThree)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()

end

function M:RefreshGuideStep()

end

function M:OnClickChooseBtnOne()
    --我是新玩家
    self:StopAimTimer()
    self.uiElemsBinder.anim1:Play("ChooseBtnOne")
    self.guideModel:SetGuideConfig(1)
    self.guideModel:SetCacheGuide(2,4)
    self.aim_timer = self.timerTable:Append(function()
        self.guideModel:SkipToStage(5)
        self.guideModel:StartGuide()
    end,1,1)
    CommonHelper.GameFlowLog("tutorial_choose_A_click")
end

function M:OnClickChooseBtnTwo()
    --略有了解
    self:StopAimTimer()
    self.uiElemsBinder.anim2:Play("ChooseBtnOne")
    self.guideModel:SetGuideConfig(2)
    self.guideModel:SetCacheGuide(2,4)
    self.aim_timer = self.timerTable:Append(function()
        self.guideModel:SkipToStage(5)
        self.guideModel:StartGuide()
        self:Close()
    end,1,1)
    CommonHelper.GameFlowLog("tutorial_choose_B_click")
end

function M:OnClickChooseBtnThree()
    --我是老玩家
    self:StopAimTimer()
    self.uiElemsBinder.anim3:Play("ChooseBtnOne")
    self.guideModel:SetGuideConfig(3)
    self.guideModel:SetCacheGuide(2,4)
    self.aim_timer = self.timerTable:Append(function()
        self.guideModel:SkipToStage(8)
        self.guideModel:StartGuide()
        self:Close()
    end,1,1)
    CommonHelper.GameFlowLog("tutorial_choose_C_click")
end

--界面销毁
function M:OnDestroy()

    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopAimTimer()
end


function M:StopAimTimer()

    if self.aim_timer ~= nil then
        self.aim_timer:Stop()
        self.aim_timer = nil
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
