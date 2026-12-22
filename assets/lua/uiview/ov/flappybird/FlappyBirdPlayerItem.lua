local M = class()

-- 高度 = 初速度 * 时间 + 0.5 * 重力加速度 * 时间的平方

local flappy_bird_config = Configuration.flappy_bird_config

local ValueFactor = 0.01

local Gravity = flappy_bird_config.Gravity * ValueFactor
local JumpVelocity = flappy_bird_config.JumpVelocity * ValueFactor

function M:ctor(gameObject, fnOnCollisionEnter2D, heightMin, heightMax)
    self.gameObject = gameObject
    self.transform = gameObject.transform
    self.fnOnCollisionEnter2D = fnOnCollisionEnter2D
    self.heightMin = heightMin
    self.heightMax = heightMax

    self.elemsBinder = CommonHelper.GetUIElemBinder(gameObject)

    local collision2DHandler = self.elemsBinder.collision2DHandler
    collision2DHandler.onCollisionEnter = function(collision2D)
        self:OnCollisionEnter(collision2D)
    end

    self:Reset()
end

function M:OnCollisionEnter(collision2D)
    if self.fnOnCollisionEnter2D then
        self.fnOnCollisionEnter2D(collision2D.gameObject)
    end
end

function M:SetSprint(isSprint)
    self.isSprint = isSprint
    self.velocity = 0
    self:SetSkin("Normal")
    self.elemsBinder.animator:SetBool("Sprint", isSprint)
    if isSprint then
        if self.sprintSoundId then
            SoundManager.StopAudioById(self.sprintSoundId)
        end
        local length, sound, id = SoundManager.Play(EnumDefine.SoundName.OV_Sprint, SoundType.GameAct)
        self.sprintSoundId = id
    end
end

function M:SetInvincible(isInvincible)
    self.isInvincible = isInvincible
    self.elemsBinder.invincibleEffect:SetActive(isInvincible)
end

function M:Jump()
    if self.isSprint then
        return
    end

    self.velocity = JumpVelocity
    self.elemsBinder.animator:SetTrigger("Jump")

    if self.jumpSoundId then
        SoundManager.StopAudioById(self.jumpSoundId)
    end
    local length, sound, id = SoundManager.Play(EnumDefine.SoundName.OV_Jump, SoundType.GameAct)
    self.jumpSoundId = id
end

function M:Smile()
    self.smileTime = 0.5
    self:SetSkin("weixiao")
    SoundManager.Play(EnumDefine.SoundName.OV_AddScore, SoundType.GameAct)
end

function M:GameOver()
    self.smileTime = 0
    self.isDeath = true
    self.velocity = 0
    self.isSprint = false
    self:SetSkin("shouji")
    SoundManager.Play(EnumDefine.SoundName.OV_Death, SoundType.GameAct)
end

function M:SetSkin(skinName)
    local skeleton = self.elemsBinder.spine.Skeleton
    skeleton:SetSkin(skinName)
    skeleton:SetSlotsToSetupPose()
end

function M:GetHeight()
    return self.transform.localPosition.y
end

function M:OnUpdate(dt)
    if self.smileTime > 0 then
        self.smileTime = self.smileTime - dt
        if self.smileTime <= 0 then
            self.smileTime = 0
            self:SetSkin("Normal")
        end
    end

    if self.isSprint then
        return
    end

    self.velocity = self.velocity + Gravity * dt

    local pos = self.transform.localPosition

    local y = pos.y
    y = y + self.velocity * dt
    if y < self.heightMin then
        y = self.heightMin
    elseif y > self.heightMax then
        y = self.heightMax
    end
    pos.y = y

    self.transform.localPosition = pos
end

function M:IsDeath()
    return self.isDeath
end

function M:IsDeathOver()
    return self.isDeath and self.transform.localPosition.y <= self.heightMin
end

function M:Reset()
    self.transform.localPosition = Vector3.zero
    self.isSprint = false
    self.velocity = 0

    self.smileTime = 0
    self.isDeath = false
    self:SetSkin("Normal")
    self.elemsBinder.animator:SetBool("Ready", true)
    self:SetInvincible(false)
end

function M:Start()
    self.elemsBinder.animator:SetBool("Ready", false)
end

return M