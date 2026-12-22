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
    self.drogOffset = Vector2.zero
    self.runTime = 0
    self.isLerpStart = false
    self.isLerpEnd = false
    self:OnInit()
    self:OnInitEvent()
end

function M:OnInit()
    UpdateBeat:Add(self.OnUpdate, self)

    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.skeleton = self.elemsBinder.skeleton

    local headIKBoundingSize = self.elemsBinder.headIKRoot.sizeDelta
    self.headIKBoundingX = headIKBoundingSize.x * 0.5
    self.headIKBoundingY = headIKBoundingSize.y * 0.5

    local lollypopBoundingSize = self.elemsBinder.lollypopBounding.sizeDelta
    self.lollypopBoundingX = lollypopBoundingSize.x * 0.5
    self.lollypopBoundingY = lollypopBoundingSize.y * 0.5
end

function M:SetIKActive(isActive)
    self.elemsBinder.lollypop:SetActive(isActive)
    self.elemsBinder.lollypopIK.gameObject:SetActive(isActive)
    self.elemsBinder.headIK.gameObject:SetActive(isActive)
end

function M:OnInitEvent()
    UITools.AddSelfOnDrag(self, self.elemsBinder.lollypop, self.OnDrag,self.OnBeginDrag,self.OnEndDrag)
end

function M:OnDrag(eventData)
    if self.isOutOfRange or self.isPlayEnd then
        return
    end

    local b, pos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.elemsBinder.lollypopBounding, eventData.position)
    pos = pos - self.drogOffset
    if pos.x < -self.lollypopBoundingX or pos.x > self.lollypopBoundingX or pos.y < -self.lollypopBoundingY or pos.y > self.lollypopBoundingY then
        self:OutOfRange(true)
        pos.x = Mathf.Clamp(pos.x, -self.lollypopBoundingX, self.lollypopBoundingX)
        pos.y = Mathf.Clamp(pos.y, -self.lollypopBoundingY, self.lollypopBoundingY)
    end
    local worldPos = self.elemsBinder.lollypopBounding:TransformPoint(pos)
    pos = self.elemsBinder.lollypopIKRoot:InverseTransformPoint(worldPos)
    pos.z = 0
    self.elemsBinder.lollypopIK.localPosition = pos

    self:FollowLollypop(true)
end

function M:OnBeginDrag(eventData)
    self.isOnDrag = true
    self.runTime = 0

    if self.isPlayEnd then
        return
    end

    local b, pos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.elemsBinder.lollypopIK, eventData.position)
    self.drogOffset = pos

    self:OutOfRange(false)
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

function M:FollowLollypop(isCheckEnd)
    local target = self.elemsBinder.headIKRoot:InverseTransformPoint(self.elemsBinder.lollypopIK.position)
    target.x = Mathf.Clamp(target.x, -self.headIKBoundingX, self.headIKBoundingX)
    target.y = Mathf.Clamp(target.y, -self.headIKBoundingY, self.headIKBoundingY)
    target.z = 0

    local pos = Vector3(target.x, target.y, 0)

    if self.isLerpStart then
        pos = Vector3.Lerp(self.elemsBinder.headIK.localPosition, pos, LERP_SPEED * Time.deltaTime)
        if Vector3.Distance(pos, target) < 10 then
            pos = target
            self.isLerpStart = false
        end
    elseif self.isLerpEnd then
        pos = Vector3.Lerp(self.elemsBinder.headIK.localPosition, Vector3.zero, LERP_SPEED * Time.deltaTime)

        if Vector3.Distance(pos, Vector3.zero) < 1 then
            pos = Vector3.zero
            self.isLerpEnd = false
            self:CheckGameEnd()
        end
    end

    self.elemsBinder.headIK.localPosition = pos

    if isCheckEnd then
        ---@type UnityEngine.PolygonCollider2D
        local mouth = self.elemsBinder.mouth
        if mouth:OverlapPoint(self.elemsBinder.headIK.position) then
            self:ReadyEnd()

            self.elemsBinder.lollypopIK.localPosition = Vector3.zero
            self.elemsBinder.headIK.localPosition = Vector3.zero

            local Complete = self.skeleton.AnimationState.Complete
            Complete = Complete + self.OnEndAnimationComplete
            self.skeleton.AnimationState.Complete = Complete

            self:PlayAnimation(0,"HEAD2",false)
            self:PlayAnimation(1,"HEAD2",false)

            SoundManager.PlayWithPath(EnumDefine.SpecialRole.RuYueLiSha, "lollypop", SoundType.UI)
            self.spineInteractive:PlaySoundPopMsgBox(7016)
        end
    end
