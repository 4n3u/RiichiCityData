
local M          = class()
local TimerTable = require "Common/TimerTable"

InternalEvt.on_mny_sp_trigger = "on_mny_sp_trigger"

function M:ctor(go,parent,preivew)
    self.go               = go
    self.parent           = parent
    self.elemsBinder      = CommonHelper.GetUIElemBinder(go)
    self.skeleton         = nil
    self.delegate         = nil
    self.preivew          = preivew
    self.count_timer      = nil
    self.display_timer    = nil
    self.spineInteractive = nil
    self.timerTable       = nil
    self.origin_pos       = nil
    self.uiCamera         = nil
    self.isOnDrag         = false
    self.box1             = nil
    self.box2             = nil
    self.box3             = nil
    self.trigger_1        = false
    self.trigger_2        = false
    self.trigger_3        = false
    self.is_trigger_game  = false
    self.count            = 0
    self:OnInit()
    self:OnInitEvent()
end

function M:OnInit()
    local elemsBinder = self.elemsBinder
    self.skeleton = elemsBinder.skeleton
    self.uiCamera = GameModules.UIMgr:GetCamera()
    self.timerTable = TimerTable.new()
    self.box1 = elemsBinder.chest
    self.box2 = elemsBinder.expand
    self.box3 = elemsBinder.ext1
    self.origin_pos = elemsBinder.bianZiNode.localPosition
    UITools.AddSelfOnDrag(self, elemsBinder.bianZiNode.gameObject, self.OnDrag,self.OnBeginDrag,self.OnEndDrag)
end

function M:OnInitEvent()
   
end

function M:OnDrag(eventData)
    local elemsBinder = self.elemsBinder
    local worldPos = self.uiCamera:ScreenToWorldPoint(eventData.position)
    elemsBinder.bianZiNode.position = worldPos
    elemsBinder.bianZiIK.position = worldPos
end

function M:OnBeginDrag(eventData)
    if not self.isOnDrag then
        -- self:StopCountDownTimer()
    end
    self.isOnDrag = true
end

