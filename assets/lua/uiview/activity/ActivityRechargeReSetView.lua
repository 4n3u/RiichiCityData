--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/9/22 11:04:30
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local function get_time_str(timestamp)
    return os.date("%Y/%m/%d", timestamp)
end

function M:ctor()
end

function M:OnInit(viewGo)
end

function M:OnShow(activity_data)
    if activity_data then
        local uiElemsBinder = self.uiElemsBinder
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.activityImg,self.OnClickImg)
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

function M:OnClickImg()
    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.fangCouponRecharge)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.goTxt.text = i18NStr.ACT_SKIN_BACK_BUY
    uiElemsBinder.subTilte.text = i18NStr.ACT_RESET_SUB_TIT
    uiElemsBinder.contentTxt.text = i18NStr.ACT_RESET_CT_DES
    uiElemsBinder.timeDesc.text = i18NStr.ACT_RESET_TIME_DESC
end

return M
