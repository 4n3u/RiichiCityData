--ins：狐火
local M = class()
--状态
local FireState = {
    Tip   = 1,
    Heart = 2,
}

function M:ctor(go,id,parent)
    self.go          = go
    self.parent      = parent
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)
    self.transform   = go.transform
    self.id          = id
    self.fire_state  = FireState.Tip
    self.is_active   = false
    self.poly        = self.elemsBinder.poly
    self.animator    = nil
    self.atkAnimator = nil
    self:Init()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.animator    = elemsBinder.animator
    self.atkAnimator = elemsBinder.atkAnimator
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

function M:Heart()
    
end

--是否在包围盒内
function M:CheckInPoly(pos)
    local over_lap = self.poly:OverlapPoint(pos)
    return over_lap
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:StartAtk()
    local elemsBinder = self.elemsBinder
    elemsBinder.tip:SetActive(false)
    elemsBinder.atk:SetActive(true)
end

function M:StartTip()
    
    local elemsBinder = self.elemsBinder
    elemsBinder.tip:SetActive(true)
    elemsBinder.atk:SetActive(false)
end

function M:Pause()
    
    self.animator.speed = 0
    self.atkAnimator.speed = 0
end

function M:KeepGoing()
    self.animator.speed = 1
    self.atkAnimator.speed = 1
end

function M:Destroy()
    self.is_active = false 
    csharp.GameObject.DestroyImmediate(self.go)
end

return M