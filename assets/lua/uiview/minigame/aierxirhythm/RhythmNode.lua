local M  = class()

local comobTimeGap = 200
local DestroyDis   = 1500
local cache_vec2   = Vector2.New(0, 0)
local NodeH        = 180

function M:ctor(go)
    self.go                         = go
    self.elemsBinder                = CommonHelper.GetUIElemBinder(go)
    self.transform                  = go.transform
end

function M:Init(trackedEvent,gameController,track,trackId,parent,IsLongNode)
    local elemsBinder              = self.elemsBinder
    self.trackedEvent               = trackedEvent
    self.trackId                    = trackId
    self.IsLongNode                 = IsLongNode
    self.parent                     = parent
    self.track                      = track
    self.gameController             = gameController
    self.endPosition                = 0
    self.is_miss                    = false
    self.is_can_recycle             = false
    self.curMoveDir                 = nil
    self.isTriggerLong              = false
    self.enabled                    = true
    self.nodeType                   = IsLongNode and 1 or 0
    self.hitOffset                  = nil
    self.curHitDelta                = nil
    self.canDestroy                 = false
    self.triggerSampleTime          = 0
    self.triggerCalculateSampleTime = 0
    self.longLenth                  = 0
    self.be_recycle                 = false

    self.curMoveDir = self.track:GetMoveDir()
    self.endPosition = self.track:GetEndLocalPos()
    if self.IsLongNode then
        elemsBinder.startNode:SetActive(true)
        elemsBinder.endNode:SetActive(true)
        elemsBinder.track.gameObject:SetActive(true)
        local time = self.trackedEvent.holdTime / 1000
        local size = elemsBinder.track.sizeDelta
        local lenght = time * self.gameController:GetNodeSpeed() + NodeH
        self.longLenth = lenght
        elemsBinder.track.sizeDelta = cache_vec2:Set(size.x,lenght)
        elemsBinder.startNodeSpr.sprite = self.gameController:GetRedSpr(self.trackId)
        elemsBinder.endNodeSpr.sprite = self.gameController:GetRedSpr(self.trackId)
    else
        elemsBinder.startNodeSpr.sprite = self.gameController:GetGoldSpr(self.trackId)
        elemsBinder.endNodeSpr.sprite = self.gameController:GetGoldSpr(self.trackId)
        elemsBinder.startNode:SetActive(true)
        elemsBinder.endNode:SetActive(false)
        elemsBinder.track.gameObject:SetActive(false)
    end
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:OnUpdate(delta)
    if self.be_recycle then
        return
    end
    self:UpdatePosition(delta)
    self:GetHitOffset()
    self:CheckDestroy()
    self:CheckLongNodeState()
end


function M:IsMissed()

    local is_missed = true
    if self.enabled then
        if  not self.IsLongNode then
            local cur_time = self.gameController:GetDelayedSampleTime()
            local nodeTime = self.trackedEvent.StartSample - self.gameController.hitDelta
            local hitWindow = self.gameController.hitWindowRangeInSamples
            if self.trackedEvent.nodeType == 2 then
                is_missed = cur_time - nodeTime > hitWindow
            else
                is_missed = cur_time - nodeTime > hitWindow
                self.canDestroy = is_missed
            end
        else
            if self.isTriggerLong == false then
                local cur_time = self.gameController:GetDelayedSampleTime() - self.gameController.hitDelta
                local node_time = self.trackedEvent.StartSample
                local end_time = self.trackedEvent.EndSample

                local remainTime = end_time - cur_time
                local totalTime = end_time - node_time
                local percent = remainTime / totalTime
                if percent >= self.gameController:GetPercentMissLongTouch() then
                    is_missed = false
                end
            else
                is_missed = false
            end
        end
    end
    return is_missed 
end

function M:CheckDestroy()
    local maxDis = DestroyDis
    if self.IsLongNode then
        maxDis = self.longLenth + DestroyDis
    end
    if self.endPosition.y - self.transform.localPosition.y >= maxDis then
        self.canDestroy = true
    end
end

