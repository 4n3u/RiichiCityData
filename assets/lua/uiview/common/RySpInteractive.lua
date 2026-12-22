
local M          = class()
local TimerTable = require "Common/TimerTable"

InternalEvt.on_ry_sp_trigger = "on_ry_sp_trigger"

function M:ctor(go,parent,preivew)
    self.go               = go
    self.parent           = parent
    self.elemsBinder      = CommonHelper.GetUIElemBinder(go)
    self.skeleton         = nil
    self.delegate         = nil
    self.preivew          = preivew
    self.in_mirror        = false
    self.is_cover         = false
    self.is_pull          = false
    self.timerTable       = nil
    self.count_timer      = nil
    self.touch_count      = 0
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

function M:Trigger(body_part)

    if self.in_mirror == false then
        if body_part == EnumDefine.BodyPartType.Chest then
            --点击胸部
            self.delegate = function(track)
                self:OnChestAnimationDone(track)
            end
            self.skeleton.AnimationState:SetAnimation(0,"1/HEAD2",false)
            local Complete = self.skeleton.AnimationState.Complete
            Complete = Complete + self.delegate
            self.skeleton.AnimationState.Complete = Complete 
            self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
            self:PlaySound("se_skin_1003505_chest")
        end
    
        if body_part == EnumDefine.BodyPartType.Buttocks then
            --点击腹部
            self.delegate = function(track)
                self:OnButtocksAnimationDone(track)
            end
            self.skeleton.AnimationState:SetAnimation(0,"1/HEAD1",false)
            local Complete = self.skeleton.AnimationState.Complete
            Complete = Complete + self.delegate
            self.skeleton.AnimationState.Complete = Complete 
            self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
            self:PlaySound("se_skin_1003505_wind")
        end
    
        if body_part == EnumDefine.BodyPartType.Head then
            --点击脸部
            self.delegate = function(track)
                self:OnQieHuan1AnimationDone(track)
            end
            self.skeleton.AnimationState:SetAnimation(0,"1/QIEHUAN1",false)
            local Complete = self.skeleton.AnimationState.Complete
            Complete = Complete + self.delegate
            self.skeleton.AnimationState.Complete = Complete 
            self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
            self:PlaySound("se_skin_1003505_mirrorappear")
        end
    else
        --镜子状态下，点击脸部
        if body_part == EnumDefine.BodyPartType.Mechanism then
            self:StopCountDownTimer()
            self.delegate = function(track)
                self:OnMechanismAnimationDone(track)
            end
            self.skeleton.AnimationState:ClearTrack(1)
            self.skeleton.AnimationState:SetAnimation(0,"jingzi/QIEHUAN2",false)
            local Complete = self.skeleton.AnimationState.Complete
            Complete = Complete + self.delegate
            self.skeleton.AnimationState.Complete = Complete 
            self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
            self:PlaySound("se_skin_1003505_mirrordisappear")
        end

        --镜子状态下，点击臀部
        if body_part == EnumDefine.BodyPartType.Mechanism2 then
            if self.is_pull then
                self:StopCountDownTimer()
                local Complete = self.skeleton.AnimationState.Complete
                Complete = Complete - self.delegate
                self.skeleton.AnimationState.Complete = Complete 
               
                if self.touch_count >= 3 then
                    self.delegate = function(track)
                        self:OnComplateAnimationDone(track)
                    end
                    self.skeleton.AnimationState:ClearTrack(1)
                    self.skeleton.AnimationState:SetAnimation(0,"jingzi/IDLE3-jieshu",false)
                    local Complete2 = self.skeleton.AnimationState.Complete
                    Complete2 = Complete2 + self.delegate
                    self.skeleton.AnimationState.Complete = Complete2
                    self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
                    self:PlaySound("se_skin_1003505_buttocks2")
                    
                else
                    self.touch_count = self.touch_count + 1
                    self.skeleton.AnimationState:SetAnimation(1,"jingzi/IDLE3-dianchu",false)
                    self:StopCountDownTimer()

                    self.count_timer = self.timerTable:Append(function ()
                      
                        self.delegate = function(track)
                            self:OnUpAnimationDone(track)
                        end
                        self.skeleton.AnimationState:ClearTrack(1)
                        self.skeleton.AnimationState:SetAnimation(0,"jingzi/IDLE3-1",false)
                        local Complete2 = self.skeleton.AnimationState.Complete
                        Complete2 = Complete2 + self.delegate
                        self.skeleton.AnimationState.Complete = Complete2 
                        self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
                        self.is_pull = false
                        self.touch_count = 0
                        self.is_cover = false
                    end,5,1)

                    self:PlaySound("se_skin_1003505_buttocks")
                end
            else
                if self.is_cover == false then
                    self:PlaySound("se_skin_1003505_la")
                    self.delegate = function(track)
                        self:OnMechanis2mAnimationDone(track)
                    end
                    self.skeleton.AnimationState:SetAnimation(0,"jingzi/IDLE1-2",false)
                    local Complete = self.skeleton.AnimationState.Complete
                    Complete = Complete + self.delegate
                    self.skeleton.AnimationState.Complete = Complete 
                    self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
                end
            end
        end

        --镜子条件下，点击idle2期间背部
        if body_part == EnumDefine.BodyPartType.Expand then
            if self.is_cover and self.is_pull == false then
                self:StopCountDownTimer()
                self.delegate = function(track)
                    self:OnPullAnimationDone(track)
                end
                self.skeleton.AnimationState:SetAnimation(0,"jingzi/IDLE2-3",false)
                local Complete = self.skeleton.AnimationState.Complete
                Complete = Complete + self.delegate
                self.skeleton.AnimationState.Complete = Complete 
                self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
                self:PlaySound("se_skin_1003505_pa")
            end
        end

    end
