--云  cmp 
local M = class()

function M:ctor(go,parent)
    self.go              = go
    self.parent          = parent
    self.elemsBinder     = CommonHelper.GetUIElemBinder(go)
    self.anim_start_time = 0
    self.track           = nil
    self.delegate        = nil
    self.is_played       = false
    self:Init()
end

function M:Init()

end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:SetWorldPos(pos)
    self.go.transform.position = pos
end

function M:Reset()
    local elemsBinder = self.elemsBinder
    if self.is_played then
        elemsBinder.skeleton.AnimationState:SetEmptyAnimation(0,0)
        elemsBinder.skeleton.Skeleton:SetToSetupPose() 
   
    end
end

function M:Stop()
    local elemsBinder = self.elemsBinder
    self:SetActive(false)
    self.parent:FreeCloud(self)
    local Complete = elemsBinder.skeleton.AnimationState.Complete
    Complete = Complete -self.delegate
    elemsBinder.skeleton.AnimationState.Complete = Complete

end

function M:Display()
    local elemsBinder = self.elemsBinder
    self.anim_start_time = os.time
    self.delegate = function(track)
        self:Stop()
    end
    self.track = elemsBinder.skeleton.AnimationState:SetAnimation(0,"IDLE",false)
    local Complete = elemsBinder.skeleton.AnimationState.Complete
    Complete = Complete + self.delegate
    elemsBinder.skeleton.AnimationState.Complete = Complete
    self.is_played = true
end


function M:SetSortOrder(idx)
    local elemsBinder = self.elemsBinder
    elemsBinder.mesh.sortingOrder = idx
end


function M:Destroy()
 
end

return M
