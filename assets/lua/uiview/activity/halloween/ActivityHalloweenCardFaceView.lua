--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/10/19 12:20:11
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.call_back = nil
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
end

function M:OnShow(call_back)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.name.text = i18NStr.item_name_26002
    uiElemsBinder.okTxt.text = i18NStr.COMMON_NAME_YES
    uiElemsBinder.content.text = i18NStr.ACT_HW_CARD_FACE_DES
    uiElemsBinder.tip.text = i18NStr.ACT_HW_CARD_FACE_TIP
    self.call_back = call_back

end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.okBtn,self.OnClickOk)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
    self.bagpackModel:userEquip()

end

function M:OnClickOk()
    self:OnClickClose()
end

function M:OnClickClose()
    self:Close()
    if self.call_back then
        self.call_back()
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end
return M
