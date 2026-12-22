local M = class()

--instane:音效师

function M:ctor(go,parent)
    self.go = go
    self.parent = parent
    self.elemsBinder = nil
    self.setting_volume = 0
    self.is_ald_playing = false
    self:Init()
end

function M:Init()
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    local audio_volume = SoundManager.GetVolume(SoundCtrlType.BgMusic)
    csharp.soundMgr:SetSoundVolume(SoundType.StoryBGM, audio_volume)
    self.setting_volume = audio_volume
end

function M:PlayBGM(path,bgm_name,autoPlay,gradually,time,loopStart,loopEnd)

    csharp.DOTween.Kill("pause_bgm_anim_true")
    csharp.DOTween.Kill("pause_bgm_anim_false")
    local audioClip = SoundManager.LoadSoundWithPath(path, bgm_name)
    csharp.soundMgr:PlayAudio(audioClip, SoundType.StoryBGM, true, false,loopStart,loopEnd)
    if autoPlay then
        SoundManager.PauseAudioByType(SoundType.back,true)
        local cur_volume = self.setting_volume
        csharp.soundMgr:SetSoundVolume(SoundType.StoryBGM,0)
        csharp.Util.DOTweenFloatTo(function(x)
            csharp.soundMgr:SetSoundVolume(SoundType.StoryBGM,x)
        end,0,cur_volume,time)
        self.is_ald_playing = true
    else
        csharp.soundMgr:StopAudioByType(SoundType.StoryBGM)
    end
end

function M:PlayEffect(path,eff_name)
    SoundManager.PlayWithPath(path, eff_name, SoundType.UIBg)
end

function M:PauseBGM(flag,gradually,time)

    if flag then
        --暂停
        SoundManager.PauseAudioByType(SoundType.back,true)
        if gradually then
            local cur_volume = self.setting_volume
            csharp.Util.DOTweenFloatTo(function(x)
                csharp.soundMgr:SetSoundVolume(SoundType.StoryBGM,x)
            end,cur_volume,0,time):OnComplete(function ()
                csharp.soundMgr:PauseAudioByType(SoundType.StoryBGM, true)
            end):SetId("pause_bgm_anim_true")
        else
            csharp.soundMgr:PauseAudioByType(SoundType.StoryBGM, true)
        end
    else
        SoundManager.PauseAudioByType(SoundType.back,true)
        --继续
        if gradually then
            local cur_volume = self.setting_volume
            csharp.soundMgr:SetSoundVolume(SoundType.StoryBGM,0)
            if self.is_ald_playing then
                csharp.soundMgr:PauseAudioByType(SoundType.StoryBGM, false)
            else
                csharp.soundMgr:PauseAudioByType(SoundType.StoryBGM, false)
            end
            csharp.Util.DOTweenFloatTo(function(x)
                csharp.soundMgr:SetSoundVolume(SoundType.StoryBGM,x)
            end,0,cur_volume,time):SetId("pause_bgm_anim_false")
        else
            csharp.soundMgr:PauseAudioByType(SoundType.StoryBGM, false)
        end
    end
end

function M:StopBGM()
    SoundManager.PauseAudioByType(SoundType.back,true)
    SoundManager.StopAudioByType(SoundType.StoryBGM)
end

function M:StopEffect()
    SoundManager.StopAudioByType(SoundType.UIBg)
end

function M:Destroy()
    self:StopEffect()
    SoundManager.StopAudioByType(SoundType.StoryBGM)
end


function M:ReSet()


end

return M