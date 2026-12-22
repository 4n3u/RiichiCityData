local M          = class()
local TimerTable = require "Common/TimerTable"
local WaitTime   = 5

local GameStatus = {

    None = 0,
    Win = 1,
    Lost = 2,
    Game = 3,
}

local Fill_Step = 0.34
-- Both SHU3 variants hide the body at 17.7s. The bop mask stays opaque
-- until 17.8667s and finishes fading before Complete at 18.4s.
local Stage2HandoffTime = 17.7
local Stage2TransitionTime = 17.0333 -- SHU3's bop white-screen fade-in starts here.

InternalEvt.on_cxl_ur_game_page_ctrl   = "on_cxl_ur_game_page_ctrl"
InternalEvt.on_cxl_ur_game_point_ctrl  = "on_cxl_ur_game_point_ctrl"
InternalEvt.on_cxl_ur_game_win_ctrl    = "on_cxl_ur_game_win_ctrl"
InternalEvt.on_cxl_ur_game_qte_trigger = "on_cxl_ur_game_qte_trigger"
InternalEvt.on_cxl_ur_game_turn_ctrl   = "on_cxl_ur_game_turn_ctrl"
InternalEvt.on_cxl_ur_game_hp_unpdate  = "on_cxl_ur_game_hp_unpdate"
InternalEvt.on_cxl_ur_game_fill_update = "on_cxl_ur_game_fill_update"
InternalEvt.on_cxl_ur_game_exit        = "on_cxl_ur_game_exit"

local cache_vec3 = Vector3.New(0, 0, 0)

function M:ctor(go,parent,uiResLoaderCmptCache)
    self.go                   = go
    self.parent               = parent
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.skeleton             = nil
    self.skeleton2            = nil
    self.spineInteractive     = nil
    self.isOnDrag             = false
    self.uiCamera             = nil
    self.animationPlayback    = nil
    self.transition           = nil
    self.is_destroyed         = false
    self.elemsBinder          = nil
    self.is_turn_player       = false
    self.player_point         = 0
    self.other_point          = 0
    self.timerTable           = TimerTable.new()
    self.win_count            = 0
    self.lost_count           = 0
    self.same_count           = 0
    self.player_hp            = 3
    self.other_hp             = 3
    self.last_game_status     = GameStatus.None
    self.game_stage           = 1
    self.is_init_win          = false
    self.last_trigger_part_id = 0
    self.isOnWeiBaDrag        = false
    self.isOnXiongDrag        = false
    self.isOnFootDrag         = false
    self.is_in_game           = false
    self.is_wake              = false
    self.fill_awake_pg        = 0
    self.is_tuo_yi            = false
    self.wait_click           = false
    self.cache_tb             = nil
    self.weiba_origin_pos     = nil
    self.foot_origin_pos      = nil
    self.xiong_orgin_pos      = nil
    self.can_throw            = true

    self.font_go              = nil
    self.back_go              = nil
    --原始的坐标
    self.origin_lp            = nil
    self.origin_sc            = nil  
    --调整的坐标
    self.change_lp            = nil
    self.change_sc            = nil
    self.animator             = nil
    self:OnInit()
    self:OnInitEvent()
end

-- Complete must belong to this exact playback. Mixing-out animations on the
-- same track can still complete, and TrackEntry objects are pooled by Spine.
function M:ClearAnimationPlayback(stopSound)
    local playback = self.animationPlayback
    if not playback then
        return
    end
    self.animationPlayback = nil
    if playback.stage2Handoff then
        self:ClearStage2Handoff(playback.stage2Handoff, stopSound)
    end
    local entry = playback.entry
    for eventName, handler in pairs(playback.listeners) do
        local evt = entry[eventName]
        entry[eventName] = evt - handler
    end
    playback.entry = nil
    if stopSound and playback.audioId and playback.audioId >= 0 then
        SoundManager.StopAudioById(playback.audioId)
    end
end

function M:PlaySpineAnimation(skeleton, trackIndex, animName, onComplete, audioName)
    if self.is_destroyed then
        return
    end
    self:ClearAnimationPlayback(true)
    if skeleton == self.skeleton2 then
        self:ClearDragTrack()
    end
    self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
    local entry = skeleton.AnimationState:SetAnimation(trackIndex, animName, false)
    local playback = {entry = entry, listeners = {}}
    self.animationPlayback = playback
    playback.listeners.Complete = function(track)
        if self.animationPlayback ~= playback or track ~= playback.entry or self.is_destroyed then
            return
        end
        self:ClearAnimationPlayback(false)
        onComplete(self, track)
    end
    local onCancel = function()
        if self.animationPlayback ~= playback then
            return
        end
        self:ClearAnimationPlayback(true)
        self.spineInteractive:SetInterLevel(nil)
    end
    playback.listeners.Interrupt = onCancel
    playback.listeners.End = onCancel
    playback.listeners.Dispose = onCancel
    for eventName, handler in pairs(playback.listeners) do
        local evt = entry[eventName]
        entry[eventName] = evt + handler
    end
    if audioName then
        local _, _, audioId = self:PlaySound(audioName)
        playback.audioId = audioId
    end
    return entry
end

function M:ClearStage2Handoff(handoff, interrupted)
    self.skeleton.UpdateLocal = self.skeleton.UpdateLocal - handoff.onUpdate
    if handoff.switched then
        self.elemsBinder.go:SetActive(false)
        self.elemsBinder.go.transform:SetSiblingIndex(handoff.siblingIndex)
    end
    if handoff.attachmentProperty then
        handoff.attachmentProperty:Destroy()
        handoff.attachmentProperty = nil
    end
    handoff.hiddenSlots = nil
    if interrupted then
        if handoff.transition and self.transition == handoff.transition then
            self:CancelTransition()
        end
    else
        -- Also cover a frame that jumps straight to Spine Complete.
        self:StartStage2Transition(handoff)
    end
end

function M:StartStage2Transition(handoff)
    if handoff.transition or self.transition or self.is_destroyed then
        return
    end
    -- StartTransition clears the active Spine playback. This overlay instead
    -- shares its lifetime with SHU3 and keeps both animations running.
    local transition = {
        animName = "ZhuanChang_2", waitForAnimation = true,
        resetAnimatorOnCancel = true, isStage2Handoff = true,
        onFinished = function()
            if not self.is_destroyed and self.is_in_game and self.game_stage == 2 then
                Event.Brocast(InternalEvt.on_cxl_ur_game_page_ctrl,2,true)
            end
        end,
    }
    handoff.transition = transition
    self.transition = transition
    self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
    self.animator:Play(transition.animName, 0, 0)
    self.animator:Update(0)
    GameModules.AddUIUpdate(self, self.OnTransitionUpdate)
    local _, _, audioId = self:PlaySound("se_skin_1005005_Transition_FX2")
    transition.audioId = audioId
end

