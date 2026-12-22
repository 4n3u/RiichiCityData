local M = class()

function M:ctor(go,select_idx,call_back,parent)
    self.go = go
    self.parent = parent
    self.call_back = call_back
    self.select_idx = select_idx
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.tabs = {}
    self:Init()
    self:InitEvent()
    self:SetSelect(select_idx)
    self:UpdateLanguage()
end

function M:Init()

end

function M:InitEvent()
    local elemsBinder = self.elemsBinder 
    for idx,go in pairs(elemsBinder.tabs or {}) do
        UITools.AddSelfClickHandle(self,go, self.OnClickTab,idx)
    end
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:SetSelect(idx,trigger)
    if trigger then
        self:OnClickTab(nil,idx)
    else
        self:RefreshSelect(idx)
    end
end

function M:SetTabActive(idx,flag)
    local elemsBinder = self.elemsBinder 
    elemsBinder.tabs[idx]:SetActive(flag)
end

function M:RefreshSelect(select_idx)
    local elemsBinder = self.elemsBinder
    for idx,go in pairs(elemsBinder.tabs or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        if select_idx == idx then
            ele.normal:SetActive(false)
            ele.select:SetActive(true)
        else
            ele.normal:SetActive(true)
            ele.select:SetActive(false)
        end 
    end
end

function M:OnClickTab(go,idx)
    if self.call_back then
        self.call_back(self.parent,idx,self.select_idx)
        self.select_idx = idx
        self:RefreshSelect(idx)
    end
end

function M:UpdateLanguage()

end

function M:Destroy()
    Event.RemoveSelfListener(self)
end


return M