
local UIViewBase = require "Modules/UIView/UIViewBase"
local SweetTipsView = class(UIViewBase)

function SweetTipsView:ctor()
    -- self.ObjName = "SweetTipsPanel"
end

function SweetTipsView:OnInit(go)
    local tmpUIElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandle(self, tmpUIElemsBinder.closeBtnGo, self.OnClickCloseBtn)
    UITools.AddSelfClickHandle(self, tmpUIElemsBinder.btn1Go, self.OnClickBtn1)
    UITools.AddSelfClickHandle(self, tmpUIElemsBinder.btn2Go, self.OnClickBtn2)
end

function SweetTipsView:OnInitEvent()
end

function SweetTipsView:OnShow(content, btn1CB, btn1Name, btn2CB, btn2Name)
    self.btn1CB = btn1CB
    self.btn2CB = btn2CB
    local tmpUIElemsBinder = self.uiElemsBinder

    if content then
        tmpUIElemsBinder.contentText.text = content
    end

    tmpUIElemsBinder.btn1Go:SetActive(btn1CB ~= nil)
    tmpUIElemsBinder.btn2Go:SetActive(btn2CB ~= nil)

    if btn1Name then
        tmpUIElemsBinder.btn1NameText.text = btn1Name
    end

    if btn2Name then
        tmpUIElemsBinder.btn2NameText.text = btn2Name
    end
end

function SweetTipsView:OnClose()
    self.btn1CB = nil
    self.btn2CB = nil
end

function SweetTipsView:OnUnInitEvent()
end

function SweetTipsView:OnDestroy()
end


function SweetTipsView:OnClickCloseBtn()
    self:Close()
end

function SweetTipsView:OnClickBtn1()
    local tmpCB = self.btn1CB
    self:Close()

    if tmpCB then
        tmpCB()
    end
end

function SweetTipsView:OnClickBtn2()
    local tmpCB = self.btn2CB
    self:Close()

    if tmpCB then
        tmpCB()
    end
end

return SweetTipsView