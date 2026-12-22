--ins：bullet
local TimerTable     = require "Common/TimerTable"
local M              = class()
local cache_vec3     = Vector3.New(0, 0, 0)

function M:ctor(go,parent)
    self.go          = go
    self.parent      = parent
    self.is_active   = false
    self.player      = nil
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)
    self.inner       = nil
    self.orgin_anchor_pos  = nil
    self.maxRadius    = 150
    self.isDrag       = false
    self.uiCamera     = nil
end

function M:SetPlayer(player)
    self.player = player
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.uiCamera = GameModules.UIMgr:GetCamera()
    self.inner = elemsBinder.inner
    self.orgin_anchor_pos = self.inner.anchoredPosition
    UITools.AddSelfOnDrag(self, self.inner.gameObject, self.OnDrag,self.OnBeginDrag,self.OnEndDrag)
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:OnDrag(eventData)
    if self.isDrag then
        local orgin_pos = self.inner.anchoredPosition 
        self.inner.anchoredPosition = orgin_pos + eventData.delta
        self.inner.anchoredPosition = Vector2.ClampMagnitude(self.inner.anchoredPosition, self.maxRadius)
        self.move_dir = self.inner.anchoredPosition / self.maxRadius
    
        if self.player then
            self.player:SetMoveDir(self.move_dir)
        end
    end
 
end

function M:OnBeginDrag()
    self.isDrag = true

end


function M:OnEndDrag(eventData)
    self.isDrag = false
    self.inner.anchoredPosition = self.orgin_anchor_pos
    self.move_dir = self.inner.anchoredPosition / self.maxRadius
    if self.player then
        self.player:SetMoveDir(self.move_dir)
    end
end

function M:Active()
    self.is_active = true
end

function M:SetPos(pos)
    self.transform.position = pos
end

function M:GetPos()
    return self.transform.position
end

function M:Pause()
    self:OnEndDrag()
end

function M:Destroy()

end

return M