function M:UpdatePosition(delta)
    if self.isTriggerLong then
        return
    end
    local dir = self.curMoveDir
    local moveTime = (self.gameController:GetDelayedSampleTime() - self.trackedEvent.StartSample) / 1000
    local dis = moveTime * self.gameController:GetNodeSpeed()
    local pos = self.endPosition + dir * dis
    self.transform.localPosition = pos
end

function M:CanCheckHit()
    local curTime = self.gameController:GetDelayedSampleTime() - self.gameController.hitDelta
    local noteTime = self.trackedEvent.StartSample
    local hitWindow = self.gameController.hitWindowRangeInSamples
    if curTime + hitWindow >= noteTime then
        return true
    end
    return false    
end


function M:CancelHit()
    if self.isTriggerLong then
        local percent = self:GetCurTapLongNodePercent()
        local hitLv= self.gameController:CheckLongHitLv(percent);
        if hitLv ~= 0 then
            self.track:LongNodeHit(hitLv,self)
        else
            self.track:LongNodeHit(0,self)
            self:SetGray();
        end
        self.track:HideLongPress()
        self:StopLongPressAudio()
        self.gameController:OnLongHitCancel(self.trackId)
    end
    self.isTriggerLong = false
end


function M:CheckLongNodeState()

    if self.isTriggerLong then
        local curTime = self.gameController:GetDelayedSampleTime()
        local endTime = self.trackedEvent.EndSample
        self:CalLineLength()
        if curTime >= endTime then
            local percent = self:GetCurTapLongNodePercent()
            self.track:HideLongPress()
            self:StopLongPressAudio()
            local hitLv = self.gameController:CheckLongHitLv(percent)
            self.track:LongNodeHit(hitLv,self)
            self.isTriggerLong = false
            --长按完成结束
            self.gameController:OnLongHitCancel(self.trackId)
        else
            local curTime = self.gameController:GetDelayedSampleTime()
            local passTime = curTime - self.triggerCalculateSampleTime
            if passTime >= comobTimeGap then
                self.triggerCalculateSampleTime = curTime;
            end
        end
    end
end

function M:CalLineLength()
    local elemsBinder = self.elemsBinder
    local remainTime = self.trackedEvent.EndSample - self.gameController:GetDelayedSampleTime() 
    if remainTime > 0 then
        local length = (remainTime  / 1000)   * self.gameController:GetNodeSpeed() + NodeH
        length = math.min(length,self.longLenth)
        local size = elemsBinder.track.sizeDelta
        elemsBinder.track.sizeDelta = cache_vec2(size.x,length)
    end
end

function M:TriggerLongNode()
    self.curHitDelta = self.hitOffset
    self.isTriggerLong = true
    self.triggerSampleTime = self.gameController:GetDelayedSampleTime()
    self.triggerCalculateSampleTime = self.triggerSampleTime
    self.track:ShowLongPress()
    self.gameController:OnLongHitStart(self.trackId)
end

function M:IsNoteHittable()
    local hitLevel = self.gameController:CheckHitLv(self.hitOffset)
    return hitLevel
end

function M:ContinuousHit()
    

end

function M:GetNodeType()
    return self.nodeType
end

function M:GetHitOffset()
    local curTime = self.gameController:GetDelayedSampleTime() - self.gameController.hitDelta;
    local noteTime = self.trackedEvent.StartSample
    self.hitOffset = noteTime - curTime
    return self.hitOffset
end

function M:GetCurTapLongNodePercent()
    local curTime = self.gameController:GetDelayedSampleTime()
    local passTime = curTime - self.triggerSampleTime
    local noteTime = self.trackedEvent.StartSample
    local endTime = self.trackedEvent.EndSample
    local totalTime = endTime - noteTime
    local percent = passTime / totalTime
    return percent
end

function M:GetPosition()
    return self.transform.position
end

function M:SetParent(root)
    self.transform.parent = root
end

function M:SetGray()


end

function M:StopLongPressAudio()
    

end

function M:Dispose()
    self.be_recycle = true
    self.track:CacheNode(self)
end

function M:Destroy()
    



end

return M
