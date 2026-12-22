local UIViewBase = require "Modules/UIView/UIViewBase"
local SrvMsgBoxView = class(UIViewBase)

function SrvMsgBoxView:ctor()
end

function SrvMsgBoxView:OnInit(go)
    local tmpUIElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandle(self, tmpUIElemsBinder.closeBtnGo, self.OnClickConfirmBtn)
    UITools.AddSelfClickHandle(self, tmpUIElemsBinder.confirmBtnGo, self.OnClickConfirmBtn)
end

function SrvMsgBoxView:OnInitEvent()
end

function SrvMsgBoxView:OnShow(content, callBack)
    local tmpUIElemsBinder = self.uiElemsBinder

    if content ~= nil then
        tmpUIElemsBinder.contentText.text = content
    end
    
    self.callBack = callBack
end

function SrvMsgBoxView:OnClose()
    self.callBack = nil
end

function SrvMsgBoxView:OnUnInitEvent()
end

function SrvMsgBoxView:OnDestroy()
    UITools.RemoveSelfClickHandle(self)
end


function SrvMsgBoxView:OnClickConfirmBtn(go)
    local tmpCallback = self.callBack

    self:Close()

    if tmpCallback then
        tmpCallback()
    end
end

return SrvMsgBoxView