function M:StartStage2Handoff(playback)
    local handoff = {}
    playback.stage2Handoff = handoff
    handoff.onUpdate = function()
        if self.animationPlayback ~= playback or self.is_destroyed then
            return
        end
        if playback.entry.TrackTime >= Stage2TransitionTime then
            self:StartStage2Transition(handoff)
        end
        if playback.entry.TrackTime < Stage2HandoffTime then
            return
        end
        if not handoff.switched then
            require 'tolua.reflection'
            tolua.loadassembly("spine-unity")
            local skeleton = self.skeleton.Skeleton
            local slots = skeleton.Slots
            local itemsField = tolua.getfield(slots:GetType(), "Items")
            local countField = tolua.getfield(slots:GetType(), "Count")
            local items, count = itemsField:Get(slots), countField:Get(slots)
            itemsField:Destroy()
            countField:Destroy()
            local attachmentProperty = tolua.getproperty(typeof("Spine.Slot"), "Attachment")
            handoff.attachmentProperty = attachmentProperty
            handoff.hiddenSlots = {}
            local mask = skeleton:FindSlot("bop")
            -- No non-mask attachment is enabled after this point in SHU3.
            -- Capture the remaining expression slots once, then suppress them
            -- after Apply without touching the mask's color, deform or bones.
            for i = 0, count - 1 do
                local slot = items[i]
                if slot ~= mask and attachmentProperty:Get(slot, nil) then
                    table.insert(handoff.hiddenSlots, slot)
                end
            end
            local oldTransform = self.elemsBinder.go.transform
            local newTransform = self.elemsBinder.go2.transform
            handoff.siblingIndex = oldTransform:GetSiblingIndex()
            self:SwitchToStage2(handoff)
            -- UI events raised by the swap may synchronously close the game.
            if self.animationPlayback ~= playback or self.is_destroyed then
                return
            end
            if handoff.siblingIndex < newTransform:GetSiblingIndex() then
                oldTransform:SetSiblingIndex(newTransform:GetSiblingIndex())
            end
        end
        for _, slot in ipairs(handoff.hiddenSlots) do
            handoff.attachmentProperty:Set(slot, nil, nil)
        end
    end
    self.skeleton.UpdateLocal = self.skeleton.UpdateLocal + handoff.onUpdate
end

function M:SwitchToStage2(handoff)
    local elemsBinder = self.elemsBinder
    elemsBinder.go2:SetActive(true)
    self.skeleton2:Initialize(false)
    self:ClearOverlayTracks()
    self:ResetState2()
    -- Re-entry can leave an old pose on state2. Prepare its first frame and
    -- mesh synchronously while state1 still covers the screen with its mask.
    self.skeleton2.AnimationState:ClearTracks()
    self.skeleton2.Skeleton:SetToSetupPose()
    local idle = self.skeleton2.AnimationState:SetAnimation(0, "IDLE1", true)
    idle.MixDuration = 0
    self.skeleton2:Update(0)
    self.skeleton2:UpdateMesh()
    self:EnterState2()
    self:SetDragCtrlActive(true)
    self.game_stage = 2
    if handoff then
        handoff.switched = true
    end
    self.is_wake = false
    self:SetCacheStage(self.game_stage)
    if self.font_go then
        self.font_go:SetActive(false)
    end
    if self.back_go then
        self.back_go:SetActive(false)
    end
    if self.parent and self.parent.uiElemsBinder.bg then
        local res_name = "homepage_1005005_2"
        self.parent.uiElemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadSingleSprite(EnumDefine.AtlasName.HallBg,res_name ,true,self.parent.uiElemsBinder.bg)
        self.parent.uiElemsBinder.bg:SetNativeSize()
    end
    self.is_turn_player = false
end

function M:ClearOverlayTracks()
    -- State2 is initially inactive in the prefab, so its AnimationState can be
    -- nil until the first activation. There are no tracks to clear in that case.
    local state = self.skeleton2 and self.skeleton2.AnimationState
    if state then
        state:SetEmptyAnimation(1, 0)
    end
    self:ClearDragTrack()
end

function M:ClearDragTrack()
    local state = self.skeleton2 and self.skeleton2.AnimationState
    if state then
        state:SetEmptyAnimation(2, 0)
    end
    self.isOnWeiBaDrag = false
    self.isOnXiongDrag = false
    self.isOnFootDrag = false
    self:ReSetDragCtrlPos()
end

function M:CancelTransition()
    local transition = self.transition
    self.transition = nil
    if transition then
        if transition.timer then
            transition.timer:Stop()
            transition.timer = nil
        end
        if transition.waitForAnimation then
            GameModules.RemoveUIUpdate(self, self.OnTransitionUpdate)
        end
        if transition.audioId and transition.audioId >= 0 then
            SoundManager.StopAudioById(transition.audioId)
        end
        if transition.resetAnimatorOnCancel then
            self.animator:Play("Daiji", 0, 0)
            self.animator:Update(0)
        end
    end
end

function M:TryFinishTransition(transition)
    if self.transition ~= transition or not transition.switched or not transition.animationFinished then
        return
    end
    self.transition = nil
    GameModules.RemoveUIUpdate(self, self.OnTransitionUpdate)
    if transition.onFinished then
        transition.onFinished()
    end
    if not self.animationPlayback and not self.transition and not self.is_destroyed then
        self.spineInteractive:SetInterLevel(nil)
    end
end

function M:OnTransitionUpdate()
    local transition = self.transition
    if not transition or not transition.waitForAnimation or self.is_destroyed then
        return
    end
    local state = self.animator:GetCurrentAnimatorStateInfo(0)
    if state:IsName(transition.animName) and state.normalizedTime >= 1 and not self.animator:IsInTransition(0) then
        transition.animationFinished = true
        self:TryFinishTransition(transition)
    end
end

-- delay is the visual swap point; these transitions can keep input locked
-- until both the swap and the complete Animator playback have finished.
-- onFinished closes the game after playback, independently of the swap point.
-- audioName is optional for transitions that only play the visual effect.
function M:StartTransition(animName, audioName, delay, onComplete, waitForAnimation, onFinished)
    if self.transition or self.is_destroyed then
        return
    end
    self:ClearAnimationPlayback(true)
    self:ClearOverlayTracks()
    local transition = {animName = animName, waitForAnimation = waitForAnimation, onFinished = onFinished}
    self.transition = transition
    self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
    self.animator:Play(animName, 0, 0)
    if waitForAnimation then
        -- Evaluate the restart before observing progress from the previous play.
        self.animator:Update(0)
        GameModules.AddUIUpdate(self, self.OnTransitionUpdate)
    end
    if audioName then
        local _, _, audioId = self:PlaySound(audioName)
        transition.audioId = audioId
    end
    transition.timer = self.timerTable:Append(function()
        if self.transition ~= transition or self.is_destroyed then
            return
        end
        transition.timer = nil
        if waitForAnimation then
            onComplete()
            transition.switched = true
            self:TryFinishTransition(transition)
        else
            self.transition = nil
            onComplete()
            if not self.animationPlayback and not self.transition and not self.is_destroyed then
                self.spineInteractive:SetInterLevel(nil)
            end
        end
    end, delay, 1)
