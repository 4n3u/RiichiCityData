--璀璨天梯赛程
local UIViewBase = require "Modules/UIView/UIViewBase"
local stage1DayComp = require("UIView/ResplendentLadder/Comps/ResplendentLadderScheduleStage1DayComp")
local stage2DayComp = require("UIView/ResplendentLadder/Comps/ResplendentLadderScheduleStage2DayComp")
local M = class(UIViewBase);
local scrollRectType = typeof(UnityEngine.UI.ScrollRect)

function M:ctor( ... )

end

function M:OnInit(viewGo)
    self.resplendentLadderModel = GameModules.ModelMgr:GetModel(EModelType.ResplendentLadderModel)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self:BindDayItemComp()
end

function M:OnShow(coStarData)
    self.resplendentLadderModel:dazzlingPkSchedule()
end

function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.button_close, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.stage1Btn, self.OnClickStage1)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.stage2Btn, self.OnClickStage2)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.stage3Btn, self.OnClickStage3)

    for dayIndex, button in ipairs(self.uiElemsBinder.dayBtnList) do
        UITools.AddSelfClickHandle(self, button, self.OnClickDay, dayIndex)
    end

    Event.AddSelfListener(self, NetEvt.dazzlingPkSchedule, self.OnDazzlingPkSchedule)
    Event.AddSelfListener(self, NetEvt.dazzlingPkInfo, self.OnPkInfoReply)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
    for _, button in ipairs(self.uiElemsBinder.dayBtnList) do
        UITools.RemoveSelfClickHandle(self, button)
    end
end

function M:OnClose()
    for index, value in ipairs(self.stage1DayComps) do
        value:Close()
    end
    for index, value in ipairs(self.stage2DayComps) do
        value:Close()
    end
end

function M:OnDestroy()
    for index, value in ipairs(self.stage1DayComps) do
        value:Destory()
    end
    for index, value in ipairs(self.stage2DayComps) do
        value:Destory()
    end
    self.stage1DayComps = nil
    self.stage2DayComps = nil
    self.stage1EleBinder = nil
    self.stage2EleBinder = nil
    self.stage3EleBinder = nil
    self.stage1ScrollRect = nil
    self.stage2ScrollRect = nil
    self.selectedDayIndex = nil
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    for index, value in ipairs(self.stage1DayComps) do
        value:UpdateLanguage()
    end
    for index, value in ipairs(self.stage2DayComps) do
        value:UpdateLanguage()
    end
    LocalizationUtil.UpdateUILanguage(self.stage1EleBinder)
    LocalizationUtil.UpdateUILanguage(self.stage2EleBinder)
    LocalizationUtil.UpdateUILanguage(self.stage3EleBinder)
end

function M:BindDayItemComp()
    self.stage1EleBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.stage1)
    self.stage2EleBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.stage2)
    self.stage3EleBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.stage3)

    -- 两个阶段独立滚动，初始化时也要找到未激活阶段的 ScrollRect。
    self.stage1ScrollRect = self.uiElemsBinder.stage1:GetComponentInChildren(scrollRectType, true)
    self.stage2ScrollRect = self.uiElemsBinder.stage2:GetComponentInChildren(scrollRectType, true)

    -- 随预制实例初始化一次，避免每次打开界面重复订阅滚动事件。
    UITools.AddScrollValueChange(self.stage1ScrollRect.gameObject, function()
        if self.IsShow and self.curStage == 1 then
            self:RefreshSelectedDay()
        end
    end)
    UITools.AddScrollValueChange(self.stage2ScrollRect.gameObject, function()
        if self.IsShow and self.curStage == 2 then
            self:RefreshSelectedDay()
        end
    end)
    self.selectedDayIndex = 0
    self:SetSelectedDay(nil)

    self.stage1DayComps = {}
    for i=1, #self.stage1EleBinder.dayItemList do
        self.stage1DayComps[i] = stage1DayComp.new()
        self.stage1DayComps[i]:Init(self.stage1EleBinder.dayItemList[i], self.uiResLoaderCmptCache, self.resplendentLadderModel)
    end
    self.stage2DayComps = {}
    for i=1, #self.stage2EleBinder.dayItemList do
        self.stage2DayComps[i] = stage2DayComp.new()
        self.stage2DayComps[i]:Init(self.stage2EleBinder.dayItemList[i], self.uiResLoaderCmptCache, self.resplendentLadderModel)
    end
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickStage1()
    self:ShowUI(1)
end

function M:OnClickStage2()
    self:ShowUI(2)
end

function M:OnClickStage3()
    self:ShowUI(3)
end

