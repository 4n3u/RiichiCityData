local M = class()
local TimerTable   = require "Common/TimerTable"

--instane:DR 音效

function M:ctor(go,parent)
    self.go = go
    self.parent = parent
    self.audio = nil
    self.timerTable  = nil
    self:Init()
end

function M:Init()
    local ele = CommonHelper.GetUIElemBinder(self.go)
    self.audio = ele.audio
    self.timerTable = TimerTable.new()
end

function M:PlayBGM(bgm_name)
    if not SoundManager.IsPlayActBgMusic(bgm_name) then
        SoundManager.PlayWithPath("discussion", bgm_name, SoundType.back, true)
    end
end

function M:PlaySoundEff(type_name)
    if type_name == "" then
        return
    end
    SoundManager.PlayWithPath("discussion", type_name, SoundType.UI)
end

function M:PlaySoundEffDelay(time,type_name)
    if type_name == "" then
        return
    end
    self.timerTable:Append(function ()
        SoundManager.PlayWithPath("discussion", type_name, SoundType.GameAct)
    end,time,1)
end

function M:PlayVoice(cfg)
    if cfg.role == nil or cfg.voice == nil or cfg.voice == "" then
        return
    end
    local audioClip = SoundManager.LoadSoundWithPath(tostring(cfg.role),cfg.voice)
    if audioClip then
        self.audio:Stop()
        self.audio.clip = audioClip
        self.audio.volume = SoundManager.GetVolume(SoundCtrlType.Audio)
        self.audio:Play()
    end
end

function M:SetAccelerate(speed)
    self.audio.pitch = speed or 1
end

function M:Destory()

    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end

end

return M