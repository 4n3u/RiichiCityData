
local M          = class()
local TimerTable = require "Common/TimerTable"

InternalEvt.on_qiongxiansp_spine_trigger = "on_qiongxiansp_spine_trigger"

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
    if self.isNotAllowClick then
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
            self:AddCurDelegate()
            --self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
            self:PlaySound("se_skin_1006502_HEAD1")
            self.isNotAllowClick = true
        end

        if body_part == EnumDefine.BodyPartType.Head then
            --点击脸部
            self.delegate = function(track)
                self:OnChangeIdle1AnimationDone(track)
            end
            self.skeleton.AnimationState:SetAnimation(0,"HEAD2",false)
            self:AddCurDelegate()
            --self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
            self:PlaySound("se_skin_1006502_HEAD2")
            self.isNotAllowClick = true
        end

        if body_part == EnumDefine.BodyPartType.Buttocks then
            --点击屁股进入状态2
            self.delegate = function(track)
                self:OnChangeAnimationDone(track,"HEAD3/STATE1-IDLE","HEAD3/STATE1-RETURN")
            end
            self.skeleton.AnimationState:SetAnimation(0,"HEAD3/CHANGE",false)
            self:AddCurDelegate()
            --self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
            self:PlaySound("se_skin_1006502_HEAD3_1")
            self.in_game = true
            self.isNotAllowClick = true
        end
    else
        --游戏状态
        if body_part == EnumDefine.BodyPartType.Buttocks then
            if self.touch_count >= 3 then
                return
            end
            self:DeleteCurDelegate()
            if self.touch_count == 0 then
                self.skeleton.AnimationState:SetAnimation(0,"HEAD3/STATE1-HIT",false)
                self.delegate = function(track)
                    self:OnChangeAnimationDone(track,"HEAD3/STATE2-IDLE","HEAD3/STATE2-RETURN")
                end
                self:PlaySound("se_skin_1006502_HEAD3_2")
            elseif self.touch_count == 1 then
                self.skeleton.AnimationState:SetAnimation(0,"HEAD3/STATE2-HIT",false)
                self.delegate = function(track)
                    self:OnChangeAnimationDone(track,"HEAD3/STATE3-IDLE","HEAD3/STATE3-RETURN")
                end
                self:PlaySound("se_skin_1006502_HEAD3_2")
            elseif self.touch_count == 2 then
                --结束
                self.skeleton.AnimationState:SetAnimation(0,"HEAD3/STATE3-HIT",false)
                self.delegate = function(track)
                    self:OnChangeGameOverDone(track)
                end
                self:PlaySound("se_skin_1006502_HEAD3_3")
            end
            self.touch_count = self.touch_count + 1
            self:AddCurDelegate()
            self.isNotAllowClick = true
            --self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
        end
    end
end

function M:AddCurDelegate()
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete + self.delegate
    self.skeleton.AnimationState.Complete = Complete
end

function M:DeleteCurDelegate()
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
end

function M:OnChangeIdle1AnimationDone(track)
    self:DeleteCurDelegate()
    self.skeleton.AnimationState:SetAnimation(0,"IDLE",true)
    self.delegate = nil
    self.isNotAllowClick = false
    --self.spineInteractive:SetInterLevel(nil) --EnumDefine.InterLevel.Mechanism
end

function M:OnChangeAnimationDone(track,nextAnimatorName,returnAnimatorName)
    self:DeleteCurDelegate()
    self.skeleton.AnimationState:SetAnimation(0,nextAnimatorName,true)
    self.delegate = function(track)
        self:OnReturnAnimationDone(track,returnAnimatorName)
    end
    self:AddCurDelegate()
    --self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Mechanism)
    self.isNotAllowClick = false
end

function M:OnReturnAnimationDone(track,returnAnimatorName)
    self:DeleteCurDelegate()
    self.skeleton.AnimationState:SetAnimation(0,returnAnimatorName,false)
    self.delegate = function(track)
        self:OnChangeGameOverDone(track)
    end
    self:AddCurDelegate()
    self.isNotAllowClick = true
end

function M:OnChangeGameOverDone(track)
    self:DeleteCurDelegate()
    --先ClearTrack再SetToSetupPose然后Update，最后再来一次Update  确保刷新！！！  重要
    self.skeleton.AnimationState:ClearTrack(0)
    self.skeleton.Skeleton:SetToSetupPose()
    self.skeleton:Update(0)
    self.skeleton.AnimationState:SetAnimation(0,"IDLE",true)
    self.skeleton:Update(0)
    self.delegate = nil
    --self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Mechanism)
    self.isNotAllowClick = false
    self.in_game = false
    self.touch_count = 0
end

function M:CheckGameTouchDone()
    return self.touch_count >= 3
end


function M:PlaySound(audio_name)
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local lan_code = playerModel:GetRoleAudioLanCode(10065)
    local lan
    if lan_code == "chs" or lan_code == "cn" or lan_code == "zh-hk" or lan_code == "zh" then
        lan ="_cn"
    else
        lan ="_jp"
    end
    audio_name = audio_name .. lan
    local len = SoundManager.PlayWithRole(10065,1006502,0, audio_name, SoundType.RoleAct)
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
        self:DeleteCurDelegate()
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