end

function M:ReadyEnd()
    self.isPlayEnd = true
    self.isLerpEnd = true
    self.elemsBinder.lollypop:SetActive(false)
end

function M.OnEndAnimationComplete(trackEntry)
    if trackEntry.TrackIndex ~= 1 then
        return
    end

    local self = _instance
    local Complete = self.skeleton.AnimationState.Complete
    Complete = Complete - self.OnEndAnimationComplete
    self.skeleton.AnimationState.Complete = Complete

    self.isPlayEnd = false

    self:TryPlayIdle()
    self.skeleton.AnimationState:ClearTrack(1)

    self:CheckGameEnd()
end

function M:TryPlayIdle()
    local track = self.skeleton.AnimationState:GetCurrent(0)
    local name = FunctionUtil.GetSpineAnimationName(track.Animation)
    if name ~= "IDLE" then
        self:PlayAnimation(0, "IDLE", true)
    end
end

function M:CheckGameEnd()
    if self.isLerpEnd or self.isPlayEnd then
        return
    end

    self.isOnGame = false
    self:SetIKActive(false)
    self.spineInteractive:SetSkinGameState(false)
end

function M:SetSpineInteractive(ins)
    self.spineInteractive = ins
end

function M:StartGame()
    if self.isOnGame then
        return
    end

    self.isOnGame = true
    self.isPlayEnd = false
    self.isOnDrag = false
    self.runTime = 0
    self.isLerpStart = true

    self:TryPlayIdle()
    self:PlayAnimation(1,"PINGUOTANG",false)

    self.elemsBinder.lollypopIK.localPosition = Vector3.zero
    self.elemsBinder.headIK.localPosition = Vector3.zero
    self:SetIKActive(true)
end

function M:PlayAnimation(trackIndex, animationName, loop)
    self.skeleton.AnimationState:SetAnimation(trackIndex, animationName, loop)
end

function M:OnUpdate()
    if self.isLerpEnd then
        self:FollowLollypop()
        return
    end

    if not self.isOnGame or self.isPlayEnd then
        return
    end

    if not self.isOnDrag then
        self.runTime = self.runTime + Time.deltaTime
    end

    if self.runTime >= TIME_OUT then
        self:ReadyEnd()

        local Complete = self.skeleton.AnimationState.Complete
        Complete = Complete + self.OnEndAnimationComplete
        self.skeleton.AnimationState.Complete = Complete

        self:TryPlayIdle()
        self:PlayAnimation(1,"PINGUOTANG2",false)
        return
    end

    if self.isTweenToStart then
        self.isLerpStart = false
        local lollypopIK = self.elemsBinder.lollypopIK
        local pos = Vector3.Lerp(lollypopIK.localPosition, Vector3.zero, LERP_SPEED * Time.deltaTime)

        if Vector3.Distance(pos, Vector3.zero) < 1 then
            pos = Vector3.zero
            self.isTweenToStart = false
        end

        lollypopIK.localPosition = pos
        self:FollowLollypop()
    elseif self.isLerpStart then
        self:FollowLollypop()
    end
end

function M:Destroy()
    UpdateBeat:Remove(self.OnUpdate, self)
    self:OnUnInitEvent()

    if self.isOnGame then
        self.spineInteractive:SetSkinGameState(false)
    end
end

return M