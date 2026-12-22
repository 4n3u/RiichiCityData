local M = class()
local _instance = nil
local TIME_OUT = 5
local LERP_SPEED = 5

function M:ctor(go,parent)
    _instance = self
    self.go = go
    self.parent = parent
    self.skeleton = nil
    self.spineInteractive = nil
    self.isOnGame = false
    self.isPlayEnd = false
    self.isOutOfRange = false
    self.isTweenToStart = false
    self.isOnDrag = false
    -- self.drogOffset = Vector2.zero
    self.runTime = 0
    self.isLerpStart = false
    self.isLerpEnd = false
    self.headIKBoundingX = 0
    self.headIKBoundingY = 0
    self.candlepopBoundingX = 0
    self.candlepopBoundingY = 0
    self.state = "HEI"
    self.leg_trigger = {}
    self.offsetPos = Vector3.zero
    self:OnInit()
    self:OnInitEvent()
end

function M:OnInit()
    UpdateBeat:Add(self.OnUpdate, self)
    self.uiCamera = GameModules.UIMgr:GetCamera()
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.skeleton = self.elemsBinder.skeleton
    local headIKBoundingSize = self.elemsBinder.headIKRoot.sizeDelta
    self.headIKBoundingX = headIKBoundingSize.x * 0.5
    self.headIKBoundingY = headIKBoundingSize.y * 0.5

    local popBoundingSize = self.elemsBinder.candlePopBounding.sizeDelta
    self.candlepopBoundingX = popBoundingSize.x * 0.5
    self.candlepopBoundingY = popBoundingSize.y * 0.5
end

function M:SetIKActive(isActive)
    local elemsBinder = self.elemsBinder
    elemsBinder.candlePop:SetActive(isActive)
    elemsBinder.candlepopIK.gameObject:SetActive(isActive)

end

function M:OnInitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfOnDrag(self, elemsBinder.candlePop, self.OnDrag,self.OnBeginDrag,self.OnEndDrag)
end

function M:OnDrag(eventData)
    if self.isOutOfRange or self.isPlayEnd then
        return
    end
    local elemsBinder = self.elemsBinder
    local b, pos = FunctionUtil.ScreenPointToLocalPointInRectangle(elemsBinder.candlePopBounding, eventData.position)
    if pos.x < -self.candlepopBoundingX or pos.x > self.candlepopBoundingX or pos.y < -self.candlepopBoundingY or pos.y > self.candlepopBoundingY then
        self:OutOfRange(true)
        pos.x = Mathf.Clamp(pos.x, -self.candlepopBoundingX, self.candlepopBoundingX)
        pos.y = Mathf.Clamp(pos.y, -self.candlepopBoundingY, self.candlepopBoundingY)
    end
    local worldPos = elemsBinder.candlePopBounding:TransformPoint(pos)
    local offsetWPos = worldPos + self.offsetPos
    self.elemsBinder.candlepopIK.position = offsetWPos
    self:FollowCandlePop(true)
end


function M:OnBeginDrag(eventData)
    self.isOnDrag = true
    self.runTime = 0
    if self.isPlayEnd then
        return
    end
    local b, pos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.elemsBinder.candlepopIK, eventData.position)
    -- self.drogOffset = pos
    if not self.elemsBinder.headIK.gameObject.activeSelf then
        self.elemsBinder.headIK.gameObject:SetActive(true)
    end    

    self:OutOfRange(false)
    local w_pos =  self.uiCamera:ScreenToWorldPoint(eventData.position)
    local g_pos = self.elemsBinder.candlepopIK.transform.position
    self.offsetPos =  g_pos - w_pos

end

function M:OnEndDrag(eventData)
    self.isOnDrag = false
    if self.isOutOfRange or self.isPlayEnd then
        return
    end

    self:OutOfRange(true)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OutOfRange(isOutOfRange)
    self.isOutOfRange = isOutOfRange
    self.isTweenToStart = isOutOfRange
end

function M:FollowCandlePop(isCheckEnd)
    local elemsBinder = self.elemsBinder
    local target = elemsBinder.headIKRoot:InverseTransformPoint(elemsBinder.candlepopIK.position)
    target.x = Mathf.Clamp(target.x, -self.headIKBoundingX, self.headIKBoundingX)
    target.y = Mathf.Clamp(target.y, -self.headIKBoundingY, self.headIKBoundingY)
    target.z = 0
    local pos = Vector3(target.x,target.y,0)
    if self.isLerpStart then
        pos = Vector3.Lerp(elemsBinder.headIK.localPosition,pos,LERP_SPEED * Time.deltaTime)
        if Vector3.Distance(pos,target) < 10 then
            pos = target
            self.isLerpStart = false
        end
    elseif self.isLerpEnd then
        pos = Vector3.Lerp(elemsBinder.headIK.localPosition,Vector3.zero,LERP_SPEED * Time.deltaTime)
        if Vector3.Distance(pos,Vector3.zero) < 1 then
           pos = Vector3.zero
           self.isLerpEnd = false
           self:CheckGameEnd() 
        end
    end

    elemsBinder.headIK.localPosition = pos

    if isCheckEnd then
        local mechanism = elemsBinder.mechanism
        if mechanism:OverlapPoint(elemsBinder.candlepopIK.position) then
            self:ReadyEnd()
            elemsBinder.candlepopIK.localPosition = Vector3.zero
            elemsBinder.headIK.localPosition = Vector3.zero
            local Complete = self.skeleton.AnimationState.Complete
            Complete = Complete - self.OnEndAnimationComplete
            Complete = Complete + self.OnEndAnimationComplete
            self.skeleton.AnimationState.Complete = Complete
            self.skeleton.AnimationState:SetAnimation(0, self.state.."/".."HEAD3", false)
            SoundManager.PlayWithRole(10012,1001203,0, "dila_02", SoundType.Voice)
        end
    end
