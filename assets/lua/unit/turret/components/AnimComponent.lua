local AnimComponent = class()

function AnimComponent:Init(entity)
    local tmpTurretTrans = entity:GetTurretTrans()
    -- self.bodyAnim = tmpTurretTrans:Find("body"):GetComponent("SkeletonAnimation")
   
    self.turretAnimator = tmpTurretTrans:GetComponent(typeof(csharp.TurretAnimator))
end

function AnimComponent:Release()
    if self.resetSpeedTimer then
        self.resetSpeedTimer:Stop()
        self.resetSpeedTimer = nil
    end
end

function AnimComponent:Play(animName, animTime)
    -- if self.bodyAnim ~= nil and self.bodyAnim.AnimationState ~= nil then
    --     self.bodyAnim.AnimationState:SetAnimation(0, animName, true)
    -- else
    --     logError("bodyAnim is nil")
    -- end

    if not self.turretAnimator then
        return
    end

    if animTime then
        self.turretAnimator:PlayInTime(animName, animTime)

        if not self.resetSpeedTimer then
            self.resetSpeedTimer = Timer.New(self.OnTimerResetAnimatorSpeed, animTime, 1, 1, self):Start()
        else
            self.resetSpeedTimer:Reset(self.OnTimerResetAnimatorSpeed, animTime, 1, 1, self)

            if not self.resetSpeedTimer.running then
                self.resetSpeedTimer:Start()
            end
        end
    else
        self.turretAnimator:Play(animName)

        if self.resetSpeedTimer then
            self.resetSpeedTimer:Stop()
        end
    end
end

function AnimComponent:OnTimerResetAnimatorSpeed()
    if not self.turretAnimator then
        return
    end

    self.turretAnimator:SetSpeed(1)
end

return AnimComponent