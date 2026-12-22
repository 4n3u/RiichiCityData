--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/11/25
    Comment     : PT折线图，支持正负对称或指定上下限，复用预制体线段和圆点。
]]
local ChartAnimation = require "UIView/ReportWeekly/ChartAnimation"
local M          = class()
local cache_vec2 = Vector2.New(0,0)
local cache_vec3 = Vector3.New(0,0,0)

local function GetValue(value)
    value = tonumber(value)
    if value == nil or value ~= value or math.abs(value) == math.huge then
        return nil
    end
    return value
end

---@class LineChartData
---@field date string 日期显示文本
---@field pt number 最终纵坐标值，支持负数；缺失时隐藏圆点并断开相邻线段
---@field matchCount number 可选的当日对局数
---@field rankIcon UnityEngine.Sprite 可选段位图标，由调用方加载
---@field rankStars number 可选段位星数，0也显示；模板需绑定starRoot/rankStars

function M:ctor(go,parent)
    self.go = go
    self.parent = parent
    self.datas = {}
    self.item_list = {}
    self.axis_min = -1
    self.axis_max = 1
    self.selected_idx = 0
    self.is_interactable = false
    self.hover_enabled = false
    self.is_destroyed = false
    self.is_init = false
    self:Init()
    self:Clear()
end

function M:Init()
    if FunctionUtil.IsNil(self.go) then
        return
    end
    local ele = CommonHelper.GetUIElemBinder(self.go)
    if ele == nil or FunctionUtil.IsNil(ele.container) or FunctionUtil.IsNil(ele.lineTmp) then
        logError("LineChartCmp: 缺少container或lineTmp绑定")
        return
    end
    self.container = ele.container
    self.goTmp = ele.lineTmp
    self.day_start = ele.dayStart
    self.day_end = ele.dayEnd
    self.zero_text = ele.zeroText
    self.top_label = ele.topY
    self.low_label = ele.lowY
    local item = CommonHelper.GetUIElemBinder(self.goTmp)
    local dot_go = item and (item.dot or item.dotStart)
    if item == nil or FunctionUtil.IsNil(item.rtf) or FunctionUtil.IsNil(dot_go) then
        logError("LineChartCmp: 模板缺少rtf或dot/dotStart")
        return
    end
    if FunctionUtil.IsNil(self.goTmp:GetComponent("Image")) then
        logError("LineChartCmp: lineTmp缺少Image")
        return
    end
    local dot = dot_go:GetComponent("RectTransform")
    self.horizontal_padding = math.max(dot.rect.width * 0.5,item.rtf.anchoredPosition.x)
    self.vertical_padding = dot.rect.height * 0.5
    self.line_height = item.rtf.rect.height
    self.goTmp:SetActive(false)
    self.is_init = true
end

--数据按日期先后排列，pt由页面准备，组件只映射坐标，不再次累加。
function M:SetData(datas,options)
    if not self.is_init or self.is_destroyed then
        return false
    end
    if datas == nil then
        datas = {}
    end
    if type(datas) ~= "table" or (options ~= nil and type(options) ~= "table") then
        return false
    end
    options = options or {}
    local values,max_value = {},0
    for idx,data in ipairs(datas) do
        if type(data) ~= "table" then
            return false
        end
        local pt = GetValue(data.pt)
        local match_count = GetValue(data.matchCount)
        values[idx] = {date = data.date ~= nil and tostring(data.date) or "",pt = pt,
            matchCount = match_count and math.max(0,math.floor(match_count)) or nil,rankIcon = data.rankIcon,rankStars = data.rankStars}
        max_value = math.max(max_value,math.abs(pt or 0))
    end
    local axis_max = math.max(1,max_value * 1.15)
    local axis_min = -axis_max
    local is_range = options.minValue ~= nil or options.maxValue ~= nil
    if is_range then
        axis_min,axis_max = GetValue(options.minValue),GetValue(options.maxValue)
        if axis_min == nil or axis_max == nil or axis_max < axis_min then
            return false
        end
    end
    if axis_max == math.huge or axis_max - axis_min == math.huge then
        return false
    end
    self.datas = values
    self.axis_min = axis_min
    self.axis_max = axis_max
    self.is_range = is_range
    self.start_date = options.startDate ~= nil and tostring(options.startDate) or nil
    self.end_date = options.endDate ~= nil and tostring(options.endDate) or nil
    self:SetSelected(0,true)
    self:RefreshAnimationData()
    return true
end