end

function M:OnInit()
    self.uiCamera = GameModules.UIMgr:GetCamera()
    local elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.elemsBinder = elemsBinder
    self.skeleton = elemsBinder.skeleton
    self.skeleton2 = elemsBinder.skeleton2 
    self.animator = elemsBinder.animator
    -- --需要融合一个有骰子出现的动画进来
    self.weiba_origin_pos     = elemsBinder.weiBaBox.localPosition
    self.foot_origin_pos      = elemsBinder.footBox.localPosition
    self.xiong_orgin_pos      = elemsBinder.xiongBox.localPosition

    self.origin_lp = self.go.transform.localPosition
    self.origin_sc = self.go.transform.localScale
    local cache = self:GetCacheStage()
    if cache.stage == 2 then
        --这里处理状态
        elemsBinder.go:SetActive(false)
        elemsBinder.go2:SetActive(true)
        self.game_stage = 2
        elemsBinder.touzi:SetActive(true)
        elemsBinder.touzi2:SetActive(false)
        if cache.win == 1 then
            self.skeleton2.AnimationState:SetAnimation(0,"IDLE-WIN",true)
            self.is_wake = true
        else
            if cache.level == 1 then
                self.skeleton2.AnimationState:SetAnimation(0,"IDLE2",true)
            elseif cache.level == 2 then
                self.skeleton2.AnimationState:SetAnimation(0,"IDLE3",true)
            else
                self.skeleton2.AnimationState:SetAnimation(0,"IDLE1",true)
            end
        
        end
    else
        elemsBinder.go:SetActive(true)
        elemsBinder.go2:SetActive(false)
        elemsBinder.touzi:SetActive(false)
        elemsBinder.touzi2:SetActive(true)
        self.is_tuo_yi = cache.tuoyi == 1
        self.game_stage = 1
        self.is_wake = true
        local anim_name = self:GetAnimName("IDLE1-1")
        self.skeleton.AnimationState:SetAnimation(0,anim_name,true)
    end
    self.animator:Play("Daiji")
end

function M:ResetState1()
    self.is_turn_player       = false
    self.player_point         = 0
    self.other_point          = 0
    self.win_count            = 0
    self.lost_count           = 0
    self.same_count           = 0
    self.player_hp            = 3
    self.other_hp             = 3
    self.last_game_status     = GameStatus.None
    self.game_stage           = 1
    self.is_init_win          = false
    self.wait_click           = false
end

function M:ResetState2()
    self.is_wake = false
    self.last_trigger_part_id = 0
    self.isOnWeiBaDrag = false
    self.isOnXiongDrag = false
    self.isOnFootDrag = false
    self.fill_awake_pg  = 0
end

function M:OnInitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfOnDrag(self, elemsBinder.weiBaBox.gameObject, self.OnWeiBaDrag,self.OnBeginDragWeiBa,self.OnEndDragWeiBa)
    UITools.AddSelfOnDrag(self, elemsBinder.xiongBox.gameObject, self.OnXiongDrag,self.OnBeginDragXiong,self.OnEndDragXiong)
    UITools.AddSelfOnDrag(self, elemsBinder.footBox.gameObject, self.OnFootDrag,self.OnBeginDragFoot,self.OnEndDragFoot)
    UITools.AddSelfClickHandle(self, elemsBinder.weiBaBox.gameObject, self.OnClickWeiBa)
    UITools.AddSelfClickHandle(self, elemsBinder.xiongBox.gameObject, self.OnClickXiong)
    UITools.AddSelfClickHandle(self, elemsBinder.footBox.gameObject, self.OnClickFoot)
    for index = 2, 4 do
        local button = elemsBinder["btnBox" .. index]
        if button then
            local bodyPart = EnumDefine.BodyPartType["Expand" .. index]
            UITools.AddSelfClickHandle(self, button, self.OnClickExpandButton, bodyPart)
            UITools.AddSelfOnDrag(self, button, nil, self.OnBeginDragExpandButton, nil, bodyPart)
        end
        -- These colliders will be removed from the prefab. Only the UI boxes
        -- should receive the interaction while both sets of nodes still exist.
        local legacy = elemsBinder["expand" .. index]
        if legacy then
            legacy.gameObject:SetActive(false)
        end
    end
    self:SetExpandButtonsActive(self.game_stage == 2 and self.is_in_game)
end

function M:SetExpandButtonsActive(active)
    for index = 2, 4 do
        local button = self.elemsBinder["btnBox" .. index]
        if not FunctionUtil.IsNil(button) then
            local graphic = button:GetComponent(typeof(UnityEngine.UI.Graphic))
            if graphic then
                graphic.raycastTarget = active
            end
            button:SetActive(active)
        end
    end
end

function M:OnClickExpandButton(_, bodyPart)
    if self.is_destroyed or self.game_stage ~= 2 or not self.is_in_game then
        return
    end
    if self.spineInteractive:DisableInterAccordingLevel() then
        return
    end
    self:Trigger(bodyPart)
end

function M:OnBeginDragExpandButton(eventData, bodyPart)
    -- Button and drag handlers share one GameObject. Suppress the release
    -- click even when the animation finishes before the pointer is released.
    eventData.eligibleForClick = false
    self:OnClickExpandButton(nil, bodyPart)
end

function M:OnInitWinEvent()
    Event.AddSelfListener(self, InternalEvt.on_cxl_ur_game_exit, self.OnCxlURGameExit)
    Event.AddSelfListener(self, InternalEvt.on_cxl_ur_game_point_ctrl, self.OnCxlURGamePointCtrl)
end

function M:RemveWinEvent()
    Event.RemoveSelfListener(self)
end

