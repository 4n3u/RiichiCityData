--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/11/25
    Comment     : 横向双柱百分比图，深蓝为我的数据，浅蓝为平均数据。
]]
local ChartAnimation = require "UIView/ReportWeekly/ChartAnimation"
local M          = class()
local cache_vec2 = Vector2.New(0,0)

local function GetValue(value)
    value = tonumber(value)
    if value == nil or value ~= value or math.abs(value) == math.huge then
        return nil
    end
    return math.max(0,math.min(100,value))
end

local function FormatPercent(value)
    --服务端已处理顺位占比，直接显示下发值，不再四舍五入。
    return tostring(value) .. "%"
end

function M:ctor(go,parent,options)
    options = options or {}
    self.go = go
    self.parent = parent
    self.datas = {}
    self.item_list = {}
    self.max_value = 0
    self.target_max = 0
    self.segment_count = 1
    self.axis_step = 10
    self.axis_max = 10
    self.row_labels = options.rowLabels
    self.axis_labels = options.axisLabels
    self.row_names = {}
    self.is_init = false
    self.is_destroyed = false
    self:Init()
    self:Clear()
end

function M:Init()
    if FunctionUtil.IsNil(self.go) then
        logError("HorizontalCompareBarChartCmp: 缺少图表节点")
        return
    end
    local binder = CommonHelper.GetUIElemBinder(self.go)
    if binder == nil or FunctionUtil.IsNil(binder.container) or FunctionUtil.IsNil(binder.itemTmp) then
        logError("HorizontalCompareBarChartCmp: 缺少container或itemTmp绑定")
        return
    end
    self.container = binder.container
    self.goTmp = binder.itemTmp
    self.row_labels = self.row_labels or binder.Ylist or {}
    self.axis_labels = self.axis_labels or binder.Xlist or {}
    self.grid_image = binder.gridImage
    local ele = CommonHelper.GetUIElemBinder(self.goTmp)
    for _,key in ipairs({"line1Rtf","line2Rtf","value1","value2"}) do
        if ele == nil or FunctionUtil.IsNil(ele[key]) then
            logError("HorizontalCompareBarChartCmp: 模板缺少字段 " .. key)
            return
        end
    end
    --模板Line1是浅蓝平均值，Line2是深蓝我的数据。
    self.my_height = ele.line2Rtf.rect.height
    self.average_height = ele.line1Rtf.rect.height
    self.group_height = math.max(self.goTmp:GetComponent("RectTransform").rect.height,
        self.my_height + self.average_height)
    if self.my_height <= 0 or self.average_height <= 0 then
        logError("HorizontalCompareBarChartCmp: 柱条高度必须大于0")
        return
    end
    self.my_font_size = ele.value2.fontSize
    self.average_font_size = ele.value1.fontSize
    self.my_text_size = Vector2.New(ele.value2.rectTransform.rect.width,ele.value2.rectTransform.rect.height)
    self.average_text_size = Vector2.New(ele.value1.rectTransform.rect.width,ele.value1.rectTransform.rect.height)
    for idx,txt in ipairs(self.row_labels) do
        self.row_names[idx] = txt.text
    end
    self.goTmp:SetActive(false)
    self.is_init = true
end

--百分数使用0~100，例如29表示29%；顺序从上往下。name可覆盖外部行标题。
function M:SetData(datas)
    if not self.is_init or self.is_destroyed then
        return false
    end
    if datas == nil then
        datas = {}
    end
    if type(datas) ~= "table" then
        return false
    end
    local values,max_value = {},0
    for idx,data in ipairs(datas) do
        if type(data) ~= "table" then
            return false
        end
        local my_value,average_value = GetValue(data.myValue),GetValue(data.averageValue)
        values[idx] = {id = data.id,name = data.name ~= nil and tostring(data.name) or nil,
            myValue = my_value,averageValue = average_value}
        max_value = math.max(max_value,my_value or 0,average_value or 0)
    end
    self.datas = values
    --使用原始百分数计算坐标轴，留白后的上限不超过100%。
    self.max_value = max_value
    self.target_max = math.min(100,max_value * 1.15)
    self.segment_count = math.min(5,math.max(1,math.ceil(self.target_max / 10)))
    --全零或空数据至少保留一个10%的区间，防止除以0。
    self.axis_step = math.max(10,math.ceil(self.target_max / self.segment_count / 10) * 10)
    self.axis_max = self.axis_step * self.segment_count
    self:RefreshAnimationData()
    return true