--以-1～1保存实际显示高度，坐标轴更新时也能从当前画面接续。
function M:GetPointRatio(data)
    local span = self.axis_max - self.axis_min
    local ratio = span > 0 and ((data.pt or self.axis_min) - self.axis_min) / span or 0.5
    return math.max(0,math.min(1,ratio)) * 2 - 1
end

function M:RefreshAnimationData()
    if not self.animation then
        self:RefreshDisplay()
        return
    end
    --首项是从左至右的生长进度，其余项是点的高度。
    --首次进入保持最终高度，只绘制线段长度；后续数据变化再插值高度。
    local targets,entries,has_value = {1},{0},false
    for idx,data in ipairs(self.datas) do
        local ratio = self:GetPointRatio(data)
        targets[idx + 1] = ratio
        entries[idx + 1] = ratio
        has_value = has_value or data.pt ~= nil
    end
    self.animation.entry_values = entries
    self.animation:SetData(has_value and targets or {})
end

function M:SetAnimationActive(flag,keep_pose)
    if not self.is_init or self.is_destroyed then
        return
    end
    if not self.animation then
        self.animation = ChartAnimation.new(function()
            self:RefreshDisplay()
            --动画期间已选圆点的位置变化，沿用原回调同步气泡锚点。
            if self.selected_idx > 0 then
                self:SetSelected(self.selected_idx,true)
            end
        end)
        self:RefreshAnimationData()
    end
    self.animation:SetActive(flag,keep_pose)
end

function M:ResetAnimation()
    if self.animation then
        self.animation:Reset()
    end
end

function M:GetAxisRange()
    return self.axis_min,self.axis_max
end

function M:Clear()
    return self:SetData(nil)
end

--callback(context,idx,data,pointRtf)，idx=0表示取消选中。
function M:SetPointClickCallBack(context,callback)
    self.context = context
    self.point_callback = callback
end

--默认仅点击；需要桌面悬停的页面显式开启。
function M:SetHoverEnabled(flag)
    if self.is_destroyed or self.hover_enabled == (flag == true) then
        return
    end
    self.hover_enabled = flag == true
    for idx,item in ipairs(self.item_list) do
        self:BindPointHover(item,idx)
    end
end

