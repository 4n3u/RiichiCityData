--飘字
local M = class()

function M:ctor(go,parent)
    self.go                   = go
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self:Init()
end

function M:Init()

end

function M:Play(pos,count)
    local elemsBinder = self.elemsBinder
    self.go:SetActive(true)
    self.go.transform.position = pos
    elemsBinder.payCount.text = string.format("+%s",count)
    pos.y = pos.y + 0.2
    self.go.transform:DOMove(pos,0.5):OnComplete(function ()
        self.go:SetActive(false)
        self.parent:JoinFree(self)
    end)
end


return M
