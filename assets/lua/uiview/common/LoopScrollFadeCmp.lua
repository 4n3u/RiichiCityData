--- 透明渐变轮播：items 为两个位置重叠的 GameObject，各自挂 VariableBinder 和 CanvasGroup。
local LoopScrollCmp = require "UIView/Common/LoopScrollCmp"
local M = class(LoopScrollCmp)

function M:InitTransition(options)
    self.fadeTime = options.fadeTime or options.moveTime or 1
    self.fadeSlot = 1
    self.canvasGroups = {}
    self.canvasAlphaProperty = FunctionUtil.GetCanvasGroupAlphaProperty()
    if #self.slotGos < 2 then
        logError("LoopScrollFadeCmp: 至少需要两个 item")
    end
    for i, itemGo in ipairs(self.slotGos) do
        self.canvasGroups[i] = itemGo:GetComponent("CanvasGroup")
        if FunctionUtil.IsNil(self.canvasGroups[i]) then
            logError("LoopScrollFadeCmp: items[" .. i .. "] 缺少 CanvasGroup")
        end
    end
end

function M:StopTransition()
    self:StopFade()
end

function M:ResetTransition()
    self.fadeSlot = 1
end

function M:OnTransitionHidden()
    self:StopFade()
    self:ShowFadeSlot(self.fadeSlot)
end

function M:DestroyTransition()
    self:StopFade()
    if self.canvasAlphaProperty ~= nil then
        self.canvasAlphaProperty:Destroy()
        self.canvasAlphaProperty = nil
    end
    self.canvasGroups = {}
end

function M:RefreshItems()
    local binder = self.slotBinders[self.fadeSlot]
    if binder and self.onRefreshItem then
        self.onRefreshItem(binder, self.index, self.dataList[self.index])
    end
end

-- 停止透明度动画。重复切换时，下次从当前页重新开始。
function M:StopFade()
    if self.fadeTimer ~= nil then
        self.fadeTimer:Stop()
        self.fadeTimer = nil
    end
end

function M:ShowFadeSlot(slot)
    for i = 1, #self.slotGos do
        local active = i == slot and self.count > 0
        local group = self.canvasGroups[i]
        if not FunctionUtil.IsNil(group) then
            self.canvasAlphaProperty:Set(group, active and 1 or 0, nil)
        end
        self:SetSlotActive(i, active)
    end
end

-- 两个重叠槽位交替承载当前页和下一页，避免切换时覆盖正在显示的内容。
function M:ApplyTransition(index, backoff, previousIndex)
    local current = self.fadeSlot
    self:StopFade()
    self:ShowFadeSlot(current)

    local animate = self.hasMoved and self.count > 1 and index ~= previousIndex
        and self.fadeTime > 0
    local nextSlot = animate and (current == 1 and 2 or 1) or current
    local binder = self.slotBinders[nextSlot]
    local nextGroup = self.canvasGroups[nextSlot]
    local currentGroup = self.canvasGroups[current]
    if binder == nil or FunctionUtil.IsNil(nextGroup) or FunctionUtil.IsNil(currentGroup) then
        local nodeName = FunctionUtil.IsNil(self.go) and "<已销毁>" or self.go.name
        logError("LoopScrollFadeCmp: 节点 %s 槽位 %s 缺少 VariableBinder=%s、CanvasGroup=%s；当前槽位 %s 的 CanvasGroup 缺失=%s",
            nodeName, tostring(nextSlot), tostring(binder == nil), tostring(FunctionUtil.IsNil(nextGroup)),
            tostring(current), tostring(FunctionUtil.IsNil(currentGroup)))
        self:StopAutoScroll()
        return
    end

    self:SetSlotActive(nextSlot, true)
    if self.onRefreshItem then
        self.onRefreshItem(binder, index, self.dataList[index])
    end
    self.fadeSlot = nextSlot

    if animate then
        self.canvasAlphaProperty:Set(nextGroup, 0, nil)
        local startTime = Time.realtimeSinceStartup
        self.fadeTimer = self.timerTable:Append(function()
            local progress = math.min(1, (Time.realtimeSinceStartup - startTime) / self.fadeTime)
            if FunctionUtil.IsNil(currentGroup) or FunctionUtil.IsNil(nextGroup) then
                self:StopFade()
                return
            end
            self.canvasAlphaProperty:Set(currentGroup, 1 - progress, nil)
            self.canvasAlphaProperty:Set(nextGroup, progress, nil)
            if progress >= 1 then
                self:StopFade()
                self:ShowFadeSlot(nextSlot)
            end
        end, 0.016, -1)
    else
        self:ShowFadeSlot(nextSlot)
    end

    return true
end


return M