function M:OnEndDrag(eventData)

    if not self.is_trigger_game then
        return
    end

    self.isOnDrag = false
    -- --鞭子放回原处
    local elemsBinder = self.elemsBinder
    local worldPos = elemsBinder.bianZiNode.position

    if self.box1:OverlapPoint(worldPos) and self.trigger_1 == false and self.trigger_2 == false and self.trigger_3 == false then
        self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
        local Complete2 = self.skeleton.AnimationState.Complete
        Complete2 = Complete2 - self.delegate
        self.skeleton.AnimationState.Complete = Complete2
        self:StopCountDownTimer()
        self:StopDisplayTimer()
        self.delegate = function(track)
            self:OnBox1AnimationDone(track)
        end
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete 
        self.skeleton.AnimationState:SetAnimation(0,"bianzi/DA1_DA2",false)
        self.count = self.count + 1
        self.trigger_1 = true
        elemsBinder.bianZiNode.localPosition = self.origin_pos
        elemsBinder.bianZiIK.localPosition = self.origin_pos
        self:PlaySound("se_skin_1001105_da1_da2")
        return
    end

    if self.box2:OverlapPoint(worldPos) and self.trigger_2 == false and self.trigger_1 == true and self.trigger_3 == false then
        self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
        local Complete2 = self.skeleton.AnimationState.Complete
        Complete2 = Complete2 - self.delegate
        self.skeleton.AnimationState.Complete = Complete2
        self:StopCountDownTimer()
        self:StopDisplayTimer()
        self.delegate = function(track)
            self:OnBox2AnimationDone(track)
        end
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete 
        self.skeleton.AnimationState:SetAnimation(0,"bianzi/DA2_DA3",false)
        self.count = self.count + 1
        self.trigger_2 = true
        elemsBinder.bianZiNode.localPosition = self.origin_pos
        elemsBinder.bianZiIK.localPosition = self.origin_pos
        self:PlaySound("se_skin_1001105_da2_da3")
        return
    end

    if self.box3:OverlapPoint(worldPos) and self.trigger_3 == false and self.trigger_1 and self.trigger_2 then
        self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
        local Complete2 = self.skeleton.AnimationState.Complete
        Complete2 = Complete2 - self.delegate
        self.skeleton.AnimationState.Complete = Complete2
        self:StopCountDownTimer()
        self:StopDisplayTimer()
        self.delegate = function(track)
            self:OnBox3AnimationDone(track)
        end
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete 
        self.skeleton.AnimationState:SetAnimation(0,"bianzi/DA3",false)
        self.count = self.count + 1
        self.trigger_3 = true
        elemsBinder.bianZiNode.gameObject:SetActive(false)
        elemsBinder.bianZiNode.localPosition = self.origin_pos
        elemsBinder.bianZiIK.localPosition = self.origin_pos
        self:PlaySound("se_skin_1001105_da3")
    end
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:Trigger(body_part)

    if body_part == EnumDefine.BodyPartType.Head and self.is_trigger_game == false  then
        self.delegate = function(track)
            self:OnHeadAnimationDone(track)
        end
        self.skeleton.AnimationState:SetAnimation(0,"HEAD1",false)
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete 
        self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
        self:PlaySound("se_skin_1001105_head1")
    end

    if body_part == EnumDefine.BodyPartType.Buttocks and self.is_trigger_game == false then
        self.delegate = function(track)
            self:OnButtocksAnimationDone(track)
        end
        self.skeleton.AnimationState:SetAnimation(0,"HEAD2",false)
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete 
        self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
        self:PlaySound("se_skin_1001105_head2")
    end

    if body_part == EnumDefine.BodyPartType.Chest and self.is_trigger_game == false then

        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete - self.delegate
        self.skeleton.AnimationState.Complete = Complete 

        --鞭子
        if self.count >= 3 then
            self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
            --重置
            self.count = 0
            self.trigger_1 = false
            self.trigger_2 = false
            self.trigger_3 = false
            self.spineInteractive:SetSkinGameState(true)
            self.skeleton.AnimationState:SetEmptyAnimation(1,0)
            self.skeleton.AnimationState:SetAnimation(0,"bianzi/DA1_IDLE",true)
            --出现控制
            local elemsBinder = self.elemsBinder
            elemsBinder.bianZiNode.gameObject:SetActive(true)
            elemsBinder.bianZiNode.localPosition = self.origin_pos
            elemsBinder.bianZiIK.localPosition = self.origin_pos
            self.is_trigger_game = true
            self:StopCountDownTimer()
            self:StartCountDown(4.2)
            self:PlaySound("se_skin_1001105_da1_idle")
        else
            self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
            self.spineInteractive:SetSkinGameState(true)
            self.skeleton.AnimationState:SetAnimation(0,"bianzi/DA1_IDLE",true)
            self.skeleton.AnimationState:ClearTrack(1)
            --出现控制
            local elemsBinder = self.elemsBinder
            elemsBinder.bianZiNode.gameObject:SetActive(true)
            elemsBinder.bianZiNode.localPosition = self.origin_pos
            elemsBinder.bianZiIK.localPosition = self.origin_pos
            self.is_trigger_game = true
            self:StopDisplayTimer()
            self:StopCountDownTimer()
            self:StartCountDown(4.2,self.count > 0)
            self:PlaySound("se_skin_1001105_da1_idle")
        end
    end
end


function M:OnBox1AnimationDone(track)
    local trackIdx = track.TrackIndex 
    if trackIdx >= 1 then
        return
    end
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    self.skeleton.AnimationState:SetAnimation(0,"bianzi/DA2_IDLE",false)
    self.delegate = function(track)
        self:OnBox1Idle(track)
    end
    local Complete2 = self.skeleton.AnimationState.Complete
    Complete2 = Complete2 + self.delegate
    self.skeleton.AnimationState.Complete = Complete2 

end

function M:OnBox1Idle(track)
    local trackIdx = track.TrackIndex 
    if trackIdx >= 1 then
        return
    end
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    self.skeleton.AnimationState:SetAnimation(0,"IDLE",true)
    self.skeleton.AnimationState:SetAnimation(1,"bianzi/JIESHU1",false)
    self:StopCountDownTimer()
    self:StopDisplayTimer()
    self:StartDisplay()
    self:StartCountDown(0.1)
end

function M:OnBox2AnimationDone(track)
    local trackIdx = track.TrackIndex 
    if trackIdx >= 1 then
        return
    end
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    self.skeleton.AnimationState:SetAnimation(0,"bianzi/DA3_IDLE",false)
    self.delegate = function(track)
        self:OnBox2Idle(track)
    end
    local Complete2 = self.skeleton.AnimationState.Complete
    Complete2 = Complete2 + self.delegate
    self.skeleton.AnimationState.Complete = Complete2 