function M:Trigger(body_part,part_config)
    if self.is_destroyed or self.transition or self.animationPlayback then
        return
    end
    local elemsBinder  = self.elemsBinder
    if self.game_stage == 2 then
        if self:TryFinishStage2() then
            return
        end
        if body_part == EnumDefine.BodyPartType.Ext1 then
            --这里可以重进游戏
             --段位战禁止
             if UIHelper.IsViewShow(UIViewDef.Matching) then
                return
             end
            if not self.is_in_game then
                self:StartTransition("ZhuanChang_2", "se_skin_1005005_Transition_FX2", 0.95, function()
                    self:IniGameWin()
                    Event.Brocast(InternalEvt.on_cxl_ur_game_page_ctrl,2,true)
                    --重置Spine的状态
                    self.skeleton2.AnimationState:SetEmptyAnimation(1,0)
                    self.skeleton2.AnimationState:SetAnimation(0,"IDLE1",true)
                    self.is_in_game = true
                    self.is_wake = false
                    --重置变量
                    self:ResetState2()
                    self:SetExpandButtonsActive(true)
                    self:SetDragCtrlActive(true)
                    self:SetCacheStage(nil,nil,0,0)
                end, true)
                return
            end
        end

        if body_part == EnumDefine.BodyPartType.Ext2 then
               --段位战禁止
            if UIHelper.IsViewShow(UIViewDef.Matching) then
                return
            end

            if self.is_in_game then
                return
            end
            
            --回到状态1
            self:StartTransition("ZhuanChang_1", "se_skin_1005005_Transition_FX1", 0.45, function()
                local elemsBinder = self.elemsBinder
                elemsBinder.go:SetActive(true)
                elemsBinder.go2:SetActive(false)
                self:ResetState2()
                self:ResetState1()
                self.game_stage = 1
                if self.font_go then
                    self.font_go:SetActive(true)
                end
                if self.back_go then
                    self.back_go:SetActive(true)
                end
                self.is_wake = true
                self.is_tuo_yi = false
                self:EnterState1()
                self:SetCacheStage(self.game_stage,0,0,0)
                if self.parent and self.parent.uiElemsBinder.bg then
                    local res_name = "homepage_1005005"
                    self.parent.uiElemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadSingleSprite(EnumDefine.AtlasName.HallBg,res_name ,true,self.parent.uiElemsBinder.bg)
                    self.parent.uiElemsBinder.bg:SetNativeSize()
                end
                local anim_name = self:GetAnimName("IDLE1-1")
                self.skeleton.AnimationState:SetAnimation(0,anim_name,true)
                elemsBinder.touzi2:SetActive(true)
            end, true)
            return
        end
        
        if not self.is_in_game then 
            if body_part == EnumDefine.BodyPartType.Other then
                self.spineInteractive:PlayByBodyPart(body_part,part_config)
            end
            return
        end

        if self.is_in_game and self.last_trigger_part_id < 3 then
            if body_part == EnumDefine.BodyPartType.Other then
                return
            end

            if body_part == EnumDefine.BodyPartType.Ext1 then
                return
            end
        end

        if self.fill_awake_pg >= 1 then
            --进度条满了
            return
        end

        if body_part == EnumDefine.BodyPartType.Other then
            return
        end

        if body_part == EnumDefine.BodyPartType.Head then
            self:PlaySpineAnimation(self.skeleton2, 1, "DIANJITOU-RH", self.OnHeadAnimationComplete, "se_skin_1005005_dianjitou_rh")
            self:FillAwakeProgress()
            return
        end

        if self.last_trigger_part_id == 0  then
            if body_part ~= EnumDefine.BodyPartType.Expand2 then
                self:FillAwakeProgress()
                self:CheckResult()
            else
                self:PlayJieAnimation()
            end
        end

        if self.last_trigger_part_id == 1 then
            if body_part ~= EnumDefine.BodyPartType.Expand4 then
                self:FillAwakeProgress()
                self:CheckResult()
            else
                self:PlayJieAnimation()
            end
        end

        if self.last_trigger_part_id == 2 then
            if body_part ~= EnumDefine.BodyPartType.Expand3 then
                self:FillAwakeProgress()
                self:CheckResult()
            else
                self:PlayJieAnimation()
            end
        end
    else

        if not self.is_in_game then
            if body_part == EnumDefine.BodyPartType.Other then
                self.spineInteractive:PlayByBodyPart(body_part,part_config)
                return
            end
        end

        if self.wait_click then
            if body_part == EnumDefine.BodyPartType.Mechanism2 then
                self:PlayYingEndAnimation()
            end
            return
        end

        if body_part == EnumDefine.BodyPartType.Mechanism then

            if UIHelper.IsViewShow(UIViewDef.Matching) then
                return
            end

            if not self.is_init_win then
                -- 每次重新开局重置局内数据，避免上局的零生命和三次失败继续累加。
                self:ResetState1()
                self:IniGameWin()
                self:EnterState1()
                self.is_in_game = true
                self.is_turn_player = false
                --触发小游戏
                Event.Brocast(InternalEvt.on_cxl_ur_game_page_ctrl,1,true)
            end

            --轮到角色的回合
            if not self.is_turn_player then
                self:OtherRollAnimation() 
            end
        end

        if body_part == EnumDefine.BodyPartType.Chest then
            --点击胸部
            if self.is_in_game then
                return
            end

            if self.is_tuo_yi then
                --这里时候切回穿衣状态
                self:StartTransition("ZhuanChang_1", "se_skin_1005005_Transition_FX1", 0.4, function()
                    self.is_tuo_yi = false
                    local anim_name = self:GetAnimName("IDLE1-1")
                    if self.win_count == 1 then
                        anim_name = self:GetAnimName("IDLE2-1")
                    elseif self.win_count == 2 then
                        anim_name = self:GetAnimName("IDLE3-1")
                    end
                    self:SetCacheStage(nil,0,nil)
                    self.skeleton.AnimationState:SetAnimation(0,anim_name,true)
                end, true)
            else
                local anim_name = self:GetAnimName("HEAD2")
                self:PlaySpineAnimation(self.skeleton, 0, anim_name, self.OnChestAnimationDone, "se_skin_1005005_head2")
            end
        end

        if body_part == EnumDefine.BodyPartType.Buttocks then

            if self.is_in_game then
                return
            end

            --点击大腿
            if self.is_tuo_yi then
                return
            end

            local anim_name = self:GetAnimName("HEAD1")
            self:PlaySpineAnimation(self.skeleton, 0, anim_name, self.OnButtockAnimationDone, "se_skin_1005005_head1")
        end
    end
end

function M:IniGameWin()
    local elemsBinder = self.elemsBinder
    local hallView = UIHelper.FindView(UIViewDef.Hall)
    if hallView then
        hallView.uiElemsBinder.hallAnimator:Play("HallPanel_NormalOut",0)
    end

    self:OnInitWinEvent()
    self.timerTable:Append(function ()
        if hallView then
            if hallView.uiElemsBinder.childViewRootTrans then
                hallView.uiElemsBinder.childViewRootTrans.gameObject:SetActive(false)
            end
        end
    end,0.5,1)

    UIHelper.ShowView(UIViewDef.CxlURMiniGame)
    self.is_init_win = true

    elemsBinder.touzi:SetActive(false)
    elemsBinder.touzi2:SetActive(false)
    self.change_lp            = self.go.transform.localPosition
    self.change_sc            = self.go.transform.localScale
    --这里要设置坐标
    self.go.transform.localPosition = self.origin_lp
    self.go.transform.localScale = self.origin_sc
    elemsBinder.chest.transform.localScale = cache_vec3:Set(0,0,0)


    local hallView = UIHelper.FindView(UIViewDef.Hall)
    if hallView == nil then
        return
    end
    local childView = hallView:GetChildView(UISubViewDef.HallViewLC.viewName)
    if childView then
        childView.uiElemsBinder.closePreClick:SetActive(false)
    end
end