end

function M:RefreshAnimationData()
    if self.animation then
        local targets = {}
        for idx,data in ipairs(self.datas) do
            targets[idx * 2 - 1] = (data.myValue or 0) / self.axis_max
            targets[idx * 2] = (data.averageValue or 0) / self.axis_max
        end
        self.animation:SetData(targets)
    else
        self:RefreshDisplay()
    end
end

--页面显隐驱动动画；切玩法的临时隐藏可保留当前柱长。
function M:SetAnimationActive(flag,keep_pose)
    if not self.is_init or self.is_destroyed then
        return
    end
    if not self.animation then
        self.animation = ChartAnimation.new(function()
            self:RefreshDisplay()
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

function M:GetMaxValue()
    return self.axis_max
end

function M:GetAxisInfo()
    return {maxValue = self.max_value,targetMax = self.target_max,
        segmentCount = self.segment_count,step = self.axis_step,axisMax = self.axis_max}
end

function M:Clear()
    return self:SetData(nil)
end

function M:SetActive(flag)
    if not self.is_destroyed and not FunctionUtil.IsNil(self.go) then
        self.go:SetActive(flag)
        if flag then
            self:RefreshDisplay()
        end
    end
end

function M:GetOrCreateItem(idx)
    local item = self.item_list[idx]
    if item == nil then
        local go = FunctionUtil.newObject(self.goTmp,self.container)
        local ele = CommonHelper.GetUIElemBinder(go)
        item = {go = go,ele = ele,rtf = go:GetComponent("RectTransform"),
            my_img = ele.line2Rtf:GetComponent("Image"),average_img = ele.line1Rtf:GetComponent("Image")}
        item.my_img.raycastTarget = false
        item.average_img.raycastTarget = false
        for _,txt in ipairs({ele.value1,ele.value2}) do
            txt.raycastTarget = false
            txt.resizeTextForBestFit = false
        end
        self.item_list[idx] = item
    end
    return item
end

function M:UpdateBar(bar,img,txt,value,width,height,y,font_size,text_size,scale,ratio)
    local has_value = value ~= nil
    bar.gameObject:SetActive(has_value)
    bar.anchorMin = cache_vec2:Set(0,0.5)
    bar.anchorMax = cache_vec2:Set(0,0.5)
    bar.pivot = cache_vec2:Set(0,0.5)
    bar.anchoredPosition = cache_vec2:Set(0,y)
    bar.sizeDelta = cache_vec2:Set(width * ratio,height)
    --0保留文字并关闭图片，避免九宫格边框形成假柱条。
    img.enabled = has_value and ratio > 0
    txt.gameObject:SetActive(has_value)
    txt.text = has_value and FormatPercent(value) or ""
    local rtf = txt.rectTransform
    rtf.anchorMin = cache_vec2:Set(1,0.5)
    rtf.anchorMax = cache_vec2:Set(1,0.5)
    rtf.pivot = cache_vec2:Set(0,0.5)
    rtf.anchoredPosition = cache_vec2:Set(8 * scale,0)
    rtf.sizeDelta = cache_vec2:Set(text_size.x * scale,text_size.y * scale)
    txt.fontSize = math.max(1,math.floor(font_size * scale))
    if txt.preferredWidth > rtf.rect.width then
        txt.fontSize = math.max(1,math.floor(txt.fontSize * rtf.rect.width / txt.preferredWidth))
    end
end

function M:RefreshDisplay()
    if not self.is_init or self.is_destroyed or FunctionUtil.IsNil(self.container) then
        return
    end
    local count = #self.datas
    local width,height = self.container.rect.width,self.container.rect.height
    if not FunctionUtil.IsNil(self.grid_image) then
        --原图固定为5等份。横向放大后只显示前N份，网格与动态刻度保持一致。
        local grid = self.grid_image.rectTransform
        grid.anchorMin = cache_vec2:Set(0,0.5)
        grid.anchorMax = cache_vec2:Set(0,0.5)
        grid.pivot = cache_vec2:Set(0,0.5)
        grid.sizeDelta = cache_vec2:Set(math.max(0,width) * 5 / self.segment_count,math.max(0,height))
        grid.position = self.container:TransformPoint(Vector3.New(-self.container.pivot.x * width,
            (0.5 - self.container.pivot.y) * height,0))
        self.grid_image.fillAmount = self.segment_count / 5
        self.grid_image.raycastTarget = false
    end
    if width <= 0 or height <= 0 then
        count = 0
    end
    if count > 0 then
        local step = math.min(self.group_height * 1.25,height / count)
        local scale = math.min(1,step / (self.group_height * 1.25))
        local my_height,average_height = self.my_height * scale,self.average_height * scale
        for idx,data in ipairs(self.datas) do
            local item = self:GetOrCreateItem(idx)
            local my_ratio = self.animation and (self.animation.values[idx * 2 - 1] or 0) or (data.myValue or 0) / self.axis_max
            local average_ratio = self.animation and (self.animation.values[idx * 2] or 0) or (data.averageValue or 0) / self.axis_max
            item.go:SetActive(true)
            item.rtf.anchorMin = cache_vec2:Set(0,0.5)
            item.rtf.anchorMax = cache_vec2:Set(0,0.5)
            item.rtf.pivot = cache_vec2:Set(0,0.5)
            item.rtf.sizeDelta = cache_vec2:Set(width,self.group_height * scale)
            item.rtf.anchoredPosition = cache_vec2:Set(0,step * ((count + 1) * 0.5 - idx))
            self:UpdateBar(item.ele.line2Rtf,item.my_img,item.ele.value2,data.myValue,
                width,my_height,average_height * 0.5,self.my_font_size,self.my_text_size,scale,my_ratio)
            self:UpdateBar(item.ele.line1Rtf,item.average_img,item.ele.value1,data.averageValue,
                width,average_height,-my_height * 0.5,self.average_font_size,self.average_text_size,scale,average_ratio)
        end
    end
    for idx = count + 1,#self.item_list do
        self.item_list[idx].go:SetActive(false)
    end
    for idx,txt in ipairs(self.row_labels) do
        txt.gameObject:SetActive(idx <= count)
        txt.raycastTarget = false
        if idx <= count then
            txt.text = self.datas[idx].name or self.row_names[idx]
            local pos = txt.rectTransform.position
            txt.rectTransform.position = Vector3.New(pos.x,self.item_list[idx].rtf.position.y,pos.z)
        end
    end
    local axis_y = self.axis_labels[1] and self.axis_labels[1].rectTransform.position.y
    for idx,txt in ipairs(self.axis_labels) do
        local visible = idx <= self.segment_count + 1
        txt.gameObject:SetActive(visible)
        txt.raycastTarget = false
        if visible then
            txt.text = FormatPercent(self.axis_step * (idx - 1))
        end
        if visible and width > 0 then
            local ratio = (idx - 1) / self.segment_count
            local point = self.container:TransformPoint(Vector3.New((ratio - self.container.pivot.x) * width,0,0))
            local pos = txt.rectTransform.position
            txt.rectTransform.position = Vector3.New(point.x,axis_y,pos.z)
        end
    end
end

--只销毁生成的柱条组，外部坐标文字和网格由所属页面持有。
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
    for _,item in ipairs(self.item_list) do
        if not FunctionUtil.IsNil(item.go) then
            item.go:SetActive(false)
            FunctionUtil.destroy(item.go)
        end
    end
    self.item_list = {}
    self.datas = {}
    self.row_labels = {}
    self.axis_labels = {}
    self.row_names = {}
    self.grid_image = nil
    self.container = nil
    self.goTmp = nil
    self.go = nil
    self.parent = nil
end

return M