end

function M:ReadyEnd()
    self.isPlayEnd = true
    self.isLerpEnd = true
    self.elemsBinder.candlePop:SetActive(false)
end

function M.OnEndAnimationComplete(trackEntry)

    local self = _instance
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.OnEndAnimationComplete
    self.skeleton.AnimationState.Complete = Complete
    self.isPlayEnd = false
    self.isLerpEnd = false
    self:PlayAnimation("IDLE",true)
    self:CheckGameEnd()
end

function M:CheckGameEnd()
    if self.isLerpEnd or self.isPlayEnd then
        return
    end
    self.isOnGame = false
    self:SetIKActive(false)
    self.elemsBinder.headIK.gameObject:SetActive(false)
    self:RemoveEvent()
    self.spineInteractive:SetSkinGameState(false)
end

function M:SetSpineInteractive(ins)
    self.spineInteractive = ins
end

function M:StartGame()
    if self.isOnGame then
        return
    end
    local track = self.skeleton.AnimationState:GetCurrent(0)
    local name = FunctionUtil.GetSpineAnimationName(track.Animation)
    self.state = "HEI"
    local is_hei = string.match(name, "HEI")

    if not is_hei then
        self.state = "BAI"
    end
    self:PlayAnimation("HEAD1",false)
    SoundManager.PlayWithRole(10012,1001203,0, "dila_01", SoundType.Voice)
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete + self.GameReadyAnimationComplate
    self.skeleton.AnimationState.Complete = Complete
end


function M.GameReadyAnimationComplate(trackEntry)
    local self = _instance
    self:TrulyGameStart()
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.GameReadyAnimationComplate
    self.skeleton.AnimationState.Complete = Complete
    self:PlayAnimation("HEAD2",true)

end

function M:TrulyGameStart()

    self.elemsBinder.candlepopIK.localPosition = Vector3.zero
    self.elemsBinder.headIK.localPosition =Vector3.zero
    self.isPlayEnd = false
    self.isOnDrag = false
    self.isOnGame = true
    self.runTime = 0
    self.isLerpStart = true
    self:SetIKActive(true)
end

function M:PlayAnimation(lastName,loop)
    local anim_name = self.state .. "/"..lastName
    self.skeleton.AnimationState:SetAnimation(0, anim_name, loop)
end


function M:OnUpdate()

    if self.isLerpEnd then
        self:FollowCandlePop()
        return
    end

    if not self.isOnGame or self.isPlayEnd then
        return
    end

    if not self.isOnDrag then
        self.runTime = self.runTime + Time.deltaTime
    end

    if self.runTime >= TIME_OUT then
        self:CheckGameEnd()
        self:RemoveEvent()
        self:PlayAnimation("IDLE",true)
        self.spineInteractive:SetSkinGameState(false)
        return
    end

    if self.isTweenToStart then
        self.isLerpStart = false
        local candlepopIK = self.elemsBinder.candlepopIK
        local pos = Vector3.Lerp(candlepopIK.localPosition, Vector3.zero, LERP_SPEED * Time.deltaTime)
        if Vector3.Distance(pos, Vector3.zero) < 1 then
            pos = Vector3.zero
            self.isTweenToStart = false
        end
        candlepopIK.localPosition = pos
        self:FollowCandlePop()
    elseif self.isLerpStart then
        self:FollowCandlePop()
    end
end

function M:TriggerLeg(dir)

    if self.leg_trigger[dir] == nil then    
        self.leg_trigger[dir] = 0
    end
    local animation_name = "SIWA2"
    if dir == 2 then
        animation_name = "SIWA"
    end
    self.leg_trigger[dir] = self.leg_trigger[dir] + 1
    if self.leg_trigger[dir] >= 3 then
        self.leg_trigger[dir] = 0
    end
    local track = self.skeleton.AnimationState:SetAnimation(dir, animation_name, false)
    local total_time = FunctionUtil.GetSpineAnimationDuration2(self.skeleton.AnimationState,animation_name)
    track.TimeScale = 0
    track.AnimationStart = total_time * 0.5 *  self.leg_trigger[dir]
end

function M:RemoveEvent()
    
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.OnEndAnimationComplete
    Complete = Complete - self.GameReadyAnimationComplate
    self.skeleton.AnimationState.Complete = Complete
end


function M:Destroy()
    self:RemoveEvent()
    UpdateBeat:Remove(self.OnUpdate, self)
    self:OnUnInitEvent()
    if self.isOnGame then
        self.spineInteractive:SetSkinGameState(false)
    end
    self.leg_trigger = {}

end


return M