function M:ExitGameWin()
    local hadPlayback = self.animationPlayback ~= nil
    self:CancelTransition()
    self:StopCountTimer()
    self.timerTable:StopAll()
    self:RemoveDelegateEvent()
    self:ClearOverlayTracks()
    self:RemveWinEvent()
    local elemsBinder = self.elemsBinder
    local gameView = UIHelper.FindView(UIViewDef.CxlURMiniGame)
    if gameView then
        gameView:DoDelayCose()
    end    
    self.is_in_game = false
    self:SetExpandButtonsActive(false)
    self.is_init_win = false
    self.wait_click = false
    self.is_turn_player = false
    local hallView = UIHelper.FindView(UIViewDef.Hall)
    if hallView then
        if  hallView.uiElemsBinder.childViewRootTrans then
            hallView.uiElemsBinder.childViewRootTrans.gameObject:SetActive(true)
        end
        hallView.uiElemsBinder.hallAnimator:Play("HallPanel_NormalIn",0)
    end
    elemsBinder.chest.transform.localScale = cache_vec3:Set(1,1,1)
    self.spineInteractive:SetInterLevel(nil)
    self.animator:Play("Daiji")
    elemsBinder.touzi:SetActive(true)
    elemsBinder.touzi2:SetActive(true)
    --这里要还原坐标
    self.go.transform.localPosition = self.change_lp
    self.go.transform.localScale = self.change_sc
    self:SetDragCtrlActive(false)
    if hadPlayback then
        if self.game_stage == 1 then
            local idleIndex = math.min(self.win_count + 1, 3)
            self.skeleton.AnimationState:SetAnimation(0,self:GetAnimName("IDLE" .. idleIndex .. "-1"),true)
        else
            local idleIndex = math.min(self.last_trigger_part_id + 1, 4)
            self.skeleton2.AnimationState:SetAnimation(0,"IDLE" .. idleIndex,true)
        end
    end
end

function M:EnterState1()
    local elemsBinder = self.elemsBinder
    elemsBinder.buttocks.transform.localScale = cache_vec3:Set(1,1,1)
   
    elemsBinder.mechanism.transform.localScale = cache_vec3:Set(1,1,1)
    elemsBinder.mechanism2.transform.localScale = cache_vec3:Set(1,1,1)

    --state2
    self:SetExpandButtonsActive(false)
    elemsBinder.ext1.transform.localScale = cache_vec3:Set(0,0,0)
    elemsBinder.head.transform.localScale = cache_vec3:Set(0,0,0)
end

function M:EnterState2()
    local elemsBinder = self.elemsBinder
    elemsBinder.buttocks.transform.localScale = cache_vec3:Set(0,0,0)
    elemsBinder.chest.transform.localScale = cache_vec3:Set(0,0,0)
    elemsBinder.mechanism.transform.localScale = cache_vec3:Set(0,0,0)
    elemsBinder.mechanism2.transform.localScale = cache_vec3:Set(0,0,0)
    --state2
    elemsBinder.head.transform.localScale = cache_vec3:Set(1,1,1)
    self:SetExpandButtonsActive(self.is_in_game)
    elemsBinder.ext1.transform.localScale = cache_vec3:Set(1,1,1)
end

function M:BackToState1()

    local elemsBinder = self.elemsBinder
    elemsBinder.buttocks.transform.localScale = cache_vec3:Set(1,1,1)
    elemsBinder.chest.transform.localScale = cache_vec3:Set(1,1,1)
    elemsBinder.mechanism.transform.localScale = cache_vec3:Set(1,1,1)
    --state2
    self:SetExpandButtonsActive(false)
    elemsBinder.ext1.transform.localScale = cache_vec3:Set(0,0,0)
    elemsBinder.head.transform.localScale = cache_vec3:Set(0,0,0)
end

function M:BackToState2() 
    local elemsBinder = self.elemsBinder
    elemsBinder.buttocks.transform.localScale = cache_vec3:Set(0,0,0)
    elemsBinder.chest.transform.localScale = cache_vec3:Set(0,0,0)
    elemsBinder.mechanism2.transform.localScale = cache_vec3:Set(0,0,0)
    elemsBinder.mechanism.transform.localScale = cache_vec3:Set(0,0,0)
    --state2
    self:SetExpandButtonsActive(false)
    elemsBinder.ext1.transform.localScale = cache_vec3:Set(1,1,1)
    elemsBinder.head.transform.localScale = cache_vec3:Set(1,1,1)
end

function M:SetDragCtrlActive(flag)
    local elemsBinder = self.elemsBinder
    elemsBinder.weiBaBox.gameObject:SetActive(flag)
    elemsBinder.xiongBox.gameObject:SetActive(flag)
    elemsBinder.footBox.gameObject:SetActive(flag)
end

function M:ReSetDragCtrlPos()
    local elemsBinder = self.elemsBinder
    elemsBinder.weiBaBox.localPosition = self.weiba_origin_pos
    elemsBinder.footBox.localPosition = self.foot_origin_pos
    elemsBinder.xiongBox.localPosition = self.xiong_orgin_pos
end

function M:FillAwakeProgress()
    Event.Brocast(InternalEvt.on_cxl_ur_game_fill_update,Fill_Step)
    self.fill_awake_pg = self.fill_awake_pg + Fill_Step
end

function M:CheckResult()
    if self.fill_awake_pg >= 1 then
        self:PlayLoseAnimation()
    end
end

function M:PlayLoseAnimation()
    local anim_name = "LOSE4"
    if self.last_trigger_part_id == 0 then
        anim_name = "LOSE1"
    elseif self.last_trigger_part_id == 1 then
        anim_name = "LOSE2"
    elseif self.last_trigger_part_id == 2 then
        anim_name = "LOSE3"
    end
    self:SetDragCtrlActive(false)
    self:ClearAnimationPlayback(true)
    self:ClearOverlayTracks()
    self:PlaySpineAnimation(self.skeleton2, 0, anim_name, self.OnLoseAnimationComplete, "se_skin_1005005_lose")
end

function M:PlayJieAnimation()
    local step = self.last_trigger_part_id + 1
    local anim_name = "JIE" .. step
    self:PlaySpineAnimation(self.skeleton2, 1, anim_name, self.OnJieAnimationComplete, "se_skin_1005005_jie" .. step)
end


function M:SetBackSpine(go)
    self.back_go = go
    if self.back_go then
        if self.game_stage == 1 then
            self.back_go:SetActive(true)
        else
            self.back_go:SetActive(false)
        end    
    end
   
end

function M:SetFontSpine(go)
    self.font_go = go
    if self.game_stage == 1 then
        self.font_go:SetActive(true)
    else
        self.font_go:SetActive(false)
    end

end

-- Consume terminal input before ordinary reactions, progress or stage changes.
function M:TryFinishStage2()
    if self.game_stage ~= 2 or not self.is_in_game or self.last_trigger_part_id ~= 3 then
        return false
    end
    if not self.is_destroyed and not self.transition and not self.animationPlayback
        and self.spineInteractive.cur_inter_level == nil then
        self:ResultWin()
    end
    return true
end

