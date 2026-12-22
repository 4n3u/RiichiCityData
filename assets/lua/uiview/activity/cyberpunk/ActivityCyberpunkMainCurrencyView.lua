local UIViewBase = require "Modules/UIView/UIViewBase"

---@class ActivityCyberpunkMainCurrencyView:UIViewBase
local M = class(UIViewBase)

function M:OnInit()
    self.isOpenTip = false
    self.tipBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.ruleTipPanel)
    self.tipBinder.content.text = i18NStr.activity_pixel_propst_001
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.itemId = nil
end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBg, self.OpenTip)

    local tipBinder = self.tipBinder
    tipBinder.trigger.onPointEvent = function()
        tipBinder.go:SetActive(false)
    end

    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnItemUpdate)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

--region 注册事件

--endregion

--region 网络事件

function M:OnItemUpdate()
    if self.itemId then
        local uiElemsBinder = self.uiElemsBinder
        local num = self.bagpackModel:GetItemNum(self.itemId)
        uiElemsBinder.currencyNum.text = FormatUtil.FormatThreeNum(num)
    end
end

--endregion

function M:SetItemId(itemId)
    self.itemId = itemId
    self:OnItemUpdate()
end

function M:IsOpenTip()
    return self.isOpenTip
end

function M:CloseTip()
    local tipBinder = self.tipBinder
    tipBinder.go:SetActive(false)
    self.isOpenTip = false
end

function M:OpenTip()
    local tipBinder = self.tipBinder
    tipBinder.go:SetActive(true)
    self.isOpenTip = true
end

return M