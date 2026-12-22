
local M          = class()
local TimerTable = require "Common/TimerTable"

InternalEvt.on_luoqiya_sp_trigger = "on_luoqiya_sp_trigger"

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

    self:OnInit()
    self:OnInitEvent()
end

function M:OnInit()
    local elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.uiCamera = GameModules.UIMgr:GetCamera()
    self.skeleton = self.elemsBinder.skeleton
    self.timerTable = TimerTable.new()
    self.trigger_polys = {}
    self.origin_pos_cream = elemsBinder.creamGoNode.localPosition
    self.origin_pos_cream_node = elemsBinder.creamGo.localPosition
    elemsBinder.creamGoNode.gameObject:SetActive(false)
    self.origin_pos_hand = elemsBinder.handNode.localPosition
    self.origin_pos_hand_node = elemsBinder.handGo.localPosition
    elemsBinder.handNode.gameObject:SetActive(false)
    self.elemsBinder.idleClickState1:SetActive(true)
    self.elemsBinder.idleClickState2:SetActive(false)

    self.curState = 0  --0:其他状态  1:准备拖动手的状态 5s不操作切换到IDLE3-2
    self.resetTime = 0
    --[[self.timerTable:Append(function()
        if self.curState ~= 1 or self.resetTime <= 0 then
            return
        end
        self.resetTime = self.resetTime - 1
        if self.resetTime <= 0 then
            self.curState = 0
            self:OnChangeToIDLE32()
        end
    end,1,-1)]]
end

function M:OnInitEvent()
    UITools.AddSelfOnDrag(self, self.elemsBinder.creamGoNode.gameObject, self.OnDragCream,self.OnBeginDragCream,self.OnEndDragCream)
    UITools.AddSelfOnDrag(self, self.elemsBinder.handNode.gameObject, self.OnDragHand,self.OnBeginDragHand,self.OnEndDragHand)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

--region-------------奶油拖动------------------------
function M:OnBeginDragCream(eventData)
    --[[if not self.isOnDrag then
        --融合一个去掉箭头的动画
        --self.shou_done = false
        --self:PlaySound("trigger_1005002_wt_ice")
        --self.shou_done = true
        if self.isOnDrag then
            self.skeleton.AnimationState:SetAnimation(0,"IDLE3", true)
        else
            self.skeleton.AnimationState:SetAnimation(0,"IDLE1", true)
            self.spineInteractive:SetSkinGameState(false)
        end
    end]]
    --self:StopCountTimer()
    self.isOnDrag = true
    self.isRightPos = false
end

function M:OnDragCream(eventData)
    local elemsBinder = self.elemsBinder
    local worldPos = self.uiCamera:ScreenToWorldPoint(eventData.position)
    elemsBinder.creamGoNode.position = worldPos
    elemsBinder.creamGo.position = worldPos

    if self.isOnDrag == false then
        return
    end
    local worldPos = elemsBinder.creamGoNode.position
    if self.elemsBinder.backTrigger:OverlapPoint(worldPos) then
        self:OnEndDragCream()
    end
end

function M:OnEndDragCream(eventData)
    if self.isOnDrag == false then
        return
    end
    self.isOnDrag = false
    --放回原处
    local elemsBinder = self.elemsBinder
    local worldPos = elemsBinder.creamGoNode.position
    self.isRightPos = false
    if self.elemsBinder.backTrigger:OverlapPoint(worldPos) then
        self.isRightPos = true
    end
    self:ResetDragGo()
    --播放动画
    --self.skeleton.AnimationState:SetEmptyAnimation(1,0)

    if self.isRightPos then
        --[[ local track = self.skeleton.AnimationState:GetCurrent(self.trigger_cfg.track)
         if track then
             if track.TrackTime >= 30 then
                 self.skeleton.AnimationState:SetEmptyAnimation(self.trigger_cfg.track,0)
             end
         end]]
        self:DeleteDelegate()
        elemsBinder.creamGoNode.gameObject:SetActive(false)
        self:PlaySound("se_skin_1006603_head2")
        self.skeleton.AnimationState:SetAnimation(0, "2/HEAD2", false)
        self.delegate =  function(track)
            self:OnCreamMoveRightComplate(track)
        end
        self:AddDelegate()
        self:SetPlaying(true)
    end
end

