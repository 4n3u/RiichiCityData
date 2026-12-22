local TimerTable = require "Common/TimerTable"
local M = class()

--instane:视频播放

function M:ctor(go,parent)
    self.go = go
    self.parent = parent
    self.elemsbinder = nil
    self.video_go = nil
    self.timerTable = nil
    self.vd_timer = nil
    self.can_skip = false
    self.is_playing_video = false
    self:Init()
end

function M:Init()
    local elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.elemsbinder = elemsBinder
    self.timerTable = TimerTable.new()
end

function M:Play(video_go,can_skip,time)

    if video_go == nil then
        if self.video_go then
            csharp.GameObject.DestroyImmediate(self.video_go)
            self.video_go = nil
        end
        self.is_playing_video = false
        self.can_skip = true
        self:StopVdTimer()
        return
    end
    --播放视频
    if self.video_go then
        csharp.GameObject.DestroyImmediate(self.video_go)
        self.video_go = nil
    end
    self.can_skip = can_skip 
    self.is_playing_video = true
    local go = FunctionUtil.newObject(video_go,self.elemsbinder.go.transform)
    local player = go:GetComponent(typeof(UnityEngine.Video.VideoPlayer))
    local raw = go:GetComponent(typeof(UnityEngine.UI.RawImage))
    local video_time = time or player.length 
    self:StopVdTimer()
    player.started = player.started + function()
        raw.texture = player.targetTexture
        self:StopVdTimer()
        self.vd_timer = self.timerTable:Append(function ()
            self.is_playing_video = false
            self.can_skip = true
            csharp.GameObject.DestroyImmediate(self.video_go)
            self.video_go = nil
        end, video_time, 1)
    end
    self.video_go = go
    return video_time
end

function M:GetIsPlayingVideo()
    return self.is_playing_video
end

function M:GetCanSkip()
    return self.can_skip
end

function M:StopVdTimer()
    if self.vd_timer then
        self.vd_timer:Stop()
        self.vd_timer = nil
    end
end

function M:Destroy()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    self:StopVdTimer()
end

return M