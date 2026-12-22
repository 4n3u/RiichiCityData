--ins：刀光
local M             = class()

function M:ctor(go,id,parent)
    self.go                   = go
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(go)
    self.transform            = go.transform
    self.poly                 = self.elemsBinder.poly
    self.animator             = self.elemsBinder.animator
    self:Init()
end

function M:Init()
    local elemsBinder = self.elemsBinder
end

function M:GetPos()
    return self.go.transform.position
end

function M:SetParent(parent)
    self.transform.parent = parent
end

function M:SetPos(pos)
    self.transform.position = pos
end

function M:SetRotate(rotate)
    self.transform.rotation = rotate
end

function M:SetScale(scale)
    self.transform.localScale = scale
end

function M:GetPoly()
    return self.poly
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:Destroy()
    csharp.GameObject.DestroyImmediate(self.go)
end

function M:Pause()
    self.animator.speed = 0
end

function M:KeepGoing()
    self.animator.speed = 1
end

return M