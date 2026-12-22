--[[
    多個toggle
]]

local M = class()
function M:ctor(toggle_list, select_idx, colors, on_change_cb, params, on_click_same)
    if select_idx == nil then
        select_idx = 1
    end
    if select_idx > #toggle_list then
        logError("MultiToggleComp select_idx:%s,%s", select_idx, #toggle_list)
        return
    end
    self.colors = colors
    self.on_change_cb = on_change_cb
    self.on_click_same_cb = on_click_same
    self.params = params
    self.select_idx = select_idx
    self.elemsBinders = {}
    self.toggle_list = toggle_list
    for _, toggle_go in ipairs(toggle_list) do
        local elemsBinder = CommonHelper.GetUIElemBinder(toggle_go)
        self.elemsBinders[_] = elemsBinder
        UITools.AddSelfClickHandle(self, toggle_go, self.OnClickToggle, _)
    end
    self:RefreshUI()
end

function M:OnClickToggle(go, idx)
    if self:IsDisableItem(idx) then
        if self.on_click_disable ~= nil then
            self.on_click_disable(self.params, idx)
        end
        return
    end
    if self.select_idx == idx then
        if self.on_click_same_cb ~= nil then
            self.on_click_same_cb(self.params, idx)
        end
        return
    end
    
    local pre_select_idx = self.select_idx
    self.pre_select_idx = pre_select_idx
    self.select_idx = idx
    self:RefreshUI()
    if self.on_change_cb ~= nil then
        self.on_change_cb(self.params, idx, pre_select_idx)
    end
end

function M:RefreshUI()
    for _, elemsBinder in ipairs(self.elemsBinders) do
        if _ == self.select_idx then
            if elemsBinder.select ~= nil then
                elemsBinder.select:SetActive(true)
            end
            if elemsBinder.normal ~= nil then
                elemsBinder.normal:SetActive(false)
            end
            if self.colors ~= nil and elemsBinder.name_txt then
                elemsBinder.name_txt.color = self.colors[1]
            end
        else
            if self.hide_list ~= nil and self.hide_list[_] then
            else
                if elemsBinder.select ~= nil then
                    elemsBinder.select:SetActive(false)
                end
                if not self:IsDisableItem(_) then
                    if elemsBinder.normal ~= nil then
                        elemsBinder.normal:SetActive(true)
                    end
                    if self.colors ~= nil and elemsBinder.name_txt then
                        elemsBinder.name_txt.color = self.colors[2]
                    end
                end
            end
        end
    end
end

function M:GetSelectIdx()
    return self.select_idx
end

function M:UpdateName(names, is_update_count)
    for _, elemsBinder in ipairs(self.elemsBinders) do
        if elemsBinder.name_txt ~= nil then
            elemsBinder.name_txt.text = names[_]
        elseif elemsBinder.names ~= nil then
            for __, name_txt in ipairs(elemsBinder.names) do
                name_txt.text = names[_]
            end
        end
    end
    if is_update_count then
        self:ShowCount(#names)
    end
end

--[[
    跳回到上次選擇的選項
]]
function M:ForwardSelect(is_toggle_event)
    if self.pre_select_idx ~= nil then
        local last_idx = self.select_idx
        self.select_idx = self.pre_select_idx
        self:RefreshUI()
        if is_toggle_event and self.on_change_cb ~= nil then
            self.on_change_cb(self.params, self.select_idx, last_idx)
        end
    end
end

--[[
    禁止編輯
]]
function M:DisableEditor(is_disable, is_clear_event)
    for _, toggle_go in ipairs(self.toggle_list) do
        local graphic = toggle_go:GetComponent("UnityEngine.UI.Graphic")
        graphic.raycastTarget = not is_disable
        if is_clear_event then
            if is_disable then
                UITools.RemoveSelfClickHandle(self, toggle_go, self.OnClickToggle, _)
            else
                UITools.AddSelfClickHandle(self, toggle_go, self.OnClickToggle, _)
            end
        end
    end
end

function M:SetSelect(idx)
    self.select_idx = idx
    self:RefreshUI()
end

function M:IsDisableItem(idx)
    -- body
    if self.disable_items == nil then
        return
    end

    return self.disable_items[idx] ~= nil
end
--[[
    禁用某个选择
]]
function M:DisableItem(idx)
    if self.disable_items == nil then
        self.disable_items = {}
    end
    self.disable_items[idx] = idx
    if self.colors ~= nil and self.colors[3] ~= nil then
        self.elemsBinders[idx].name_txt.color = self.colors[3]
    end
    if self.elemsBinders[idx].disable ~= nil then
        self.elemsBinders[idx].disable:SetActive(true)
        if self.elemsBinders[idx].normal ~= nil then
            self.elemsBinders[idx].normal:SetActive(false)
        end
    end
end

--[[
    启用某个选择
]]
function M:EnableItem(idx)
    if self.disable_items == nil then
        self.disable_items = {}
    end
    self.disable_items[idx] = nil
    if self.colors ~= nil and self.colors[1] ~= nil then
        self.elemsBinders[idx].name_txt.color = self.colors[1]
    end
    if self.elemsBinders[idx].disable ~= nil then
        self.elemsBinders[idx].disable:SetActive(false)
        if self.elemsBinders[idx].normal ~= nil then
            self.elemsBinders[idx].normal:SetActive(true)
        end
    end
end

function M:SetActive(idx, b)
    self.toggle_list[idx]:SetActive(b)
    if self.hide_list == nil then
        self.hide_list = {}
    end
    self.hide_list[idx] = not b
end

function M:ClearDisableItems()
    if self.disable_items ~= nil then
        for _, __ in pairs(self.disable_items) do
            if self.colors ~= nil and self.colors[2] ~= nil then
                self.elemsBinders[_].name_txt.color = self.colors[2]
            end
            self.disable_items[_] = nil
        end
    end
    self.hide_list = nil
end

function M:UpdateTxtStyle(rot, sizeDelta)
    for _, elemsBinder in ipairs(self.elemsBinders) do
        if elemsBinder.name_txt ~= nil then
            local name_trans = elemsBinder.name_txt.transform
            name_trans.localEulerAngles = rot
            name_trans.sizeDelta = sizeDelta
        elseif elemsBinder.names ~= nil then
            for __, name_txt in ipairs(elemsBinder.names) do
                local name_trans = name_txt.transform
                name_trans.localEulerAngles = rot
                name_trans.sizeDelta = sizeDelta
            end
        end
        
    end
end

function M:ShowCount(count)
    for _, go in ipairs(self.toggle_list) do
        go:SetActive(_ <= count)
    end
end

return M