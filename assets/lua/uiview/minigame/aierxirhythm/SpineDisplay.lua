
local TimerTable = require "Common/TimerTable"
local M          = class()

function M:ctor(go,parent)
    self.go          = go
    self.parent      = parent
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.skeleton    = nil
    self.delegate    = nil
    self.cur_lv      = 1
    self.longTaps    = { [1] = false,[2] = false}
    self:Init()
end

function M:Init()
    local elemsBinder = self.elemsBinder
    self.skeleton     = elemsBinder.skeleton
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:TriggerTap(trackId)
    if trackId == 1 then
        --左边
        self.skeleton.AnimationState:SetEmptyAnimation(2,0)
        self.skeleton.AnimationState:SetAnimation(1,"zuo",false)
    else
        --右边
        self.skeleton.AnimationState:SetAnimation(2,"you",false)
    end
    self:PlaySound("se_skin_1003406_pat")
end

function M:TriggerLong(trackId)
    if self.longTaps[trackId] then
        return
    end
    self.longTaps[trackId] = true

    if trackId == 1 then
        --左边
        self.skeleton.AnimationState:SetAnimation(3,"zuo_changan",true)    
    else
        --右边
        self.skeleton.AnimationState:SetAnimation(4,"you_changan",true)    
    end
end

function M:CancelLong(trackId)
    self.longTaps[trackId] = false
    local idx = 3
    if trackId == 2 then
        idx = 4
    end
    self.skeleton.AnimationState:SetEmptyAnimation(idx,0)
end


function M:Pause()
    self.skeleton.timeScale = 0
end

function M:KeepGoing()
    self.skeleton.timeScale = 1
end

function M:TriggerFade(form,to)

    if form == 1 and to == 2 then  
        --1-2状态变化

        self.delegate = function(track)
            self:OnAnimationFadeForm1To2(track)
        end
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete 
        self.skeleton.AnimationState:SetAnimation(0, "idle_1-2", false)
        SoundManager.PlayWithRole(10034,1003406,0,7015, SoundType.Voice)
    end

    if form == 2 and to == 3 then
        self.delegate = function(track)
            self:OnAnimationFadeForm2To3(track)
        end
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete 
        self.skeleton.AnimationState:SetAnimation(0, "idle_2-3", false)
        SoundManager.PlayWithRole(10034,1003406,0,7016, SoundType.Voice)
    end

    if form == 3 and to == 4 then
        self.delegate = function(track)
            self:OnAnimationFadeForm3To4(track)
        end
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete 
        self.skeleton.AnimationState:SetAnimation(0, "idle_3-4", false)
    end
end

function M:OnAnimationFadeForm1To2(track)
    
    if track.TrackIndex ~= 0 then
        return
    end
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    self.skeleton.AnimationState:SetAnimation(0, "idle_2", true)
    self.cur_lv = 2
end

function M:OnAnimationFadeForm2To3(track)

    if track.TrackIndex ~= 0 then
        return
    end
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    self.skeleton.AnimationState:SetAnimation(0, "idle_3", true)
    self.cur_lv = 3
end

function M:OnAnimationFadeForm3To4(track)
    if track.TrackIndex ~= 0 then
        return
    end
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    self.skeleton.AnimationState:SetAnimation(0, "idle_4", true)
    self.cur_lv = 4
end

function M:ResetToIdle()
    self.skeleton.AnimationState:SetAnimation(0, "idle_1", true)
    self.cur_lv = 1
end


function M:PlaySound(audio_name)
   local len = SoundManager.PlayWithPath("10034", audio_name, SoundType.UIBg)
    return len
end



function M:Destroy()

end

return M