local M = class()
local TimerTable = require "Common/TimerTable"
local HOLD_TIME = 5
function M:ctor(go,parent)
    self.go               = go
    self.parent           = parent
    self.skeleton         = nil
    self.spineInteractive = nil
    self.is_open          = true
    self.delegate         = nil
    self.is_drag_active   = false
    self.lalianTrack      = nil
    self.readyTrack       = nil
    self.lalian_progress  = 0
    self.timerTable       = TimerTable.new()
    self.start_pos        = nil
    self.cur_play_time    = 0
    self.countDowmTimer   = nil
    self.time2            = 0
    self.time1            = 0
    self.lalian_as_id     = nil
    self.is_in_drag       = false
    self.cur_drag_pos     = nil
    self.check_cur_time   = 0
    self.as_play_time     = 0 
    self.check_pos        = nil
    self:OnInit()
    self:OnInitEvent()
end

function M:OnInit()
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.skeleton = self.elemsBinder.skeleton
    self.is_open = self:GetIsOpen()
    self.time2 = FunctionUtil.GetSpineAnimationDuration2(self.skeleton.AnimationState,"LALIAN2")
    self.time1 = FunctionUtil.GetSpineAnimationDuration2(self.skeleton.AnimationState,"LALIAN1")
    if not self.is_open then
        self.lalianTrack = self.skeleton.AnimationState:SetAnimation(1,"LALIAN2",false)
        self.lalianTrack.TrackTime = self.time2
        self.lalianTrack.TimeScale = 0
    end

    UpdateBeat:Add(self.OnUpdate, self)
end

function M:OnInitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfOnDrag(self, elemsBinder.dragNode, self.OnDrag,self.OnBeginDrag,self.OnEndDrag)
end


function M:SetSpineInteractive(ins)
    self.spineInteractive = ins
end

function M:OnBeginDrag(eventData)
    if not self.is_drag_active then
        return
    end

    if self.lalianTrack == nil then
        self.lalianTrack = self.skeleton.AnimationState:SetAnimation(1,"LALIAN2",false)
        self.lalianTrack.TrackTime = 0
        self.lalianTrack.TimeScale = 0
    end
    local b, pos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.elemsBinder.dragNodeRtf,  eventData.position)
    self.start_pos = pos
    self:StopTimer()
end

function M:OnUpdate()

    if not self.is_drag_active then
        return
    end
    if not self.is_in_drag then
        return
    end
    if self.check_pos == nil then
        self.check_pos = self.start_pos
    end

    self.as_play_time = self.as_play_time + Time.deltaTime
    if self.as_play_time >= 0.2 then
        local offset = Vector2.Distance(self.check_pos,self.cur_drag_pos)
        if offset <= 2 then
            if self.lalian_as_id then
                SoundManager.StopAudioById(self.lalian_as_id)
                self.lalian_as_id = nil
            end
        end
        self.check_pos = self.cur_drag_pos
        self.as_play_time = 0
    end
end


function M:OnDrag(eventData)
    if not self.is_drag_active then
        return
    end

    self.is_in_drag = true
    self:StopTimer()
    local b, pos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.elemsBinder.dragNodeRtf,  eventData.position)
    local cur_pos = pos
    local dis = Vector2.Distance(cur_pos,self.start_pos)
    local prcent = math.min(1.4,dis / 270)
    self.cur_drag_pos = cur_pos
    if self.lalian_as_id == nil then
        local _,_,id = SoundManager.PlayWithRole(10016,1001604,0, "se_skin_1001604_lalian_keep", SoundType.Voice)
        self.lalian_as_id = id
    end
    self.cur_drag_dis = dis
    if cur_pos.y > self.start_pos.y then
        --上滑動
        if self.lalianTrack then
            self.cur_play_time = prcent
            self.lalianTrack.TimeScale = 0
            self.lalianTrack.TrackTime = self.cur_play_time 
        end
    else
        if self.lalianTrack then
            self.cur_play_time = math.max(0,self.cur_play_time - prcent )
            self.lalianTrack.TimeScale = 0
            self.lalianTrack.TrackTime = self.cur_play_time
        end
    end
end

function M:OnEndDrag()
    self.is_in_drag = false
    if not self.is_drag_active then
        return
    end
    if self.lalianTrack then
        if self.cur_play_time >= 1.4 then
            --完全拉起來了
            self.is_open = false
            self.spineInteractive:SetSkinGameState(false)
            self.elemsBinder.dragNode:SetActive(false)
            self.is_drag_active = false
            self:SetIsOpen(0)
            if self.lalian_as_id then
                SoundManager.StopAudioById(self.lalian_as_id)
                self.lalian_as_id = nil
            end
        elseif self.cur_play_time >= 0.66 then
            if self.is_drag_active then
                self.lalianTrack.TimeScale = 1
                self.elemsBinder.dragNode:SetActive(false)
                self.is_drag_active = false
                self:StopTimer()
                local _,_,id = SoundManager.PlayWithRole(10016,1001604,0, "se_skin_1001604_lalian_reset", SoundType.Voice)
                self.lalian_as_id = id
                self.countDowmTimer = self.timerTable:Append(function ()
                    self.is_open = false
                    self.spineInteractive:SetSkinGameState(false)
                    self:SetIsOpen(0)
                    if self.lalian_as_id then
                        SoundManager.StopAudioById(self.lalian_as_id)
                        self.lalian_as_id = nil
                    end
                end,math.max(0,self.time2 - self.cur_play_time),1)
            end
        else
            if self.is_drag_active then
                self.lalianTrack.TimeScale = -1
                self.elemsBinder.dragNode:SetActive(false)
                self.is_drag_active = false
                self:StopTimer()
                local _,_,id = SoundManager.PlayWithRole(10016,1001604,0, "se_skin_1001604_lalian_reset", SoundType.Voice)
                self.lalian_as_id = id
                self.countDowmTimer = self.timerTable:Append(function ()
                    self.readyTrack = self.skeleton.AnimationState:SetAnimation(1,"LALIAN1",false)
                    self.readyTrack.TrackTime = self.time1
                    self.readyTrack.TimeScale = -1
                    self.timerTable:Append(function ()
                        self.spineInteractive:SetSkinGameState(false)
                        if self.lalian_as_id then
                            SoundManager.StopAudioById(self.lalian_as_id)
                            self.lalian_as_id = nil
                        end
                    end,self.time1,1)
                end,self.cur_play_time,1)
            end
        end
    end
