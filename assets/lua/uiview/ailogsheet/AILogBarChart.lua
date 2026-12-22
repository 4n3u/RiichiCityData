local UIResLoaderComponent = require "UIView/Components/UIResLoaderComponent"
local SimpleListView = require "UIView.Common.SimpleListView"

---@class AILogBarChart
local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)

local maxWeight = 1220
local maxHeight = 746

local maxBarWeight = 600
local minBarWeight = 45

local maxBarHeight = 742

function M:ctor(chartGo)
    self.uiResLoaderCmptCache =  UIResLoaderComponent.new()
    self.uiResLoaderCmptCache:OnInit()
    local elemsBinder = CommonHelper.GetUIElemBinder(chartGo)
    self.elemsBinder = elemsBinder


    self.chartList = SimpleListView.new(self.elemsBinder.content, self.elemsBinder.barChartItem, self.OnInitItem, self.OnUpdateItem, self)

    --UITools.AddSelfClickHandle(self, elemsBinder.sureBtn, self.OnClickSureBtn)

    UITools.AddSelfClickHandle(self, elemsBinder.leftBtn.gameObject, self.OnClickLeftBtn)
    UITools.AddSelfClickHandle(self, elemsBinder.rightBtn.gameObject, self.OnClickRightBtn)
end

function M:UpdateDatas(datas,isPlayAnimator)
    self.isPlayAnimator = isPlayAnimator
    self.datas = datas
    self.isLefting = true
    self.elemsBinder.scrollView.horizontalNormalizedPosition = 0
    local elemsBinder = self.elemsBinder
    local dataNum = #datas
    local spaceNum = dataNum + 1
    --初步计算大小 设长度为W （0.8*W*(n+1) + W*n <= maxWeight） => 1.8Wn + 0.8W <= maxWeight  W = maxWeight / (1.8n+0.8)
    local barWeight = maxWeight / (1.8 * dataNum + 0.8)
    local spaceWeight = 0.8 * barWeight
    --矫正
    if dataNum <= 15 then
        --一个数据那就是两个空格和一个圆柱，两个数据就是三个空格和两个圆柱以此类推....n个数据就是 n+1个空格
        --所有圆柱和空格长度加起来不能超过maxWeight(间隔一般情况下取圆柱长度的80%)
        if barWeight > maxBarWeight then
            barWeight = maxBarWeight
            spaceWeight = (maxWeight - barWeight * dataNum) / (dataNum + 1)
        elseif barWeight < minBarWeight then
            barWeight = minBarWeight
            spaceWeight = 0.8 * minBarWeight
        end
        self.elemsBinder.leftBtn.gameObject:SetActive(false)
        self.elemsBinder.rightBtn.gameObject:SetActive(false)
    else
        --大于16个可以超过最长尺寸，变成可滑动
        barWeight = minBarWeight
        spaceWeight = 0.8 * minBarWeight
        self.elemsBinder.leftBtn.gameObject:SetActive(true)
        self.elemsBinder.rightBtn.gameObject:SetActive(true)
        self:SetNextStates()
    end

    self.barWeight = barWeight
    self.spaceWeight = spaceWeight

    --生成对应位置合大小数据
    self.posDatasMap = {}
    for i=1,dataNum do
        local posData = {}
        posData.posX = self.spaceWeight * i + self.barWeight * (i - 1)
        self.posDatasMap[i] = posData
    end

    self.elemsBinder.content.sizeDelta = Vector2.New(dataNum * self.barWeight + (dataNum + 1) * self.spaceWeight,828)
    self.chartList:UpdateListData(self.datas)
    self.isPlayAnimator = false
end

function M:OnInitItem(item_info)
    local elemsBinder = item_info.elemsBinder
    --UITools.AddSelfClickHandle(self, elemsBinder.askItem, self.OnClickAskItem, item_info)
end

function M:OnUpdateItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.itemNameText.text = data.name
    elemsBinder.valueText.text = data.value .. "%"

    local barHeight
    if data.value >= 100 then
        barHeight = maxBarHeight
    elseif data.value <= 0 then
        barHeight = maxBarHeight * 0.01
    else
        barHeight = (data.value / 100) * maxBarHeight
    end
    elemsBinder.barChartItemBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("AILogSheet", self:GetBarBgColorImgStr(data.value))

    elemsBinder.barChartItemTrans.sizeDelta = Vector2.New(self.barWeight, barHeight)
    elemsBinder.barChartItemTrans.localPosition = Vector3.New(self.posDatasMap[data_idx].posX,43,0)

    if self.isPlayAnimator then
        elemsBinder.barChartItemBgTrans.sizeDelta = Vector2.New(self.barWeight, barHeight)
        elemsBinder.barChartItemBgTrans.localPosition = Vector3.New(0,-barHeight,0)
        elemsBinder.valueTextTrans.localPosition = Vector3.New(0,0,0)
        elemsBinder.barChartItemBgTrans:DOLocalMoveY(0,0.5):SetEase(csharp.Ease.OutCirc) --播放动画
        elemsBinder.valueTextTrans:DOLocalMoveY(barHeight,0.5):SetEase(csharp.Ease.OutCirc) --播放动画
    end
end

function M:GetBarBgColorImgStr(value)
    local bgStr = ""
    if value >= 0 and value < 10 then
        bgStr = "center_group3_bar-chart5"
    elseif value >= 10 and value < 30 then
        bgStr = "center_group3_bar-chart6"
    elseif value >= 30 and value < 60 then
        bgStr = "center_group3_bar-chart3"
    elseif value >= 60 and value < 80 then
        bgStr = "center_group3_bar-chart2"
    elseif value >= 80 and value <= 100 then
        bgStr = "center_group3_bar-chart1"
    end
    return bgStr
end

function M:OnClickLeftBtn()
    if self.isLefting then
        return
    end
    self.isLefting = true
    self.elemsBinder.scrollView.horizontalNormalizedPosition = 0
    self:SetNextStates()
end

function M:OnClickRightBtn()
    if not self.isLefting then
        return
    end
    self.isLefting = false
    self.elemsBinder.scrollView.horizontalNormalizedPosition = 1
    self:SetNextStates()
end

function M:OnClickSureBtn()
    local text = self.elemsBinder.inputField.text
    local datas = self:StrToTable(text)
    self:UpdateDatas(datas)
end

function M:StrToTable(str)
    if str == nil or type(str) ~= "string" then
        return
    end
    local fun = loadstring("return " .. str)
    return fun()
end

function M:SetNextStates()
    self:SetNextState(true,self.isLefting)
    self:SetNextState(false,not self.isLefting)
end

function M:SetNextState(isLeft,isGrey)
    local imgStr = isGrey and "changeImgGrey" or "changeImgNormal"
    if isLeft then
        self.elemsBinder.leftBtn.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("AILogSheet", imgStr)
    else
        self.elemsBinder.rightBtn.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("AILogSheet", imgStr)
    end
end

function M:UnLoadRes()
    Event.RemoveSelfListener(self)
    self.uiResLoaderCmptCache:OnClose()
end

return M