function M:OnCreamMoveRightComplate(track)
    --触发动画播完了
    --[[if track.TrackIndex ~= 0 then
        return
    end]]
    self:DeleteDelegate()
    self.skeleton.AnimationState:SetAnimation(0,"2/IDLE3",false)
    self:SetDragGoState(self.elemsBinder.handNode.gameObject,true)
    --IDLE3状态下有一个5s定时器，5s没有任何操作的话进入IDLE3-2,拖动手的话打断定时器，停止拖动的话重启定时器
    self.delegate = function(track)
        self:OnChangeToIDLE32(track)
        self:SetDragGoState(self.elemsBinder.handNode.gameObject,false)
    end
    self:AddDelegate()
   --[[ self.curState = 1
    self.resetTime = 5
    --定时器会开始计时]]
end

--IDLE3 停止操作5s后播放IDLE3-2 可正常触发大厅语音，20s后返回IDLE1
function M:OnChangeToIDLE32(track)
    self:SetPlaying(false)
    self:DeleteDelegate()
    self.skeleton.AnimationState:SetAnimation(0,"2/IDLE3-2", true)
    self.delegate = function(track)
        self:OnCreamMoveReturnIdle1(track)
    end
    self:AddDelegate()
end

function M:OnCreamMoveReturnIdle1(track)
    self:DeleteDelegate()
    self.skeleton.AnimationState:SetAnimation(0,"2/IDLE1", true)
end
--endregion----------奶油拖动----------------------------

--region-------------手拖动------------------------
function M:OnBeginDragHand(eventData)
    --[[if not self.isOnDrag then
        --融合一个去掉箭头的动画
        --self.shou_done = false
        --self:PlaySound("trigger_1005002_wt_ice")
        --self.shou_done = true
        if self.isOnDrag then
            self.skeleton.AnimationState:SetAnimation(0,"IDLE3", true)
        else
            self.skeleton.AnimationState:SetAnimation(0,"IDLE1", true)
            self.spineInteractive:SetSkinGameState(false)
        end
    end]]
    --self:StopCountTimer()
    self.isOnDrag = true
    self.isRightPos = false
end

function M:OnDragHand(eventData)
    local elemsBinder = self.elemsBinder
    local worldPos = self.uiCamera:ScreenToWorldPoint(eventData.position)
    elemsBinder.handNode.position = worldPos
    elemsBinder.handGo.position = worldPos

    if self.isOnDrag == false then
        return
    end
    local worldPos = elemsBinder.handNode.position
    if self.elemsBinder.piGuTrigger:OverlapPoint(worldPos) then
        self:OnEndDragHand()
    end
end

function M:OnEndDragHand(eventData)
    if self.isOnDrag == false then
        return
    end
    self.isOnDrag = false
    --放回原处
    local elemsBinder = self.elemsBinder
    local worldPos = elemsBinder.handNode.position
    self.isRightPos = false
    if self.elemsBinder.piGuTrigger:OverlapPoint(worldPos) then
        self.isRightPos = true
    end
    elemsBinder.handNode.localPosition = self.origin_pos_hand
    elemsBinder.handGo.localPosition = self.origin_pos_hand_node

    --播放动画
    --self.skeleton.AnimationState:SetEmptyAnimation(1,0)

    if self.isRightPos then
        --[[ local track = self.skeleton.AnimationState:GetCurrent(self.trigger_cfg.track)
         if track then
             if track.TrackTime >= 30 then
                 self.skeleton.AnimationState:SetEmptyAnimation(self.trigger_cfg.track,0)
             end
         end]]
        self:SetDragGoState(self.elemsBinder.handNode.gameObject,false)
        self:DeleteDelegate()
        self:PlaySound("se_skin_1006603_head3")
        self.skeleton.AnimationState:SetAnimation(0, "2/HEAD3", false)
        self.delegate =  function(track)
            self:OnHandMoveRightComplate(track)
        end
        self:AddDelegate()
        self:SetPlaying(true)
    end
end

function M:OnHandMoveRightComplate(track)
    --触发动画播完了
    --[[if track.TrackIndex ~= 0 then
        return
    end]]
    self:DeleteDelegate()
    self.skeleton.AnimationState:SetAnimation(0,"2/IDLE4",false)
    --IDLE3状态下有一个5s定时器，5s没有任何操作的话进入IDLE3-2,拖动手的话打断定时器，停止拖动的话重启定时器
    self.delegate = function(track)
        self:OnHandMoveReturnIdle1(track)
    end
    self:AddDelegate()
    self:SetPlaying(false)
end

function M:OnHandMoveReturnIdle1(track)
    self:DeleteDelegate()
    self.skeleton.AnimationState:SetAnimation(0,"2/IDLE1", true)
end
--endregion----------手拖动----------------------------

