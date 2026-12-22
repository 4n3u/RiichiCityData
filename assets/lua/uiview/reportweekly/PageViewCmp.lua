--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/11/25
    Comment     : ScrollRect横向分页，管理布局、缓动、拖动吸附及页码事件。
]]
local M = class()
rawset(M,"Event",{PageChanged = "pageChanged",Scroll = "scroll",PageSettled = "pageSettled"})

local function IsValidIndex(idx,count)
    return type(idx) == "number" and idx >= 1 and idx <= count and idx % 1 == 0
end

function M:ctor(scroll,parent,options)
    options = options or {}
    self.scroll = scroll
    self.parent = parent
    self.pages = {}
    self.listeners = {}
    self.index = 0
    self.target_index = 0
    self.settled_index = 0
    self.motion_id = 0
    self.duration = options.duration or 0.35
    self.ease = options.ease or csharp.Ease.OutCubic
    self.drag_threshold = options.dragThreshold or 0.15
    self.is_enabled = false
    self.is_destroyed = false
    --项目桥接只支持添加滚动监听；用独立代理在销毁时断开对组件的引用。
    local listener_state = {owner = self}
    self.scroll_listener_state = listener_state
    self.scroll_listener = function()
        local owner = listener_state.owner
        if owner and owner.is_enabled and not owner.is_destroyed then
            owner:ReportPosition()
        end
    end
    self.scroll_listener_bound = false
    self.dimensions_listener = function()
        self:OnViewportDimensionsChange()
    end
    scroll.vertical = false
    scroll.inertia = false
    scroll.scrollSensitivity = 0
    scroll.enabled = false
end

--handler(owner,...)，同一owner同一事件重复注册时替换回调。
function M:AddListener(owner,event,handler)
    if self.is_destroyed or owner == nil or type(handler) ~= "function" or
        (event ~= M.Event.PageChanged and event ~= M.Event.Scroll and event ~= M.Event.PageSettled) then
        return false
    end
    self:RemoveListener(owner,event)
    self.listeners[event] = self.listeners[event] or {}
    table.insert(self.listeners[event],{owner = owner,handler = handler,active = true})
    return true
end

function M:RemoveListener(owner,event)
    for key,list in pairs(self.listeners) do
        if event == nil or event == key then
            for idx = #list,1,-1 do
                if list[idx].owner == owner then
                    list[idx].active = false
                    table.remove(list,idx)
                end
            end
        end
    end
end

function M:Emit(event,...)
    if not self.is_enabled or self.is_destroyed then
        return
    end
    local snapshot = {}
    for _,listener in ipairs(self.listeners[event] or {}) do
        table.insert(snapshot,listener)
    end
    local motion_id = self.motion_id
    for _,listener in ipairs(snapshot) do
        if self.is_destroyed or not self.is_enabled or self.motion_id ~= motion_id then
            break
        end
        if listener.active then
            listener.handler(listener.owner,...)
        end
    end
end

function M:SetEnabled(flag)
    if self.is_destroyed or self.is_enabled == flag then
        return
    end
    self.is_enabled = flag
    if not FunctionUtil.IsNil(self.scroll) then
        if flag then
            if not self.scroll_listener_bound then
                UITools.AddScrollValueChange(self.scroll.gameObject,self.scroll_listener)
                self.scroll_listener_bound = true
            end
            UITools.AddSelfOnDrag(self, self.scroll.gameObject, nil,self.OnBeginDrag,self.OnEndDrag)
            UITools.AddDimensionsChange(self.scroll.viewport.gameObject,self.dimensions_listener)
        else
            UITools.AddSelfOnDrag(self, self.scroll.gameObject, nil,nil,nil)
            if not FunctionUtil.IsNil(self.scroll.viewport) then
                UITools.AddDimensionsChange(self.scroll.viewport.gameObject,nil)
            end
        end
        self.scroll.enabled = flag
    end
    if not flag then
        self:Stop()
    end
end

