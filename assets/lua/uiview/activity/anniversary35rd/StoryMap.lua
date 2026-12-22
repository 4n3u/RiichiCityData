

local M = class()

function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.uiCamera             = GameModules.UIMgr:GetCamera()
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.backgroundRect       = self.elemsBinder.backgroundRect
    self.mapContainer         = self.elemsBinder.mapContainer
    self.centerNode           =  self.elemsBinder.centerNode 
    self.start_drag_pos       = nil
    self.start_offset_pos     = nil
    self.minDragPosition      = nil
    self.maxDragPosition      = nil
    self.originPos            = nil
    self:Init()
    self:InitEvent()
end

function M:Init()
    self:CalculateDragBounds()
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfOnDrag(self, elemsBinder.dragNode, self.OnDrag,self.OnBeginDrag,self.OnEndDrag)
    UITools.AddSelfClickHandle(self,elemsBinder.dragNode,self.OnClickBg)
end

function M:OnClickBg()

    self.parent:HideStoryInfo()
end

function M:CalculateDragBounds()
    local elemsBinder = self.elemsBinder
    local backgroundSize = self.backgroundRect.sizeDelta
    local container = elemsBinder.go:GetComponent("RectTransform")
    local canvasSize = {x = container.rect.width,y = container.rect.height}
    local minX = canvasSize.x * 0.5 - backgroundSize.x * 0.5 
    local maxX = backgroundSize.x * 0.5 - canvasSize.x * 0.5
    local minY = canvasSize.y * 0.5 - backgroundSize.y * 0.5
    local maxY = backgroundSize.y * 0.5 - canvasSize.y * 0.5
    self.minDragPosition = Vector2.New(Mathf.Min(0, minX), Mathf.Min(0, minY))
    self.maxDragPosition = Vector2.New(Mathf.Max(0, maxX), Mathf.Max(0, maxY))
end

function M:OnBeginDrag(eventData)
    local screen_pos = eventData.position
    screen_pos.z = 0
    local b,localPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.backgroundRect,screen_pos)
    self.start_drag_pos = localPos
end

function M:OnDrag(eventData)
    local screen_pos = eventData.position
    screen_pos.z = 0
    local b,localPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.backgroundRect,screen_pos)
    local offset = localPos - self.start_drag_pos
    local orgin_pos = self.backgroundRect.anchoredPosition
    local newPos = orgin_pos + offset
    local clampedPosition = Vector2.New(Mathf.Clamp(newPos.x, self.minDragPosition.x, self.maxDragPosition.x),Mathf.Clamp(newPos.y, self.minDragPosition.y, self.maxDragPosition.y))
    self.backgroundRect.anchoredPosition = clampedPosition
end

function M:OnEndDrag(eventData)
end

function M:Focus(pos,call_back)
    local center_pos = self.centerNode.transform.position
    local call_pos = center_pos - pos
    local screen_pos = self.uiCamera:WorldToScreenPoint(call_pos)
    local b,localPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.backgroundRect, screen_pos)
    local offset = localPos
    local orgin_pos = self.backgroundRect.anchoredPosition
    local newPos = orgin_pos + offset
    local clampedPosition = Vector2.New(Mathf.Clamp(newPos.x, self.minDragPosition.x, self.maxDragPosition.x),Mathf.Clamp(newPos.y, self.minDragPosition.y, self.maxDragPosition.y))
  
  
    local cur_pos = self.backgroundRect.localPosition
    local dis = Vector2.Distance(cur_pos,clampedPosition)
    local t = 0.5
    if dis <= 20 then
        t = 0.1
    end
    self.backgroundRect:DOLocalMove(clampedPosition,t):OnComplete(function ()
        if call_back then
            call_back()
        end
    end)
end

function M:UpdateLanguage()
    
end

function M:Destroy()
    


end

return M