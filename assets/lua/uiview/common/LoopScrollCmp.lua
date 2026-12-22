--- 循环轮播基类：负责数据、索引、交互、圆点和定时器。
--- 请使用 LoopScrollSlideCmp 或 LoopScrollFadeCmp 创建实例。
local TimerTable = require "Common/TimerTable"
local M          = class()

---@param go GameObject 父节点
---@param options table 轮播参数
function M:ctor(go, options)
    options = options or {}
    self.go            = go
    self.elemsBinder   = CommonHelper.GetUIElemBinder(go)
    self.autoInterval  = options.autoInterval or 0
    self.onRefreshItem = options.onRefreshItem
    self.onIndexChanged= options.onIndexChanged
    self.onClickItem   = options.onClickItem
    self.playSound     = options.playSound ~= false

    self.dataList   = nil
    self.count      = 0
    self.index      = 1
    self.hasMoved   = false
    self.isDragging = false
    self.lastChangeTime = nil
    self.timerTable = nil
    self.autoTimer  = nil
    self.slotGos    = {}
    self.slotBinders= {}
    self.dotBinders = {}

    self:Init()
    self:InitTransition(options)
    self:InitEvent()
end

function M:Init()
    self.timerTable = TimerTable.new()
    local elemsBinder = self.elemsBinder
    if elemsBinder == nil then
        logError("LoopScrollCmp: 父节点上没有 VariableBinder")
        return
    end
    if elemsBinder.items == nil then
        logError("LoopScrollCmp: VariableBinder 缺少 items 字段")
        return
    end
    for i, itemGo in ipairs(elemsBinder.items) do
        self.slotGos[i]     = itemGo
        self.slotBinders[i] = CommonHelper.GetUIElemBinder(itemGo)
        if self.slotBinders[i] == nil then
            logError("LoopScrollCmp: items[" .. i .. "] 上没有挂 VariableBinder")
        end
    end
end

--是否配了圆点
function M:HasDots()
    local elemsBinder = self.elemsBinder
    if elemsBinder == nil then
        return false
    end
    return not FunctionUtil.IsNil(elemsBinder.dot_root) and not FunctionUtil.IsNil(elemsBinder.dot)
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    if elemsBinder == nil then
        return
    end
    local touchGo = elemsBinder.scrollBtn
    if FunctionUtil.IsNil(touchGo) then
        touchGo = self.go
    end

    local drag_start_pos
    csharp.EventHandlerComp.GetOrAdd(touchGo).onBeginDrag = function(comp, eventData)
        drag_start_pos  = eventData.position
        self.isDragging = true
    end
    csharp.EventHandlerComp.GetOrAdd(touchGo).onEndDrag = function(comp, eventData)
        self.isDragging = false
        if drag_start_pos == nil then
            return
        end
        local delta_pos = eventData.position - drag_start_pos
        if self.count > 1 then
            self:OnSwipe(delta_pos.x < 0)
            if self.playSound then
                SoundManager.Play(EnumDefine.SoundName.TabSwitch, SoundType.UI)
            end
        end
    end
    csharp.EventHandlerComp.GetOrAdd(touchGo).onPointerUp = function(comp, eventData)
        if not eventData.dragging then
            self:OnClick()
        end
    end
end

--region-----------------------------------------对外接口----------------------------

function M:GetCurCount()
    return self.count
end

--喂数据。列表内容变了调这个，会回到第1条
---@param dataList table 数组，元素内容由外部自定义
function M:UpdateList(dataList)
    self:StopTransition()
    self:ResetTransition()
    self.dataList = dataList
    self.count    = dataList and #dataList or 0
    self.index    = 1
    self.hasMoved = false
    self:StopAutoScroll()

    if self.count <= 0 then
        self:SetItemsActive(false)
        self:RefreshDots()
        return
    end

    self:SetItemsActive(true)
    self:RefreshDots()
    self:UpdateSlots(self.index)
    self:StartAutoScroll()
end

--数据内容原地变了(比如票数刷新)，不改索引、不重启动画
function M:Refresh()
    if self.count <= 0 then
        return
    end
    self:RefreshItems()
    self:RefreshDots()
end

--跳到指定序号
---@param index number
---@param anim boolean 是否播放切换动画
---@param backoff boolean true:内容从左往右进(往回翻)  false/nil:从右往左进(往前翻)
function M:SetIndex(index, anim, backoff)
    if self.count <= 0 then
        return
    end
    index = self:WrapIndex(index)
    if not anim then
        self.hasMoved = false
    end
    self:UpdateSlots(index, backoff)
    self:RefreshLastChangeTime()
end

--翻到下一条，方向和手动左滑一致
function M:Next()
    self:OnSwipe(true)
end

--翻到上一条，方向和手动右滑一致
function M:Prev()
    self:OnSwipe(false)
end

function M:GetIndex()
    return self.index
end

function M:GetCount()
    return self.count
end

function M:GetCurData()
    if self.dataList == nil then
        return nil
    end
    return self.dataList[self.index]
end