--只停止本组件持有的补间，不触发旧动画的完成回调。
function M:Stop()
    self.motion_id = self.motion_id + 1
    local tween = self.tween
    self.tween = nil
    if tween then
        tween:Kill(false)
    end
    local was_dragging = self.is_dragging
    self.is_dragging = false
    self.drag_start_pos = nil
    self.target_index = self.index
    if not FunctionUtil.IsNil(self.scroll) then
        self.scroll:StopMovement()
        if was_dragging then
            --同时重置ScrollRect内部拖动状态，分组切换后旧手势不再移动新内容。
            self.scroll.enabled = false
            self.scroll.enabled = self.is_enabled
        end
    end
end

--pages为GameObject数组；调用方拥有节点，组件不创建或销毁页面。
function M:SetPages(pages,idx)
    if self.is_destroyed or type(pages) ~= "table" or FunctionUtil.IsNil(self.scroll) then
        return false
    end
    local copy,seen = {},{}
    for _,go in ipairs(pages) do
        if FunctionUtil.IsNil(go) or seen[go] then
            return false
        end
        seen[go] = true
        table.insert(copy,go)
    end
    local viewport_rect = self.scroll.viewport.rect
    if #copy > 0 and (not IsValidIndex(idx or 1,#copy) or viewport_rect.width <= 0 or viewport_rect.height <= 0) then
        return false
    end
    self:Stop()
    for _,go in ipairs(self.pages) do
        if not FunctionUtil.IsNil(go) then
            go:SetActive(false)
        end
    end
    self.pages = copy
    self.index = 0
    self.target_index = #copy > 0 and (idx or 1) or 0
    self.settled_index = 0
    self.reported_position = nil
    for _,go in ipairs(copy) do
        go:SetActive(true)
        go:GetComponent("RectTransform"):SetParent(self.scroll.content,false)
    end
    self.scroll.horizontal = #copy > 1
    if #copy == 0 then
        self.scroll.content.sizeDelta = Vector2.New(0,0)
        self.scroll.content.anchoredPosition = Vector2.New(0,0)
        return true
    end
    return self:RefreshLayout()
end

