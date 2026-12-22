--[[
    针对一些固定奖励， 使用UGUI自带的Layout布局
    init_item_comps_fun可以传空
]]
---@class SimpleListView
local M = class()
local cache_vec2 = Vector2.New(0, 0)

function M:ctor(parentTran, tempGo, init_item_comps_fun, update_item_fun, handler, params)
    self.parent = parentTran
    self.tempGo = tempGo
    self.init_item_comps_fun = init_item_comps_fun
    self.update_item_fun = update_item_fun
    self.handler = handler
    self.params = params
    self.item_go_2_data = {}
    local scroll_rect = self.scroll_rect
    if scroll_rect == nil then
        scroll_rect = self.parent.gameObject:GetComponentInParent(typeof(UnityEngine.UI.ScrollRect))
        self.scroll_rect = scroll_rect
    end
end

function M:GetItemInfo(itemGo,index)
    local item_info = self.item_go_2_data[itemGo]
    if item_info == nil then
        item_info = {}
        self.item_go_2_data[itemGo] = item_info
        item_info.itemGo = itemGo
        item_info.elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
        if self.init_item_comps_fun ~= nil then
            self.init_item_comps_fun(self.handler, item_info, self.params,index)
        end
    end
    return item_info
end

function M:Clear()
    self.item_go_2_data = {}
end

function M:UpdateListData(datas)
    local childCount = self.parent.childCount
    local dataCount = #datas
    self.list_data = datas
    self.dataCount = dataCount
    for _, data in ipairs(datas) do
        local itemGo
        if _ <= childCount then
            itemGo = self.parent:GetChild(_ - 1).gameObject
        else
            itemGo = FunctionUtil.newObject(self.tempGo, self.parent)
        end
        itemGo:SetActive(true)
        local item_info = self:GetItemInfo(itemGo,_)
        if self.update_item_fun ~= nil then
            item_info.data = data
            item_info.data_idx = _
            self.update_item_fun(self.handler, item_info, data, _, self.params)
        end
    end

    --隐藏多余的组件
    if dataCount < childCount then
        for i = dataCount + 1, childCount do
            local child = self.parent:GetChild(i - 1)
            child.gameObject:SetActive(false)
        end
    end
end

--[[

]]
function M:AppendListData(datas)
    local childCount = self.parent.childCount
    local dataCount = #datas
    for _, data in ipairs(datas) do
        table.insert(self.list_data, data)
        local itemGo
        local childIdx = _ + self.dataCount
        if childIdx <= childCount then
            itemGo = self.parent:GetChild(childIdx - 1).gameObject
        else
            itemGo = FunctionUtil.newObject(self.tempGo, self.parent)
        end
        itemGo:SetActive(true)
        local item_info = self:GetItemInfo(itemGo,_)
        if self.update_item_fun ~= nil then
            item_info.data = data
            item_info.data_idx = childIdx
            self.update_item_fun(self.handler, item_info, data, childIdx, self.params)
        end
    end

    self.dataCount = self.dataCount + #datas
end

function M:ReloadDatas()
    if self.list_data == nil then
        return
    end
    for _, data in ipairs(self.list_data) do
        local itemGo = self.parent:GetChild(_ - 1).gameObject
        local item_info = self:GetItemInfo(itemGo,_)
        if self.update_item_fun ~= nil then
            item_info.data = data
            item_info.data_idx = _
            self.update_item_fun(self.handler, item_info, data, _, self.params)
        end
    end
end

function M:GetItemInfoByIdx(idx)
    if idx > self.dataCount then
        logError("idx is overflow idx:%s, dataCount:%s", idx, self.dataCount)
        return
    end
    local itemGo = self.parent:GetChild(idx - 1).gameObject
    return self:GetItemInfo(itemGo,idx)
end

function M:ScrollToPercent( percent )
    local scroll_rect = self.scroll_rect
    if scroll_rect == nil then
        scroll_rect = self.parent.gameObject:GetComponentInParent(typeof(UnityEngine.UI.ScrollRect))
        self.scroll_rect = scroll_rect
    end
    if scroll_rect == nil then
        logError("SimpleListView ScrollTo scrollrect is nil")
        return
    end
     if scroll_rect.vertical then
        scroll_rect.verticalNormalizedPosition = percent
    end
    if scroll_rect.horizontal then
        scroll_rect.horizontalNormalizedPosition = percent
    end
end

function M:ScrollTo(data_idx)
    local count = #self.list_data
    if count <= 0 then
        return
    end
    if data_idx > count then
        data_idx = count
    else
        data_idx = data_idx - 1
    end
    local scroll_rect = self.scroll_rect
    if scroll_rect == nil then
        scroll_rect = self.parent.gameObject:GetComponentInParent(typeof(UnityEngine.UI.ScrollRect))
        self.scroll_rect = scroll_rect
    end
    if scroll_rect == nil then
        logError("SimpleListView ScrollTo scrollrect is nil ")
        return
    end
    local normal_pos = data_idx / count
    if scroll_rect.vertical then
        scroll_rect.verticalNormalizedPosition = 1 - normal_pos
        --local pos = scroll_rect.normalizedPosition
        --scroll_rect.normalizedPosition = cache_vec2:Set(normal_pos, pos.y)
    end
    if scroll_rect.horizontal then
        if data_idx == 0 then
            scroll_rect.horizontalNormalizedPosition = 0
        elseif data_idx == count-1 then
            scroll_rect.horizontalNormalizedPosition = 1
        else
            scroll_rect.horizontalNormalizedPosition = (data_idx+1) / count
        end

        --local pos = scroll_rect.normalizedPosition
        --scroll_rect.normalizedPosition = cache_vec2:Set(pos.x, normal_pos)
    end
end

return M