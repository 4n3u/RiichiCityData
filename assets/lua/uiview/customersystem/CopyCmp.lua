local M = class()

function M:ctor(go,parent)
    self.go          = go
    self.parent      = parent
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.copy_msg    = ""
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()

end

function M:InitEvent()
    local elemsBinder = self.elemsBinder 
    UITools.AddSelfClickHandle(self, elemsBinder.copyBtn, self.OnClickCopy)
    elemsBinder.rayCast.onPointEvent = function()
        self:SetActive(false)
    end
end

function M:ShowCopy(position,copy_msg)
    local elemsBinder = self.elemsBinder 
    elemsBinder.copyBtn.transform.position = position
    self.copy_msg = copy_msg
    self:SetActive(true)
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:OnClickCopy()

    csharp.NativeBridge.CopyTextToClipboard(self.copy_msg)
    CommonHelper.ShowTips(i18NStr.CONTACT_COPY_TIPS)
    self:SetActive(false)
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder 
    elemsBinder.copyTxt.text = i18NStr.ASSISTANT_FAQ_COPY_1
end

function M:Destroy()
    Event.RemoveSelfListener(self)
end


return M