-- UI boxes bypass Trigger, so they also need its game/animation guards and
-- terminal settlement. True means the input was blocked or already handled.
function M:HandleStage2BoxInput()
    if self.is_destroyed or self.game_stage ~= 2 or not self.is_in_game
        or self.transition or self.animationPlayback or self.spineInteractive.cur_inter_level ~= nil then
        return true
    end
    return self:TryFinishStage2()
end

function M:ResultWin()
    self:ClearAnimationPlayback(true)
    self:ClearOverlayTracks()
    self:PlaySpineAnimation(self.skeleton2, 0, "WIN", self.OnWinAnimationComplete, "se_skin_1005005_win")
    Event.Brocast(InternalEvt.on_cxl_ur_game_page_ctrl,2,false)
end

------------------------状态1--------------------------------------

function M:PlayYingEndAnimation()
    local anim_name = self:GetAnimName("YING1-1-IDLE-END")
    if self.lost_count == 2 then
        anim_name = self:GetAnimName("YING2-1-IDLE-END")
    elseif self.lost_count == 3 then
        anim_name = self:GetAnimName("YING3-1-IDLE-END")
    end
    self:PlaySpineAnimation(self.skeleton, 0, anim_name, self.OnYingAnimationDone, "se_skin_1005005_ying_1_idle_end")
end

function M:OnYingAnimationDone(track)
    if track.TrackIndex ~= 0 then
        return
    end
    --回到idle
    self.wait_click  = false
    local anim_name = self:GetAnimName("IDLE1-1")
    if self.win_count == 1 then
        anim_name = self:GetAnimName("IDLE2-1")
    elseif self.win_count == 2 then
        anim_name = self:GetAnimName("IDLE3-1")
    end
    self.is_turn_player = false
    if self.player_hp <= 0 then
        self:StopCountTimer()
        self:StartTransition("ZhuanChang_2", "se_skin_1005005_Transition_FX2", 2.1, function()
            self.skeleton.AnimationState:SetAnimation(0,anim_name,true)
        end, true, function()
            self:ExitGameWin()
            self:BackToState1() 
        end)
    else
        self.skeleton.AnimationState:SetAnimation(0,anim_name,true)
        self.spineInteractive:SetInterLevel(nil)
        self:OtherRollAnimation()
    end
end

function M:OnButtockAnimationDone(track)
    if track.TrackIndex ~= 0 then
        return
    end
    self.spineInteractive:SetInterLevel(nil)

    local anim_name = self:GetAnimName("IDLE1-1")
    if self.win_count == 1 then
        anim_name = self:GetAnimName("IDLE2-1")
    elseif self.win_count == 2 then
        anim_name = self:GetAnimName("IDLE3-1")
    end
    self.skeleton.AnimationState:SetAnimation(0,anim_name,true)
end

function M:OnChestAnimationDone(track)
    if track.TrackIndex ~= 0 then
        return
    end
    self.is_tuo_yi = true
    self:SetCacheStage(nil,1,nil)
    self.spineInteractive:SetInterLevel(nil)

    local anim_name = self:GetAnimName("IDLE1-1")
    if self.win_count == 1 then
        anim_name = self:GetAnimName("IDLE2-1")
    elseif self.win_count == 2 then
        anim_name = self:GetAnimName("IDLE3-1")
    end
    self.skeleton.AnimationState:SetAnimation(0,anim_name,true)
end


function M:OnPaoTouAnimationDone(track)
    if track.TrackIndex ~= 0 then
        return
    end
    
    local elemsBinder = self.elemsBinder

    Event.Brocast(InternalEvt.on_cxl_ur_game_page_ctrl,3,true)
    local point = math.random(1,6)
    Event.Brocast(InternalEvt.on_cxl_ur_game_point_ctrl,0,point,false)
    self.other_point = point
    self:StopCountTimer()
    self.countTimer = self.timerTable:Append(function ()
        Event.Brocast(InternalEvt.on_cxl_ur_game_point_ctrl,1,point,false)
        Event.Brocast(InternalEvt.on_cxl_ur_game_page_ctrl,3,false)
        --轮到角色
        elemsBinder.touzi2:SetActive(false)
        Event.Brocast(InternalEvt.on_cxl_ur_game_qte_trigger,1)
    end,1,1)
    --角色进入待机
    self.spineInteractive:SetInterLevel(nil)
    local anim_name = self:GetAnimName("IDLE1-1")
    self.skeleton.AnimationState:SetAnimation(0,anim_name,true)
    elemsBinder.touzi2:SetActive(true)
end


function M:OnCxlURGameExit()

    self:SetDragCtrlActive(false)
    if self.game_stage == 2 then
        if self.last_trigger_part_id ==3 then
           self:ResultWin() 
        else
            self:ExitGameWin()
        end
    else
        self:ExitGameWin()
    end

end

function M:OnCxlURGamePointCtrl(idx,point,animation)
    local elemsBinder = self.elemsBinder
    if idx == 3 then
        elemsBinder.touzi2:SetActive(true)
        self.player_point = point
        --判断谁赢
        if self.player_point > self.other_point then
            --玩家赢
            self.last_game_status = GameStatus.Win
            self.win_count = self.win_count + 1
            self.other_hp = self.other_hp - 1
            self:StopCountTimer()
            self.countTimer = self.timerTable:Append(function ()
                Event.Brocast(InternalEvt.on_cxl_ur_game_page_ctrl,3,false)
                Event.Brocast(InternalEvt.on_cxl_ur_game_win_ctrl,2)
                Event.Brocast(InternalEvt.on_cxl_ur_game_hp_unpdate,self.player_hp,self.other_hp)
                Event.Brocast(InternalEvt.on_cxl_ur_game_qte_trigger,0)
                self:PlayResultAnimation()
            end,1,1)
        elseif self.player_point < self.other_point then
            --角色赢
            self.last_game_status = GameStatus.Lost
            self.lost_count = self.lost_count + 1
            self.player_hp = self.player_hp - 1
            self:StopCountTimer()
            self.countTimer = self.timerTable:Append(function ()
                Event.Brocast(InternalEvt.on_cxl_ur_game_page_ctrl,3,false)
                Event.Brocast(InternalEvt.on_cxl_ur_game_win_ctrl,1)
                Event.Brocast(InternalEvt.on_cxl_ur_game_qte_trigger,0)
                Event.Brocast(InternalEvt.on_cxl_ur_game_hp_unpdate,self.player_hp,self.other_hp)
                self:PlayResultAnimation()
            end,1,1)
        else
            --平局
            self.last_game_status = GameStatus.Same
            self.same_count = self.same_count + 1
            self:StopCountTimer()
            self.countTimer = self.timerTable:Append(function ()
                Event.Brocast(InternalEvt.on_cxl_ur_game_page_ctrl,3,false)
                Event.Brocast(InternalEvt.on_cxl_ur_game_win_ctrl,0)
                Event.Brocast(InternalEvt.on_cxl_ur_game_qte_trigger,0)
                --立马重投
                self:OtherRollAnimation()
            end,0.5,1)
        end
    end
