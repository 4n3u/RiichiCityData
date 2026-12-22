local M = class()
--base
function M:Create(go,parent,ins_type)
    self.ins_type = ins_type
    self.parent = parent
    self.go = go
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)
    self.is_init = false
end

function M:Init()
    self.is_init = true
end

function M:Refresh(data)
end

function M:IsInit()
    return self.is_init
end

function M:Active()
    self.go:SetActive(true)
end

function M:DisActive()
    self.go:SetActive(false)
end

function M:Destroy()

end

--度过一天了
function M:PassDay()
    
end


function M:RefreshTimes()
    
end

function M:UpdateLanguage()


end

return M