function M:Trigger(body_part,part_configs,isPre)
    if self.isPlaying then
        return
    end
    if not self.in_game then
        if body_part == EnumDefine.BodyPartType.Other then
            self.spineInteractive:PlayByBodyPart(body_part,part_configs)
            return
        end

        if body_part == EnumDefine.BodyPartType.Chest then
            self:DeleteDelegate()
            self.delegate = function(track)
                self:OnChangeIdleAnimationDone(track,"1/IDLE")
            end
            self.skeleton.AnimationState:SetAnimation(0,"1/HEAD",false)
            self:AddDelegate()
            --self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
            self:PlaySound("se_skin_1006603_head")
            self:SetPlaying(true)
        end

        if body_part == EnumDefine.BodyPartType.Buttocks then
            --点击胯部进入小游戏状态
            --进入小游戏会有个特效
            self.elemsBinder.effVfxGo:SetActive(false)
            self.elemsBinder.effVfxGo:SetActive(true)
            self.isPlaying = true
            self.timerTable:Append(function()
                self.isPlaying = false
                self.skeleton.AnimationState:SetAnimation(0,"2/IDLE1",true)
                self:PlaySound("se_skin_1006603_idle")
                self.elemsBinder.idleClickState1:SetActive(false)
                self.elemsBinder.idleClickState2:SetActive(true)
                if isPre then
                    return
                end
                self.in_game = true
            end,0.1,1)
        end
    else
        if body_part == EnumDefine.BodyPartType.Other then
            self.spineInteractive:PlayByBodyPart(body_part,part_configs)
            return
        end

        if body_part == EnumDefine.BodyPartType.Head then
            self:DeleteDelegate()
            --点击脸部
            self.delegate = function(track)
                self:OnChangeIdleAnimationDone2(track)
            end
            self.skeleton.AnimationState:SetAnimation(0,"2/HEAD1",false)
            self:SetDragGoState(self.elemsBinder.creamGoNode.gameObject,true)
            self:AddDelegate()
            --self:PlaySound("se_skin_1006603_idle")
            self:SetPlaying(true)
            return
        end

        if body_part == EnumDefine.BodyPartType.Foot then
            --退出小游戏会有个特效
            self.elemsBinder.effVfxGo:SetActive(false)
            self.elemsBinder.effVfxGo:SetActive(true)
            self.isPlaying = true
            if self.timerTable then
                self.timerTable:Clear()
            end
            self:DeleteDelegate()
            self.timerTable:Append(function()
                self.isPlaying = false
                self.skeleton.AnimationState:SetAnimation(0,"1/IDLE",true)
                self:PlaySound("se_skin_1006603_idle")
                self.in_game = false
                self.elemsBinder.idleClickState1:SetActive(true)
                self.elemsBinder.idleClickState2:SetActive(false)
            end,0.1,1)
        end
    end
end

function M:OnChangeIdleAnimationDone(track,animation)
    self:DeleteDelegate()
    self.skeleton.AnimationState:SetAnimation(0,animation,true)
    self.delegate = nil
    self:SetPlaying(false)
end

function M:OnChangeIdleAnimationDone2(track)
    self:DeleteDelegate()
    self.skeleton.AnimationState:SetAnimation(0,"2/IDLE2",false)
    self.delegate = function(track)
        self:OnChangeIdleAnimationDone(track,"2/IDLE1")
        self:SetDragGoState(self.elemsBinder.creamGoNode.gameObject,false)
    end
    self:AddDelegate()
end

function M:PlaySound(audio_name)
    local len = SoundManager.PlayWithRole(10066,1006603,0, audio_name, SoundType.RoleAct)
    return len
end

function M:SetDragGoState(dragGo,state)
    self:ResetDragGo()
    dragGo:SetActive(state)
end

function M:ResetDragGo()
    self.elemsBinder.creamGoNode.localPosition = self.origin_pos_cream
    self.elemsBinder.creamGo.localPosition = self.origin_pos_cream_node
    self.elemsBinder.handNode.localPosition = self.origin_pos_hand
    self.elemsBinder.handGo.localPosition = self.origin_pos_hand_node
end

function M:DeleteDelegate(track)
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.delegate
    self.skeleton.AnimationState.Complete = Complete
end

function M:AddDelegate(track)
    local Complete2 = self.skeleton.AnimationState.Complete
    Complete2 = Complete2 + self.delegate
    self.skeleton.AnimationState.Complete = Complete2
end


function M:StopCountDownTimer()
    if self.count_timer then
        self.count_timer:Stop()
        self.count_timer = nil
    end
end

function M:SetPlaying(isPlaying)
    --isPlaying 为true则点击无效，也无法触发对话
    self.isPlaying = isPlaying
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
    SoundManager.StopAudioByType(SoundType.RoleAct)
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