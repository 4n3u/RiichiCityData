-- PieChartGo 圆环数据图，根据数据条数创建扇区，重复刷新时复用节点。
-- partTmp 为白色圆形 Image 的 GameObject，partRoot 为扇区容器。
local ChartAnimation = require "UIView/ReportWeekly/ChartAnimation"
local M          = class()
local cache_vec3 = Vector3.New(0,0,0)
local PartColors = {
    Color.New(248 / 255,203 / 255,93 / 255,1),
    Color.New(168 / 255,218 / 255,120 / 255,1),
    Color.New(173 / 255,155 / 255,235 / 255,1),
    Color.New(124 / 255,209 / 255,237 / 255,1),
    Color.New(168 / 255,210 / 255,226 / 255,1),
}

---@class PieChartData
---@field value number 数值，组件自动计算占比；小于等于0的项不显示
---@field id number|string 可选分类标识，同一组件中相同id保持颜色不变
---@field name string 可选名称，由调用方用于图例
---@field color UnityEngine.Color 可选颜色，未设置时自动分配

function M:ctor(go,parent)
    self.go              = go
    self.parent          = parent
    self.elemsBinder     = CommonHelper.GetUIElemBinder(self.go)
    self.goTmp           = nil
    self.container       = nil
    self.part_list       = {}
    self.datas           = {}
    self.values          = {}
    self.colors          = {}
    self.id_colors       = {}
    self.color_index     = 0
    self.total_value     = 0
    self.start_angle     = 0
    self.gap_angle       = 1.5
    self.is_init         = false
    self.is_destroyed    = false
    self:Init()
    self:Clear()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    if elemsBinder == nil then
        logError("PieChartCmp: PieChartGo 缺少 VariableBinder")
        return
    end
    self.goTmp = elemsBinder.partTmp
    -- 兼容当前预制体中 rartRoot 的拼写，后续可直接改名为 partRoot。
    self.container = elemsBinder.partRoot or elemsBinder.rartRoot
    if FunctionUtil.IsNil(self.goTmp) or FunctionUtil.IsNil(self.container) then
        logError("PieChartCmp: VariableBinder 缺少 partTmp 或 partRoot")
        return
    end
    local img = self.goTmp:GetComponent("Image")
    if FunctionUtil.IsNil(img) then
        logError("PieChartCmp: partTmp 缺少 Image 组件")
        return
    end
    -- 模板必须为 Filled / Radial360；Top=2，从12点方向开始。
    img.fillOrigin = 2
    img.fillClockwise = true
    img.fillAmount = 0
    img.color = Color.New(1,1,1,1)
    img.raycastTarget = false
    self.goTmp:SetActive(false)
    self.is_init = true
end

--region-----------------------------------------对外接口----------------------------

---@param datas PieChartData[]|number[] 按数组顺序排列扇区，数量不限
---@return boolean 是否更新成功；数据格式错误或总值溢出时保留原来的显示
function M:SetData(datas)
    if not self.is_init or self.is_destroyed then
        return false
    end
    datas = datas or {}
    if type(datas) ~= "table" then
        logWarn("PieChartCmp: SetData 需要数组")
        return false
    end
    local values = {}
    local total_value = 0
    for idx,data in ipairs(datas) do
        local value = tonumber(type(data) == "table" and data.value or data) or 0
        -- 无效值按0处理，避免负数、NaN和无穷值破坏后续扇区的角度。
        if value ~= value or value <= 0 or value == math.huge then
            value = 0
        end
        values[idx] = value
        total_value = total_value + value
    end
    if total_value == math.huge then
        logWarn("PieChartCmp: 数据总值溢出")
        return false
    end
    self.datas = datas
    self.values = values
    self.total_value = total_value
    self.colors = {}
    for idx,data in ipairs(datas) do
        self.colors[idx] = self:GetDataColor(data,idx)
    end
    self:RefreshAnimationData()
    return true
end

