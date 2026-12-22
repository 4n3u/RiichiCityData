local M          = class()
local TimerTable = require "Common/TimerTable"
local WaitTime   = 5
function M:ctor(go,parent,preview)
    self.go               = go
    self.parent           = parent
    self.skeleton         = nil
    self.spineInteractive = nil
    self.isOnDrag         = false
    self.uiCamera         = nil
    self.delegate         = nil
    self.is_start_game    = false
    self.countTimer       = nil
    self.origin_pos       = nil
    self.cur_stage        = 0
    self.is_hand_up       = false
    self.battle_ready     = false
    self.anim_ready       = false
    self.readyTimer       = nil
    self.preview          = preview
    self:OnInit()
    self:OnInitEvent()
end

function M:OnInit()
    self.uiCamera = GameModules.UIMgr:GetCamera()
    local elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.elemsBinder = elemsBinder
    self.skeleton    = elemsBinder.skeleton
    self.timerTable  = TimerTable.new()
    self.origin_pos  = elemsBinder.battleNode.localPosition
end

function M:OnInitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfOnDrag(self, elemsBinder.battleNode.gameObject, self.OnDrag,self.OnBeginDragA,self.OnEndDrag)
end

function M:Trigger(body_part)


    if body_part == EnumDefine.BodyPartType.Head then
        if self.is_hand_up  then
            return
        end

        if self.cur_stage == 0 then
            self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
            self.delegate = function(track)
                self:OnHeadAimationComplate(track)
            end
            local Complete = self.skeleton.AnimationState.Complete
            Complete = Complete + self.delegate
            self.skeleton.AnimationState.Complete = Complete 
            self.skeleton.AnimationState:SetAnimation(0, "HEAD1", false)  
            self:PlaySound("se_skin_1005003_HEAD1")
        end
    end
    
    if body_part == EnumDefine.BodyPartType.Chest then
        if self.is_start_game then
            return
        end
        if self.is_hand_up then
            --手被举起来了，这时候回到最开始的状态
            if self.cur_stage == 0 then
                self.delegate = function(track)
                    self:OnHandBackAnimationComplate(track)
                end
                local Complete = self.skeleton.AnimationState.Complete
                Complete = Complete + self.delegate
                self.skeleton.AnimationState.Complete = Complete 
                self.skeleton.AnimationState:SetAnimation(0, "HEAD3-shouhui", false)
                self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
                self:PlaySound("se_skin_1005003_HEAD3_shouhui")
            else
                self.delegate = function(track)
                    self:OnHandBackAnimationComplate(track)
                end
                local Complete = self.skeleton.AnimationState.Complete
                Complete = Complete + self.delegate
                self.skeleton.AnimationState.Complete = Complete 
                self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
                self.skeleton.AnimationState:SetAnimation(0, "HEAD2-idle-2-2-shouhui", false)
                self:PlaySound("se_skin_1005003_HEAD2_idle_2_2_shouhui")
            end
        else
            --手没有举起来的状态下
            if self.cur_stage == 0 then
                self.delegate = function(track)
                    self:GameReadyAnimationComplate(track)
                end
                local Complete = self.skeleton.AnimationState.Complete
                Complete = Complete + self.delegate
                self.skeleton.AnimationState.Complete = Complete 
                self.skeleton.AnimationState:SetAnimation(0, "HEAD2", false)
                self.is_start_game = true
                self.spineInteractive:SetSkinGameState(true)
                self:PlaySound("se_skin_1005003_HEAD2")
            else
                self.delegate = function(track)
                    self:GameReadyAnimationComplate(track)
                end
                self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
                local Complete = self.skeleton.AnimationState.Complete
                Complete = Complete + self.delegate
                self.skeleton.AnimationState.Complete = Complete 
                self.skeleton.AnimationState:SetAnimation(0, "HEAD2-idle-2-1", false)
                self:PlaySound("se_skin_1005003_HEAD2_idle_2_1")
            end
        end
    end


    if body_part == EnumDefine.BodyPartType.Expand then

        if self.is_hand_up then
            return
        end

        if self.cur_stage == 0 then
            self.delegate = function(track)
                self:OnExpandAimationComplate(track)
            end
            local Complete = self.skeleton.AnimationState.Complete
            Complete = Complete + self.delegate
            self.skeleton.AnimationState.Complete = Complete 
            self.skeleton.AnimationState:SetAnimation(0, "HEAD3", false)
            if not self.preview then
                self.is_hand_up = true
            end
          
            self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
            self:PlaySound("se_skin_1005003_HEAD3")
        else
            self.delegate = function(track)
                self:OnExpandAimationComplate(track)
            end
            local Complete = self.skeleton.AnimationState.Complete
            Complete = Complete + self.delegate
            self.skeleton.AnimationState.Complete = Complete 
            self.skeleton.AnimationState:SetAnimation(0, "HEAD2-idle-2-2", false)
            if not self.preview then
                self.is_hand_up = true
            end
            self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
            self:PlaySound("se_skin_1005003_HEAD2_idle_2_2")
        end
    end

end

function M:OnHandBackAnimationComplate(track)
    if track.TrackIndex ~= 0 then
        return
    end
    local elemsBinder = self.elemsBinder
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    self.skeleton.AnimationState:SetAnimation(0, "IDLE", true)
    self.cur_stage = 0
    self.is_hand_up = false
    self.spineInteractive:SetInterLevel(nil)
end

function M:OnExpandAimationComplate(track)
    if track.TrackIndex ~= 0 then
        return
    end
    local elemsBinder = self.elemsBinder
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    if self.cur_stage == 0 then
        self.skeleton.AnimationState:SetAnimation(0, "HEAD3-idle", true)
    else
        self.skeleton.AnimationState:SetAnimation(0, "HEAD2-idle-2-2-idle", true)
    end
    self.spineInteractive:SetInterLevel(nil)
