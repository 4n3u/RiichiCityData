
local M = class()

function M:ctor(go,parent)
    self.go                   = go
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.expand               = false
    self.item_gos             = {}
    self.select_id            = 0
    self.item_eles            = {}
    self.datas                = {}
    self.handle               = nil
    self.handle2              = nil
    self.callback             = nil
    self.callback2            = nil
    self.unselect_name        = ""
    self:Init()
    self:InitEvent()
end

function M:Init()

end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.arrowBtn, self.OnClickExpand)
end
function M:BindSelectEvent(handle,callback)
    self.handle = handle
    self.callback = callback
end

function M:BindExpandEvent(handle,callback)
    self.handle2 = handle
    self.callback2 = callback
end

function M:SetUnSeletName(name)
    local elemsBinder = self.elemsBinder
    self.unselect_name = name
    if self.select_id == 0 then
        elemsBinder.selectTxt.text = self.unselect_name
    end
end

function M:SetName(name)
    local elemsBinder = self.elemsBinder
    elemsBinder.name.text = name
end

function M:SetNavs(list)
    self.item_eles = {}
    self.datas = list
    for k,go in pairs(self.item_gos or {}) do
        go:SetActive(false)
    end
    for k,v in pairs(list or {}) do
        local go = self:GetOrCreateNavItem(k)
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.navName.text = v.name
        UITools.RemoveSelfClickHandle(self, ele.go)
        UITools.AddSelfClickHandle(self, ele.go, self.OnClickSelectItem,k,v)
        table.insert(self.item_eles,ele)
        if self.select_id == v.id then
            ele.select:SetActive(true)
        else
            ele.select:SetActive(false)
        end
    end
end

function M:SetSelect(id)
    local elemsBinder = self.elemsBinder
    self.select_id = id
    local idx = 0
    for k,v in ipairs(self.datas or {}) do
        if v.id == id then
            idx = k
            break
        end
    end

    for k, ele in pairs(self.item_eles or {}) do
        if k == idx then
           ele.select:SetActive(true) 
        else
           ele.select:SetActive(false)
        end
    end
    local data = self.datas[idx]
    elemsBinder.selectTxt.text = data.name 
    if idx == 0 then
        elemsBinder.selectTxt.text = self.unselect_name
    end
end

function M:HideExpand()
    self.expand = false
    self.elemsBinder.expandNode:SetActive(false)
end

function M:OnClickSelectItem(go,idx,data)

    if data.disable then
        return
    end
    self:SetSelect(data.id)
    self:OnClickExpand()
    if self.callback then
        self.callback(self.handle,idx,data)
    end
end

function M:GetOrCreateNavItem(idx)
    local elemsBinder = self.elemsBinder
    local go = self.item_gos[idx]
    if go == nil then
        go = FunctionUtil.newObject(elemsBinder.navItem,  elemsBinder.expandRtf)
        self.item_gos[idx] = go
    end
    go:SetActive(true)
    return go
end

function M:OnClickExpand()
    self.expand = not self.expand
    local elemsBinder = self.elemsBinder
    elemsBinder.expandNode:SetActive(self.expand)
    if self.callback2 then
        self.callback2(self.handle2,self.expand)
    end
end


function M:Destroy()


end


return M