function M:RefreshAnimationData()
    if not self.animation then
        self:RefreshDisplay()
        return
    end
    local targets = {}
    if self.total_value > 0 then
        --缩短数组时旧扇区仍参与收拢，之后继续复用已有节点。
        local count = math.max(#self.values,#self.animation.values)
        for idx = 1,count do
            targets[idx] = (self.values[idx] or 0) / self.total_value
        end
    end
    self.animation:SetData(targets)
end

function M:SetAnimationActive(flag)
    if not self.is_init or self.is_destroyed then
        return
    end
    if not self.animation then
        self.animation = ChartAnimation.new(function()
            self:RefreshDisplay()
        end)
        self:RefreshAnimationData()
    end
    self.animation:SetActive(flag)
end

function M:ResetAnimation()
    if self.animation then
        self.animation:Reset()
    end
end

--起始角度，0为12点方向，正数为顺时针旋转。
function M:SetStartAngle(angle)
    angle = tonumber(angle) or 0
    if angle ~= angle or math.abs(angle) == math.huge then
        return
    end
    self.start_angle = angle % 360
    self:RefreshDisplay()
end

--扇区之间的白色间隔，单位为度；0表示无间隔，默认1.5度。
function M:SetGapAngle(angle)
    angle = tonumber(angle) or 0
    if angle ~= angle or math.abs(angle) == math.huge then
        return
    end
    self.gap_angle = math.max(0,math.min(angle,360))
    self:RefreshDisplay()
end

--由调用方传入本地化后的空数据文案，未设置时保留预制体文案。
function M:SetEmptyTips(tips)
    if not self.is_destroyed and self.elemsBinder and self.elemsBinder.emptyTxt and tips ~= nil then
        self.elemsBinder.emptyTxt.text = tips
    end
end

--返回实际数据占比（0~100），不扣除视觉上的间隔。
function M:GetPercent(idx)
    if self.total_value <= 0 then
        return 0
    end
    return (self.values[idx] or 0) / self.total_value * 100
end

function M:GetTotalValue()
    return self.total_value
end

--返回指定数据项的颜色副本，外部图例可直接使用，不影响组件的颜色缓存。
function M:GetColor(idx)
    local color = self.colors[idx]
    if color then
        return Color.New(color.r,color.g,color.b,color.a)
    end
end

function M:Clear()
    return self:SetData(nil)
end

function M:SetActive(flag)
    if not self.is_destroyed then
        self.go:SetActive(flag)
    end
end

--endregion------------------------------------------------------------------------

function M:GetDefaultColor(idx)
    local color = PartColors[idx]
    if color then
        return color
    end
    -- 超过预设颜色后继续生成柔和配色，避免新增扇区重复使用前五种颜色。
    return Color.HSVToRGB(((idx - #PartColors) * 0.61803398875) % 1,0.45,0.95)
end

function M:GetDataColor(data,idx)
    local id = type(data) == "table" and data.id
    local color = type(data) == "table" and data.color
    if id ~= nil and id ~= false then
        if not color then
            color = self.id_colors[id]
        end
        if not color then
            self.color_index = self.color_index + 1
            color = self:GetDefaultColor(self.color_index)
        end
        color = Color.New(color.r,color.g,color.b,color.a)
        self.id_colors[id] = color
    else
        color = color or self:GetDefaultColor(idx)
        color = Color.New(color.r,color.g,color.b,color.a)
    end
    return color
end

function M:GetOrCreatePart(idx)
    local part = self.part_list[idx]
    if part == nil then
        local go = FunctionUtil.newObject(self.goTmp,self.container)
        local img = go:GetComponent("Image")
        part = {go = go,img = img,rtf = img.rectTransform}
        self.part_list[idx] = part
    end
    return part
end

function M:RefreshDisplay()
    if not self.is_init or self.is_destroyed then
        return
    end
    local elemsBinder = self.elemsBinder
    local has_data = self.total_value > 0
    if elemsBinder.emptyTxt then
        elemsBinder.emptyTxt.gameObject:SetActive(not has_data)
    end
    local ratios = self.animation and self.animation.values
    local count = math.max(#self.values,ratios and #ratios or 0)
    local part_count = 0
    for idx = 1,count do
        local ratio = ratios and (ratios[idx] or 0) or (has_data and self.values[idx] / self.total_value or 0)
        if ratio > 0 then
            part_count = part_count + 1
        end
    end
    local offset_angle = self.start_angle
    for idx = 1,count do
        local ratio = ratios and (ratios[idx] or 0) or (has_data and self.values[idx] / self.total_value or 0)
        local part = self:GetOrCreatePart(idx)
        local show = has_data and ratio > 0
        part.go:SetActive(show)
        part.img.fillAmount = 0
        if self.colors[idx] then
            part.img.color = self.colors[idx]
        end
        if show then
            local angle = ratio * 360
            -- 单扇区显示完整圆环；很小的扇区缩小间隔，至少保留一半可见角度。
            local gap = part_count > 1 and math.min(self.gap_angle,angle * 0.5) or 0
            part.img.fillAmount = (angle - gap) / 360
            part.rtf.localEulerAngles = cache_vec3:Set(0,0,-offset_angle - gap * 0.5)
            offset_angle = offset_angle + angle
        end
    end
    -- 缩短数据或Clear时保留已创建节点，下一次刷新继续复用。
    for idx = count + 1,#self.part_list do
        local part = self.part_list[idx]
        part.go:SetActive(false)
        part.img.fillAmount = 0
    end
end

--只销毁组件创建的扇区，不销毁预制体的模板、容器或根节点。
function M:Destroy()
    if self.animation then
        self.animation:Destroy()
        self.animation = nil
    end
    self.is_destroyed = true
    self.is_init = false
    for _,part in ipairs(self.part_list) do
        if not FunctionUtil.IsNil(part.go) then
            part.go:SetActive(false)
            FunctionUtil.destroy(part.go)
        end
    end
    self.part_list = {}
    self.datas = {}
    self.values = {}
    self.colors = {}
    self.id_colors = {}
    self.total_value = 0
    self.elemsBinder = nil
    self.parent = nil
    self.goTmp = nil
    self.container = nil
    self.go = nil
end

return M
