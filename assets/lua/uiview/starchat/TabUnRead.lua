--tab未读数据
local M = class()

function M:ctor(go,parent)
    self.go = go
    self.parent = parent
    self.un_read_num = 0
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
end


function M:SetUnRead(num)
    local elemsBinder = self.elemsBinder
    self.un_read_num = num
    if self.un_read_num > 0 then
        self.go:SetActive(true)
        elemsBinder.unread.text = self.un_read_num
    else
        self.go:SetActive(false)
    end
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:GetUnReadNum()
    return self.un_read_num
end

function M:Destroy()

end

return M