function M:RefreshLayout()
    if self.is_destroyed or FunctionUtil.IsNil(self.scroll) or #self.pages == 0 then
        return false
    end
    local viewport_rect = self.scroll.viewport.rect
    local width,height = viewport_rect.width,viewport_rect.height
    if width <= 0 or height <= 0 then
        return false
    end
    self.viewport_width = width
    self.viewport_height = height
    local idx = self.target_index > 0 and self.target_index or 1
    self:Stop()
    local content = self.scroll.content
    content.anchorMin = Vector2.New(0,0.5)
    content.anchorMax = Vector2.New(0,0.5)
    content.pivot = Vector2.New(0,0.5)
    content.localScale = Vector3.New(1,1,1)
    content.sizeDelta = Vector2.New(width * #self.pages,height)
    for page_idx,go in ipairs(self.pages) do
        local rtf = go:GetComponent("RectTransform")
        rtf.anchorMin = Vector2.New(0,0.5)
        rtf.anchorMax = Vector2.New(0,0.5)
        rtf.pivot = Vector2.New(0.5,0.5)
        rtf.localScale = Vector3.New(1,1,1)
        rtf.sizeDelta = Vector2.New(width,height)
        rtf.anchoredPosition = Vector2.New(width * (page_idx - 0.5),0)
    end
    content.anchoredPosition = Vector2.New(-width * (idx - 1),0)
    return self:SetPage(idx,false)
end

function M:OnViewportDimensionsChange()
    if not self.is_enabled or self.is_destroyed or #self.pages == 0 then
        return
    end
    local rect = self.scroll.viewport.rect
    if rect.width ~= self.viewport_width or rect.height ~= self.viewport_height then
        self:RefreshLayout()
    end
end

function M:ReportPosition()
    if self.is_destroyed or FunctionUtil.IsNil(self.scroll) or #self.pages == 0 then
        return
    end
    local pos = math.max(0,math.min(1,self.scroll.horizontalNormalizedPosition))
    if self.reported_position and math.abs(pos - self.reported_position) < 0.000001 then
        return
    end
    self.reported_position = pos
    local page_pos = 1 + pos * (#self.pages - 1)
    local idx = math.floor(page_pos + 0.5)
    local motion_id = self.motion_id
    if self.index ~= idx then
        local previous = self.index
        self.index = idx
        if self.is_dragging then
            self.target_index = idx
        end
        self:Emit(M.Event.PageChanged,idx,previous,self.pages[idx])
    end
    if self.motion_id == motion_id then
        self:Emit(M.Event.Scroll,idx,page_pos,pos)
    end
end

function M:ApplyPosition(pos)
    if FunctionUtil.IsNil(self.scroll) then
        return
    end
    self.scroll.horizontalNormalizedPosition = pos
    self:ReportPosition()
end

function M:SetPage(idx,animate)
    if self.is_destroyed or FunctionUtil.IsNil(self.scroll) or not IsValidIndex(idx,#self.pages) then
        return false
    end
    if self.tween and self.target_index == idx and animate ~= false then
        return true
    end
    self:Stop()
    self.target_index = idx
    local motion_id = self.motion_id
    local target = #self.pages > 1 and (idx - 1) / (#self.pages - 1) or 0
    local start = self.scroll.horizontalNormalizedPosition
    local function complete()
        if self.is_destroyed or self.motion_id ~= motion_id then
            return
        end
        self.tween = nil
        self:ApplyPosition(target)
        if self.motion_id == motion_id and self.settled_index ~= idx then
            self.settled_index = idx
            self:Emit(M.Event.PageSettled,idx,self.pages[idx])
        end
    end
    if animate == false or not self.is_enabled or self.duration <= 0 or math.abs(start - target) < 0.000001 then
        complete()
    else
        self.settled_index = 0
        self.tween = csharp.Util.DOTweenFloatTo(function(value)
            if self.is_enabled and not self.is_destroyed and self.motion_id == motion_id then
                self:ApplyPosition(value)
            end
        end,start,target,self.duration)
        self.tween:SetEase(self.ease)
        self.tween:SetUpdate(true)
        self.tween:OnComplete(complete)
    end
    return true
end

function M:Next()
    return self:SetPage(self.target_index + 1)
end

function M:Prev()
    return self:SetPage(self.target_index - 1)
end

function M:GetCurrentPage()
    return self.index
end
function M:GetTargetPage()
    return self.target_index
end
function M:GetPageCount()
    return #self.pages
end
function M:IsMoving()
    return self.tween ~= nil or self.is_dragging == true
end

function M:OnBeginDrag()
    if not self.is_enabled or #self.pages <= 1 then
        return
    end
    self:ReportPosition()
    if not self.is_enabled or self.is_destroyed or #self.pages <= 1 then
        return
    end
    self:Stop()
    self.is_dragging = true
    self.drag_origin_page = self.index
    self.drag_start_pos = self.scroll.horizontalNormalizedPosition
    self.settled_index = 0
end

function M:OnEndDrag()
    if not self.is_enabled or self.drag_start_pos == nil then
        return
    end
    local delta = (self.scroll.horizontalNormalizedPosition - self.drag_start_pos) * (#self.pages - 1)
    local idx = self.drag_origin_page
    if math.abs(delta) >= self.drag_threshold then
        idx = idx + (delta > 0 and 1 or -1)
    end
    self:SetPage(math.max(1,math.min(#self.pages,idx)))
end

function M:Destroy()
    if self.is_destroyed then
        return
    end
    self:SetEnabled(false)
    self:Stop()
    self.is_destroyed = true
    self.pages = {}
    self.index = 0
    self.target_index = 0
    self.settled_index = 0
    self.listeners = {}
    self.scroll_listener_state.owner = nil
    self.scroll_listener_state = nil
    self.scroll_listener = nil
    self.dimensions_listener = nil
    self.scroll = nil
    self.parent = nil
end

return M
