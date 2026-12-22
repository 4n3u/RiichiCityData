--[[
    静态的TabList, 已经在Prefab中创建好所有的Tab
]]
local M = class()
function M:ctor(tabs, on_change_cb, handle)
    self.on_change_cb = on_change_cb
    self.tab_infos = {}
    self.handle = handle
    for _, tabGo in ipairs(tabs) do
        local tab_info = {}
        tab_info.tabGo = tabGo
        local elemsBinder = CommonHelper.GetUIElemBinder(tabGo)
        tab_info.elemsBinder = elemsBinder
        tab_info.idx = _
        UITools.AddSelfClickHandle(self, elemsBinder.eventGo, self.OnClickTab, tab_info)
        for _, stateGo in ipairs(elemsBinder.states) do
            stateGo:SetActive(false)
        end
        if #elemsBinder.states > 1 then
            elemsBinder.states[1]:SetActive(true)
        end

        self.tab_infos[_] = tab_info
    end
end

function M:OnClickTab(go, tab_info)
    if self.select_tab_info == tab_info then
        return
    end

    local pre_select_idx
    if self.select_tab_info ~= nil then
        local states = self.select_tab_info.elemsBinder.states
        --只设置了一个状态则默认是选中状态
        local states_len = #states
        if states_len == 1 then
            states[1]:SetActive(false)
        elseif states_len > 1 then
            states[1]:SetActive(true)
            states[2]:SetActive(false)
        end
        pre_select_idx = self.select_tab_info.idx
    end

    self.select_tab_info = tab_info
    local states = tab_info.elemsBinder.states
    local states_len = #states
    if states_len == 1 then
        states[1]:SetActive(true)
    elseif states_len > 1 then
        states[1]:SetActive(true)
        states[2]:SetActive(false)
    end

    if self.on_change_cb ~= nil then
        self.on_change_cb(self.handle, go, tab_info, pre_select_idx)
    end
end

function M:SelectTab(idx)
    self:OnClickTab(nil, self.tab_infos[idx])
end

return M