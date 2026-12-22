--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/5/30 14:21:25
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
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.summerLiveModel = GameModules.ModelMgr:GetModel(EModelType.SummerLiveModel)

end

function M:OnShow(activity_data,ice_data)
    local uiElemsBinder = self.uiElemsBinder
    self.activity_data = activity_data
    self.ice_data = ice_data
    uiElemsBinder.descTxt.text = string.format(i18NStr.SUMMER_ICE_CREATE_TIP,20,1)

end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.fasterBtn,self.OnClickFaster)
    UITools.AddSelfClickHandle(self,uiElemsBinder.createBtn,self.OnClickCreate)
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)

    --NET_EVENT
    Event.AddSelfListener(self, InternalEvt.makeIce, self.makeIce)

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
    self:Close()
end

function M:OnClickFaster()
    local is_eno_juan = self.ice_data.couponNum > 0
    if is_eno_juan == false then
        CommonHelper.ShowTips(i18NStr.SUMMER_JUAN_NO_ENO)
        return 
    end
    local activityId = self.activity_data.activityId
    local useIceCoupon = true
    self.summerLiveModel:makeIce(activityId,useIceCoupon)
end

function M:OnClickCreate()

    local activityId = self.activity_data.activityId
    local useIceCoupon = false
    self.summerLiveModel:makeIce(activityId,useIceCoupon)
    self:Close()
end

function M:makeIce(data,req_data)

end



function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.okTxt.text = i18NStr.CHANGENAME_BTN_OK
    uiElemsBinder.fasterTxt.text = i18NStr.SUMMER_LIVE_FASTER_CREATE
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
