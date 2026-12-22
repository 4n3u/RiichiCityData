local AnimComponent = class()
local color_red = Color.New(1, 0, 0, 1)
local color_white = Color.New(1, 1, 1, 1)
local EnumDefine = EnumDefine
local EFishAnimName = EnumDefine.EFishAnimName

function AnimComponent:Init(entity)
    self.entity = entity

    local tmpFishGo = self.entity:GetFishGo()
    self.fishBehaviour = self.entity:GetFishBehaviour()
    self.fishBehaviour:SetColor(color_white)
    self:EnableCollider(true)
    --self.fishBehaviour:PauseAnim(false)
    -- 起始动画
    self:Play(EFishAnimName.IDLE)
end

function AnimComponent:Release()

end

function AnimComponent:SetAnimSpeed(speed)
    self.fishBehaviour:Speed(speed)
end

function AnimComponent:Play(animName)
    if self.is_pause_anim and animName == EFishAnimName.DIE then
        self:PauseAnim(false)
    end
    --在非idle状态下不播放HIT
    if animName == EFishAnimName.HIT then
        if not self:IsPlaying(EFishAnimName.IDLE) then
            return 0
        end

        self.currAnimLen = self:CrossFade(animName, 0.2)
    else
        self.currAnimLen = self.fishBehaviour:Play(animName)
    end
    

    return self.currAnimLen
end

function AnimComponent:PlayWithTime(name, normalizedTime)
    return self.fishBehaviour:PlayWithTime(name, normalizedTime)
end

function AnimComponent:CrossFade(animName, blendLen)
    self.currAnimLen = self.fishBehaviour:CrossFade(animName, blendLen)
    return self.currAnimLen
end

function AnimComponent:GetCurrAnimLen()
    return self.currAnimLen or 0
end

function AnimComponent:IsPlaying(animName)
    return self.fishBehaviour:IsPlaying(animName)
end

function AnimComponent:HasAnim(animName)
    return self.fishBehaviour:HasAnim(animName)
end

function AnimComponent:EnableCollider(flag)
    self.fishBehaviour:EnableCollider(flag)
end

function AnimComponent:RedFade2White()
    self.fishBehaviour:FadeToColor(color_red, color_white, 1)
end

function AnimComponent:PauseAnim(b)
    self.is_pause_anim = b
    self.fishBehaviour:PauseAnim(b)
end

return AnimComponent