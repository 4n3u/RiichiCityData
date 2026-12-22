
--多选toggle ，但至少选择一个
-- is_single_select  是否是单选
-- is_least_one   是否最少选择一个

local M = class()
function M:ctor(toggle_list,selects,stateColor, on_change_cb,param,context)
    self.toggle_list      = toggle_list
    self.kvselects        = {}
    self.is_single_select = false
    self.is_least_one     = false
    self.stateColor       = stateColor
    self.on_change_cb     = on_change_cb
    self.param            = param
    self.context          = context
    self.mappingTb        = {}
    self.toggleEles       = {}
    self.disables         = {}
    self:Init(selects)
end

function M:SetSingleSelect(flag)
    self.is_single_select = flag
end

function M:SetLeastOne(flag)
    self.is_least_one = flag
end

function M:SetMappingTb(map_tb)
    self.mappingTb = map_tb
end

function M:Init(selects)
    self.toggleEles = {}
    self.kvselects = {}
    local smp = {}
    for k,v in pairs(selects or {}) do
        self.kvselects[k] = true
    end
    for k,go in pairs(self.toggle_list or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.toggleEles,ele)
        UITools.AddSelfClickHandle(self, go, self.OnClickChips, k)
        local selected = self.kvselects[k] 
        if selected == nil then
            selected = false
        end
        self:RefreshState(ele,selected)
    end
end

function M:Select(idx,flag)
    if self.is_single_select then
        --单选
        for _,flag in pairs(self.kvselects or {}) do
            if flag then
                self.kvselects[_] = false
                local ele  = self.toggleEles[_]
                self:RefreshState(ele,false)
                break
            end
        end
        local ele  = self.toggleEles[idx]
        if ele.go.activeSelf then
            self:RefreshState(ele,true)
            self.kvselects[idx] = true 
        end      
    else
        --多选
        if self.is_least_one and flag == false then
            --至少选一个
            local selected = self:GetSelects()
            if #selected <= 1 then
                return
            end
        end
        local ele  = self.toggleEles[idx]
        if ele.go.activeSelf then
            self:RefreshState(ele,flag)
            self.kvselects[idx] = flag
        end
    end
end

--根据映射做选择
function M:SelectByMappingVal(map_val,flag)
    for k,v in pairs(self.mappingTb or {}) do
        if map_val == v then
            self:Select(k,flag)
            break
        end
    end
end

function M:GetSelects()
    local selected = {}
    for k,v in pairs(self.kvselects or {}) do
        if v then
            table.insert(selected,k)
        end
    end
    return selected
end

function M:GetSelectMappingVals()
    local vals = {}
    for k,v in pairs(self.kvselects or {}) do
        if v then
            local val = self.mappingTb[k]
            table.insert(vals,val)
        end
    end
    return vals
end

function M:GetSelectNames()
    
    local names = {}
    for k,v in pairs(self.kvselects or {}) do
        if v then
            local ele = self.toggleEles[k]
            local name = ele.name.text
            table.insert(names,name)
        end
    end
    return names
end

function M:GetKvSelects()
    return self.kvselects
end

function M:OnClickChips(go,idx)
    if self.disables[idx] then
        return
    end
    if self.is_single_select then
        for k,flag in pairs(self.kvselects or {}) do
            if flag then
                local ele = self.toggleEles[k]
                self:RefreshState(ele,false)
                self.kvselects[k] = false 
                break
            end
        end   
        local ele = self.toggleEles[idx]
        self:RefreshState(ele,true)
        self.kvselects[idx] = true
        if self.on_change_cb then
            self.on_change_cb(self.context,idx,true,self.param) 
        end
       
    else
        if self.is_least_one then
            --至少选择一个
            local flag = self.kvselects[idx]
            local change = not flag
            local selected = self:GetSelects()
            if flag and #selected <= 1 then
                return
            end
            local ele = self.toggleEles[idx]
            self:RefreshState(ele,change)
            self.kvselects[idx] = change
        else
            local flag = self.kvselects[idx]
            local change = not flag
            local ele = self.toggleEles[idx]
            self:RefreshState(ele,change)
            self.kvselects[idx] = change
        end
        if self.on_change_cb then
            self.on_change_cb(self.context,idx,true,self.param) 
        end
    end
end

function M:RefreshState(ele,flag)
    ele.normal:SetActive(not flag)
    ele.select:SetActive(flag)
    local color_idx = flag and 1 or 2
    ele.name.color = self.stateColor[color_idx]
end

function M:SetChipActive(idx,flag)
    local ele = self.toggleEles[idx]
    ele.go:SetActive(flag)
end

function M:SetChipActiveByMappingVal(map_val,flag)
    for k,v in pairs(self.mappingTb or {}) do
        if v == map_val then
            self:SetChipActive(k,flag)     
            break
        end
    end
end


function M:DisableItem(idx,flag)
    self.disables[idx] = flag
    local ele = self.toggleEles[idx]
    ele.disable:SetActive(flag)
end

function M:DisableItemByMappingVal(map_val,flag)
    for k,v in pairs(self.mappingTb or {}) do
        if v == map_val then
            self:DisableItem(k,flag)     
            break
        end
    end
end

function M:IsSelectAllActive()
    --是否选中了，所有激活的选项
    local active_count = 0
    for k,ele in pairs(self.toggleEles or {}) do
        if ele.go.activeSelf then
            active_count = active_count + 1
        end
    end
    local select_count = 0
    for k,v in pairs(self.kvselects or {}) do
        if v then
            select_count = select_count + 1
        end
    end
    return active_count == select_count
end

function M:SelectAllActive(flag)

    for k,ele in pairs(self.toggleEles or {}) do
        if ele.go.activeSelf then
            self:Select(k,true)
        end
    end
end


function M:GetParam()
    return self.param
end


return M