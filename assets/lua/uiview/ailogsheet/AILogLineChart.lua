local SimpleListView = require "UIView.Common.SimpleListView"
local UIResLoaderComponent = require "UIView/Components/UIResLoaderComponent"
local TimerTable = require "Common/TimerTable"

---@class AILogBarLine
local M = class()
local cache_vec3 = Vector3.New(0, 0, 0)
local Input = csharp.Input

local LineColorMap = {
    [1] = Color.New(251 / 255,251 / 255, 127 / 255, 1), --粉色
    [2] = Color.New(0 / 255,213 / 255, 255 / 255, 1), --橘黄
    [3] = Color.New(255 / 255,153 / 255, 102 / 255, 1),  --亮黄
    [4] = Color.New(0 / 255,255 / 255, 128 / 255, 1),  --绿色
}

local LinePointOffsetY = 15 --折线点的偏移值 （由于UI关系，拼界面无法做到完全对齐）
local LineHeight = 4

local LineMaxLength = 16

local OriginPoint = 25000
local OriginPoint3 = 35000

local MaxWeight = 1050
local MaxHeight = 742

local MaxBarWeight = 1050
local MinBarWeight = 66

local MaxBarHeight = 742

function M:ctor(chartGo)
    self.uiResLoaderCmptCache =  UIResLoaderComponent.new()
    self.uiResLoaderCmptCache:OnInit()
    self.timerTable = TimerTable.new()
    local elemsBinder = CommonHelper.GetUIElemBinder(chartGo)
    self.elemsBinder = elemsBinder

    self.UICmera = GameModules.UIMgr:GetCamera()
    self.chartList = SimpleListView.new(self.elemsBinder.content, self.elemsBinder.barChartItem, self.OnInitItem, self.OnUpdateItem, self)

    UITools.AddSelfClickHandle(self, elemsBinder.leftBtn.gameObject, self.OnClickLeftBtn)
    UITools.AddSelfClickHandle(self, elemsBinder.rightBtn.gameObject, self.OnClickRightBtn)
end

function M:UpdateDatas(datas,parentOder,isPlayeAnimator,player_count,originPoint)

    self.parentOder = parentOder
    self.isShowPointing = false
    self.isPlayAnimator = isPlayeAnimator
    self.isLefting = true
    self.elemsBinder.scrollView.horizontalNormalizedPosition = 0
    self.datas = datas
    local elemsBinder = self.elemsBinder
    local dataNum = #datas
    if originPoint then
        OriginPoint = originPoint
    elseif player_count == 3 then
        OriginPoint = 35000
    else
        OriginPoint = 25000
    end


    --第一步  计算出最大值和最小值，然后确定初始点 25000点的位置
    local curMaxPoint = 0
    local curMinPoint = OriginPoint
    --顺便预处理一下数据
    local pointDataMap = {}
    for i,v in pairs(datas) do
        for k,point in pairs(v.playerValueList) do
            local pos = {}
            if point > curMaxPoint then
                curMaxPoint = point
            end
            if point < curMinPoint then
                curMinPoint = point
            end
        end
    end

    self.pointDataMap = pointDataMap
    self.curMaxPoint = curMaxPoint
    self.curMinPoint = curMinPoint

    self.curMaxLength = self.curMaxPoint - self.curMinPoint
    local orignTextPosY = ((OriginPoint - self.curMinPoint) / self.curMaxLength) * (MaxHeight - 22) --22是文本的高度的一半
    self.isSpecialLine = self.curMaxLength <= 0 --如果最高和最低分数是一样的，那么判定为异常对局，显示一条直线即可
    if self.isSpecialLine then
        self.curMaxLength = 1
        orignTextPosY = 393
    end
    self.elemsBinder.orignTextRect.anchoredPosition = Vector2.New(-586.149,orignTextPosY - 22)
    self.orignTextPosY = orignTextPosY

    
    if player_count == 3 then
        self.elemsBinder.orignText.text = OriginPoint3
    else
        self.elemsBinder.orignText.text = OriginPoint
    end



    self.elemsBinder.hightestText.text = self.curMaxPoint
    self.elemsBinder.lowestText.text = self.curMinPoint

    --
    local barWeight = MaxWeight / dataNum
    --矫正
    if dataNum <= LineMaxLength then
        --所有折线item加起来不能超过maxWeight
        if barWeight > MaxBarWeight then
            barWeight = MaxBarWeight
        elseif barWeight < MinBarWeight then
            barWeight = MinBarWeight
        end
        self.elemsBinder.leftBtn.gameObject:SetActive(false)
        self.elemsBinder.rightBtn.gameObject:SetActive(false)
    else
        --大于16个可以超过最长尺寸，变成可滑动
        barWeight = MinBarWeight
        self.elemsBinder.leftBtn.gameObject:SetActive(true)
        self.elemsBinder.rightBtn.gameObject:SetActive(true)
        self:SetNextStates()
    end
    self.barWeight = barWeight

    local allPointPosDataMap = {}
    for i,v in pairs(self.datas) do
        for k,point in pairs(v.playerValueList) do
            local pos = {}
            if allPointPosDataMap[k] == nil then
                allPointPosDataMap[k] = {}
                --[[--插入初始起点，四个人肯定都一样
                local orignPos = {}
                orignPos.x = 0
                orignPos.y =  ((OriginPoint - self.curMinPoint) / self.curMaxLength) * MaxHeight
                orignPos.z = 0
                table.insert(allPointPosDataMap[k],orignPos)]]
            end
            pos.x = self.barWeight * i
            if self.isSpecialLine then
                pos.y = 393
            else
                pos.y =  ((point - self.curMinPoint) / self.curMaxLength) * MaxHeight
            end
            pos.z = 0
            table.insert(allPointPosDataMap[k],pos)
        end
    end
    self.allPointPosDataMap = allPointPosDataMap

    self:DrawLines()