function M:GetCurrentDayScroll()
    if self.curStage == 1 then
        return self.stage1EleBinder, self.stage1ScrollRect
    elseif self.curStage == 2 then
        return self.stage2EleBinder, self.stage2ScrollRect
    end
end

function M:SetSelectedDay(dayIndex)
    if self.selectedDayIndex == dayIndex then
        return
    end
    self.selectedDayIndex = dayIndex
    for index, selectedGo in ipairs(self.uiElemsBinder.daySelecedtList) do
        selectedGo:SetActive(index == dayIndex)
    end
end

function M:RefreshSelectedDay(rebuildLayout)
    local elemsBinder, scrollRect = self:GetCurrentDayScroll()
    if not elemsBinder or not scrollRect or not scrollRect.content then
        self:SetSelectedDay(nil)
        return
    end

    if rebuildLayout then
        csharp.Util.ForceRebuildLayoutImmediate(scrollRect.content)
    end
    local viewport = scrollRect.viewport or scrollRect.transform
    local viewRect = viewport.rect
    local selectedDay, maxVisibleHeight = nil, 0
    for index, dayItem in ipairs(elemsBinder.dayItemList) do
        local dayRect = dayItem.transform
        local top = viewport:InverseTransformPoint(dayRect:TransformPoint(Vector3.New(0, dayRect.rect.yMax, 0))).y
        local bottom = viewport:InverseTransformPoint(dayRect:TransformPoint(Vector3.New(0, dayRect.rect.yMin, 0))).y
        local visibleHeight = math.max(0, math.min(viewRect.yMax, top) - math.max(viewRect.yMin, bottom))
        -- 两天显示面积相等时保留当前选择，避免边界抖动或覆盖刚点击的天数。
        if visibleHeight > maxVisibleHeight + 0.01
            or (visibleHeight > 0 and math.abs(visibleHeight - maxVisibleHeight) <= 0.01 and index == self.selectedDayIndex) then
            selectedDay = index
            maxVisibleHeight = visibleHeight
        end
    end

    -- 弹性拖动可能暂时把所有日项拉出视口，此时保持首日或末日选中。
    if not selectedDay and #elemsBinder.dayItemList > 0 then
        selectedDay = scrollRect.verticalNormalizedPosition >= 0.5 and 1 or #elemsBinder.dayItemList
    end
    self:SetSelectedDay(selectedDay)
end

function M:OnClickDay(go, dayIndex)
    local elemsBinder, scrollRect = self:GetCurrentDayScroll()
    if not elemsBinder then
        return
    end

    local dayItem = elemsBinder.dayItemList[dayIndex]
    if not scrollRect or not dayItem or not scrollRect.content then
        return
    end

    local content = scrollRect.content
    local viewport = scrollRect.viewport or scrollRect.transform
    csharp.Util.ForceRebuildLayoutImmediate(content)
    scrollRect:StopMovement()

    local scrollableHeight = content.rect.height - viewport.rect.height
    if scrollableHeight <= 0 then
        scrollRect.verticalNormalizedPosition = 1
        self:SetSelectedDay(dayIndex)
        return
    end

    -- 按日项的实际顶部定位，兼容布局高度变化；末尾限制在可滚动范围内。
    local dayRect = dayItem.transform
    local dayTop = content:InverseTransformPoint(dayRect:TransformPoint(Vector3.New(0, dayRect.rect.yMax, 0)))
    local offset = content.rect.yMax - dayTop.y
    local progress = math.max(0, math.min(1, offset / scrollableHeight))
    scrollRect.verticalNormalizedPosition = 1 - progress
    self:SetSelectedDay(dayIndex)
end

function M:OnDazzlingPkSchedule()
    self:ConvertMatchInfo()
    self:ShowUI(self.curStage or 1)
end

function M:OnPkInfoReply()
    self:ShowUI(self.curStage or 1)
end

function M:ConvertMatchInfo()
    local matchInfo = self.resplendentLadderModel:GetPkSchedule()
    if not matchInfo then
        return
    end
    self.stageInfoList_1 = {}
    self.stageInfoList_2 = {}
    
    --拆分1，2阶段数据
    for i=1, #matchInfo.days do
        if matchInfo.days[i].stage == 1 then
            table.insert(self.stageInfoList_1, matchInfo.days[i])
        elseif matchInfo.days[i].stage == 2 then
            table.insert(self.stageInfoList_2, matchInfo.days[i])
        end
    end
    self.stageInfoList_3 = matchInfo.coStarRoles
end

