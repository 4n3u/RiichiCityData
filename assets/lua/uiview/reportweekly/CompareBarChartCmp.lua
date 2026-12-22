-- 双柱百分比对比图：BarChartGo绑定lineTmp、container，每个LineTmp显示一组数据。
local ChartAnimation = require "UIView/ReportWeekly/ChartAnimation"
local M          = class()
local cache_vec2 = Vector2.New(0,0)
local MaxValue   = 100
local GroupSpacing = 1.45

---@class CompareBarChartData
---@field id number|string 可选分类标识
---@field name string 分类名称，由调用方传入本地化文本
---@field myValue number|nil 我的百分比，16.4表示16.4%，nil表示缺少数据
---@field averageValue number|nil 平均百分比，数值范围0~100

local function GetValue(value)
    value = tonumber(value)
    if value == nil or value ~= value or math.abs(value) == math.huge then
        return nil
    end
    return math.max(0,math.min(value,MaxValue))
end

function M:ctor(go,parent)
    self.go                   = go
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.goTmp                = nil
    self.container            = nil
    self.datas                = {}
    self.item_list            = {}
    self.group_width          = 0
    self.my_width             = 0
    self.average_width        = 0
    self.my_font_size         = 0
    self.average_font_size    = 0
    self.name_font_size       = 0
    self.name_y               = 0
    self.my_text_y            = 0
    self.average_text_y       = 0
    self.is_init              = false
    self.is_destroyed         = false
    self.axis_max             = MaxValue
    self.decimal_places       = nil
    self:Init()
    self:Clear()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    if elemsBinder == nil then
        logError("CompareBarChartCmp: BarChartGo缺少VariableBinder")
        return
    end
    self.goTmp = elemsBinder.lineTmp
    self.container = elemsBinder.container
    if FunctionUtil.IsNil(self.goTmp) or FunctionUtil.IsNil(self.container) then
        logError("CompareBarChartCmp: VariableBinder缺少lineTmp或container")
        return
    end
    local ele = CommonHelper.GetUIElemBinder(self.goTmp)
    for _,name in ipairs({"chart_Bar_me","chart_Bar_Average","text_me","text_average","lineName"}) do
        if ele == nil or FunctionUtil.IsNil(ele[name]) then
            logError("CompareBarChartCmp: LineTmp缺少绑定字段 " .. name)
            return
        end
    end
    self.my_width = ele.chart_Bar_me.rect.width
    self.average_width = ele.chart_Bar_Average.rect.width
    self.group_width = math.max(self.goTmp:GetComponent("RectTransform").rect.width,
        self.my_width + self.average_width)
    if self.my_width <= 0 or self.average_width <= 0 then
        logError("CompareBarChartCmp: 柱状模板宽度必须大于0")
        return
    end
    self.my_font_size = ele.text_me.fontSize
    self.average_font_size = ele.text_average.fontSize
    self.name_font_size = ele.lineName.fontSize
    self.name_y = ele.lineName.rectTransform.anchoredPosition.y
    self.my_text_y = ele.text_me.rectTransform.anchoredPosition.y
    self.average_text_y = ele.text_average.rectTransform.anchoredPosition.y
    self.goTmp:SetActive(false)
    self.is_init = true
end

--region-----------------------------------------对外接口----------------------------

---@param datas CompareBarChartData[] 按数组顺序从左向右排列，百分比使用0~100单位
---@return boolean 是否更新成功，格式错误时保留原来的显示
function M:SetData(datas)
    if not self.is_init or self.is_destroyed then
        return false
    end
    if datas == nil then
        datas = {}
    end
    if type(datas) ~= "table" then
        logWarn("CompareBarChartCmp: SetData需要数组")
        return false
    end
    local values = {}
    for idx,data in ipairs(datas) do
        if type(data) ~= "table" then
            logWarn("CompareBarChartCmp: 每个分类需要name、myValue、averageValue字段")
            return false
        end
        values[idx] = {
            id = data.id,
            name = tostring(data.name or ""),
            myValue = GetValue(data.myValue),
            averageValue = GetValue(data.averageValue),
        }
    end
    self.datas = values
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

function M:Clear()
    return self:SetData(nil)
end

--纵轴最大值由业务提供；不传小数位时保持原有去掉末尾.0的显示。
function M:SetAxis(max_value,decimal_places)
    if self.is_destroyed then
        return false
    end
    self.axis_max = max_value > 0 and max_value or MaxValue
    self.decimal_places = decimal_places
    self:RefreshAnimationData()
    return true
end

function M:SetActive(flag)
    if not self.is_destroyed then
        self.go:SetActive(flag)
        if flag then
            self:RefreshDisplay()
        end
    end
end

--endregion------------------------------------------------------------------------

