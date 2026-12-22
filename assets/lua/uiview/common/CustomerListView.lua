
local UIListView = require "UIView/Common/UIListView"
local M = class(UIListView)

function M:OnEndDrag()
    self.tigger_end = false
    local offset = -self.list_view.scrollOffset
    if offset <= self.load_height then
        if self.load_call_back ~= nil then
            self.load_call_back(self.handler, self.params)
        end
    end
end

function M:OnDrag()
    local list_view = self.list_view
    local offset = - list_view.scrollOffset
    if offset <= self.load_height then
        if self.drag_to_end ~= nil and not self.tigger_end then
            self.drag_to_end(self.handler, self.params)
            self.tigger_end = true
        end
    end
end

function M:GetScrollOffsetByDataIdx(data_idx)
    data_idx = Mathf.Clamp(data_idx, 0, self.list_view.datas.Count - 1);
    local contentSize = self.list_view.contentSize
    local viewSize = self.list_view.viewSize
    if (contentSize > viewSize) then
        local item =  self.list_view.datas:get_Item(data_idx)
        local targetOffset = -item.cachedPosition - item.cachedItemSize
        local scrollOffset = Mathf.Clamp(targetOffset, -(contentSize - viewSize), 0)
        return scrollOffset 
    else
        return nil
    end
end



return M