end

function M:PlayResultAnimation()
 


    local anim_name = nil
    local audio_name
    if self.last_game_status == GameStatus.Win then
        if self.win_count == 1 then
            anim_name = self:GetAnimName("SHU1-1")
            audio_name = "se_skin_1005005_shu1shu2"
        elseif self.win_count == 2 then
            anim_name = self:GetAnimName("SHU2-1")
            audio_name = "se_skin_1005005_shu1shu2"
        elseif self.win_count == 3 then
            anim_name = self:GetAnimName("SHU3-1")
            audio_name = "se_skin_1005005_shu3"
            --结束UI退场
            Event.Brocast(InternalEvt.on_cxl_ur_game_page_ctrl,1,false)
        end
    end

    if self.last_game_status == GameStatus.Lost then
        if self.lost_count == 1 then
            anim_name = self:GetAnimName("YING1-1")
        elseif self.lost_count == 2 then
            anim_name = self:GetAnimName("YING2-1")
        elseif self.lost_count == 3 then
            anim_name = self:GetAnimName("YING3-1")
        end
        audio_name = "se_skin_1005005_ying"
    end

    if anim_name then 

        local entry = self:PlaySpineAnimation(self.skeleton, 0, anim_name, self.OnResultAnimationComplete, audio_name)
        if entry and self.last_game_status == GameStatus.Win and self.win_count == 3 and self.other_hp <= 0 then
            self:StartStage2Handoff(self.animationPlayback)
        end
    end

end

function M:OnResultAnimationComplete(track)
    if track.TrackIndex ~= 0 then
        return
    end

    if self.last_game_status == GameStatus.Win then
        if  self.other_hp <= 0 then
            -- Normally prepared under SHU3's opaque mask. Also handle a frame
            -- that skips the whole handoff window before Complete is drained.
            if self.game_stage ~= 2 then
                self:SwitchToStage2()
            end
            self.elemsBinder.go:SetActive(false)
            -- Show Page2 only after the stage2 pose is ready and both the
            -- original Spine playback and ZhuanChang_2 have completed.
            local transition = self.transition
            if transition and transition.isStage2Handoff then
                transition.switched = true
                self:TryFinishTransition(transition)
            end
        else
            --下一次掷骰已经持有新的交互锁。
            self:OtherRollAnimation()
            return
        end
    else
        -- 第三次失败也先等待点击酒杯，结束动作播完后再进入失败退场。
        local anim_name = self:GetAnimName("YING1-1-IDLE")
        if self.lost_count == 1 then
            anim_name = self:GetAnimName("YING1-1-IDLE")
        elseif self.lost_count == 2 then
            anim_name = self:GetAnimName("YING2-1-IDLE")
        elseif self.lost_count == 3 then
            anim_name = self:GetAnimName("YING3-1-IDLE")
        end
        self.skeleton.AnimationState:SetAnimation(0,anim_name,true)
        self.wait_click = true
    end
    if not self.animationPlayback and not self.transition and not self.is_destroyed then
        self.spineInteractive:SetInterLevel(nil)
    end

end

function M:OtherRollAnimation()

    local elemsBinder = self.elemsBinder
    local anim_name = self:GetAnimName("PAOTOUZI1-1")
    if self.last_game_status == GameStatus.Win or self.last_game_status == GameStatus.None then
        if self.win_count == 0 then
            anim_name = self:GetAnimName("PAOTOUZI1-1")
        elseif self.win_count == 1 then
            anim_name = self:GetAnimName("PAOTOUZI2-1")
        elseif self.win_count == 2 then
            anim_name = self:GetAnimName("PAOTOUZI3-1")
        end
    end

    local audio_name
    if self.last_game_status == GameStatus.Same then
        if self.same_count == 1 then
            anim_name =  self:GetAnimName("PINGJU1-1")
        end
        if self.same_count == 2 then
            anim_name = self:GetAnimName("PINGJU2-1")
        end
        if self.same_count == 3 then
            anim_name = self:GetAnimName("PINGJU3-1")
        end
        audio_name = "se_skin_1005005_pingju"
    else
        audio_name = "se_skin_1005005_paotouzi"
    end

    --清空显示
    elemsBinder.touzi2:SetActive(false)
    Event.Brocast(InternalEvt.on_cxl_ur_game_point_ctrl,-1)
    Event.Brocast(InternalEvt.on_cxl_ur_game_win_ctrl,0)
    self:PlaySpineAnimation(self.skeleton, 0, anim_name, self.OnPaoTouAnimationDone, audio_name)
    self.is_turn_player = true
end

------------------------状态1--------------------------------------

function M:OnWinAnimationComplete(track)
    if track.TrackIndex ~= 0 then
        return
    end
    self.last_trigger_part_id = 4
    self.is_wake = true
    self:ExitGameWin()
    self:SetCacheStage(nil,nil,1,0)
    self.skeleton2.AnimationState:SetAnimation(0,"IDLE-WIN",true)
end

function M:OnLoseAnimationComplete(track)
    if track.TrackIndex ~= 0 then
        return
    end
    -- All four LOSE animations share the silent visual transition. Change
    -- the pose under its mask, then restore the hall after the effect ends.
    self:StartTransition("ZhuanChang_2", nil, 0.95, function()
        self.skeleton2.AnimationState:SetAnimation(0,"IDLE-XING",true)
        self.is_wake = true
        self.last_trigger_part_id = 0
    end, true, function()
        self:ExitGameWin()
    end)
    Event.Brocast(InternalEvt.on_cxl_ur_game_page_ctrl,2,false)
end

function M:OnJieAnimationComplete(track)
    if track.TrackIndex ~= 1 then
        return
    end
    self.skeleton2.AnimationState:SetEmptyAnimation(1,0)
    self.last_trigger_part_id = self.last_trigger_part_id + 1
    local anim_name = "IDLE" .. (self.last_trigger_part_id + 1)
    self:SetCacheStage(nil,nil,nil,self.last_trigger_part_id)
    self.skeleton2.AnimationState:SetAnimation(0,anim_name,true)
    self.spineInteractive:SetInterLevel(nil)
end

function M:OnWeiBaAnimationComplete(track)
    if track.TrackIndex ~= 1 then
        return
    end
    self.spineInteractive:SetInterLevel(nil)
    self.skeleton2.AnimationState:SetEmptyAnimation(1,0)
    self:CheckResult()
end

function M:OnHeadAnimationComplete(track)
    if track.TrackIndex ~= 1 then
        return
    end
    self.spineInteractive:SetInterLevel(nil)
    self.skeleton2.AnimationState:SetEmptyAnimation(1,0)
    self:CheckResult()
end

function M:OnXiongAnimationComplete(track)
    if track.TrackIndex ~= 1 then
        return
    end
    self.spineInteractive:SetInterLevel(nil)
    self.skeleton2.AnimationState:SetEmptyAnimation(1,0)
    self:CheckResult()