function M:SetActive(flag)
    if not flag then
        self:OnTransitionHidden()
    end
    if not FunctionUtil.IsNil(self.go) then
        self.go:SetActive(flag)
    end
    if flag then
        self:StartAutoScroll()
    else
        self:StopAutoScroll()
    end
end

--暂停/恢复自动轮播(比如弹了子界面)
function M:Pause()
    self:StopAutoScroll()
end

function M:Resume()
    self:RefreshLastChangeTime()
    self:StartAutoScroll()
end

function M:Destroy()
    self:DestroyTransition()
    self:StopAutoScroll()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.dataList    = nil
    self.slotGos     = {}
    self.slotBinders = {}
    self.dotBinders  = {}
end

--endregion--------------------------------------对外接口----------------------------


--region-----------------------------------------内部实现----------------------------

function M:WrapIndex(index)
    if self.count <= 0 then
        return 1
    end
    if index > self.count then
        index = 1
    elseif index < 1 then
        index = self.count
    end
    return index
end

function M:SetSlotActive(slotIdx, flag)
    local go = self.slotGos[slotIdx]
    if not FunctionUtil.IsNil(go) then
        go:SetActive(flag)
    end
end

function M:SetItemsActive(flag)
    for i = 1, #self.slotGos do
        self:SetSlotActive(i, flag)
    end
end

-- 子类实现切换效果；索引、圆点及外部回调由基类统一更新。
function M:InitTransition(options) end
function M:StopTransition() end
function M:ResetTransition() end
function M:OnTransitionHidden() end
function M:DestroyTransition()
    self:StopTransition()
end
function M:RefreshItems() end
function M:ApplyTransition(index, backoff)
    logError("LoopScrollCmp: 请使用具体的轮播子类")
    return false
end

function M:UpdateSlots(index, backoff)
    if self.count <= 0 then return end
    local previousIndex = self.index
    self.index = index
    if not self:ApplyTransition(index, backoff, previousIndex) then
        self.index = previousIndex
        return
    end
    self.hasMoved = true
    self:HighlightDot(index)
    if self.onIndexChanged then
        self.onIndexChanged(index, self.dataList and self.dataList[index] or nil)
    end
end

function M:OnSwipe(forward)
    if self.count <= 1 then
        return
    end
    local index = self:WrapIndex(forward and (self.index + 1) or (self.index - 1))
    self:UpdateSlots(index, not forward)
    self:RefreshLastChangeTime()
end

function M:OnClick()
    if self.count <= 0 or self.onClickItem == nil then
        return
    end
    if self.playSound then
        SoundManager.Play(EnumDefine.SoundName.BtnClick, SoundType.UI)
    end
    self.onClickItem(self.index, self.dataList and self.dataList[self.index] or nil)
end

--endregion--------------------------------------内部实现----------------------------


--region-----------------------------------------圆点----------------------------

--重建圆点。没配 dot_root/dot 时整段跳过
function M:RefreshDots()
    if not self:HasDots() then
        self.dotBinders = {}
        return
    end
    local elemsBinder = self.elemsBinder
    local dotBinders  = {}
    local len = self.count
    if len > 0 then
        for i = 1, len do
            local go = UIHelper.GetChildObj(elemsBinder.dot_root, elemsBinder.dot, i)
            dotBinders[i] = CommonHelper.GetUIElemBinder(go)
        end
    end
    self.dotBinders = dotBinders
    --只有一条时不显示圆点
    if len <= 1 then
        len = 0
    end
    UIHelper.HideLeftObj(elemsBinder.dot_root, len)
    self:HighlightDot(self.index)
end

function M:HighlightDot(index)
    for i, binder in ipairs(self.dotBinders) do
        if binder ~= nil and not FunctionUtil.IsNil(binder.solid) then
            binder.solid:SetActive(i == index)
        end
    end
end

--endregion--------------------------------------圆点----------------------------


--region-----------------------------------------自动轮播----------------------------

function M:StartAutoScroll()
    if self.autoInterval <= 0 or self.count <= 1 then
        return
    end
    if self.autoTimer ~= nil then
        return
    end
    self.autoTimer = self.timerTable:Append(self.OnAutoScroll, self.autoInterval, -1, self, true)
end

function M:StopAutoScroll()
    if self.autoTimer ~= nil then
        self.autoTimer:Stop()
        self.autoTimer = nil
    end
end

function M:RefreshLastChangeTime()
    self.lastChangeTime = Time.realtimeSinceStartup
end

function M:OnAutoScroll()
    --拖拽过程中不自动翻
    if self.isDragging then
        return
    end
    if self.lastChangeTime == nil then
        self.lastChangeTime = Time.realtimeSinceStartup
    else
        --防止退后台回来后一次性补帧翻很多条
        if Time.realtimeSinceStartup - self.lastChangeTime < self.autoInterval * 0.5 then
            return
        end
        self.lastChangeTime = Time.realtimeSinceStartup
    end
    self:UpdateSlots(self:WrapIndex(self.index + 1))
end

--endregion--------------------------------------自动轮播----------------------------

return M
