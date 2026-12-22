--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/8/1 10:28:38
    Comment:    
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    self.ok_call_back = nil
    self.cancel_call_back = nil
    self.dis_mask = nil
end

function M:OnShow(tip,ok_call_back,cancel_call_back,dis_mask)
    local uiElemsBinder = self.uiElemsBinder
    self.ok_call_back = ok_call_back
    self.cancel_call_back = cancel_call_back
    self.dis_mask = dis_mask
    uiElemsBinder.content.text = tip or ""
    uiElemsBinder.cancelBtn:SetActive(cancel_call_back ~= nil)
    uiElemsBinder.okBtn:SetActive(ok_call_back ~= nil)
    uiElemsBinder.closeBtn:SetActive(dis_mask == nil)
end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickMask)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cancelBtn, self.OnClickCancel)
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

---------------------------------------------------------------------

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickMask()
    if self.dis_mask then
        return
    end
    self:OnClickClose()
end

function M:OnClickCancel()
    if self.cancel_call_back then
        self.cancel_call_back()
    end
    self:OnClickClose()
end

function M:OnClickOk()
    if self.ok_call_back then
        self.ok_call_back()
    end
    self:OnClickClose()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.act_lycoris_game_title_005
    uiElemsBinder.okTxt.text = i18NStr.act_lycoris_game_btn_002
    uiElemsBinder.cancelTxt.text = i18NStr.act_lycoris_game_btn_003
end

return M