function M:GetOrCreateItem(idx)
    local item = self.item_list[idx]
    if item == nil then
        local go = FunctionUtil.newObject(self.goTmp,self.container)
        local ele = CommonHelper.GetUIElemBinder(go)
        item = {
            go = go,
            ele = ele,
            rtf = go:GetComponent("RectTransform"),
            my_img = ele.chart_Bar_me:GetComponent("Image"),
            average_img = ele.chart_Bar_Average:GetComponent("Image"),
        }
        item.rtf.anchorMin = cache_vec2:Set(0,0)
        item.rtf.anchorMax = cache_vec2:Set(0,0)
        item.rtf.pivot = cache_vec2:Set(0.5,0)
        item.my_img.raycastTarget = false
        item.average_img.raycastTarget = false
        for _,txt in ipairs({ele.text_me,ele.text_average,ele.lineName}) do
            txt.raycastTarget = false
            txt.resizeTextForBestFit = false
        end
        self.item_list[idx] = item
    end
    return item
end

--按实际文字宽度缩小字体，避免相邻柱顶数值或分类名称互相覆盖。
function M:FitText(txt,width,font_size)
    txt.fontSize = math.max(1,math.floor(font_size))
    local preferred_width = txt.preferredWidth
    if preferred_width > width then
        txt.fontSize = math.max(1,math.floor(txt.fontSize * width / preferred_width))
    end
end

function M:UpdateBar(bar,img,txt,value,width,height,x,text_y,font_size,ratio)
    local has_value = value ~= nil
    bar.gameObject:SetActive(has_value)
    bar.anchorMin = cache_vec2:Set(0.5,0)
    bar.anchorMax = cache_vec2:Set(0.5,0)
    bar.pivot = cache_vec2:Set(0.5,0)
    bar.anchoredPosition = cache_vec2:Set(x,0)
    bar.sizeDelta = cache_vec2:Set(width,height * ratio)
    -- 0仍显示文字，但不让Sliced图片的边框产生一截假柱子。
    img.enabled = has_value and ratio > 0
    txt.gameObject:SetActive(has_value)
    if not has_value then
        txt.text = ""
        return
    end
    txt.text = self.decimal_places and string.format("%." .. self.decimal_places .. "f",value) or string.format("%.1f",value):gsub("%.0$","")
    local rtf = txt.rectTransform
    rtf.anchorMin = cache_vec2:Set(0.5,1)
    rtf.anchorMax = cache_vec2:Set(0.5,1)
    rtf.pivot = cache_vec2:Set(0.5,1)
    rtf.anchoredPosition = cache_vec2:Set(0,text_y)
    rtf.sizeDelta = cache_vec2:Set(width,rtf.sizeDelta.y)
    self:FitText(txt,width,font_size)
end

--容器尺寸改变后也可由外部调用此方法，重新计算柱宽、间距和高度。
function M:RefreshDisplay()
    if not self.is_init or self.is_destroyed then
        return
    end
    local count = #self.datas
    local width = self.container.rect.width
    local height = self.container.rect.height
    if count > 0 and width > 0 and height > 0 then
        -- 只有少量分类时保持模板宽度并靠左排列，分类变多后等比例缩小双柱。
        local step = math.min(self.group_width * GroupSpacing,width / count)
        local scale = math.min(1,step / (self.group_width * GroupSpacing))
        local my_width = self.my_width * scale
        local average_width = self.average_width * scale
        for idx,data in ipairs(self.datas) do
            local item = self:GetOrCreateItem(idx)
            local my_ratio = self.animation and (self.animation.values[idx * 2 - 1] or 0) or (data.myValue or 0) / self.axis_max
            local average_ratio = self.animation and (self.animation.values[idx * 2] or 0) or (data.averageValue or 0) / self.axis_max
            local ele = item.ele
            item.go:SetActive(true)
            item.rtf.sizeDelta = cache_vec2:Set(self.group_width * scale,height)
            item.rtf.anchoredPosition = cache_vec2:Set(step * (idx - 0.5),0)
            ele.lineName.text = data.name
            local name_rtf = ele.lineName.rectTransform
            name_rtf.anchoredPosition = cache_vec2:Set(0,self.name_y)
            name_rtf.sizeDelta = cache_vec2:Set(step,name_rtf.sizeDelta.y)
            self:FitText(ele.lineName,step,self.name_font_size * scale)
            self:UpdateBar(ele.chart_Bar_me,item.my_img,ele.text_me,data.myValue,
                my_width,height,-average_width * 0.5,self.my_text_y,self.my_font_size * scale,my_ratio)
            self:UpdateBar(ele.chart_Bar_Average,item.average_img,ele.text_average,data.averageValue,
                average_width,height,my_width * 0.5,self.average_text_y,self.average_font_size * scale,average_ratio)
        end
    else
        count = 0
    end
    for idx = count + 1,#self.item_list do
        self.item_list[idx].go:SetActive(false)
    end
end

--只释放组件生成的分类节点，BarChartGo、LineTmp和背景网格由所属View管理。
function M:Destroy()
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
    self.elemsBinder = nil
    self.goTmp = nil
    self.container = nil
    self.parent = nil
    self.go = nil
end

return M
