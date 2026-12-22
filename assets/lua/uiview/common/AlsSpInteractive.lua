local M = class()

local BodyPartType  = EnumDefine.BodyPartType
local DefaultBinder = "skeleton"

-- 拖拽部位
local Body2Name = {
    [BodyPartType.Foot]       = "foot",
    [BodyPartType.Buttocks]   = "buttocks",
}

-- 拖拽部位状态
local Body2State = {
    [BodyPartType.Foot]       = 1,
    [BodyPartType.Buttocks]   = 2,
}

function M:ctor(go,parent)
    self.go = go
    self.parent = parent
    self.interactiveModel = nil
    self.elemsBinder = nil
    self.skeleton = nil
    self.spineInteractive = nil
    self.uiCamera = nil
    self.isOnDrag = false
    self.isReset = false
    self.animationTrack = nil
    self.animationTime = 0
    self.isForward = true
    self.isTween = false
    self.targetTrackTimeProgress = 0
    self.roleId = 0
    self.skinId = 0
    self.model = 0
    self.userId = 0
    self.dragRangeConfig = nil
    self.dragRange = nil
    self.isMobile = false
    self:OnInit()
    self:OnInitEvent()
end

function M:OnInit()
    UpdateBeat:Add(self.OnUpdate, self)

    self.interactiveModel = GameModules.ModelMgr:GetModel(EModelType.InteractiveModel)
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.skeleton = self.elemsBinder.skeleton
    self.uiCamera = GameModules.UIMgr:GetCamera()

    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    local hallDiyDesignData = hallDiyDesignModel:GetCurHallDiyDesignData()
    self.roleId = hallDiyDesignData.roleID
    self.skinId = hallDiyDesignData.skinID
    self.model = hallDiyDesignData.model
    self.userId = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()

    self.isMobile = csharp.Application.isMobilePlatform

    self.dragRangeConfig = {
        [BodyPartType.Buttocks] = {
            startPoint = self.elemsBinder.buttocksStart,
            endRange = 0.3,
            min = 0,
            max = self.elemsBinder.buttocksEnd.localPosition.x,
        },
        [BodyPartType.Foot] = {
            startPoint = self.elemsBinder.footStart,
            endRange = 0.55,
            min = self.elemsBinder.footEnd.localPosition.x,
            max = 0,
        },
    }
end

function M:OnInitEvent()
    UITools.AddSelfOnDrag(self, self.go, self.OnDrag,self.OnBeginDrag,self.OnEndDrag)
end

function M:OnDrag(eventData)
    if not self.isOnDrag then
        return
    end

    local worldPos = self:GetTouchWorldPos()

    local pos = self.dragRange.startPoint:InverseTransformPoint(worldPos)
    local progress = Mathf.InverseLerp(self.dragRange.min, self.dragRange.max, pos.x)
    if not self.isForward then
        progress = 1 - progress
    end
    if progress >= 1 then
        self.isOnDrag = false
        self.animationTrack.TimeScale = 1
    else
        self.targetTrackTimeProgress = progress * self.dragRange.endRange
    end
end

function M:OnBeginDrag(eventData)
    if self.isReset or self.spineInteractive.skin_game_playing then
        return
    end

    local state = self.spineInteractive:DisableInterAccordingLevel()
    if state then
        return
    end

    local bodyPart = self:GetTriggerBodyPart()
    if bodyPart == BodyPartType.Other then
        return
    end

    local stage = self:GetAnimationStage()
    if Body2State[bodyPart] == stage then
        return
    end

    self.isForward = bodyPart == BodyPartType.Buttocks
    self:ResetTrack(self.isForward and 1 or 2)
    self.targetTrackTimeProgress = 0

    self.dragRange = self.dragRangeConfig[bodyPart]

    self.isOnDrag = true
    self.isReset = false
    self.isTween = true
    self.spineInteractive:SetSkinGameState(true)
end

function M:OnEndDrag(eventData)
    if not self.isOnDrag then
        return
    end

    self.isOnDrag = false
    self.isReset = true
    self.targetTrackTimeProgress = 0
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnUpdate()
    if not self.isTween then
        return
    end

    local trackTime = self.animationTrack.TrackTime

    if self.isOnDrag then
        self:TweenTrack()
    elseif self.isReset then
        self:TweenTrack()
        if trackTime <= 0 then
            self.isReset = false
            self.isTween = false
            self.skeleton.AnimationState:ClearTrack(1)
            self.spineInteractive:SetSkinGameState(false)
        end
    else
        if trackTime >= self.animationTime then
            self.isTween = false

            self:SetCacheStage(self.isForward and 2 or 1)
            -- 因为穿丝袜和脱丝袜的两个Idle之间融合会导致腿部闪烁，所以要重置轨道同时还原轨道进度，去除掉两个Idle的过渡
            local track = self.skeleton.AnimationState:GetCurrent(0)
            local cutTime = track.TrackTime
            self.skeleton.AnimationState:ClearTracks()
            self.skeleton.AnimationState:SetAnimation(0, self:GetIdleAnim(), true)
            track = self.skeleton.AnimationState:GetCurrent(0)
            track.TrackTime = cutTime
            self.spineInteractive:SetSkinGameState(false)
        end
    end
end

function M:TweenTrack()
    local trackTime = self.animationTrack.TrackTime
    local targetTrackTime = self.targetTrackTimeProgress * self.animationTime
    trackTime = Mathf.Lerp(trackTime, targetTrackTime, 0.1)
    if Mathf.Abs(targetTrackTime - trackTime) <= 0.03 then
        trackTime = targetTrackTime
    end
    self.animationTrack.TrackTime = trackTime
end

function M:SetSpineInteractive(ins)
    self.spineInteractive = ins
end

function M:ResetTrack(stage)
    local animName = stage == 1 and "SIWA" or "SIWA2"
    self.skeleton.AnimationState:SetAnimation(1, animName, false)
    self.animationTrack = self.skeleton.AnimationState:GetCurrent(1)
    self.animationTrack.TimeScale = 0
    self.animationTime = FunctionUtil.GetSpineAnimationDuration2(self.skeleton.AnimationState,animName)
end

function M:GetTouchWorldPos()
    local screenPos = nil
    if self.isMobile then
        if csharp.Input.touchCount <= 0 then
            return
        end
        screenPos = csharp.Input.GetTouch(0).position
    else
        screenPos = csharp.Input.mousePosition
    end
    screenPos.z = 0
    return self.uiCamera:ScreenToWorldPoint(screenPos)
end

function M:GetTriggerBodyPart()
    local bodyPart = BodyPartType.Other
    local worldPos = self:GetTouchWorldPos()
    for partType, partName in pairs(Body2Name) do
        local ployCmp = self.elemsBinder[partName]
        if ployCmp then
            if ployCmp:OverlapPoint(worldPos) then
                bodyPart = partType
                break
            end
        end
    end
    return bodyPart
end

function M:GetAnimationStage()
    return self.interactiveModel:GetAnimationStage(self.userId, self.roleId, self.skinId, self.model, DefaultBinder)
end

function M:SetCacheStage(stage)
    self.interactiveModel:SetCacheInfo(self.userId, self.roleId, self.skinId, self.model, DefaultBinder, "IDLE", stage)
end

function M:GetIdleAnim()
    return self.interactiveModel:GetIdleAnim(self.userId, self.roleId, self.skinId, self.model, DefaultBinder)
end

function M:Destroy()
    UpdateBeat:Remove(self.OnUpdate, self)
    self:OnUnInitEvent()

    self.spineInteractive:SetSkinGameState(false)
    self.skeleton.AnimationState:ClearTrack(1)
end

return M