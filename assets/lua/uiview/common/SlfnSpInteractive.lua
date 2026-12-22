
local M          = class()
local TimerTable = require "Common/TimerTable"

InternalEvt.on_slfnsp_spine_trigger = "on_slfnsp_spine_trigger"

function M:ctor(go,parent,preivew)
    self.go               = go
    self.parent           = parent
    self.elemsBinder      = CommonHelper.GetUIElemBinder(go)
    self.skeleton         = nil
    self.delegate         = nil
    self.preivew          = preivew
    self.in_game        = false
    self.is_cover         = false
    self.is_pull          = false
    self.timerTable       = nil
    self.count_timer      = nil
    self.touch_count      = 0
    self.touch_map = {}
    self:OnInit()
    self:OnInitEvent()
end

function M:OnInit()
   
    self.skeleton = self.elemsBinder.skeleton
    self.timerTable = TimerTable.new()
end

function M:OnInitEvent()
   
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:Trigger(body_part,part_configs)
    if self.isPlaying then
        return
    end
    if not self.in_game then
        if body_part == EnumDefine.BodyPartType.Other then
            self.spineInteractive:PlayByBodyPart(body_part,part_configs)
            return
        end

        if body_part == EnumDefine.BodyPartType.Chest then
            --点击胸部
            self.delegate = function(track)
                self:OnChangeIdle1AnimationDone(track)
            end
            self.skeleton.AnimationState:SetAnimation(0,"HEAD1",false)
            local Complete = self.skeleton.AnimationState.Complete
            Complete = Complete + self.delegate
            self.skeleton.AnimationState.Complete = Complete 
            --self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
            self:PlaySound("se_skin_1005103_head1")
            self.isPlaying = true
        end

        if body_part == EnumDefine.BodyPartType.Head then
            --点击脸部
            self.delegate = function(track)
                self:OnChangeIdle1AnimationDone(track)
            end
            self.skeleton.AnimationState:SetAnimation(0,"HEAD2",false)
            local Complete = self.skeleton.AnimationState.Complete
            Complete = Complete + self.delegate
            self.skeleton.AnimationState.Complete = Complete
            --self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
            self:PlaySound("se_skin_1005103_head2")
            self.isPlaying = true
        end

        if body_part == EnumDefine.BodyPartType.Buttocks then
            --点击屁股进入状态2
            self.delegate = function(track)
                self:OnChangeIdle2AnimationDone(track)
            end
            self.skeleton.AnimationState:SetAnimation(0,"TANGXIA",false)
            local Complete = self.skeleton.AnimationState.Complete
            Complete = Complete + self.delegate
            self.skeleton.AnimationState.Complete = Complete 
            --self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
            self:PlaySound("se_skin_1005103_tangxia")
            self.in_game = true
            self.isPlaying = true
        end
    else
        if body_part == EnumDefine.BodyPartType.Expand2 then
            --点击脸部 --点击头部退出IDLE2状态，回到IDLE1状态
            self.delegate = function(track)
                self:OnChangeIdle1AnimationDone(track)
            end
            self.skeleton.AnimationState:SetAnimation(0,"QISHENG",false)
            local Complete = self.skeleton.AnimationState.Complete
            Complete = Complete + self.delegate
            self.skeleton.AnimationState.Complete = Complete
            --self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
            --self:PlaySound("se_skin_1003505_mirrorappear")
            self:PlaySound("se_skin_1005103_exit")
            self.isPlaying = true
            return
        end

        --躺下状态
        if body_part == EnumDefine.BodyPartType.Butterfly then
            --点击肩膀
            self.delegate = function(track)
                self:OnChangeIdle2AnimationDone(track)
            end
            self.touch_map[EnumDefine.BodyPartType.Butterfly] = true
            self.skeleton.AnimationState:SetAnimation(0,"MO1",false)
            local Complete = self.skeleton.AnimationState.Complete
            Complete = Complete + self.delegate
            self.skeleton.AnimationState.Complete = Complete
            --self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
            self:PlaySound("se_skin_1005103_mo")
            self.isPlaying = true
        end

        if body_part == EnumDefine.BodyPartType.Buttocks then
            --点击屁股
            if self:CheckGameTouchDone() then
                self.delegate = function(track)
                    self:OnChangeResetAnimationDone(track)
                end
                self.touch_map = {}
                self.skeleton.AnimationState:SetAnimation(0,"MO4",false)
                local Complete = self.skeleton.AnimationState.Complete
                Complete = Complete + self.delegate
                self.skeleton.AnimationState.Complete = Complete
                self.isPlaying = true
                --self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
                self:PlaySound("se_skin_1005103_mo4")
            else
                self.delegate = function(track)
                    self:OnChangeIdle2AnimationDone(track)
                end
                self.touch_map[EnumDefine.BodyPartType.Buttocks] = true
                self.skeleton.AnimationState:SetAnimation(0,"MO2",false)
                local Complete = self.skeleton.AnimationState.Complete
                Complete = Complete + self.delegate
                self.skeleton.AnimationState.Complete = Complete
                --self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
                self.isPlaying = true
                self:PlaySound("se_skin_1005103_mo")
            end
        end

        if body_part == EnumDefine.BodyPartType.Foot then
            --点击腿
            if self:CheckGameTouchDone() then
                self.delegate = function(track)
                    self:OnChangeResetAnimationDone(track)
                end
                self.touch_map = {}
                self.skeleton.AnimationState:SetAnimation(0,"MO4",false)
                local Complete = self.skeleton.AnimationState.Complete
                Complete = Complete + self.delegate
                self.skeleton.AnimationState.Complete = Complete
                self.isPlaying = true
                self:PlaySound("se_skin_1005103_mo4")
                --self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
            else
                self.delegate = function(track)
                    self:OnChangeIdle2AnimationDone(track)
                end
                self.touch_map[EnumDefine.BodyPartType.Foot] = true
                self.skeleton.AnimationState:SetAnimation(0,"MO3",false)
                local Complete = self.skeleton.AnimationState.Complete
                Complete = Complete + self.delegate
                self.skeleton.AnimationState.Complete = Complete
                self.isPlaying = true
                --self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
                self:PlaySound("se_skin_1005103_mo")
            end
        end
    end