end

function M:OnFootAnimationComplete(track)
    if track.TrackIndex ~= 1 then
        return
    end
    self.skeleton2.AnimationState:SetEmptyAnimation(1,0)
    self.spineInteractive:SetInterLevel(nil)
    self:CheckResult()
end

function M:PlaySound(audio_name)
    return SoundManager.PlayWithRole(10050,1005005,0, audio_name, SoundType.RoleAct)
end

function M:GetAnimName(anim_name)
    local fm = "CHUANYI/%s"
    if self.is_tuo_yi then
        fm = "TUOYI/%s"
    end
    return string.format(fm,anim_name)
end


function M:GetCacheStage()
    local str = csharp.PlayerPrefs.GetString("cxl_ur_spine_cache","")
    local tb = nil
    if str == "" then
        tb = {
            stage = 1,
            tuoyi = 0,
            win = 0,
            level = 0
        }
    else
       tb = Json.decode(str)
    end
    self.cache_tb = tb
    return tb
end

function M:SetCacheStage(stage,tuoyi,win,level)
    if stage then
        self.cache_tb.stage = stage 
    end
    if tuoyi then
        self.cache_tb.tuoyi = tuoyi  
    end
    
    if win then
        self.cache_tb.win = win  
    end

    if level then
        self.cache_tb.level = level
    end

    log("the level is %s",level)
    local str = Json.encode(self.cache_tb)
    csharp.PlayerPrefs.SetString("cxl_ur_spine_cache",str)
end

-------------------拖动尾巴---------------------------

function M:OnClickWeiBa()

    if self:HandleStage2BoxInput() then
        return
    end

    if not self.isOnWeiBaDrag then
        self:PlaySpineAnimation(self.skeleton2, 1, "WEIBA-DONGHUA", self.OnWeiBaAnimationComplete, "se_skin_1005005_weiba_donghua1")
        self:FillAwakeProgress()
    end
end

function M:OnClickXiong()

    if self:HandleStage2BoxInput() then
        return
    end

    if not self.isOnXiongDrag then
        self:PlaySpineAnimation(self.skeleton2, 1, "DIANJIXIONG-RH", self.OnXiongAnimationComplete, "se_skin_1005005_dianjixiong_rh")
        self:FillAwakeProgress()
    end
end


function M:OnClickFoot()

    if self:HandleStage2BoxInput() then
        return
    end

    if not self.isOnFootDrag then
        self:PlaySpineAnimation(self.skeleton2, 1, "DIANJIKUA-RH", self.OnFootAnimationComplete, "se_skin_1005005_dianjikua_rh")
        self:FillAwakeProgress()
    end
end

function M:OnWeiBaDrag(eventData)
    if self:HandleStage2BoxInput() then
        return
    end
    local elemsBinder = self.elemsBinder
    local worldPos = self.uiCamera:ScreenToWorldPoint(eventData.position)
    elemsBinder.weiBaBox.position = worldPos
    elemsBinder.weiBaIk.position = worldPos
end

function M:OnBeginDragWeiBa(eventData)

    eventData.eligibleForClick = false
    if self:HandleStage2BoxInput() then
        return
    end
    if not self.isOnWeiBaDrag then
        --融合一个动画
        self.skeleton2.AnimationState:SetAnimation(2,"WEIBA-RH",false)
        self.isOnWeiBaDrag = true
    end
end

function M:OnEndDragWeiBa(eventData)
    if self:HandleStage2BoxInput() then
        return
    end
    self.isOnWeiBaDrag = false
    self.skeleton2.AnimationState:SetEmptyAnimation(2,0)
    self:PlaySpineAnimation(self.skeleton2, 1, "WEIBA-DONGHUA", self.OnWeiBaAnimationComplete, "se_skin_1005005_weiba_donghua1")
    self:FillAwakeProgress()
    self:ReSetDragCtrlPos()
end

------------------拖动胸-----------------------

function M:OnXiongDrag(eventData)

    if self:HandleStage2BoxInput() then
        return
    end

    local elemsBinder = self.elemsBinder
    local worldPos = self.uiCamera:ScreenToWorldPoint(eventData.position)
    elemsBinder.xiongBox.position = worldPos
    elemsBinder.xiongIK.position = worldPos
end

function M:OnBeginDragXiong(eventData)
    eventData.eligibleForClick = false
    if self:HandleStage2BoxInput() then
        return
    end
    self.isOnXiongDrag = true

end

function M:OnEndDragXiong(eventData)
    if self:HandleStage2BoxInput() then
        return
    end
    self:PlaySpineAnimation(self.skeleton2, 1, "DIANJIXIONG-RH", self.OnXiongAnimationComplete, "se_skin_1005005_dianjixiong_rh")
    self.isOnXiongDrag = false
    self:FillAwakeProgress()
    self:ReSetDragCtrlPos()
  
end

------------------拖动退-----------------------
function M:OnFootDrag(eventData)
    if self:HandleStage2BoxInput() then
        return
    end
    local elemsBinder = self.elemsBinder
    local worldPos = self.uiCamera:ScreenToWorldPoint(eventData.position)
    elemsBinder.footBox.position = worldPos
    elemsBinder.footIK.position = worldPos
end

function M:OnBeginDragFoot(eventData)
    eventData.eligibleForClick = false
    if self:HandleStage2BoxInput() then
        return
    end
    self.isOnFootDrag = true
end

function M:OnEndDragFoot(eventData)
    if self:HandleStage2BoxInput() then
        return
    end
    self:PlaySpineAnimation(self.skeleton2, 1, "DIANJIKUA-RH", self.OnFootAnimationComplete, "se_skin_1005005_dianjikua_rh")
    self:FillAwakeProgress()
    self:ReSetDragCtrlPos()
    self.isOnFootDrag = false
end

function M:OnUnInitEvent()
    for index = 2, 4 do
        local button = self.elemsBinder["btnBox" .. index]
        if not FunctionUtil.IsNil(button) then
            UITools.RemoveSelfClickHandle(self, button)
            UITools.AddSelfOnDrag(self, button, nil, nil, nil)
        end
    end
    self:SetExpandButtonsActive(false)
    Event.RemoveSelfListener(self)
end

function M:StopCountTimer()
    if self.countTimer then
        self.countTimer:Stop()
        self.countTimer = nil
    end
end

function M:SetSpineInteractive(ins)
    self.spineInteractive = ins
end

function M:GetStage()
    return self.game_stage
end

function M:GetIsWake()
    return self.is_wake
end

function M:RemoveDelegateEvent()
    self:ClearAnimationPlayback(true)
end

function M:Destroy()
    if self.is_destroyed then
        return
    end
    self.is_destroyed = true
    self:CancelTransition()
    self:OnUnInitEvent()
    self:StopCountTimer()
    self:RemoveDelegateEvent()
    self:ClearOverlayTracks()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.spineInteractive:SetSkinGameState(false)
    self.spineInteractive:SetInterLevel(nil)
end


return M
