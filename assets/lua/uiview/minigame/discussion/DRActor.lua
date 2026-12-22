local M = class()

--instane:DR 登场角色

function M:ctor(role_id,go,uiResLoaderCmptCache,parent)
    self.go = go
    self.role_id = role_id
    self.parent = parent
    self.elemBinder = nil
    self.skeletonAnim = nil
    self:Init()
end

function M:Init()
    self.elemBinder = CommonHelper.GetUIElemBinder(self.go)
    self.skeletonAnim = self.elemBinder.skeleton
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:SetState(state)
    if state == nil or state == "" then
        return
    end
    if self.skeletonAnim == nil then
        return
    end
    self.skeletonAnim.Skeleton:SetSkin(state)
    self.skeletonAnim.Skeleton:SetSlotsToSetupPose()
end

function M:SetAccelerate(speed)
    self.skeletonAnim.timeScale = speed
end

function M:GetRoleId()
    return self.role_id
end

--销毁自己
function M:Destroy()
    if self.go then
        csharp.GameObject.DestroyImmediate(self.go)
        self.go = nil
    end
end

return M