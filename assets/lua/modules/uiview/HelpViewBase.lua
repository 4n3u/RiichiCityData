local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
    self.titleLanKey = nil
end

function M:OnInit(viewGo)
    local uiElemsBinder =  self.uiElemsBinder

    self.dragStartPos = nil
    self.lastPageIndex = nil
    self.curPageIndex = 1

    self.pageCnt = #uiElemsBinder.pages
    self.pageWidth = uiElemsBinder.pages[1].sizeDelta.x

    if uiElemsBinder.dots then
        self.dots = {}
        for i, v in ipairs(uiElemsBinder.dots) do
            self.dots[i] = CommonHelper.GetUIElemBinder(v)
        end
    else
        self.dots = nil
    end

    self.cacheV2 = Vector2.New(0, 0)
    self.cacheV3 = Vector3.New(0, 0, 0)
end

function M:OnShow(index)
    self.curPageIndex = index or 1
    self.dragStartPos = nil
    self.lastPageIndex = nil
    self:SwitchPage(self.curPageIndex, false, true)
end

function M:DragPage(isRight)
    if isRight then
        self.curPageIndex = self.curPageIndex + 1
        if self.curPageIndex > self.pageCnt then
            self.curPageIndex = 1
        end
    else
        self.curPageIndex = self.curPageIndex - 1
        if self.curPageIndex < 1 then
            self.curPageIndex = self.pageCnt
        end
    end
    self:SwitchPage(self.curPageIndex, isRight)
end

function M:SwitchPage(index, isRight, isOpen)
    local uiElemsBinder = self.uiElemsBinder

    self.curPageIndex = index

    local curPage = uiElemsBinder.pages[self.curPageIndex]

    if self.lastPageIndex then
        local lastPage = uiElemsBinder.pages[self.lastPageIndex]
        lastPage:DOKill()
        lastPage.anchoredPosition = self.cacheV2:Set(0, 0)
        if isRight then
            lastPage:DOLocalMove(self.cacheV3:Set(-self.pageWidth, 0, 0), 1)
        else
            lastPage:DOLocalMove(self.cacheV3:Set(self.pageWidth, 0, 0), 1)
        end
    end

    if isOpen then
        for i, v in ipairs(uiElemsBinder.pages) do
            if i == self.curPageIndex then
                v.anchoredPosition = self.cacheV2:Set(0, 0)
            else
                v.anchoredPosition = self.cacheV2:Set(self.pageWidth, 0)
            end
        end
    else
        --动画移动
        curPage:DOKill()
        if isRight then
            curPage.anchoredPosition = self.cacheV2:Set(self.pageWidth, 0)
        else
            curPage.anchoredPosition = self.cacheV2:Set(-self.pageWidth, 0)
        end
        curPage:DOLocalMove(self.cacheV3:Set(0, 0, 0), 1)
    end

    if self.dots then
        for i, v in ipairs(self.dots) do
            v.normal:SetActive(i ~= self.curPageIndex)
            v.selected:SetActive(i == self.curPageIndex)
        end
    end

    if self.titleLanKey then
        uiElemsBinder.titleText.text = string.format(i18NStr[self.titleLanKey], self.curPageIndex, self.pageCnt)
    else
        uiElemsBinder.titleText.text = string.format("(%s/%s)", self.curPageIndex, self.pageCnt)
    end

    self.lastPageIndex = self.curPageIndex
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    if uiElemsBinder.closeButton then
        UITools.AddSelfClickHandleSafe(self, uiElemsBinder.closeButton, self.OnClickClose)
    end

    if uiElemsBinder.mask then
        UITools.AddSelfClickHandleSafe(self, uiElemsBinder.mask, self.OnMaskClick)
    end

    csharp.EventHandlerComp.GetOrAdd(uiElemsBinder.scrollView).onBeginDrag = function(comp, eventData)
        self.dragStartPos = eventData.position
    end

    csharp.EventHandlerComp.GetOrAdd(uiElemsBinder.scrollView).onEndDrag = function(comp, eventData)
        local deltaPos = eventData.position - self.dragStartPos
        self:DragPage(deltaPos.x < 0)
    end

    if uiElemsBinder.leftButton then
        UITools.AddSelfClickHandleSafe(self, uiElemsBinder.leftButton, self.OnLeftButtonClick)
    end

    if uiElemsBinder.rightButton then
        UITools.AddSelfClickHandleSafe(self, uiElemsBinder.rightButton, self.OnRightButtonClick)
    end
end

function M:OnMaskClick()
    self:TryAnimatorClose()
end

function M:OnClickClose()
    self:TryAnimatorClose()
end

function M:TryAnimatorClose()
    if self.uiElemsBinder.animator then
        self.uiElemsBinder.animator:Play("close_common")
        self:DelayClose(GameParam.NormalPopDelayTime)
    else
        self:Close()
    end
end

function M:OnLeftButtonClick()
    self:DragPage(false)
end

function M:OnRightButtonClick()
    self:DragPage(true)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M