end


function M:DrawLines()
    --绘制表格
    local pointLength = #self.datas
    local startIndex,endIndex
    if self.isLefting then
        startIndex = 1
        endIndex = LineMaxLength
    else
        startIndex = pointLength - LineMaxLength + 1
        endIndex = pointLength
    end
    local needDrawPointItems  ={}
    for i=startIndex,endIndex do
        table.insert(needDrawPointItems,self.datas[i])
    end
    local pointPosDataMap = {}
    for i,v in pairs(needDrawPointItems) do
        for k,point in pairs(v.playerValueList) do
            local pos = {}
            if pointPosDataMap[k] == nil then
                pointPosDataMap[k] = {}
            end
            pos.x = self.barWeight * i
            if self.isSpecialLine then
                pos.y = 393
            else
                pos.y =  ((point - self.curMinPoint) / self.curMaxLength) * MaxHeight
            end
            pos.z = 0
            table.insert(pointPosDataMap[k],pos)
        end
    end
    self.pointPosDataMap = pointPosDataMap
    self.chartList:UpdateListData(needDrawPointItems)

    --生成折线
    self:ClearOldLines()

    for i,pointList in pairs(self.pointPosDataMap) do
        local pos = {}
        if self.isLefting then
            pos.x = 0
            pos.y = self.orignTextPosY
            pos.z = 0
        else
            pos.x = 0
            pos.y = self.allPointPosDataMap[i][pointLength - LineMaxLength].y
            pos.z = 0
        end
        table.insert(pointList,1,pos)
    end

    self.drawLines = {}
    for lineIndex = 1,#self.pointPosDataMap do
        local _curLine = FunctionUtil.newObject(self.elemsBinder.lineItem)
        FunctionUtil.setParent(_curLine, self.elemsBinder.linsesRect,true)
        _curLine.transform.anchoredPosition =  Vector2.zero
        local curLine = _curLine:GetComponent(typeof(UnityEngine.LineRenderer));
        curLine.startColor = LineColorMap[lineIndex]
        curLine.endColor = LineColorMap[lineIndex]
        curLine.startWidth = 0.008
        curLine.endWidth  = 0.008
        curLine.numCapVertices = 8
        curLine.sortingOrder = self.parentOder + lineIndex + 1
        if not self.isPlayAnimator then
            curLine.positionCount = #self.pointPosDataMap[lineIndex]
            for i, pos in ipairs(self.pointPosDataMap[lineIndex]) do
               local t_pos = Vector3(pos.x,pos.y,pos.z)
               curLine:SetPosition(i - 1,t_pos)
            end
        end
        table.insert(self.drawLines,curLine)
    end

    self:PlayLineAnimator()
