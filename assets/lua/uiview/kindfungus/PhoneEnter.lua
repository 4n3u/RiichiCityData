local M     = class()
--instane:手机入口
function M:ctor(go,parent)
    self.go          = go
    self.parent      = parent
    self.elemsBinder = nil
    self:Init()
    self:InitEvent()
end

function M:Init()
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self,elemsBinder.go,self.OnClickPhoneGo)
end

function M:SetActive(flag)
    local elemsBinder = self.elemsBinder
    elemsBinder.go:SetActive(flag)
end

function M:OnClickPhoneGo()

    self.parent:ShowPhone()
end


function M:Destroy()

end

return M