end


function M:OnHeadAimationComplate(track)
    if track.TrackIndex ~= 0 then
        return
    end
    local elemsBinder = self.elemsBinder
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    self.skeleton.AnimationState:SetAnimation(0, "IDLE", true)
    self.spineInteractive:SetInterLevel(nil)
end


function M:GameReadyAnimationComplate(track)

    if track.TrackIndex ~= 0 then
        return
    end
    local elemsBinder = self.elemsBinder
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    if self.cur_stage == 0 then
        --准备开始酒瓶触发
        self.skeleton.AnimationState:SetAnimation(0, "HEAD2-idle", true)
        elemsBinder.battleNode.gameObject:SetActive(true)
        self:StopCountTimer()
        self.countTimer = self.timerTable:Append(function ()
            elemsBinder.battleNode.gameObject:SetActive(false)
            self.skeleton.AnimationState:SetAnimation(0, "IDLE", true)
            self.spineInteractive:SetSkinGameState(false)
            self.is_start_game = false
        end,5,1)
    else
        self.spineInteractive:SetInterLevel(nil)
        self.skeleton.AnimationState:SetAnimation(0, "IDLE", true)
        self.cur_stage = 0
    end
end

function M:OnBeginDragAnimationComplate(track)
    if track.TrackIndex ~= 0 then
        return
    end
    local elemsBinder = self.elemsBinder
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    self.skeleton.AnimationState:SetAnimation(0, "HEAD2-idle-1-2", true)
    self.battle_ready = true
end

function M:OnGameTriggerAnimatioComplate(track)
    if track.TrackIndex ~= 0 then
        return
    end
    local elemsBinder = self.elemsBinder
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    self.skeleton.AnimationState:SetAnimation(0, "HEAD2-idle-2", true)
    self.cur_stage = 1
    self.is_start_game = false
    self.battle_ready = false
    self.anim_ready = false
    self.spineInteractive:SetSkinGameState(false)
end

function M:OnDrag(eventData)
    if self.anim_ready == false then
        return
    end
    local elemsBinder = self.elemsBinder
    local worldPos = self.uiCamera:ScreenToWorldPoint(eventData.position)
    elemsBinder.battleNode.position = worldPos
    elemsBinder.battleIK.position = worldPos
end

function M:OnBeginDragA(eventData)
    if not self.isOnDrag then
        local elemsBinder = self.elemsBinder
        if self.anim_ready == false then
            
            self.skeleton.AnimationState:SetAnimation(0,"HEAD2-idle-1",false)
            self.skeleton.AnimationState:SetAnimation(1, "JIUPING", false)
            local Complete2 = self.skeleton.AnimationState.Complete
            self.delegate = function(track)
                self:OnBeginDragAnimationComplate(track)
            end
            Complete2 = Complete2 + self.delegate
            self.skeleton.AnimationState.Complete = Complete2
            self.anim_ready = true
            self:StopReadyTimer()
            self:PlaySound("se_skin_1005003_HEAD2_idle_1")
    
            self.readyTimer = self.timerTable:Append(function ()
                --回到idle
                self.skeleton.AnimationState:SetEmptyAnimation(1,0)
                elemsBinder.battleNode.gameObject:SetActive(false)
                elemsBinder.battleNode.localPosition = self.origin_pos
                self.skeleton.AnimationState:SetAnimation(0, "IDLE", true)
                self.is_start_game = false
                self.spineInteractive:SetSkinGameState(false)
                self.anim_ready = false
                self.battle_ready = false
                self.isOnDrag = false
            end,5,1)
        end
    end
    self:StopCountTimer()
    self.isOnDrag = true
end


function M:OnEndDrag(eventData)

    if self.anim_ready == false then
        return
    end
    self.isOnDrag = false
    --杯子放回原处
    local elemsBinder = self.elemsBinder
    local worldPos = elemsBinder.battleNode.position
    local is_trigger = false
    if elemsBinder.chest:OverlapPoint(worldPos) then
        is_trigger = true
    end

    if is_trigger and self.battle_ready then
        self:StopReadyTimer()
        elemsBinder.battleNode.localPosition = self.origin_pos
        elemsBinder.battleNode.gameObject:SetActive(false)
        self.skeleton.AnimationState:SetEmptyAnimation(1,0)
        self.skeleton.AnimationState:SetAnimation(0, "HEAD2-idle-1-3", false)
        self:PlaySound("se_skin_1005003_HEAD2_idle_1_3")
        local Complete2 = self.skeleton.AnimationState.Complete
        self.delegate = function(track)
            self:OnGameTriggerAnimatioComplate(track)
        end
        Complete2 = Complete2 + self.delegate
        self.skeleton.AnimationState.Complete = Complete2
    end
end


function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:StopCountTimer()
    if self.countTimer then
        self.countTimer:Stop()
        self.countTimer = nil
    end
end

function M:StopReadyTimer()
    if self.readyTimer then
        self.readyTimer:Stop()
        self.readyTimer = nil
    end
end

function M:SetSpineInteractive(ins)
    self.spineInteractive = ins
end


function M:PlaySound(audio_name)
    local len = SoundManager.PlayWithRole(10050,1005002,0, audio_name, SoundType.RoleAct)
    return len
end

function M:RemoveEvent() 
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
end

function M:Destroy()
    self:RemoveEvent()
    self:OnUnInitEvent()
    self:StopCountTimer()
    self:StopReadyTimer()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.spineInteractive:SetSkinGameState(false)
end


return M