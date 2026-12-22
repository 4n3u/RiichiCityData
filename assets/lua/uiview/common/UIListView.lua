--[[
    ListView的lua封装
]]
----@class UIListView
local UIListView = class()
local unpack = unpack
--
--[[
    创建:UIList.new
    init_item_comps_fun(itemGo):初始化item组件
    update_item_fun(item_info, data): 组件数据更新,一般是初始化 或者组件动态替换刷新
    用法 参照RankingView
]]
function UIListView:ctor(list_view, init_item_comps_fun, update_item_fun, handler, params)
    if list_view == nil then
        logError("list_view is nil")
    end

    if init_item_comps_fun == nil or update_item_fun == nil then
        logError(" init_item_comps_fun, update_item_fun is nil")
    end

    self.list_view = list_view
    self.init_item_comps_fun = init_item_comps_fun
    self.update_item_fun = update_item_fun
    self.handler = handler
    self.params = params

    list_view.onSetupEvent = function(item_data)
        self:OnSetupEvent(item_data)
    end

    -- list_view 创建的item -> item的组件详情信息(缓存)
    self.item_go_2_data = {}
end

function UIListView:SetOnScrolling( func )
    self.list_view.onScrolling = function ( ... )
        if func ~= nil then
            func(self.handler)
        end
    end
end

--[[
只有DListView才需要
]]
function UIListView:SetItemSizeFun(set_item_size)
    self.set_item_size = set_item_size
end

--[[
    ListViewSwipeHandler
]]
function UIListView:SetCenterOnFun(swipe_handler, center_on_fun)
    -- body
    self.swipe_handler = swipe_handler
    self.center_on_fun = center_on_fun
    swipe_handler.centerOn = function(idx)
        if center_on_fun ~= nil then
            if self.list_view.datas.Count <= 0 then
                --self.select_idx = 0
                return
            end
            --logWarn("select idx = %s", idx)
            local pre_select_idx = self.select_idx
            local pre_item_info
            if pre_select_idx ~= nil then
                pre_item_info = self:GetItemInfoByDataIdx(pre_select_idx + 1)
            end
            local item_info = self:GetItemInfoByDataIdx(idx + 1)
            if item_info == nil then
                --logError("item_info is nil idx = %s", idx)
            end
            self.select_idx = idx
            if item_info == nil then
                --当前的可能还未显示出来
                self.select_data_idx = nil
            else
                self.select_data_idx = idx + 1
            end
            center_on_fun(self.handler, item_info, idx + 1, pre_item_info)
        end
    end
end

function UIListView:OnSetupEvent(item_data)
    local itemGo = item_data.item.gameObject
    local item_data_idx = item_data.dataIndex
    local data_idx = item_data_idx + 1
    itemGo:SetActive(true)

    local item_info = self.item_go_2_data[itemGo]
    --还没有初始化过
    if item_info == nil then
        item_info = self.init_item_comps_fun(self.handler, itemGo, self.params)
        self.item_go_2_data[itemGo] = item_info
    end
    local data = self.list_data[data_idx]
    --数据不一致
    if item_info.data ~= data then
        --logWarn("OnSetupEvent data_idx = %s", data_idx)
        item_info.data_idx = data_idx
        --更新item的数据
        item_info.data = data
    end
    self.update_item_fun(self.handler, item_info, data, data_idx, self.params)
    --刷新下选择的item
    if self.select_idx ~= nil and self.select_data_idx == nil and self.select_idx == item_data_idx then
        self.select_data_idx  = data_idx
        if self.center_on_fun ~= nil then
            self.center_on_fun(self.handler, item_info, self.select_data_idx, nil)
        end
    end
end

function UIListView:RefreshData()
    if self.list_data ~= nil then
        for i, item_info in pairs(self.item_go_2_data) do
            if item_info.data then
                self.update_item_fun(self.handler, item_info, item_info.data, item_info.data_idx, self.params)
            end
        end
    end
end

--[[
    必须是数组型table，下标从1开始连续
]]
function UIListView:InitListData(list_data)
    if list_data == nil then
        list_data = {}
    end
    local list_view = self.list_view
    self.list_data = list_data
    for _, data in ipairs(list_data) do
        list_view:AddLuaData()
    end
    self:UpdateItemSize()
end

function UIListView:UpdateListData(list_data, resetScrollOffset)
    if list_data == nil then
        list_data = {}
    end
    local list_view = self.list_view
    local cur_count = list_view.datas.Count
    local total_count = #list_data
    self.list_data = list_data
    if cur_count < total_count then
        --有增加
        local add_count = total_count - cur_count
        for i = 1, add_count do
            list_view:AddLuaData()
        end
    elseif cur_count > total_count then
        -- 有减少
        local remove_count = cur_count - total_count
        for i = cur_count, total_count + 1, -1 do
            list_view:RemoveData(i - 1)
        end
    end
    self:UpdateItemSize()

    if resetScrollOffset == nil then
        resetScrollOffset = false
    end
    --刷新当前显示的数据
    list_view:ReloadDatas(resetScrollOffset)
    self.select_data_idx = nil
