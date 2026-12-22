--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/8/24 16:25:47
    Comment     : 
]]
local UIViewBase       = require "Modules/UIView/UIViewBase"
local TimerTable       = require "Common/TimerTable"
local MultiToggleComp  =  require "UIView.Common.MultiToggleComp"
local M                = class(UIViewBase)

local ColorBlue = Color.New(52/255, 114/255, 159/255, 1)
local ColorRed = Color.New(246/255, 111/255, 150/255, 1)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.bagModel             = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.cost_way_cmp         = MultiToggleComp.new(uiElemsBinder.toggles, 1, nil, self.OnWaySelect, self)
    self.select_idx           = 1
    self.price_1 = 0
    self.price_2 = 0
end

function M:OnShow(msg,price_1,price_2,callback)
    local uiElemsBinder = self.uiElemsBinder
    self.callback = callback
    uiElemsBinder.content.text = msg
    uiElemsBinder.cost2.text = price_2
    uiElemsBinder.cost1.text = price_1 
    self.price_1 = price_1
    self.price_2 = price_2
    self:OnCMDRefreshCurrency()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOK)

    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCMDRefreshCurrency)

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

function M:OnCMDRefreshCurrency()
    local uiElemsBinder = self.uiElemsBinder
    local total_1 = self.bagModel:GetTicketNum()
    local total_2 = self.bagModel:GetItemNum(EnumDefine.ItemID.ClubCreate)
    uiElemsBinder.hasNum1.text = total_1
    uiElemsBinder.hasNum2.text = total_2
    
    if total_1 >= self.price_1 then
        uiElemsBinder.cost1.color = ColorBlue
    else
        uiElemsBinder.cost1.color = ColorRed
    end

    if total_2 >= self.price_2 then
        uiElemsBinder.cost2.color = ColorBlue
    else
        uiElemsBinder.cost2.color = ColorRed
    end
end

function M:OnWaySelect(idx)
    self.select_idx = idx
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOK()
    if self.callback then

        local item_id = EnumDefine.ItemID.ClubCreate
        if self.select_idx == 1 then
            item_id = EnumDefine.ItemID.FangCoupon
        end
        self.callback(self.select_idx,item_id)
    end
    self:OnClickClose()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.title.text = i18NStr.PROMPT_TITLE
    uiElemsBinder.okTxt.text = i18NStr.COMMON_NAME_QUEREN
    uiElemsBinder.hasTxt1.text = i18NStr.EXCHANGE_HAS_NAME
    uiElemsBinder.hasTxt2.text = i18NStr.EXCHANGE_HAS_NAME
    self.cost_way_cmp:UpdateName({i18NStr.Club_Create_Cost,i18NStr.Club_Create_Cost})
end

return M