function M:BindPointHover(item,idx)
    local gos = {item.dot_go}
    if item.rank_img then
        gos[#gos + 1] = item.rank_img.gameObject
    end
    item.hover_handlers = {}
    for _,go in ipairs(gos) do
        local cmp = csharp.EventHandlerComp.GetOrAdd(go)
        if self.hover_enabled then
            UITools.AddSelfOnPointerEnterHandle(self,go,self.OnHoverPoint,idx)
            UITools.AddSelfOnPointerExitHandle(self,go,self.OnExitPoint,idx)
        else
            cmp.onPointerEnter = nil
            cmp.onPointerExit = nil
        end
        item.hover_handlers[#item.hover_handlers + 1] = cmp
    end
end

function M:OnHoverPoint(go,idx)
    if self.is_destroyed or not self.hover_enabled or not self.is_interactable then
        return
    end
    self:SetSelected(idx,true)
end

function M:OnExitPoint(go,idx)
    if self.is_destroyed or not self.hover_enabled or not self.is_interactable then
        return
    end
    if self.selected_idx == idx then
        self:SetSelected(0,true)
    end
end

function M:SetInteractable(flag)
    if self.is_destroyed then
        return
    end
    self.is_interactable = flag == true
    for _,item in ipairs(self.item_list) do
        item.dot_img.raycastTarget = self.is_interactable
        if item.rank_img then
            item.rank_img.raycastTarget = self.is_interactable
        end
    end
    if not self.is_interactable then
        self:SetSelected(0,true)
    end
end

function M:SetSelected(idx,notify)
    if not self.is_init or self.is_destroyed then
        return false
    end
    if idx ~= 0 and (self.datas[idx] == nil or self.datas[idx].pt == nil) then
        return false
    end
    if idx ~= 0 and self.animation and
        idx - 1 > (self.animation.values[1] or 0) * math.max(0,#self.datas - 1) then
        return false
    end
    self.selected_idx = idx
    for n,item in ipairs(self.item_list) do
        if item.ele.select then
            item.ele.select:SetActive(n == idx)
        end
        local scale = item.dot_scale
        local factor = n == idx and 1.2 or 1
        item.dot_rtf.localScale = cache_vec3:Set(scale.x * factor,scale.y * factor,scale.z)
    end
    if notify and self.point_callback then
        local item = self.item_list[idx]
        self.point_callback(self.context,idx,self.datas[idx],item and item.dot_rtf)
    end
    return true
end

function M:OnClickPoint(go,idx)
    if self.is_destroyed or not self.is_interactable then
        return
    end
    self:SetSelected(not self.hover_enabled and self.selected_idx == idx and 0 or idx,true)
end

function M:GetOrCreateItem(idx)
    local item = self.item_list[idx]
    if item then
        return item
    end
    local go = FunctionUtil.newObject(self.goTmp,self.container)
    local ele = CommonHelper.GetUIElemBinder(go)
    local dot_go = ele.dot or ele.dotStart
    item = {go = go,ele = ele,rtf = ele.rtf,line_img = go:GetComponent("Image"),
        dot_go = dot_go,dot_rtf = dot_go:GetComponent("RectTransform"),dot_img = dot_go:GetComponent("Image"),
        rank_img = ele.rankIcon,rank_rtf = ele.rankIcon and ele.rankIcon.rectTransform}
    item.dot_scale = item.dot_rtf.localScale
    --圆点和图标独立于旋转的线段，避免跟随旋转，并统一放在线段上层。
    item.dot_rtf:SetParent(self.container,false)
    if item.rank_rtf then
        item.rank_rtf:SetParent(self.container,false)
    end
    --简版模板用dotStart表示数据点，隐藏重复的线段终点。
    if ele.dotEnd then
        ele.dotEnd:SetActive(false)
    end
    item.line_img.raycastTarget = false
    item.dot_img.raycastTarget = self.is_interactable
    if ele.select then
        ele.select:GetComponent("Image").raycastTarget = false
    end
    UITools.AddSelfClickHandle(self,dot_go,self.OnClickPoint,idx)
    if item.rank_img then
        item.rank_img.raycastTarget = self.is_interactable
        UITools.AddSelfClickHandle(self,item.rank_img.gameObject,self.OnClickPoint,idx)
    end
    if self.hover_enabled then
        self:BindPointHover(item,idx)
    end
    self.item_list[idx] = item
    return item
end

function M:PositionPoint(rtf,x,y)
    rtf.anchorMin = cache_vec2:Set(0,0.5)
    rtf.anchorMax = cache_vec2:Set(0,0.5)
    rtf.pivot = cache_vec2:Set(0.5,0.5)
    rtf.anchoredPosition = cache_vec2:Set(x,y)
    rtf.localEulerAngles = cache_vec3:Set(0,0,0)
end

function M:RefreshDate(txt,date,x)
    if FunctionUtil.IsNil(txt) then
        return
    end
    local rtf = txt.rectTransform.parent
    rtf.gameObject:SetActive(#self.datas > 0 and self.container.rect.width > 0 and self.container.rect.height > 0)
    txt.text = date or ""
    txt.raycastTarget = false
    local point = self.container:TransformPoint(Vector3.New(x - self.container.pivot.x * self.container.rect.width,0,0))
    local pos = rtf.position
    rtf.position = Vector3.New(point.x,pos.y,pos.z)
end

function M:RefreshBoundLabel(txt,y)
    if FunctionUtil.IsNil(txt) then
        return
    end
    txt.raycastTarget = false
    local point = self.container:TransformPoint(Vector3.New(0,y + (0.5 - self.container.pivot.y) * self.container.rect.height,0))
    local pos = txt.rectTransform.position
    txt.rectTransform.position = Vector3.New(pos.x,point.y,pos.z)
end

function M:RefreshDisplay()
    if not self.is_init or self.is_destroyed or FunctionUtil.IsNil(self.container) then
        return
    end
    local width,height = self.container.rect.width,self.container.rect.height
    local count = width > 0 and height > 0 and #self.datas or 0
    local padding = math.min(self.horizontal_padding,math.max(0,width) * 0.5)
    local half_height = math.max(0,height * 0.5 - self.vertical_padding)
    local growth = self.animation and (self.animation.values[1] or 0) or 1
    local reached = growth * math.max(0,count - 1)
    local points = {}
    for idx = 1,count do
        local data = self.datas[idx]
        local x = count == 1 and width * 0.5 or padding + (width - padding * 2) * (idx - 1) / (count - 1)
        local ratio = self.animation and (self.animation.values[idx + 1] or self:GetPointRatio(data)) or self:GetPointRatio(data)
        points[idx] = {x = x,y = ratio * half_height}
        self:GetOrCreateItem(idx)
    end
    for idx,item in ipairs(self.item_list) do
        local data,point = self.datas[idx],points[idx]
        local has_point = point ~= nil and data.pt ~= nil
        local visible = has_point and idx - 1 <= reached
        item.go:SetActive(visible)
        item.dot_go:SetActive(visible)
        if item.rank_img then
            item.rank_img.gameObject:SetActive(visible and not FunctionUtil.IsNil(data.rankIcon))
        end
        if item.ele.starRoot then
            local show_stars = visible and not FunctionUtil.IsNil(data.rankIcon) and data.rankStars ~= nil
            item.ele.starRoot:SetActive(show_stars)
            item.ele.rankStars.text = show_stars and tostring(data.rankStars) or ""
        end
        if item.ele.select then
            item.ele.select:SetActive(visible and self.selected_idx == idx)
        end
        if has_point then
            local next_point,next_data = points[idx + 1],self.datas[idx + 1]
            local has_line = next_point ~= nil and next_data.pt ~= nil
            local line_progress = math.max(0,math.min(1,reached - (idx - 1)))
            local dx,dy = 0,0
            if has_line then
                dx = next_point.x - point.x;
                dy = next_point.y - point.y
            end
            item.rtf.anchorMin = cache_vec2:Set(0,0.5)
            item.rtf.anchorMax = cache_vec2:Set(0,0.5)
            item.rtf.pivot = cache_vec2:Set(0,0.5)
            item.rtf.anchoredPosition = cache_vec2:Set(point.x,point.y)
            item.rtf.sizeDelta = cache_vec2:Set(math.sqrt(dx * dx + dy * dy) * line_progress,self.line_height)
            item.rtf.localEulerAngles = cache_vec3:Set(0,0,has_line and math.atan2(dy,dx) * 180 / math.pi or 0)
            item.line_img.enabled = has_line and visible and line_progress > 0
            self:PositionPoint(item.dot_rtf,point.x,point.y)
            item.dot_rtf:SetAsLastSibling()
            if item.rank_rtf then
                self:PositionPoint(item.rank_rtf,point.x,point.y)
                item.rank_img.sprite = data.rankIcon
                item.rank_rtf:SetAsLastSibling()
            end
        end
    end
    self:RefreshDate(self.day_start,self.start_date or (self.datas[1] and self.datas[1].date),padding)
    self:RefreshDate(self.day_end,self.end_date or (self.datas[#self.datas] and self.datas[#self.datas].date),width - padding)
    self:RefreshBoundLabel(self.top_label,half_height)
    self:RefreshBoundLabel(self.low_label,-half_height)
    if not FunctionUtil.IsNil(self.zero_text) then
        self.zero_text.gameObject:SetActive(not self.is_range)
        self.zero_text.text = "0 PT"
        self.zero_text.raycastTarget = false
        local point = self.container:TransformPoint(Vector3.New(0,(0.5 - self.container.pivot.y) * height,0))
        local pos = self.zero_text.rectTransform.position
        self.zero_text.rectTransform.position = Vector3.New(pos.x,point.y,pos.z)
    end
end

function M:SetActive(flag)
    if self.is_destroyed or FunctionUtil.IsNil(self.go) then
        return
    end
    self.go:SetActive(flag)
    if flag then
        self:RefreshDisplay()
    else
        self:SetSelected(0,true)
    end
end

function M:Destroy()
    if self.is_destroyed then
        return
    end
    if self.animation then
        self.animation:Destroy()
        self.animation = nil
    end
    self.is_destroyed = true
    self.is_init = false
    UITools.RemoveSelfClickHandle(self)
    for _,item in ipairs(self.item_list) do
        for _,cmp in ipairs(item.hover_handlers or {}) do
            if not FunctionUtil.IsNil(cmp) then
                cmp.onPointerEnter = nil
                cmp.onPointerExit = nil
            end
        end
        local gos = {item.go,item.dot_go}
        if item.rank_img then
            gos[#gos + 1] = item.rank_img.gameObject
        end
        for _,go in ipairs(gos) do
            if not FunctionUtil.IsNil(go) then
                go:SetActive(false)
                FunctionUtil.destroy(go)
            end
        end
    end
    self.item_list = {}
    self.datas = {}
    self.point_callback = nil
    self.context = nil
    self.container = nil
    self.goTmp = nil
    self.day_start = nil
    self.day_end = nil
    self.zero_text = nil
    self.top_label = nil
    self.low_label = nil
    self.go = nil
    self.parent = nil
end

return M