end

function M:PlayLineAnimator()
    if not self.isPlayAnimator then
        return
    end
    self.isPlayAnimator = false

    local animatorPointPosDataMap = TableUtil.DeepCopy(self.pointPosDataMap)
    local splitNum = 6 --每一条线段拆成六份
    local smoothPoints = {}
    for i,pointList in pairs(animatorPointPosDataMap) do
        if smoothPoints[i] == nil then
            smoothPoints[i] = {}
        end
        for k,point in pairs(pointList) do
            if k == 1 then
                table.insert(smoothPoints[i],point)
            else
                for index=1,splitNum do
                    local pos = {}
                    pos.x = (point.x - pointList[k - 1].x) * (index / splitNum) + pointList[k - 1].x
                    pos.y = (point.y - pointList[k - 1].y) * (index / splitNum) + pointList[k - 1].y
                    pos.z = 0
                    table.insert(smoothPoints[i],pos)
                end
            end
        end
    end
    animatorPointPosDataMap = smoothPoints

    local pointNum = #animatorPointPosDataMap[1]
    local curIndex = 1
    self.curDrawingPoints = {}
    for i,line in pairs(self.drawLines) do
        line:SetPositions({})
    end
    self.timerTable:Append(function()
        for i,line in pairs(self.drawLines) do
            if self.curDrawingPoints[i] == nil then
                self.curDrawingPoints[i] = {}
            end
            local pos = animatorPointPosDataMap[i][curIndex]
            local t_pos = Vector3(pos.x,pos.y,pos.z)
            table.insert(self.curDrawingPoints[i],t_pos)
            line.positionCount = #self.curDrawingPoints[i]
            line:SetPositions(self.curDrawingPoints[i])
        end
        curIndex = curIndex + 1
        if curIndex > pointNum then
            self.timerTable:Clear()
        end
    end,0.006,-1)

end

function M:ClearOldLines()
    if self.drawLines ~= nil then
        for i, v in pairs(self.drawLines) do
            FunctionUtil.destroy(v.gameObject);
        end
        self.drawLines = {};
    end
end


function M:OnInitItem(item_info)
    local elemsBinder = item_info.elemsBinder
    --UITools.AddSelfClickHandle(self, elemsBinder.askItem, self.OnClickAskItem, item_info)
    local isMobilePlatform = csharp.Application.isMobilePlatform
    if isMobilePlatform then
        UITools.AddSelfPointerDown(self, elemsBinder.interactionArea, self.OnPointEventBtnDown,item_info)
        UITools.AddSelfPointerUp(self, elemsBinder.interactionArea, self.OnPointEventBtnUp,item_info)
    else
        UITools.AddSelfOnPointerEnterHandle(self, elemsBinder.interactionArea, self.OnPointerEnter,item_info)
        UITools.AddSelfOnPointerExitHandle(self, elemsBinder.interactionArea, self.OnPointerExit,item_info)
    end
end

