--- 横向平移轮播：items 为三个横向排列的 GameObject，layout_root 为容器。
local LoopScrollCmp = require "UIView/Common/LoopScrollCmp"
local M = class(LoopScrollCmp)
local cache_vec2 = Vector2.New(0, 0)
local cache_vec3 = Vector3.New(0, 0, 0)
local SLOT_PREV, SLOT_CUR, SLOT_NEXT = 1, 2, 3

function M:InitTransition(options)
    self.itemWidth = options.itemWidth or 0
    self.moveTime = options.moveTime or 1
    self.moveEase = options.moveEase or csharp.Ease.Linear
    if self.itemWidth <= 0 then
        logError("LoopScrollSlideCmp: itemWidth 必须大于0")
    end
end

function M:StopTransition()
    local binder = self.elemsBinder
    if binder ~= nil and not FunctionUtil.IsNil(binder.layout_root) then
        binder.layout_root:DOKill()
    end
end

function M:RefreshItems()
    self:FillSlots(self.index)
end

--把三个槽位的数据交给外部回调去填
function M:FillSlots(index)
    if self.onRefreshItem == nil then
        return
    end
    local slots = self.slotBinders
    local curBinder = slots[SLOT_CUR]
    if curBinder ~= nil then
        self.onRefreshItem(curBinder, index, self.dataList and self.dataList[index] or nil)
    end

    if self.count <= 1 then
        --只有一条时左右两个槽位用不上，直接隐掉，避免露出上一次的残留内容
        self:SetSlotActive(SLOT_PREV, false)
        self:SetSlotActive(SLOT_NEXT, false)
        return
    end

    local prevIndex, nextIndex
    if self.count == 2 then
        prevIndex = (index == 1) and 2 or 1
        nextIndex = prevIndex
    else
        prevIndex = self:WrapIndex(index - 1)
        nextIndex = self:WrapIndex(index + 1)
    end

    for _, v in ipairs({ { SLOT_PREV, prevIndex }, { SLOT_NEXT, nextIndex } }) do
        local binder = slots[v[1]]
        if binder ~= nil then
            self:SetSlotActive(v[1], true)
            self.onRefreshItem(binder, v[2], self.dataList and self.dataList[v[2]] or nil)
        end
    end
end

function M:ApplyTransition(index, backoff)
    local elemsBinder = self.elemsBinder
    if elemsBinder == nil or FunctionUtil.IsNil(elemsBinder.layout_root) then
        return
    end

    self:FillSlots(index)

    local layout_root = elemsBinder.layout_root
    local restX = -self.itemWidth
    if self.hasMoved and self.count > 1 then
        layout_root:DOKill()
        if backoff then
            layout_root.anchoredPosition = cache_vec2:Set(-(self.itemWidth * 2), 0)
        else
            layout_root.anchoredPosition = cache_vec2:Set(0, 0)
        end
        local tween = layout_root:DOLocalMove(cache_vec3:Set(restX, 0, 0), self.moveTime)
        if self.moveEase ~= nil then
            tween:SetEase(self.moveEase)
        end
    else
        layout_root:DOKill()
        layout_root.anchoredPosition = cache_vec2:Set(restX, 0)
    end
    return true
end

return M
