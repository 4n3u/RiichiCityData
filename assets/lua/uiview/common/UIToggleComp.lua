--[[
    Toggle組件
]]
local M = class()
function M:ctor(toggle_go, is_select, colors, on_change_cb, params)
    self.toogle_go = toggle_go
    self.on_change_cb = on_change_cb
    self.params = params
    self.colors = colors
    self.elemsBinder = CommonHelper.GetUIElemBinder(toggle_go)
    if is_select == nil then
        is_select = true
    end
    self.is_select = is_select
    self:RefreshUI()
    self.toggle_go = toggle_go
    UITools.AddClick(toggle_go, function ()
        self.is_select = not self.is_select
        self:RefreshUI()
        if self.on_change_cb ~= nil then
            self.on_change_cb(self.is_select, self.params)
        end
    end)
end

function M:RefreshUI()
    if self.elemsBinder.close ~= nil then
        self.elemsBinder.close:SetActive(not self.is_select)
    end
    self.elemsBinder.open:SetActive(self.is_select)
    local color_idx
    if self.is_select then
        color_idx = 1
    else
        color_idx = 2
    end
    local name_txt = self.elemsBinder.name_txt
    if name_txt ~= nil then
        if self.colors ~= nil then
            name_txt.color = self.colors[color_idx]
        end
        if self.names ~= nil then
            name_txt.text = self.names[color_idx]
        end
    end
    
end

function M:IsSelect()
    return self.is_select
end

function M:UpdateName(names)
    self.names = names
    if self.elemsBinder.names ~= nil then
        for idx, name_txt in ipairs(self.elemsBinder.names) do
            name_txt.text = names[idx]
        end
    end
    self:RefreshUI()
end

--[[
    禁止編輯
]]
function M:DisableEditor(is_disable)
    local graphic = self.toggle_go:GetComponent("UnityEngine.UI.Graphic")
    graphic.raycastTarget = not is_disable

    if self.elemsBinder.normalDisable ~= nil and self.elemsBinder.normalSelect ~= nil and self.elemsBinder.lockDisable ~= nil and self.elemsBinder.lockSelect ~= nil then
        self.elemsBinder.normalDisable:SetActive(not is_disable)
        self.elemsBinder.normalSelect:SetActive(not is_disable)
        self.elemsBinder.lockSelect:SetActive(is_disable)
        self.elemsBinder.lockDisable:SetActive(is_disable)
    end
end

function M:SetSelect(is_select)
    self.is_select = is_select
    self:RefreshUI()
end

return M