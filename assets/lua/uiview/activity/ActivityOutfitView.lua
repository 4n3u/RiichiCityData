--[[
    Copyright(c) HappyWoods
    Creator     : 
    Date        : 
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

function M:OnShow(activity_data)
    self.activity_data = activity_data
    if activity_data then
        local uiElemsBinder = self.uiElemsBinder
        local rec_end_time = activity_data.receiveEndTime
        local cur_server_time = GameModules.ModelMgr:GetModel(EModelType.SDK):GetCurrentServerTime()
        local left_time = rec_end_time - cur_server_time
        uiElemsBinder.timeDes.text = string.format(i18NStr.ACTIVITY_OUTFIT_TIME_LEFT, DateUtil.FormateDateBySec(left_time))
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.goBtn, self.OnClickGo)
    UITools.AddSelfClickHandle(self, uiElemsBinder.activityImg, self.OnClickImg)
    UITools.AddSelfButtonClick(self, uiElemsBinder.infoBtn, self.OnClickInfo)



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

function M:OnClickGo()
    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.costumeCouponRecharge)
end

function M:OnClickImg()
    self:OnClickGo()
end

function M:OnClickInfo()
    local activity_data = self.activity_data
    local start_time = activity_data.startTime
    local rec_end_time = activity_data.receiveEndTime
    local m1 = tonumber(os.date("%m", start_time))
    local d1 = tonumber(os.date("%d", start_time))
    local m2 = tonumber(os.date("%m", rec_end_time))
    local d2 = tonumber(os.date("%d", rec_end_time))
    local hm = os.date(" %H:%M", rec_end_time)
    local content = string.format(i18NStr.ACTIVITY_OUTFIT_POPUP_CONTENT,m1,d1,m2,d2, hm)
    UIHelper.ShowView(UIViewDef.CommonPopupRegular, i18NStr.ACTIVITY_OUTFIT_POPUP_TITLE, content)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
end

return M