end


function M:OnChestAnimationDone(track)
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    self.skeleton.AnimationState:SetAnimation(0,"1/IDLE",true)
    self.delegate = nil
    self.spineInteractive:SetInterLevel(nil)
end

function M:OnButtocksAnimationDone(track)
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    self.skeleton.AnimationState:SetAnimation(0,"1/IDLE",true)
    self.delegate = nil
    self.spineInteractive:SetInterLevel(nil)
end

function M:OnQieHuan1AnimationDone(track)
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    self.skeleton.AnimationState:SetAnimation(0,"jingzi/IDLE1",true)
    self.delegate = nil
    self.in_mirror = true
    self.spineInteractive:SetInterLevel(nil)

    local elemsBinder = self.elemsBinder
    elemsBinder.chest.transform.localScale = Vector3.New(0,0,0)
    elemsBinder.head.transform.localScale = Vector3.New(0,0,0)
    elemsBinder.buttocks.transform.localScale = Vector3.New(0,0,0)

    elemsBinder.mechanism.transform.localScale = Vector3.New(1,1,1)
    elemsBinder.mechanism2.transform.localScale = Vector3.New(1,1,1)
    elemsBinder.expand.transform.localScale = Vector3.New(1,1,1)
end

function M:OnMechanismAnimationDone(track)
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    self.skeleton.AnimationState:SetAnimation(0,"1/IDLE",true)
    self.delegate = nil
    self.in_mirror = false
    self.is_cover = false
    self.is_pull = false
    self.touch_count = 0
    self.spineInteractive:SetInterLevel(nil)

    local elemsBinder = self.elemsBinder
    elemsBinder.chest.transform.localScale = Vector3.New(1,1,1)
    elemsBinder.head.transform.localScale = Vector3.New(1,1,1)
    elemsBinder.buttocks.transform.localScale = Vector3.New(1,1,1)

    elemsBinder.mechanism.transform.localScale = Vector3.New(0,0,0)
    elemsBinder.mechanism2.transform.localScale = Vector3.New(0,0,0)
    elemsBinder.expand.transform.localScale = Vector3.New(0,0,0)

end

function M:OnMechanis2mAnimationDone(track)
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    self.skeleton.AnimationState:SetAnimation(0,"jingzi/IDLE2",true)
    self.delegate = nil
    self.spineInteractive:SetInterLevel(nil)
    self:StopCountDownTimer()
    self.is_cover = true
    self.count_timer = self.timerTable:Append(function ()
        self.delegate = function(track)
            self:OnBackAnimationDone(track)
        end
        self.skeleton.AnimationState:SetAnimation(0,"jingzi/IDLE2-1",false)
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete 
        self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
        self.is_cover = false
        self.touch_count = 0
    end,5,1)
end


function M:OnBackAnimationDone(track)
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    self.skeleton.AnimationState:SetAnimation(0,"jingzi/IDLE1",true)
    self.delegate = nil
    self.spineInteractive:SetInterLevel(nil)
end

function M:OnPullAnimationDone(track)

    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    self.skeleton.AnimationState:SetAnimation(0,"jingzi/IDLE3",true)
    self.delegate = nil
    self.spineInteractive:SetInterLevel(nil)
    self.is_pull = true
    self:StopCountDownTimer()
    self.count_timer = self.timerTable:Append(function ()
        self.delegate = function(track)
            self:OnUpAnimationDone(track)
        end
        self.skeleton.AnimationState:SetAnimation(0,"jingzi/IDLE3-1",false)
        local Complete2 = self.skeleton.AnimationState.Complete
        Complete2 = Complete2 + self.delegate
        self.skeleton.AnimationState.Complete = Complete2 
        self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
        self.is_pull = false
        self.touch_count = 0
        self.is_cover = false 
    end,5,1)
end

function M:OnUpAnimationDone(track)
    
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    self.skeleton.AnimationState:SetAnimation(0,"jingzi/IDLE1",true)
    self.delegate = nil
    self.spineInteractive:SetInterLevel(nil)
end

function M:OnDianChuAnimationDone(track)
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    self.skeleton.AnimationState:SetAnimation(0,"jingzi/IDLE3",true)
    self.delegate = nil
    self.spineInteractive:SetInterLevel(nil)

   

end

function M:OnComplateAnimationDone(track)
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete 
    self.skeleton.AnimationState:SetAnimation(0,"1/IDLE",true)
    self.delegate = nil
    self.spineInteractive:SetInterLevel(nil)
    self.is_pull = false
    self.touch_count = 0
    self.is_cover = false
    self.in_mirror = false

    local elemsBinder = self.elemsBinder
    elemsBinder.chest.transform.localScale = Vector3.New(1,1,1)
    elemsBinder.head.transform.localScale = Vector3.New(1,1,1)
    elemsBinder.buttocks.transform.localScale = Vector3.New(1,1,1)

    elemsBinder.mechanism.transform.localScale = Vector3.New(0,0,0)
    elemsBinder.mechanism2.transform.localScale = Vector3.New(0,0,0)
    elemsBinder.expand.transform.localScale = Vector3.New(0,0,0)

end

function M:PlaySound(audio_name)
    local len = SoundManager.PlayWithRole(10035,1003505,0, audio_name, SoundType.RoleAct)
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
    self:RemoveEvent()
    self:OnUnInitEvent()
    self.spineInteractive:SetSkinGameState(false)
end


return M