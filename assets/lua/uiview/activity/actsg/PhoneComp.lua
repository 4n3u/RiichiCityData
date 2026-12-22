local M = class()

local PhoneStyle = {
    Black = 1,
    Blue = 2,
}

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go = go
    self.parent = parent
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)
    self.phone_normal_go = nil
    self.phone_light_go  = nil
    self.cur_style = PhoneStyle.Blue 
    self.has_msg = false
    self:Init()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    if self.cur_style == PhoneStyle.Blue then
        self.phone_normal_go = elemsBinder.phonBlue
        self.phone_light_go = elemsBinder.phoneBlueLight
    else
        self.phone_normal_go = elemsBinder.phoneBlack
        self.phone_light_go = elemsBinder.phoneBlackLight
    end
end

function M:SetPhoneStyle(style)
    self.cur_style = style
    self:Init()
end

function M:SetPhoneMsg(flag)
    self.has_msg = flag
    self.phone_light_go:SetActive(flag)
    self.phone_normal_go:SetActive(not flag)
end

function M:GetHasMsg()
    return self.has_msg
end

function M:UpdateLanguage()

end

function M:Destroy()

end

return M