local M = class()

local TimerTable = require "Common/TimerTable"


function M:ctor(go,parent)
    self.go               = go
    self.parent           = parent
    self.skeleton         = nil
    self.spineInteractive = nil
    self.trigger_head     = false
    self.trigger_buttocks = false
    self.trigger_ready    = false
    self.trigger_head_ready = false
    self.trigger_buttocks_ready = false
    self.is_mobile  = false
    self.uiCamera   = nil
    self.timerTable       = TimerTable.new()
    self.delegate_head    = nil
    self.delegate_buttock = nil 
    self.head_step        = 0
    self.trigger_times    = 0
    self.otherTrack       = nil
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

function M:TriggerAny()
    --头部触发
    if self.trigger_head then
        if self.trigger_head_ready then
            self.trigger_head_ready = false
            self.head_step = 2
            self.skeleton.AnimationState:SetAnimation(0,"HEAD1-3",false)
            self:PlayRoleSound("sound1_3")
        end
    elseif self.trigger_buttocks then

        local screenPos = false
        if self.is_mobile then
            if csharp.Input.touchCount <= 0 then
                return
            end
            screenPos = csharp.Input.GetTouch(0).position
        else
            screenPos = csharp.Input.mousePosition
        end
        screenPos.z = 0
        local world_pos = self.uiCamera:ScreenToWorldPoint(screenPos)
        local found_part = nil
        --获取点击的部位
        if self.elemsBinder.mechanism2:OverlapPoint(world_pos) then
            --触发
            self:TriggerButtocks()
        end
    end
end


function M:TriggerHead()
    
    if self.trigger_buttocks then
        return 
    end
    if self.trigger_head then
        return
    end
    self.trigger_head = true
    self.head_step = 1
    self.trigger_head_ready = false
    self.skeleton.AnimationState:SetAnimation(0,"HEAD1-1",false)
    local Complete = self.skeleton.AnimationState.Complete
    self.delegate_head = function(trarck)
        self:OnAnimationHeadComplete(trarck)
    end
    Complete = Complete + self.delegate_head
    self.skeleton.AnimationState.Complete = Complete
    self:PlayRoleSound("sound1_1")
end

function M:TriggerButtocks()
    if self.trigger_head then
        return
    end

    --step 1
    if not self.trigger_buttocks then
        self.trigger_buttocks = true
        self.trigger_buttocks_ready = false
        self.skeleton.AnimationState:SetAnimation(0,"HEAD2-1",false)

        local Complete = self.skeleton.AnimationState.Complete
        self.delegate_buttock = function(trarck)
            self:OnAnimationButtocksComplete(trarck)
        end
        Complete = Complete + self.delegate_buttock
        self.skeleton.AnimationState.Complete = Complete
        self:PlayRoleSound("sound2_1")
    elseif self.trigger_buttocks_ready then
        self.otherTrack = self.skeleton.AnimationState:SetAnimation(1,"HEAD2-3",false)
        self:PlayRoleSound("sound2_3")
    end
end

function M:OnAnimationHeadComplete(track)
    
    self.trigger_head_ready = true
    if self.head_step == 1 then
        self.skeleton.AnimationState:SetAnimation(0,"HEAD1-2",true)
    end
    --头部的完成
    if self.head_step == 2 then
        self.head_step = 0
        self.trigger_head = false
        self.skeleton.AnimationState:SetAnimation(0,"IDLE",true)
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete - self.delegate_head
        self.skeleton.AnimationState.Complete = Complete
        self.spineInteractive:SetSkinGameState(false)
    end
end

function M:OnAnimationButtocksComplete(track)

    --开启倒计时
    self.trigger_buttocks_ready = true
    self.skeleton.AnimationState:SetAnimation(0,"HEAD2-2",true)
    self.timerTable:Append(function ()
        self:ResetToIdle()
    end,10,1)
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate_buttock
    self.skeleton.AnimationState.Complete = Complete
end

function M:ResetToIdle()
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate_head
    Complete = Complete - self.delegate_buttock
    self.skeleton.AnimationState.Complete = Complete
    self.skeleton.AnimationState:SetAnimation(0,"IDLE",true)
    self.skeleton.AnimationState:SetEmptyAnimation(1, 0)
    self.trigger_buttocks = false
    self.trigger_buttocks_ready = false
    self.trigger_head = false
    self.trigger_head_ready = false
    self.spineInteractive:SetSkinGameState(false)
end

function M:PlayRoleSound(name)
    if self.id then
        SoundManager.StopAudioById(self.id)
    end
    local _,_,id = SoundManager.PlayWithRole(10023,1002304,0,name,SoundType.Voice)
    self.id = id
end

function M:Destroy()
    self:OnUnInitEvent()
    self.spineInteractive:SetSkinGameState(false)
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

return M