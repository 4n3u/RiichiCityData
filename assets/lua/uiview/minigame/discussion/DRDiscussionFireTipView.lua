--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/4/22 14:47:37
    Comment     : 不间断讨论开始
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local UIToggleComp = require "UIView.Common.UIToggleComp"
local M = class(UIViewBase)

function M:OnInit(viewGo)
    self.dRGameModel = GameModules.ModelMgr:GetModel(EModelType.DRGameModel)
    self.call_back = nil
    self.is_select = false
    self.is_trigger = false
end

function M:OnShow(call_back)
    self.call_back = call_back
end
--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    -- UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UIToggleComp.new(uiElemsBinder.skipToggle, false, nil, function(is_select,idx)
        self.is_select = is_select
    end,self)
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

function M:OnClickClose()
    
    if self.is_trigger then
        return
    end
    self.is_trigger = true
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
    self.dRGameModel:SetShowFireTip(not self.is_select)
    if self.call_back then
        self.call_back()
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.skipText.text = i18NStr.DR_ACTIVITY_NONSTOPDEBATE_DONTSHOW
end

return M