end


function M:OnChangeIdle1AnimationDone(track)
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    self.skeleton.AnimationState:SetAnimation(0,"IDLE1",true)
    self.delegate = nil
    self.isPlaying = false
    self.in_game = nil
    self.touch_map = {}
    --self.spineInteractive:SetInterLevel(nil) --EnumDefine.InterLevel.Mechanism
end

function M:OnChangeIdle2AnimationDone(track)
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    self.skeleton.AnimationState:SetAnimation(0,"IDLE2",true)
    self.delegate = nil
    --self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Mechanism)
    self.isPlaying = false
end

function M:OnChangeResetAnimationDone(track)
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    self.skeleton.AnimationState:SetAnimation(0,"IDLE2",true)
    self.delegate = nil
    self.in_game = true
    self.touch_map = {}
    self.isPlaying = false
end

function M:CheckGameTouchDone()
    local touchCount = 0
    for i,v in pairs(self.touch_map or {}) do
        if v == true then
            touchCount = touchCount + 1
        end
    end
    return touchCount >= 3
end


function M:PlaySound(audio_name)
    local len = SoundManager.PlayWithRole(10051,1005103,0, audio_name, SoundType.RoleAct)
    return len
end



function M:StopCountDownTimer()
    if self.count_timer then
        self.count_timer:Stop()
        self.count_timer = nil
    end
end


function M:SetSpineInteractive(ins)
    self.spineInteractive = ins
end

function M:RemoveEvent()
    if self.delegate then
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete - self.delegate
        self.skeleton.AnimationState.Complete = Complete
    end
end

function M:Destroy()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopCountDownTimer()
    self:RemoveEvent()
    self:OnUnInitEvent()
    self.spineInteractive:SetSkinGameState(false)
end


return M