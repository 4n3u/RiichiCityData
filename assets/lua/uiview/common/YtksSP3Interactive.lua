
local M = class()

InternalEvt.on_ytkssp3_spine_trigger = "on_ytkssp3_spine_trigger"

function M:ctor(go,parent,preivew)
    self.go               = go
    self.parent           = parent
    self.elemsBinder      = CommonHelper.GetUIElemBinder(go)
    self.skeleton         = nil
    self.preivew          = preivew
    self.spineInteractive = nil
    self:OnInit()
    self:OnInitEvent()
end

function M:OnInit()
    self.skeleton = self.elemsBinder.skeleton
    --将预制体碰撞节点映射到interact_config的部位，供通用点击检测使用
    --dragonHead -> expand(CLICK1)，head -> head(CLICK2)，body -> chest(CLICK3)
    self.elemsBinder.expand = self.elemsBinder.dragonHead
    self.elemsBinder.chest = self.elemsBinder.body
end

function M:OnInitEvent()
    self.animationStartDelegate = function(track)
        if track.TrackIndex ~= 0 then
            return
        end
        local anim = FunctionUtil.GetSpineAnimationName(track.Animation)
        self:StopClickEffects()
        if anim == "CLICK1" then
            self:SetClickEffectsActive(self.elemsBinder.clickEffect1,true)
        elseif anim == "CLICK3" then
            self:SetClickEffectsActive(self.elemsBinder.clickEffect3,true)
        end
    end
    local Start = self.skeleton.AnimationState.Start
    Start = Start + self.animationStartDelegate
    self.skeleton.AnimationState.Start = Start
end

function M:OnUnInitEvent()
    if self.animationStartDelegate then
        local Start = self.skeleton.AnimationState.Start
        Start = Start - self.animationStartDelegate
        self.skeleton.AnimationState.Start = Start
        self.animationStartDelegate = nil
    end
    Event.RemoveSelfListener(self)
end

function M:SetClickEffectsActive(effects,active)
    for _,effect in ipairs(effects or {}) do
        if not FunctionUtil.IsNil(effect) then
            effect:SetActive(active)
        end
    end
end

function M:StopClickEffects()
    self:SetClickEffectsActive(self.elemsBinder.clickEffect1,false)
    self:SetClickEffectsActive(self.elemsBinder.clickEffect3,false)
end

function M:SetSpineInteractive(ins)
    self.spineInteractive = ins
end

--交互动画、表情和语音由通用逻辑按interact_config驱动，动作播完返回IDLE
function M:Trigger(body_part,part_configs)
    self.spineInteractive:PlayByBodyPart(body_part,part_configs)
end

function M:Destroy()
    self:OnUnInitEvent()
    self:StopClickEffects()
    if self.spineInteractive then
        self.spineInteractive:SetSkinGameState(false)
    end
end


return M
