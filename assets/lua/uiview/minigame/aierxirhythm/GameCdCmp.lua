
local M = class()
local CdTime = 20

function M:ctor(go,parent)
    self.go          = go
    self.parent      = parent
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.isPause     = false
    self.cur_time    = 0
    self.maxCount    = 0
    self.tapCount    = 0
    self.isTimeOut   = false
    self.combo       = 0
end

function M:SetMaxCount(count)
    local elemsBinder = self.elemsBinder
    self.maxCount = count
    elemsBinder.cdTxt.text = count

end

function M:Start()
    UpdateBeat:Add(self.OnUpdate, self)
end

function M:Pause()
    self.isPause = true
end

function M:KeepGoing()
    self.isPause = false
end

function M:GetIsTimeOut()
    return self.isTimeOut
end

function M:OnUpdate()
    if self.isPause then
        return
    end

    if self.isTimeOut then
        return
    end

    local elemsBinder = self.elemsBinder
    self.cur_time = self.cur_time + Time.deltaTime
    if self.cur_time >= CdTime then
        self.isTimeOut = true
        Event.Brocast(InternalEvt.aierxi_music_game_over)
    else
        local precent = self.cur_time / CdTime
        elemsBinder.cdInner.fillAmount = precent
    end
end

function M:GetCount()
    return math.max(self.maxCount,self.tapCount)
end

function M:ReduceOne()

    local offset = 1
    self.combo = self.combo + 1
    if self.combo >= 30 then
        self.tapCount = self.tapCount + 2
        offset = 2
        if self.maxCount - self.tapCount < 0 then  --不足了
            offset = 1
        end
    else
        self.tapCount = self.tapCount + 1
    end

    local count = math.max(self.maxCount - self.tapCount,0)
    local elemsBinder = self.elemsBinder
    elemsBinder.cdTxt.text = count
    if (self.maxCount - self.tapCount) <= 0 then
        self.isTimeOut = true
        Event.Brocast(InternalEvt.aierxi_music_game_over)
    end
    elemsBinder.skeletonAnim:Play("")
    elemsBinder.skeletonAnim:Play("SkeletonGo_Shake")


    return offset
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:Destroy()
    UpdateBeat:Remove(self.OnUpdate, self)
end

return M