end

function UIListView:ReloadDatas(resetScrollOffset)
    resetScrollOffset = resetScrollOffset or false
    self.list_view:ReloadDatas(resetScrollOffset)
end

--[[
    ListViewItemData. cachedItemSize
]]
function UIListView:UpdateItemSize()
    if self.set_item_size ~= nil then
        local datas = self.list_view.datas
        for i, data in ipairs(self.list_data) do
            local item = datas:get_Item(i - 1)
            if item == nil then
                logError("item is nil i %s, %s", i, #self.list_data)
            end
            self.set_item_size(self.handler, item, data, i)
        end
    end
end

--[[

]]
function UIListView:SmoothScrollTo(data_idx)
    if self.swipe_handler == nil then
        logError("only support swipe_hander please set!")
        return
    end
    --可能gameObject是active false状态
    if self.swipe_handler.listView == nil then
        return
    end
    self.swipe_handler:SmoothScrollTo(data_idx - 1)
end

function UIListView:ScrollTo(data_idx)
    if data_idx > 0 then
        self.list_view:ScrollTo(data_idx - 1)
    else
        self.list_view:ScrollTo(0)
    end
end

function UIListView:GetItemInfoByDataIdx(data_idx)
    if data_idx <= 0 then
        logError("data_idx is %s", data_idx)
        return
    end
    if self.list_data == nil then
        return
    end
    local dataCount = #self.list_data
    if dataCount <= 0 or data_idx > dataCount then
        return
    end
    local item = self.list_view.datas:get_Item(data_idx - 1)
    if item == nil then
        logError("item is nil data_idx %s", data_idx)
        return
    end
    if item.item == nil then
        --还未显示出来
        return
    end
    return self.item_go_2_data[item.item.gameObject]
end

function UIListView:GetItemGoByDataIdx(data_idx)
    if data_idx <= 0 then
        logError("data_idx is %s", data_idx)
        return
    end
    if self.list_data == nil then
        return
    end
    local dataCount = #self.list_data
    if dataCount <= 0 or data_idx > dataCount then
        return
    end
    local item = self.list_view.datas:get_Item(data_idx - 1)
    if item == nil then
        logError("item is nil data_idx %s", data_idx)
        return
    end
    if item.item == nil then
        --还未显示出来
        return
    end
    return item.item.gameObject
end

function UIListView:AddDragLoad(load_call_back, load_height, drag_to_end)
    if load_height == nil then
        load_height = 100
    end
    self.load_height = load_height
    self.load_call_back = load_call_back
    self.drag_to_end = drag_to_end
    local event_handler_comp = csharp.EventHandlerComp.GetOrAdd(self.list_view.gameObject)
    event_handler_comp.onEndDrag = function()
        self:OnEndDrag()
    end
    event_handler_comp.onDrag = function()
        self:OnDrag()
    end
end

function UIListView:OnEndDrag()
    self.tigger_end = false
    local offset = -self.list_view.scrollOffset - self.list_view.contentSize + self.list_view.viewSize
    --log("offset %s", offset)
    if offset >= self.load_height then
        log("drag to load. %s", offset)
        if self.load_call_back ~= nil then
            self.load_call_back(self.handler, self.params)
        end
    end
    --log("end normalizedOffset %s", self.list_view.normalizedOffset)
end

function UIListView:OnDrag()
    local list_view = self.list_view
    local offset = -list_view.scrollOffset - list_view.contentSize + list_view.viewSize
    log("drag offset %s", offset)
    if offset >= self.load_height then
        if self.drag_to_end ~= nil and not self.tigger_end then
            self.drag_to_end(self.handler, self.params)
            self.tigger_end = true
        end
    end

    --log("drag normalizedOffset %s", self.list_view.normalizedOffset)
    --local offset = -self.list_view.scrollOffset - self.list_view.contentSize + self.list_view.viewSize
    --log("drag offset %s, %s, %s", self.list_view.scrollOffset, self.list_view.contentSize, offset)
end

function UIListView:CheckHasAfter(data_idx)
    if data_idx <= 0 then
        return false
    end
    if self.list_data == nil then
        return false
    end
    local dataCount = #self.list_data
    if dataCount <= 0 or data_idx > dataCount then
        return false
    end
    local item = self.list_view.datas:get_Item(data_idx - 1)
    if item == nil then
        return false
    end
    return true
end

function UIListView:GetScrollOffset()

    return self.list_view.scrollOffset
end

function UIListView:SetScrollOffset(offset)
    self.list_view.scrollOffset = offset
end

function UIListView:GetDataCount()

    local list = self.list_data or {}
    return #list 
end

return UIListView
