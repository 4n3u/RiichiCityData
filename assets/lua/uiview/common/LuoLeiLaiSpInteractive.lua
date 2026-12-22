local M          = class()
local TimerTable = require "Common/TimerTable"
local WaitTime   = 10

function M:ctor(go,parent,preivew)
    self.go                     = go
    self.parent                 = parent
    self.preivew                = preivew
    self.skeleton               = nil
    self.spineInteractive       = nil
    self.uiCamera               = nil
    self.timerTable             = TimerTable.new()
    self.delegate               = nil
    self.head_step              = 0
    self.trigger_times          = 0
    self.otherTrack             = nil
    self.show_idx               = 0
    self.is_tunru               = false

    self:OnInit()
    self:OnInitEvent()
end

function M:OnInit()
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.skeleton = self.elemsBinder.skeleton
    self.is_mobile = csharp.Application.isMobilePlatform
    self.uiCamera = GameModules.UIMgr:GetCamera()
end

function M:OnInitEvent()

end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:SetSpineInteractive(ins)
    self.spineInteractive = ins
end

function M:Trigger(body_part)

    if self.is_tunru then
        --点击腿
        if body_part == EnumDefine.BodyPartType.Foot then
            local anim_name = self:GetAnimName("chushou1")
            local Complete = self.skeleton.AnimationState.Complete
            self.skeleton.AnimationState:SetAnimation(0,anim_name,false)
            self.delegate = function(trarck)
                self:OnAnimationFootComplete(trarck)
            end
            Complete = Complete + self.delegate
            self.skeleton.AnimationState.Complete = Complete
            self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
            self:PlaySound("se_skin_1004404_chushou1")
            return
        end
    

        if body_part == EnumDefine.BodyPartType.Buttocks then
            local anim_name = self:GetAnimName("chushou2")
            local Complete = self.skeleton.AnimationState.Complete
            self.skeleton.AnimationState:SetAnimation(0,anim_name,false)
            self.delegate = function(trarck)
                self:OnAnimationButtocksComplete(trarck)
            end
            Complete = Complete + self.delegate
            self.skeleton.AnimationState.Complete = Complete
            self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
            self:PlaySound("se_skin_1004404_chushou2")
        end

        if body_part == EnumDefine.BodyPartType.Head then
            --吐出
            local anim_name = self:GetAnimName("tuchu")
            local Complete = self.skeleton.AnimationState.Complete
            self.skeleton.AnimationState:SetAnimation(0,anim_name,false)
            self.delegate = function(trarck)
                self:OnAnimationTuChuComplete(trarck)
            end
            Complete = Complete + self.delegate
            self.skeleton.AnimationState.Complete = Complete 
            self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
            self:PlaySound("se_skin_1004404_tuchu")
        end

        return
    end
    
    if body_part == EnumDefine.BodyPartType.Head then

        local anim_name = "CSxiaoshi"
        if self.show_idx == 1 then
            anim_name = "CSchuxian"
        end
        local Complete = self.skeleton.AnimationState.Complete
        self.skeleton.AnimationState:SetAnimation(0,anim_name,false)
        self.delegate = function(trarck)
            self:OnAnimationHeadComplete(trarck)
        end
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete
        self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
        self:PlaySound("se_skin_1004404_CSchuxian")
        return
    end

    if body_part == EnumDefine.BodyPartType.Chest then
        local anim_name = self:GetAnimName("head2")
        local Complete = self.skeleton.AnimationState.Complete
        self.skeleton.AnimationState:SetAnimation(0,anim_name,false)
        self.delegate = function(trarck)
            self:OnAnimationChestComplete(trarck)
        end
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete
        self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
        self:PlaySound("se_skin_1004404_head2")
        return
    end

    if body_part == EnumDefine.BodyPartType.Buttocks then

        local anim_name = self:GetAnimName("tunru")
        local Complete = self.skeleton.AnimationState.Complete
        self.skeleton.AnimationState:SetAnimation(0,anim_name,false)
        self.delegate = function(trarck)
            self:OnAnimationButtocksComplete(trarck)
        end
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete
        self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
        self:PlaySound("se_skin_1004404_tunru")
        return
    end

    if body_part == EnumDefine.BodyPartType.Ext1 then
        local anim_name = self:GetAnimName("head1")
        self.skeleton.AnimationState:SetAnimation(0,anim_name,false)
        local Complete = self.skeleton.AnimationState.Complete
        self.delegate = function(trarck)
            self:OnAnimationExt1Complete(trarck)
        end
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete
        self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
        self:PlaySound("se_skin_1004404_head1")
        return
    end
end

function M:OnAnimationHeadComplete(track)
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    self.show_idx = self.show_idx == 0 and 1 or 0
    local anim_name = self:GetAnimName("IDLE")
    self.skeleton.AnimationState:SetAnimation(0,anim_name,true)
    self.spineInteractive:SetInterLevel(nil)
end

function M:OnAnimationChestComplete(track)
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    local name = self:GetAnimName("IDLE")
    self.skeleton.AnimationState:SetAnimation(0,name,true)
    self.spineInteractive:SetInterLevel(nil)
end

function M:OnAnimationExt1Complete(track)
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    local name = self:GetAnimName("IDLE")
    self.skeleton.AnimationState:SetAnimation(0,name,true)
    self.spineInteractive:SetInterLevel(nil)
end

function M:OnAnimationButtocksComplete(track)
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    if self.is_tunru then
        local name = self:GetAnimName("IDLE2")
        self.skeleton.AnimationState:SetAnimation(0,name,true)
    else
        local name = self:GetAnimName("IDLE2")
        self.skeleton.AnimationState:SetAnimation(0,name,true)
        self.is_tunru = true
    end
    self.spineInteractive:SetInterLevel(nil)
end

function M:OnAnimationFootComplete(track)
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    local name = self:GetAnimName("IDLE2")
    self.skeleton.AnimationState:SetAnimation(0,name,true)
    self.spineInteractive:SetInterLevel(nil)
end

function M:OnAnimationTuChuComplete(track)
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    local name = self:GetAnimName("IDLE")
    self.skeleton.AnimationState:SetAnimation(0,name,true)
    self.is_tunru = false
    self.spineInteractive:SetInterLevel(nil)
end

function M:GetAnimName(name)

    local suffix = ""
    if name == "IDLE" and self.show_idx == 1 then
        suffix = "yincang/"
    end

    if name == "head1" and self.show_idx == 1 then
        suffix = "yincang/"
    end

    if name == "head2" and self.show_idx == 1 then
        suffix = "yincang/"
    end

    if name == "tunru" and self.show_idx == 1 then
        suffix = "yincang/"
    end
    return suffix..name
end

function M:PlaySound(audio_name)
    local len = SoundManager.PlayWithRole(10044,1004404,0, audio_name, SoundType.RoleAct)
    return len
end


function M:Destroy()
    self:OnUnInitEvent()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

return M