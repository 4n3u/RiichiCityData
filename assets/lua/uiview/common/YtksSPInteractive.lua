
local M          = class()
local TimerTable = require "Common/TimerTable"

InternalEvt.on_ytkssp_spine_trigger = "on_ytkssp_spine_trigger"

local ROLE_ID        = 20014
local SKIN_ID        = 2001402
local DEFAULT_BINDER = "skeleton"
--配置里没有填back时的兜底待机动画
local IDLE_ANIM      = "idle"

function M:ctor(go,parent,preivew)
    self.go               = go
    self.parent           = parent
    self.elemsBinder      = CommonHelper.GetUIElemBinder(go)
    self.skeleton         = nil
    self.preivew          = preivew
    self.delegate         = nil
    self.back_anim        = nil
    self.isPlaying        = false
    self.timerTable       = nil
    self.spineInteractive = nil
    self:OnInit()
    self:OnInitEvent()
end

function M:OnInit()
    self.skeleton   = self.elemsBinder.skeleton
    self.timerTable = TimerTable.new()
end

function M:OnInitEvent()

end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:SetSpineInteractive(ins)
    self.spineInteractive = ins
end

--从导表配置里取出对应部位的配置(anim/back/sound)
function M:GetPartConfig(body_part,part_configs)
    local part_name = self.spineInteractive:GetBodyNames()[body_part]
    if part_name == nil then
        return nil
    end
    for k,cfg in pairs(part_configs or {}) do
        --这个皮肤只有默认的skeleton绑定
        local binder = cfg.binder
        if binder == nil or binder == "" or binder == DEFAULT_BINDER then
            local trigger_config = cfg[part_name]
            if trigger_config and trigger_config.anim then
                return trigger_config
            end
        end
    end
    return nil
end

function M:Trigger(body_part,part_configs)
    --点击非交互区域，走通用的语音/表情逻辑，不受头部动画播放状态影响
    if body_part == EnumDefine.BodyPartType.Other then
        self.spineInteractive:PlayByBodyPart(body_part,part_configs)
        return
    end

    --头部动画播放期间不重复触发
    if self.isPlaying then
        return
    end

    if body_part == EnumDefine.BodyPartType.Head then
        --点击头部，播放表里配置的动画，播完回待机
        self:PlayPartAnim(self:GetPartConfig(body_part,part_configs))
        return
    end
end

function M:PlayPartAnim(trigger_config)
    if trigger_config == nil then
        return
    end
    --配置里的动画名可能和spine对不上，先确认存在再播
    local len = FunctionUtil.GetSpineAnimationDuration2(self.skeleton.AnimationState,trigger_config.anim)
    if len == nil then
        return
    end
    self.back_anim = trigger_config.back or IDLE_ANIM
    self.delegate  = function(track)
        self:OnTriggerAnimationDone(track)
    end
    self.skeleton.AnimationState:SetAnimation(0,trigger_config.anim,false)
    self:AddDelegate()
    self:PlaySound(trigger_config.sound)
    self.isPlaying = true
end

function M:OnTriggerAnimationDone(track)
    if track.TrackIndex > 0 then
        return
    end
    self:DeleteDelegate()
    self.delegate = nil
    local back_anim = self.back_anim or IDLE_ANIM
    local len = FunctionUtil.GetSpineAnimationDuration2(self.skeleton.AnimationState,back_anim)
    if len ~= nil then
        self.skeleton.AnimationState:SetAnimation(0,back_anim,true)
    end
    self.back_anim = nil
    self.isPlaying = false
end

function M:PlaySound(audio_name)
    if audio_name == nil or audio_name == "" then
        return
    end
    local len = SoundManager.PlayWithRole(ROLE_ID,SKIN_ID,0, audio_name, SoundType.RoleAct)
    return len
end

function M:AddDelegate()
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete + self.delegate
    self.skeleton.AnimationState.Complete = Complete
end

function M:DeleteDelegate()
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
end

function M:RemoveEvent()
    if self.delegate then
        self:DeleteDelegate()
        self.delegate = nil
    end
end

function M:Destroy()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.isPlaying = false
    self:RemoveEvent()
    self:OnUnInitEvent()
    if self.spineInteractive then
        self.spineInteractive:SetSkinGameState(false)
    end
end


return M
