--[[所有角色的基类]]
local M = class()

function M:Init(tagID, go, ...)
    self.gameObject = go
    self.transform = go.transform
    self.EffectBone = self.transform:Find("EffectBone")
    self.spineComponent = self.transform:GetComponent("Spine.Unity.SkeletonGraphic")
    local Complete = self.spineComponent.AnimationState.Complete
    Complete = Complete + function(track_entry)
        self:OnAnimComplete(track_entry)
    end
    self.spineComponent.AnimationState.Complete = Complete
    self.play_anim = "idle"
    local animation_type = typeof("Spine.Animation")
    self.un_loop_anims = {
        idle = true,
        failure = true,
        win = true,
    }
end

function M:Update(deltaTime)
end

function M:Destroy()
    return self.gameObject
end


function M:OnAnimComplete(track_entry)
    --log("event name %s", track_entry.Animation.Name)
    local name = FunctionUtil.GetSpineAnimationName(track_entry.Animation)
    --log("event name %s", name)
    if self.un_loop_anims[name] == nil then
        self.spineComponent.AnimationState:SetAnimation(0, self:GetRealAnimName("idle"), true)
        self:SetTimeScale(1)
        --self.transform.localPosition = Vector3.New(0, 0, 0)
    end
end

function M:PlayAnim(anim_name, move_pos, time_scale)
    self.play_anim = anim_name
    if move_pos ~= nil then
        self.transform.localPosition = move_pos
    end
    local is_loop = false
    if anim_name == "idle" then
        is_loop = true
    end
    local track_entry = self.spineComponent.AnimationState:SetAnimation(0, self:GetRealAnimName(anim_name), is_loop)
    if time_scale == nil then
        time_scale = 1
    end
    self:SetTimeScale(time_scale)
    -- if track_entry ~= nil then
    --     return FunctionUtil.GetSpineAnimationDuration(track_entry.Animation)
    -- end
end

function M:SetTimeScale(scale)
    self.spineComponent.timeScale = scale
end

function M:SetAnimSuffix(suffix)
    self.anim_suffix = suffix
    self.un_loop_anims["idle" .. suffix] = true
    self.un_loop_anims["failure" .. suffix] = true
    self.un_loop_anims["win" .. suffix] = true
end

local un_use_suffix = {
    hit = true
}

function M:GetRealAnimName(name)
    if self.anim_suffix == nil then
        return name
    end
    if un_use_suffix[name] then
        return name
    end
    return name .. self.anim_suffix
end

function M:ChangeParent(parent)
    self.transform.parent = parent
end

function M:UpdatePos(pos)
    self.transform.localPosition = pos
end

function M:GetTransform()
    return self.transform
end

function M:GetEffectBone()
    return self.EffectBone
end

return M