--[[
 datas = {
    {playerValueList = {28000,26000,10000,38000},name = "东1},
    {playerValueList = {18000,36000,20000,18000},name = "2},
    {playerValueList = {28000,16000,20000,48000},name = "南1},
    {playerValueList = {28000,26000,10000,38000},name = "2},
    {playerValueList = {48000,24000,40000,58000},name = "3},
    {playerValueList = {28000,26000,50000,38000},name = "西1},
    {playerValueList = {28000,66000,10000,18000},name = "北1},
 }
]]

function M:OnUpdateItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.itemNameText.text = data.name
    elemsBinder.barChartItemTrans.sizeDelta = Vector2.New(self.barWeight, 785)
    --生成折线

    --[[local newLineGo = FunctionUtil.newObject(elemsBinder.lineImgGo, elemsBinder.maskTrans)
            local lineBinder = CommonHelper.GetUIElemBinder(newLineGo)
            lineBinder.lineImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("AILogSheet", LineSpriteMap[lineIndex])
            lineBinderList[lineIndex] = lineBinder
            local curPoint = data.playerValueList[lineIndex]
            local prePosY,curPosY,curAngle,lineLength,singleY
            if data_idx <= 1 then
                prePosY = self.orignTextPosY
            else
                prePosY = ((self.pointDataMap[data_idx - 1][lineIndex] - self.curMinPoint) / self.curMaxLength) * MaxHeight
            end
            curPosY = ((curPoint - self.curMinPoint) / self.curMaxLength) * MaxHeight
            curAngle = self:GetAngleByPos(Vector2.New(0,prePosY),Vector2.New(self.barWeight,curPosY))
            singleY = curPosY - prePosY
            lineLength = math.sqrt(self.barWeight * self.barWeight + singleY * singleY)

            lineBinder.lineImgTrans.sizeDelta = Vector2.New(lineLength+4,LineHeight)
            lineBinder.lineImgTrans.anchoredPosition = cache_vec3:Set(-2,prePosY,0)
            lineBinder.lineImgTrans.localRotation = Quaternion.Euler(0, 0, curAngle)]]


    --播放动画
    --[[elemsBinder.barChartItemBgTrans.sizeDelta = Vector2.New(self.barWeight, barHeight)
    elemsBinder.barChartItemBgTrans.localPosition = Vector3.New(0,-barHeight,0)
    elemsBinder.valueTextTrans.localPosition = Vector3.New(0,0,0)
    elemsBinder.barChartItemBgTrans:DOLocalMoveY(0,0.5):SetEase(csharp.Ease.OutCirc) --播放动画
    elemsBinder.valueTextTrans:DOLocalMoveY(barHeight,0.5):SetEase(csharp.Ease.OutCirc) --播放动画]]
end


function M:SetPointEvent(clickHanderActive,clickHanderCancle)
    self.clickHanderActive = clickHanderActive
    self.clickHanderCancle = clickHanderCancle
end

function M:OnPointerEnter(eventData,item_info)
    if self.clickHanderActive and not self.isShowPointing then
        local binder = item_info.elemsBinder
        binder.lightLine:SetActive(true)
        self.clickHanderActive(item_info.data)
        self.isShowPointing = true
    end
end

function M:OnPointerExit(eventData,item_info)
    if self.clickHanderCancle then
        local mousePos = Input.mousePosition
        local isInside = UnityEngine.RectTransformUtility.RectangleContainsScreenPoint(item_info.elemsBinder.interactionArea.transform,mousePos,self.UICmera)
        if isInside then
            return
        end
        local binder = item_info.elemsBinder
        binder.lightLine:SetActive(false)
        self.clickHanderCancle(item_info.data)
        self.isShowPointing = false
    end
end

function M:OnPointEventBtnDown(go,_,item_info,eventData)
    if self.clickHanderActive then
        local binder = item_info.elemsBinder
        binder.lightLine:SetActive(true)
        self.clickHanderActive(item_info.data)
    end
end

function M:OnPointEventBtnUp(go,_,item_info,eventData)
    if self.clickHanderCancle then
        local binder = item_info.elemsBinder
        binder.lightLine:SetActive(false)
        self.clickHanderCancle(item_info.data)
    end
end


--夹角[-180° ~ 180°]
function M:GetAngleByPos(p1,p2)
    local p = {}
    p.x = p2.x - p1.x
    p.y = p2.y - p1.y
    local r = math.atan2(p.y,p.x)*180/math.pi
    return r
end


function M:OnClickLeftBtn()
    --self.elemsBinder.scrollView.horizontalNormalizedPosition = 0
    if self.isLefting then
        return
    end
    self.isLefting = true
    self:SetNextStates()
    self:DrawLines()
end

function M:OnClickRightBtn()
    if not self.isLefting then
        return
    end
    --self.elemsBinder.scrollView.horizontalNormalizedPosition = 1
    self.isLefting = false
    self:SetNextStates()
    self:DrawLines()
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
    self.isShowPointing = false
    Event.RemoveSelfListener(self)
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:ClearOldLines()
    self.uiResLoaderCmptCache:OnClose()
end

return M