end

function M:OnBox2Idle(track)
    local trackIdx = track.TrackIndex 
    if trackIdx >= 1 then
        return
    end
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    self.skeleton.AnimationState:SetAnimation(0,"IDLE",true)
    self.skeleton.AnimationState:SetAnimation(1,"bianzi/JIESHU2",false)
    self:StopCountDownTimer()
    self:StopDisplayTimer()
    self:StartDisplay()
    self:StartCountDown(0.1)
end

function M:OnBox3AnimationDone(track)
    local trackIdx = track.TrackIndex 
    if trackIdx >= 1 then
        return
    end
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    self.delegate = nil
    self.skeleton.AnimationState:SetAnimation(0,"IDLE",true)
    self.skeleton.AnimationState:SetAnimation(1,"bianzi/JIESHU3",false)
    self:StopDisplayTimer()
    self:StopCountDownTimer()
    self:StartDisplay()
    self:StartCountDown(0.1)
end

function M:OnHeadAnimationDone(track)

    local trackIdx = track.TrackIndex 
    if trackIdx >= 1 then
        return
    end
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    self.skeleton.AnimationState:SetAnimation(0,"IDLE",true)
    self.delegate = nil
    self.spineInteractive:SetInterLevel(nil)
end

function M:OnButtocksAnimationDone(track)
    local trackIdx = track.TrackIndex 
    if trackIdx >= 1 then
        return
    end
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    self.skeleton.AnimationState:SetAnimation(0,"IDLE",true)
    self.delegate = nil
    self.spineInteractive:SetInterLevel(nil)
end


function M:PlaySound(audio_name)
    local len = SoundManager.PlayWithRole(10011,1001105,0, audio_name, SoundType.RoleAct)
    return len
end

function M:StartCountDown(t,is_keep_going)
    local elemsBinder = self.elemsBinder
    self.count_timer = self.timerTable:Append(function ()
        --鞭子消失
        if self.count == 0 then
            self.skeleton.AnimationState:SetAnimation(0,"IDLE",true)
            self.spineInteractive:SetInterLevel(nil)
            self.spineInteractive:SetSkinGameState(false)
            elemsBinder.bianZiNode.gameObject:SetActive(false)
            self.is_trigger_game = false

        elseif is_keep_going then

            self.skeleton.AnimationState:SetAnimation(0,"IDLE",true)
            self.spineInteractive:SetInterLevel(nil)
            self.spineInteractive:SetSkinGameState(false)
            elemsBinder.bianZiNode.gameObject:SetActive(false)
            self.is_trigger_game = false

            if self.count == 1 then
                self.skeleton.AnimationState:SetAnimation(1,"bianzi/JIESHU1",false)
            elseif self.count == 2 then
                self.skeleton.AnimationState:SetAnimation(1,"bianzi/JIESHU2",false)
            end
            self:StopDisplayTimer()
            self:StartDisplay()
        else
            self.is_trigger_game = false
            self.spineInteractive:SetInterLevel(nil)
            self.spineInteractive:SetSkinGameState(false)
            elemsBinder.bianZiNode.gameObject:SetActive(false)
        end
    end,t,1)
end

function M:StartDisplay()
    self.display_timer = self.timerTable:Append(function ()
        local elemsBinder = self.elemsBinder
        self.trigger_1 = false
        self.trigger_2 = false
        self.trigger_3 = false
        self.count = 0
        self.is_trigger_game = false
        elemsBinder.bianZiNode.gameObject:SetActive(false)
        self.skeleton.AnimationState:SetAnimation(0,"IDLE",true)
    end,20,1)
end

function M:StopCountDownTimer()
    if self.count_timer then
        self.count_timer:Stop()
        self.count_timer = nil
    end
end

function M:StopDisplayTimer()
    
    if self.display_timer then
        self.display_timer:Stop()
        self.display_timer = nil
    end
end

function M:SetSpineInteractive(ins)
    self.spineInteractive = ins
end

function M:RemoveEvent() 
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
end

function M:Destroy()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    self:StopCountDownTimer()
    self:StopDisplayTimer()
  
    self:RemoveEvent()
    self:OnUnInitEvent()
end

return M