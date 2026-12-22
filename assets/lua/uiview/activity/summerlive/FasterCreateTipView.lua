--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/6/1 12:22:33
    Comment: 
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
function M:ctor()
end

function M:OnInit(viewGo)
    self.summerLiveModel = GameModules.ModelMgr:GetModel(EModelType.SummerLiveModel)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
end

function M:OnShow(activity_id,ice_data)
    self.activity_id = activity_id
    self.ice_data = ice_data
    local uiElemsBinder = self.uiElemsBinder
    if ice_data then
        local num = ice_data.couponNum
        uiElemsBinder.needNum.text = num
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.cancelBtn,self.OnClickCancel)
    UITools.AddSelfClickHandle(self,uiElemsBinder.okBtn,self.OnClickOk)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()

end

function M:OnClickClose()

    self:Close()
end

function M:OnClickCancel()

    self:Close()
end

function M:OnClickOk()
    self.summerLiveModel:makeIce(self.activity_id,true)
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.okTxt.text = i18NStr.COMMON_NAME_OK
    uiElemsBinder.cancelTxt.text = i18NStr.COMMON_NAME_QUXIAO
    uiElemsBinder.askTxt.text = i18NStr.SUMMER_USE_FASTER
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
