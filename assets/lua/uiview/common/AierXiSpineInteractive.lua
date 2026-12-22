local M          = class()
local TimerTable = require "Common/TimerTable"
local WaitTime   = 5
function M:ctor(go,parent,ispreview)
    self.go               = go
    self.parent           = parent
    self.skeleton         = nil
    self.spineInteractive = nil
    self.isOnDrag         = false
    self.delegate         = nil
    self.cur_state        = 1
    self.cur_idle         = 1
    self.ispreview        = ispreview
    self.origin_pos       = nil
    self.origin_scale     = nil

    self.anim_pos         = Vector3.New(-6,-156,0)
    self.anim_scale       = Vector3.New(0.42,0.42,0.42)

    self.anim_done_pos    = Vector3.New(22,-137,0)
    self.anim_done_scale    = Vector3.New(0.32,0.32,0.32)

    self:OnInit()
    self:OnInitEvent()
end

function M:OnInit()
    local elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.elemsBinder = elemsBinder
    self.skeleton    = elemsBinder.skeleton
    self.timerTable  = TimerTable.new()
    self.cur_state = csharp.PlayerPrefs.GetInt(PrefsKey.aierxi_ur_skin_state, 1)
end


function M:OnInitEvent()
    local elemsBinder = self.elemsBinder
    Event.AddSelfListener(self,InternalEvt.on_aierxi_ur_game_state,self.OnGameState)
    
end


function M:SetSpineInteractive(ins)
    self.spineInteractive = ins
end


function M:SetAnimPos()
   
    self.go.transform.localPosition = self.anim_pos
    self.go.transform.localScale = self.anim_scale
end

function M:SetInitPos()
    self.go.transform.localPosition = self.origin_pos
    self.go.transform.localScale = self.origin_scale  
end

function M:SetDonePos()
    self.go.transform.localPosition = self.anim_done_pos
    self.go.transform.localScale = self.anim_done_scale 
end

function M:Trigger(body_part)

    if self.origin_pos == nil then
        self.origin_pos = self.go.transform.localPosition
        self.origin_scale = self.go.transform.localScale 
    end

    if self.cur_idle == 2 then
        self:SetAnimPos()
        self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
        self.delegate = function(track)
            self:OnIdleAimationComplate(track)
        end
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete 
        self.skeleton.AnimationState:SetAnimation(0, "HEAD1-3", false)  
        return
    end

    if body_part == EnumDefine.BodyPartType.Head then
        self:SetDonePos()
        self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
        self.delegate = function(track)
            self:OnHeadAimationComplate(track)
        end
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete 
        self.skeleton.AnimationState:SetAnimation(0, "RUCHANG", false)  
    end

    if body_part == EnumDefine.BodyPartType.Chest then
        self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
        self.delegate = function(track)
            self:OnChestAimationComplate(track)
        end
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete 
        self.skeleton.AnimationState:SetAnimation(0, "HEAD2", false) 
        self:PlaySound("se_skin_1003406_HEAD2") 
    end

    if body_part == EnumDefine.BodyPartType.Buttocks then
        self:SetDonePos()
        self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
        self.delegate = function(track)
            self:OnButtocksAimationComplate(track)
        end
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete 
        self.skeleton.AnimationState:SetAnimation(0, "HEAD1-1", false)  
        self:PlaySound("se_skin_1003406_HEAD1") 
    end

    if body_part == EnumDefine.BodyPartType.Mechanism then
      
        UIHelper.ShowView(UIViewDef.AierXiRhythmGameMain)
    end
end

function M:OnGameState(flag)
    self.spineInteractive:SetSkinGameState(flag)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnHeadAimationComplate(track)
    if track.TrackIndex ~= 0 then
        return
    end
    local elemsBinder = self.elemsBinder
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    self.cur_state = self.cur_state == 1 and 2 or 1
    local base_name = "fuzhuang/fuzhuang1"
    if self.cur_state == 2 then
        base_name = "fuzhuang/fuzhunag2"
    end
    self:SetSkin(base_name,"Normal")
    self.skeleton.AnimationState:SetAnimation(0, "IDLE", true)
    self.spineInteractive:SetInterLevel(nil)
    self:SetInitPos()
    if not self.ispreview then
        csharp.PlayerPrefs.SetInt(PrefsKey.aierxi_ur_skin_state, self.cur_state) 
    end
end

function M:OnChestAimationComplate(track)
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

function M:OnButtocksAimationComplate(track)
    if track.TrackIndex ~= 0 then
        return
    end
    local elemsBinder = self.elemsBinder
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    self.skeleton.AnimationState:SetAnimation(0, "HEAD1-2", true)
    self.spineInteractive:SetInterLevel(nil)
    self.cur_idle = 2

end

function M:OnIdleAimationComplate(track)
    if track.TrackIndex ~= 0 then
        return
    end
    local elemsBinder = self.elemsBinder
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    self:SetInitPos()
    self.skeleton.AnimationState:SetAnimation(0, "IDLE", true)
    self.spineInteractive:SetInterLevel(nil)
    self.cur_idle = 1
end

function M:SetSkin(baseName,skinName)
    
    local skinList = {}
    table.insert(skinList,baseName)
    table.insert(skinList,skinName)
    
    local skins = FunctionUtil.GetSpineSkins(self.skeleton.SkeletonData,skinList)
    local mult_skin = FunctionUtil.CreateMultSkins("mult_skin",skins)
    self.skeleton.Skeleton:SetSkin(mult_skin)
    self.skeleton.Skeleton:SetToSetupPose()
end

function M:StopCountTimer()
    if self.countTimer then
        self.countTimer:Stop()
        self.countTimer = nil
    end
end



function M:PlaySound(audio_name)
    local len = SoundManager.PlayWithRole(10034,1003406,0, audio_name, SoundType.RoleAct)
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
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.spineInteractive:SetSkinGameState(false)
end


return M