function M:ShowUI(stage)
    self.curStage = stage
    for i=1, #self.uiElemsBinder.tabSelectList do
        self.uiElemsBinder.tabSelectList[i]:SetActive(i == stage)
    end

    self:ShowLeftDay(stage)

    self.uiElemsBinder.stage1:SetActive(stage == 1)
    self.uiElemsBinder.stage2:SetActive(stage == 2)
    self.uiElemsBinder.stage3:SetActive(stage == 3)

    if stage == 1 then
        self:ShowStageInfo1()
    elseif stage == 2 then
        self:ShowStageInfo2()
    elseif stage == 3 then
        self:ShowStageInfo3()
    end
    self:RefreshSelectedDay(true)
end

--显示左边天数
function M:ShowLeftDay(stage)
    local isShowDay = stage == 1 or stage == 2
    self.uiElemsBinder.left:SetActive(isShowDay)
    if isShowDay then--1v1,2v2阶段
        local pkInfo = self.resplendentLadderModel:GetPkInfo()
        if not pkInfo then return end

        self.is_previewStage = pkInfo.stage == 0
        self.is_1v1Stage = pkInfo.stage == 1
        self.is_2v2Stage = pkInfo.stage == 2
        self.is_personStage = pkInfo.stage == 3
        self.is_endStage = pkInfo.stage == 4

        for i=1, #self.uiElemsBinder.dayDoingList do
            --显示当前比赛中的阶段 and 等于当前比赛日
            local isShowDoing = pkInfo.stage == stage and pkInfo.stageDay == i
            self.uiElemsBinder.dayDoingList[i]:SetActive(isShowDoing)
        end

        for i=1, #self.uiElemsBinder.dayNormalList do
            --比赛还没到显示的阶段 or (显示当前比赛中的阶段 and 大于当前比赛日)
            local isShowNormal = pkInfo.stage < stage or (pkInfo.stage == stage and pkInfo.stageDay < i)
            self.uiElemsBinder.dayNormalList[i]:SetActive(isShowNormal)
        end

        for i=1, #self.uiElemsBinder.dayEndList do
            --已经比赛过的阶段 or (显示当前比赛的阶段 and 小于当前比赛日)
            local isShowEnd = pkInfo.stage > stage or (pkInfo.stage == stage and pkInfo.stageDay > i)
            self.uiElemsBinder.dayEndList[i]:SetActive(isShowEnd)
        end

        self.uiElemsBinder.end_tips:SetActive(pkInfo.stage > stage)
    end
end

--显示1v1赛程
function M:ShowStageInfo1()
    local pkInfo = self.resplendentLadderModel:GetPkInfo()
    if pkInfo then 
        self.stage1EleBinder.stageEndline:SetActive(pkInfo.stage > 1)
    end
    if not self.stageInfoList_1 then
        return
    end
    for i=1, #self.stageInfoList_1 do
        local dayIndex = self.stageInfoList_1[i].stageDay
        if dayIndex < 0 or dayIndex > #self.stage1DayComps then
            error("ShowStageInfo1 dazzlingPkScheduleDay day out : "..dayIndex)
        else
            self.stage1DayComps[dayIndex]:ShowUI(self.stageInfoList_1[i])
        end
    end
end

--显示2v2赛程
function M:ShowStageInfo2()
    local pkInfo = self.resplendentLadderModel:GetPkInfo()
    if pkInfo then 
        self.stage2EleBinder.stageEndline:SetActive(pkInfo.stage > 2)
    end
    if not self.stageInfoList_2 then
        return
    end

    for i=1, #self.stageInfoList_2 do
        local dayIndex = self.stageInfoList_2[i].stageDay
        if dayIndex < 0 or dayIndex > #self.stage2DayComps then
            error("ShowStageInfo2 dazzlingPkScheduleDay day out : "..dayIndex)
        else
            self.stage2DayComps[dayIndex]:ShowUI(self.stageInfoList_2[i])
        end
    end
end

--个人战赛程
function M:ShowStageInfo3()
    local pkInfo = self.resplendentLadderModel:GetPkInfo()
    if pkInfo then 
        self.stage3EleBinder.endineStage3:SetActive(pkInfo.stage > 3)
        self.stage3EleBinder.inglineStage3:SetActive(pkInfo.stage == 3)
        self.stage3EleBinder.noStartStage3:SetActive(pkInfo.stage < 3)
    end
    if not self.stageInfoList_3 then
        return
    end

    for i=1, #self.stageInfoList_3 do
        local roleID = self.stageInfoList_3[i]

        local roleIcon = self.stage3EleBinder.roleIconList[i]
        local roleName = self.stage3EleBinder.roleNameList[i]
        roleIcon.sprite = UIHelper.LoadBigHead(roleID,0,0,self.uiResLoaderCmptCache);
        roleName.text = i18NStr["role_name_" .. roleID]
    end
end

return M