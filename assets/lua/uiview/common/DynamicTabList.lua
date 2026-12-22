--[[
    动态的tablist， 需要一个template，然后根据数据动态生成
    elemsBinder中 states(List)：3中状态 1:正常 2：选中 3：无效(灰色),三种状态是互斥的；如果List只有一个元素 则当做选中状态
                  names(List):  次tab的名称（可能会有多个text组件，但是内容都是相同的）
                  eventGo(GameObject): 响应点击事件
]]
local M = class()

function M:ctor(templateGo, on_init_cb, on_change_cb, handle)
    self.templateGo = templateGo
    self.ParentTrans = templateGo.transform.parent
    self.on_change_cb = on_change_cb
    self.on_init_cb = on_init_cb
    self.handle = handle
end

--[[
    datas: 数据，主要是tab 的名称
]]
function M:InitDatas(datas)
    local num = #datas
    self.num = num
    self.tab_infos = {}
    for i = 1, num do
        local tab_info = {}
        local tabGo
        if i == 1 then
            tabGo = self.templateGo
        else
            tabGo = FunctionUtil.newObject(self.templateGo, self.ParentTrans)
        end
        tabGo:SetActive(true)
        tab_info.tabGo = tabGo
        tab_info.idx = i
        local elemsBinder = CommonHelper.GetUIElemBinder(tabGo)
        tab_info.elemsBinder = elemsBinder
        for _, stateGo in ipairs(elemsBinder.states) do
            stateGo:SetActive(false)
        end
        if #elemsBinder.states > 1 then
            elemsBinder.states[1]:SetActive(true)
        end
        
        UITools.AddSelfClickHandle(self, elemsBinder.eventGo, self.OnClickTab, tab_info)
        self.tab_infos[i] = tab_info
        if self.on_init_cb ~= nil then
            self.on_init_cb(self.handle, tab_info, datas[i], i)
        else
            if elemsBinder.names ~= nil then
                for _, nameTxt in ipairs(elemsBinder.names) do
                    nameTxt.text = datas[i]
                end
            end
        end
    end
end

function M:OnClickTab(go, tab_info)
    --灰色状态下不可选
    if tab_info.disable then
        if self.on_change_cb ~= nil then
            self.on_change_cb(self.handle, go, tab_info, nil, tab_info.disable)
        end
        return
    end

    if self.select_tab_info == tab_info then
        return
    end

    local pre_select_idx
    if self.select_tab_info ~= nil then
        local states = self.select_tab_info.elemsBinder.states
        local states_len = #states
        --只设置了一个状态则默认是选中状态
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
        states[1]:SetActive(false)
        states[2]:SetActive(true)
    end
    
    if self.on_change_cb ~= nil then
        self.on_change_cb(self.handle, go, tab_info, pre_select_idx, tab_info.disable)
    end

end

function M:DisableTab(idx, disable)
    local tab_info = self.tab_infos[idx]
    if tab_info == nil then
        logError("tab_info is nil idx :%s", idx)
        return
    end

    tab_info.disable = disable
    local states = tab_info.elemsBinder.states
    states[1]:SetActive(not disable)
    states[2]:SetActive(false)
    states[3]:SetActive(disable)
end

function M:SelectTab(idx)
    self:OnClickTab(nil, self.tab_infos[idx])
end

function M:GetTabInfo(idx)
    return self.tab_infos[idx]
end

return  M