end

function M:ReadyReset()    
    if self.is_drag_active then
        self:StopTimer()
        self.countDowmTimer = self.timerTable:Append(function ()
            self.elemsBinder.dragNode:SetActive(false)
            self.readyTrack = self.skeleton.AnimationState:SetAnimation(1,"LALIAN1",false)
            local _,_,id = SoundManager.PlayWithRole(10016,1001604,0, "se_skin_1001604_lalian_reset", SoundType.Voice)
            self.lalian_as_id = id
            self.readyTrack.TrackTime = self.time1
            self.readyTrack.TimeScale = -1
            self.is_drag_active = false
            self.timerTable:Append(function ()
                self.spineInteractive:SetSkinGameState(false)
                if self.lalian_as_id then
                    SoundManager.StopAudioById(self.lalian_as_id)
                    self.lalian_as_id = nil
                end
            end,self.time1,1)
        end,HOLD_TIME,1)
    end
end

function M:StopTimer()
    if self.countDowmTimer then
        self.countDowmTimer:Stop()
        self.countDowmTimer = nil
    end
end

function M:Trigger(body_part)
    local elemsBinder = self.elemsBinder
    if body_part == EnumDefine.BodyPartType.Head then
        local anim_name = ""
        if self.is_open then
            anim_name = "GUAN/HEAD2"
        else
            anim_name = "KAI/HEAD2"
        end
        self.skeleton.AnimationState:ClearTrack(1)
        self.skeleton.AnimationState:SetAnimation(0,anim_name,false)
        self.delegate = function (trarck)
            self:OnAnimationComplete()
        end
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete
        SoundManager.PlayWithRole(10016,1001604,0, "se_skin_1001604_click_head", SoundType.Voice)
    end

    if body_part == EnumDefine.BodyPartType.Buttocks then
        local anim_name = ""
        if self.is_open then
            anim_name = "GUAN/HEAD1"
        else
           anim_name = "KAI/HEAD1"
        end
        self.skeleton.AnimationState:ClearTrack(1)
        self.skeleton.AnimationState:SetAnimation(0,anim_name,false)
        self.delegate = function (trarck)
            self:OnAnimationComplete()
        end
        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.delegate
        self.skeleton.AnimationState.Complete = Complete
        SoundManager.PlayWithRole(10016,1001604,0, "se_skin_1001604_click_foot", SoundType.Voice)
    end

    if body_part == EnumDefine.BodyPartType.Chest then
        if not self.is_open then
            self.skeleton.AnimationState:SetAnimation(0,"HEAD3",false)
            self.timerTable:Append(function ()
                self.skeleton.AnimationState:ClearTrack(1)
            end,0.2,1)
          
            local Complete = self.skeleton.AnimationState.Complete
            self.delegate = function()
                self:OnAnimationComplete(true)
            end
            Complete = Complete + self.delegate
            self.skeleton.AnimationState.Complete = Complete
            self:SetIsOpen(1)
            SoundManager.PlayWithRole(10016,1001604,0, "se_skin_1001604_click_beast", SoundType.Voice)
        else
            self.readyTrack = self.skeleton.AnimationState:SetAnimation(1,"LALIAN1",false)

            local _,_,id = SoundManager.PlayWithRole(10016,1001604,0, "se_skin_1001604_lalian_keep", SoundType.Voice)
            self.lalian_as_id = id

            self.readyTrack.TimeScale = 1
            self.readyTrack.TrackTime = 0

            local Complete = self.skeleton.AnimationState.Complete
            self.delegate = function()
                self:OnLaLianReadyComplete()
            end
            Complete = Complete + self.delegate
            self.skeleton.AnimationState.Complete = Complete
        end
    end
end

function M:OnLaLianReadyComplete()
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    local elemsBinder = self.elemsBinder
    self.lalianTrack = nil
    --開啟滑動操作
    self.is_drag_active = true
    elemsBinder.dragNode:SetActive(true)
    
    if self.lalian_as_id then
        SoundManager.StopAudioById(self.lalian_as_id)
        self.lalian_as_id = nil
    end
    self:ReadyReset()
end

function M:OnAnimationComplete(reset)
    self.skeleton.AnimationState:SetAnimation(0,"IDLE",true)
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
    self.spineInteractive:SetSkinGameState(false)
    if reset then
        self.is_open = true
    end

    if self.is_open == false then
        local track = self.skeleton.AnimationState:SetAnimation(1,"LALIAN2",false)
        track.TrackTime = self.time2
        track.TimeScale = 0
    end
end

function M:GetIsOpen()
    local state = csharp.PlayerPrefs.GetInt("jgl_sp_lalian",1)
    return state == 1
end

function M:SetIsOpen(val)
    csharp.PlayerPrefs.SetInt("jgl_sp_lalian",val)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:Destroy()
    self:OnUnInitEvent()
    self.spineInteractive:SetSkinGameState(false)

    self:StopTimer()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    UpdateBeat:Remove(self.OnUpdate, self)
end

return M