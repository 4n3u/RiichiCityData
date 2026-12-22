--[[
--  File Name: SoundManager
--  Description: 音效控制层的总管理器
--]]
require "Common/define"

SoundManager = {}
local csharp = csharp
local PlayerPrefs = csharp.PlayerPrefs

local this = SoundManager
local soundList = {} -- 音效列表
local path_to_sound_list = {}

local SoundSceneType =
{
    Hall=1,--局外音效
    Game=2,--局内音效
}
--[[
    SoundCtrlType为可以
    value为{volume = 0.5, toggle = true}
    volue:音量大小， toogle：音量开关
]]

local sound_volume_config

--具体角色的音效控制
local role_volume_config

function SoundManager.Init()
    ---@type UnityEngine.GameObject
    this.mSoundMgrGo = csharp.GameObject.Find("SoundManager");
    if this.mSoundMgrGo ~= nil then
        this.mBgmAudioSource = this.mSoundMgrGo:GetComponent("AudioSource");
    end
    if csharp.PlayerPrefs.HasKey(PrefsKey.SOUND_VOLUME) then
        local sound_volume_str = csharp.PlayerPrefs.GetString(PrefsKey.SOUND_VOLUME, "")
        if sound_volume_str ~= nil and sound_volume_str ~= "" then
            sound_volume_config = Json.decode(sound_volume_str)
        end
    end

    if csharp.PlayerPrefs.HasKey(PrefsKey.ROLE_VOLUME) then
        local role_volume_str = csharp.PlayerPrefs.GetString(PrefsKey.ROLE_VOLUME, "")
        if role_volume_str ~= nil and role_volume_str ~= "" then
            role_volume_config = Json.decode(role_volume_str)
        end
    end

    if sound_volume_config == nil then
        sound_volume_config = {}
        for _, key in pairs(SoundCtrlType) do
            sound_volume_config[key] = { volume = 0.8, toggle = true}
        end
        this.SaveVolumeConfig()
    else
        local isSave = false;
        for _, key in pairs(SoundCtrlType) do
            if sound_volume_config[key] == nil then
                sound_volume_config[key] = { volume = 0.8, toggle = true}
                isSave = true;
            end
        end
        if isSave then
            this.SaveVolumeConfig()
        end
    end

    if role_volume_config == nil then
        role_volume_config = {}
    end

    for soundType, soundCtrlType in pairs(SoudTypeToCtrlType) do
        csharp.soundMgr:SetSoundVolume(soundType, this.GetVolume(soundCtrlType))
    end
    ---@type ResourceLoadModel
    this.resourceLoaderModel = GameModules.ModelMgr:GetModel(EModelType.ResourceLoadModel)
    this.defaultBgMusic = {
        [SoundType.BackLiZhi]="bgm_lizhi_default",
        [SoundType.back]="bgm_hall_default_renew",
        [SoundType.BackZhanDou]="bgm_rank_default_renew",
    }
    return this
end

--获取当前音效场景
function SoundManager.GetSoundSceneType( ... )
    local curProceType = GameModules.ProceMgr.readyProce;
    --补充
    if UIHelper.IsViewShow(UIViewDef.SkillMahjongRoom) then
        return SoundSceneType.Game,curProceType;
    end
    if curProceType == nil or curProceType == EProceStateType.Login
     or curProceType == EProceStateType.Hall or curProceType == EProceStateType.Lottery or curProceType == EProceStateType.Guide then--局外
        return SoundSceneType.Hall,curProceType;
    end
    return SoundSceneType.Game,curProceType;
end

function SoundManager.IsLogin()
    local curProceType = GameModules.ProceMgr.readyProce
    return curProceType == EProceStateType.Login
end


function SoundManager.SaveVolumeConfig()
    local sound_volume_str = Json.encode(sound_volume_config)
    csharp.PlayerPrefs.SetString(PrefsKey.SOUND_VOLUME, sound_volume_str)
end

function SoundManager.SaveRoleVolumeConfig()
    local role_volume_str = Json.encode(role_volume_config)
    csharp.PlayerPrefs.SetString(PrefsKey.ROLE_VOLUME, role_volume_str)
end

function SoundManager.UpdateVolume(sound_ctrl_type, volume)
    if volume == nil then
        logError("UpdateVolume volume is nil %s", sound_ctrl_type)
        return
    end
    this.GetVolumeCfgItem(sound_ctrl_type).volume = volume
    this.SaveVolumeConfig()

    for soundType, soundCtrlType in pairs(SoudTypeToCtrlType) do
        if soundCtrlType == sound_ctrl_type then
            csharp.soundMgr:SetSoundVolume(soundType, this.GetVolume(sound_ctrl_type))
        end
    end
end

function SoundManager.UpdateGameVolume(sound_ctrl_type, volume)
    if volume == nil then
        logError("UpdateVolume volume is nil %s", sound_ctrl_type)
        return
    end
    for soundType, soundCtrlType in pairs(SoudTypeToCtrlType) do
        if soundCtrlType == sound_ctrl_type then
            csharp.soundMgr:SetSoundVolume(soundType, this.GetVolume(sound_ctrl_type))
        end
    end
end

function SoundManager.UpdateVolumeToggle(sound_ctrl_type, toggle)
    this.GetVolumeCfgItem(sound_ctrl_type).toggle = toggle
    this.SaveVolumeConfig()
    for soundType, soundCtrlType in pairs(SoudTypeToCtrlType) do
        if soundCtrlType == sound_ctrl_type then
            csharp.soundMgr:SetSoundVolume(soundType, this.GetVolume(sound_ctrl_type))
        end
    end
    --开启立直音乐的时候检测开启立直BGM
    if sound_ctrl_type == SoundCtrlType.BgLiZhiMusic and toggle == true then
        if this.curLizhiCache then 
            --fix:如果没有播放，就播放。（否则调整音量会不断重复播放）
            if not this.IsPlayBgMusic(this.curLizhiCache) then
                SoundManager.PlayLizhiCacheMusic()
            else
                --重新关闭其他音效
                csharp.soundMgr:StopAudioByType(SoundType.back)
                csharp.soundMgr:StopAudioByType(SoundType.BackZhanDou)
            end 
        end 
    end
end

function SoundManager.DisableAllSound(b)
    for soundType, soundCtrlType in pairs(SoudTypeToCtrlType) do
        if b then
            csharp.soundMgr:SetSoundVolume(soundType, 0)
        else
            csharp.soundMgr:SetSoundVolume(soundType, this.GetVolume(soundCtrlType))
        end
    end
end

function SoundManager.GetVolume(sound_ctrl_type)
    --总音量关闭了，则关闭
    local all_cfg_item = sound_volume_config[SoundCtrlType.AllSound]
    if not all_cfg_item.toggle then
        return 0
    end

    local cfg_item = this.GetVolumeCfgItem(sound_ctrl_type)
    if not cfg_item.toggle then
        return 0
    end
    local offset_val = 1
    --这里需要考虑当前的角色音量播放逻辑
    if sound_ctrl_type == SoundCtrlType.Voice or sound_ctrl_type == SoundCtrlType.VoiceOut then
        if this.cache_role_volume_id then
            local volume_cfg_item = this.GetRoleVolumeCfgItem(this.cache_role_volume_id)
            if not volume_cfg_item.toggle then
                offset_val = 0
            else
                offset_val = volume_cfg_item.volume
            end
        end
    end
    return cfg_item.volume * all_cfg_item.volume * offset_val
end

function SoundManager.GetVolumeCfgItem(sound_ctrl_type)
    local volume_cfg_item = sound_volume_config[sound_ctrl_type]
    if volume_cfg_item == nil then
        volume_cfg_item = { volume = 0.8, toggle = true}
        sound_volume_config[sound_ctrl_type] = volume_cfg_item
    end
    return volume_cfg_item
end

function SoundManager.UpdateRoleVolume(volume_id, volume)
    local volume_cfg_item = this.GetRoleVolumeCfgItem(volume_id)
    volume_cfg_item.volume = volume
    this.SaveRoleVolumeConfig()
    -- shit code
    --当前的播放id 等于更新音量的id 才会真的去更新音量
    if this.cache_role_volume_id == volume_id then
        local aim_ctrl_type = SoundCtrlType.Voice
        local soundSceneType = this.GetSoundSceneType();
        if soundSceneType == SoundSceneType.Hall then
            aim_ctrl_type = SoundCtrlType.VoiceOut
        end
        local volume =  this.GetVolume(aim_ctrl_type)
        for k,v in pairs(SoudTypeToCtrlType or {}) do
            if v == aim_ctrl_type then
               csharp.soundMgr:SetSoundVolume(k,volume)
            end
        end
    end
end

function SoundManager.UpdateRoleVolumeToggle(volume_id, toggle)
    local volume_cfg_item = this.GetRoleVolumeCfgItem(volume_id)
    volume_cfg_item.toggle = toggle
    this.SaveRoleVolumeConfig()
   -- shit code
    --当前的播放id 等于更新音量的id 才会真的去更新音量
    if this.cache_role_volume_id == volume_id then
        local aim_ctrl_type = SoundCtrlType.Voice
        local soundSceneType = this.GetSoundSceneType();
        if soundSceneType == SoundSceneType.Hall then
            aim_ctrl_type = SoundCtrlType.VoiceOut
        end
        local volume =  this.GetVolume(aim_ctrl_type)
        for k,v in pairs(SoudTypeToCtrlType or {}) do
            if v == aim_ctrl_type then
               csharp.soundMgr:SetSoundVolume(k,volume)
            end
        end
    end
end


function SoundManager.GetRoleGlobalVolume(ctrl_type)
     --总音量关闭了，则关闭
     local all_cfg_item = sound_volume_config[SoundCtrlType.AllSound]
     if not all_cfg_item.toggle then
         return 0,0
     end
     local scene_cfg_item
     local soundSceneType = this.GetSoundSceneType();
     if ctrl_type == nil then
        if soundSceneType == SoundSceneType.Hall then--局外角色
            scene_cfg_item = sound_volume_config[SoundCtrlType.VoiceOut]
        else--局内角色
            scene_cfg_item = sound_volume_config[SoundCtrlType.Voice]
        end
     else
        scene_cfg_item = sound_volume_config[ctrl_type]
     end

     if scene_cfg_item == nil then
         scene_cfg_item = { volume = 0.8, toggle = true}
     end
     if not scene_cfg_item.toggle then
         return 0,0
     end   
    return all_cfg_item.volume,scene_cfg_item.volume
end

--角色结合皮肤形态组合而成的音量控制id
function SoundManager.GetRoleVolume(role_id,skin_id,model)
    local all_volume,scene_volume = this.GetRoleGlobalVolume()
    local volume_id = this.GetRoleVolumeCtrlId(role_id,skin_id,model)    
    local volume_cfg_item = this.GetRoleVolumeCfgItem(volume_id)
    if not volume_cfg_item.toggle then
        return 0,volume_id
    end
    return volume_cfg_item.volume * all_volume * scene_volume,volume_id
end

function SoundManager.GetRoleVolumeByCtrlId(volume_id,ctrl_type)
    local all_volume,scene_volume = this.GetRoleGlobalVolume(ctrl_type)
    local volume_cfg_item = this.GetRoleVolumeCfgItem(volume_id)
    if not volume_cfg_item.toggle then
        return 0
    end
    return volume_cfg_item.volume * all_volume * scene_volume
end

--这里找角色的音量控制id
function SoundManager.GetRoleVolumeCtrlId(role_id,skin_id,model)
    
    local skin_class_volume_id = nil
    local model_class_volume_id = nil
    local volume_cfg = Configuration.role_volume_config[role_id]

    if volume_cfg == nil then
        volume_cfg = Configuration.role_volume_config[10001]
    end

    local default_class_volume_id = volume_cfg[1] and volume_cfg[1].volume_id or nil
    for k, v in ipairs(volume_cfg or {}) do
        if #v.distinguish_skin > 0 then
            for _,skinid in pairs(v.distinguish_skin or {}) do
               if skinid == skin_id then
                 skin_class_volume_id = v.volume_id
               end
            end
        end
        if #v.distinguish_model > 0 then
           for _,_model in pairs(v.distinguish_model or {}) do
             if _model == model then
                 model_class_volume_id = v.volume_id
             end
           end
        end
    end

    if skin_class_volume_id then
        return skin_class_volume_id
    end
    if model_class_volume_id then
        return model_class_volume_id
    end
    if default_class_volume_id then
        return default_class_volume_id
    end
    return "volume_10001"
end

--获取对局音量设置
function SoundManager.GetOperVolume()
     --总音量关闭了，则关闭
     local all_cfg_item = sound_volume_config[SoundCtrlType.AllSound]
     if not all_cfg_item.toggle then
         return 0
     end
    local oper_cfg_item = sound_volume_config[SoundCtrlType.Voice]
    if not oper_cfg_item.toggle then
        return 0
    end
    return oper_cfg_item.volume * all_cfg_item.volume
end

function SoundManager.GetRoleVolumeCfgItem(volume_id)
    
    local volume_cfg_item
    for _, cfg_item in ipairs(role_volume_config) do
        if cfg_item.volume_id == volume_id then
            volume_cfg_item = cfg_item
        end
    end
    if volume_cfg_item == nil then
        volume_cfg_item = {volume = 0.8, toggle = true,volume_id = volume_id}
        table.insert(role_volume_config, volume_cfg_item)
    end
    return volume_cfg_item
end

function SoundManager.StopAudioById(id)
    csharp.soundMgr:StopAudio(id)
end

function SoundManager.StopAudioByName(audioName)
    csharp.soundMgr:StopAudio(audioName)
end

function SoundManager.StopAudioByType(soundType)
    csharp.soundMgr:StopAudioByType(soundType)
end

function SoundManager.PauseAudioById(id, isPause)
    csharp.soundMgr:PauseAudio(id, isPause)
end

function SoundManager.PauseAudioByName(audioName, isPause)
    csharp.soundMgr:PauseAudio(audioName, isPause)
end

function SoundManager.PauseAudioByType(soundType, isPause)
    csharp.soundMgr:PauseAudioByType(soundType, isPause)
end

-- 设置音量
function SoundManager.SetAudioValue(audioname, value)
    csharp.soundMgr:SetAudioValue(audioname, value)
end

-- 播放音效
function SoundManager.Play(soundName, soundType, loop, wait, bundle,startTime,endTime)
    if loop == nil then
        loop = false;
    end
    if wait == nil then
        wait = true;
    end
    if startTime == nil then
        startTime = 0;
    end
    if endTime == nil then
        endTime = 0;
    end
    local audioClip = this.GetSound(soundName, bundle)
    if audioClip ~= nil then
        local id = csharp.soundMgr:PlayAudio(audioClip, soundType, loop, wait,startTime,endTime)
        return this.PlayReturn(audioClip, id)
    else
        logError(tostring(soundName) .. "is nil")
    end
    return this.PlayReturn()
end

function SoundManager.PlayLizhiCacheMusic()
    if this.curLizhiCache then
        return SoundManager.PlayBgMusic(this.curLizhiCache)
    end
    return SoundManager.PlayReturn()
end

--[[
    播放背景音乐
    立直音乐也属于背景音乐，但是音量是需要单独控制的， 所以独立出AudioSource处理
]]
function SoundManager.PlayBgMusic(name,startTime,endTime)

    GameHelper.StopHallBGMTimer() --停止播放背景音乐的时候默认停止大厅bgm的循环
    GameHelper.StopRankBGMTimer()

    --设置当前的clip到淡出的as里
    local soundSceneType  = this.GetSoundSceneType()
    local length, audioClip, id = SoundManager.PlayReturn()
    if startTime == nil or endTime == nil  then
        --设置循环
        local loop_cfg = Configuration.bgm_loop_config[name]
        if loop_cfg then
            startTime = loop_cfg.startTime
            endTime = loop_cfg.endTime
        else
            startTime = 0
            endTime = 0
        end
    end

    local to_ctrl = SoundCtrlType.BgMusic
    local fade_data = {flag = false,time = 0,name = "",volume = 0}
    local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    local is_lizhi =  bagpackModel:CheckIsLizhiBgm(name)
    if is_lizhi then
        this.curLizhiCache = name
    else
        this.curLizhiCache = nil
    end
    if this.curloopAudio ~= nil then
        this.curloopAudio.clip = nil;
        this.curloopAudio = nil;
    end

    local soundSceneType,proce = this.GetSoundSceneType()
    if soundSceneType == SoundSceneType.Hall and proce ~= EProceStateType.Login then
        --获取上一个bgm的播放进度
        if this.cacheBgmClip and this.cacheBgmClip.name then
            if this.tweener then
                --上一个淡入淡出没有完成？
                this.tweener:Kill()
                this.fadeAs.clip = nil
                this.fadeAs = nil
                this.tweener = nil
            end
            local bgmas = this.getAudioSourceByAudioName(this.cacheBgmClip.name)
            if bgmas then
                fade_data.flag = true
                fade_data.time = bgmas.time
                fade_data.name = this.cacheBgmClip.name
            end
        end
    end

    local all_volume_cfg_item = SoundManager.GetVolumeCfgItem(SoundCtrlType.BgLiZhiMusic)
    local is_login = SoundManager.IsLogin()
    if is_lizhi and (not is_login) then
        SoundManager.StopAudioByType(SoundType.BackLiZhi)
        if not this.IsAudioExists(name) then
            name = this.defaultBgMusic[SoundType.BackLiZhi];
        end
        length, audioClip, id = SoundManager.Play(name, SoundType.BackLiZhi, true)
        if audioClip == nil then
            return;
        end
        if all_volume_cfg_item.toggle then 
            csharp.soundMgr:StopAudioByType(SoundType.back)
            csharp.soundMgr:StopAudioByType(SoundType.BackZhanDou)
        end
    
        --记录当前播放的bgm
        this.cacheBgmClip = {
            type = SoundType.BackLiZhi,
            name = audioClip.name,
        }
        if fade_data.flag then
            csharp.soundMgr:SetSoundVolume(SoundType.BackLiZhi, 0)
        end
        to_ctrl = SoundCtrlType.BgLiZhiMusic
    else
        local soundSceneType = this.GetSoundSceneType();
        if soundSceneType == SoundSceneType.Game then
            SoundManager.StopAudioByType(SoundType.BackZhanDou)
            if not this.IsAudioExists(name) then
                name = this.defaultBgMusic[SoundType.BackZhanDou];
            end
            length, audioClip, id = SoundManager.Play(name, SoundType.BackZhanDou, true,true,nil,startTime,endTime)
            csharp.soundMgr:StopAudioByType(SoundType.back)
        else
            if not this.IsAudioExists(name) then
                name = this.defaultBgMusic[SoundType.back];
            end
            length, audioClip, id = SoundManager.Play(name, SoundType.back, true,true,nil,0,0)
            if audioClip == nil then
                return;
            end
            if startTime > 0 and endTime > 0 then
                this.AddLoopAudio(audioClip, startTime, endTime, length);
            end
            csharp.soundMgr:StopAudioByType(SoundType.BackZhanDou)
            this.cacheBgmClip = {
                type = SoundType.back,
                name = audioClip.name,
                ctrl = SoundCtrlType.BgMusic,
            }
            if fade_data.flag then
                csharp.soundMgr:SetSoundVolume(SoundType.back, 0)
            end
        end
        to_ctrl = SoundCtrlType.BgMusic
        csharp.soundMgr:StopAudioByType(SoundType.BackLiZhi)
    end

    if fade_data.flag then
        if this.cacheBgmClip then
            SoundManager.Play(fade_data.name, SoundType.BgmFadeOut, true)
            local fadeas = this.getAudioSourceByAudioName(fade_data.name)
            if fadeas then
                local ctrl_volume = SoundManager.GetVolume(to_ctrl)
                fadeas.time = fade_data.time
                fadeas.volume = ctrl_volume
                this.fadeAs = fadeas
                this.tweener = csharp.Util.DOTweenFloatTo(function(x)
                    fadeas.volume = x
                    csharp.soundMgr:SetSoundVolume(SoundType.back, ctrl_volume - x)
                end,ctrl_volume,0,1):OnComplete(function ()
                    fadeas.clip = nil
                    this.tweener = nil
                    this.fadeAs = nil
                end)
            end
        end
    end
    return length, audioClip, id
end

function SoundManager.AddLoopAudio( clip, startTime, endTime, totalTime)
    this.curloopAudio = {};
    this.curloopAudio.clip = clip;
    this.curloopAudio.startTime = startTime;
    this.curloopAudio.endTime = endTime;
    this.curloopAudio.totalTime = totalTime;
    this.curloopAudio.startPlayTime = Time.realtimeSinceStartup;
end

function SoundManager.OnUpdate()
    if this.curloopAudio ~= nil then
        if this.curloopAudio.clip ~= nil and this.mBgmAudioSource ~= null and this.mBgmAudioSource.isPlaying then
            local passTime = Time.realtimeSinceStartup - this.curloopAudio.startPlayTime;
            if passTime >= this.curloopAudio.totalTime then
                if this.mBgmAudioSource.clip == this.curloopAudio.clip then
                    this.curloopAudio.totalTime = this.curloopAudio.endTime - this.curloopAudio.startTime;
                    this.curloopAudio.startPlayTime = Time.realtimeSinceStartup;
                    this.mBgmAudioSource.time = this.curloopAudio.startTime;
                    this.mBgmAudioSource:Play();
                    this.mBgmAudioSource.time = this.curloopAudio.startTime;
                    this.mBgmAudioSource:Play();
                else
                    this.curloopAudio.clip = null;
                end
            end
        end
    end
end

function SoundManager.GetBgmAudioSource()
    return this.mBgmAudioSource
end

function SoundManager.PauseBg()
    if this.mBgmAudioSource then
        this.mBgmAudioSource:Pause();
    end
end

function SoundManager.ContinueBg()
    if this.mBgmAudioSource then
        this.mBgmAudioSource:Play();
    end
end

function SoundManager.PlayPreMusic(name)
    GameHelper.StopHallBGMTimer()
    SoundManager.StopAudioByType(SoundType.back)
    local all_volume_cfg_item = SoundManager.GetVolumeCfgItem(SoundCtrlType.AllSound)
    csharp.soundMgr:SetSoundVolume(SoundType.PreVoice, all_volume_cfg_item.volume)
    return SoundManager.Play(name, SoundType.PreVoice, true)
end

function SoundManager.PlayBgMusicWithPath(path, name)
    local length, audioClip, id = SoundManager.PlayReturn()
    local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    local is_lizhi = bagpackModel:CheckIsLizhiBgm(name)
    if is_lizhi then
        SoundManager.StopAudioByType(SoundType.BackLiZhi)
        length, audioClip, id = SoundManager.PlayWithPath(path, name, SoundType.BackLiZhi, true)
        csharp.soundMgr:StopAudioByType(SoundType.back)
        csharp.soundMgr:StopAudioByType(SoundType.BackZhanDou)
    else
        local soundSceneType = this.GetSoundSceneType();
        if soundSceneType == SoundSceneType.Game then
            SoundManager.StopAudioByType(SoundType.BackZhanDou)
            length, audioClip, id = SoundManager.PlayWithPath(path, name, SoundType.BackZhanDou, true)
            csharp.soundMgr:StopAudioByType(SoundType.back)
        else
            length, audioClip, id = SoundManager.PlayWithPath(path, name, SoundType.back, true)
            csharp.soundMgr:StopAudioByType(SoundType.BackZhanDou)
        end
        csharp.soundMgr:StopAudioByType(SoundType.BackLiZhi)
    end
    return length, audioClip, id
end

--[[
    播放活动背景音乐
   --不管什么音源，SoundType  = back
]]
function SoundManager.PlayActBgMusic(name)
    GameHelper.StopHallBGMTimer()
    csharp.soundMgr:StopAudioByType(SoundType.BackLiZhi)
    csharp.soundMgr:StopAudioByType(SoundType.BackZhanDou)
    return SoundManager.Play(name, SoundType.back, true)
end

function SoundManager.IsPlayActBgMusic(audioname)

    return SoundManager.IsPlayAudio(SoundType.back, audioname)
end
----
function SoundManager.StopBgMusic()
    SoundManager.StopAudioByType(SoundType.back)
    SoundManager.StopAudioByType(SoundType.BackLiZhi)
    SoundManager.StopAudioByType(SoundType.BackZhanDou)
    --清掉这个缓存
    this.curLizhiCache = nil
end

function SoundManager.IsPlayAudio(soundType, audioname)
    return csharp.soundMgr:IsPlayAudio(soundType, audioname)
end

function SoundManager.IsPlayBgMusic(audioname)
    local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    local is_lizi = bagpackModel:CheckIsLizhiBgm(audioname)
    if is_lizi then
        return SoundManager.IsPlayAudio(SoundType.BackLiZhi, audioname)
    else
        return SoundManager.IsPlayAudio(SoundType.back, audioname) or SoundManager.IsPlayAudio(SoundType.BackZhanDou, audioname)
    end
end

-- 预加载音效
function SoundManager.PerLoadSound(soundNameList, bundle)
    for i = 0, #soundNameList do
        local soundName = soundNameList[i].resname
        this.AddSound(soundName, bundle)
    end
end

function SoundManager.IsAudioExists(soundName,needLoad,callBack)
    local tmpPath = EResType.Audio .. "/" .. soundName
    local bundle_name = string.lower(tmpPath);
    local result = not this.resourceLoaderModel:CheckResNeedLoad(bundle_name);
    if needLoad and result == false then
        this.resourceLoaderModel:LoadBaseRes({bundle_name},callBack)
    end
    return result
end

-- 添加音效--
function SoundManager.AddSound(soundName, bundle,showLoadingUI)
    local soundObj = GameModules.ResMgr:LoadAudio(soundName,showLoadingUI)
    if soundObj ~= nil then
        soundList[soundName] = soundObj
    else
        logError("sound: %s is  nil ", soundName)
    end
end

-- 获取音效--
function SoundManager.GetSound(soundName, bundle)
    if soundList[soundName] then
        return soundList[soundName]
    else
        this.AddSound(soundName, bundle)
        return soundList[soundName]
    end
end

---@param showLoadingUI true 显示加载界面 2 不显示错误提示
function SoundManager.AddSoundWithPath(path, soundName,showLoadingUI)
    local soundObj = GameModules.ResMgr:LoadAudioWithPath(path, soundName,showLoadingUI)
    if soundObj ~= nil then
        local sound_list =  path_to_sound_list[path]
        if sound_list == nil then
            sound_list = {}
            path_to_sound_list[path] = sound_list
        end
        sound_list[soundName] = soundObj
        return soundObj
    else
        if not showLoadingUI and showLoadingUI ~= 2 then
            logError("AddSoundWithPath: %s/%s is  nil ", path, soundName)
        end
    end
end

-- 获取音效--
function SoundManager.LoadSoundWithPath(path, soundName,showLoadingUI)
    local sound_list =  path_to_sound_list[path]
    if sound_list ~= nil then
        if sound_list[soundName] then
            return sound_list[soundName]
        end
    end
    return this.AddSoundWithPath(path, soundName,showLoadingUI)
end

function SoundManager.Clear()
    csharp.soundMgr:StopAll()
    soundList = {}
end

--加载所有未完成的， 以避免卸载AB后报错
function SoundManager.LoadOverAll()
    csharp.soundMgr:LoadAll()
end

local EMjFangType = EMjFangType
local fan_type_to_audio_name = {

    [EMjFangType.fangTypeYiPaiZhong]          = 1005,
    [EMjFangType.fangTypeYiPaiBai]            = 1006,
    [EMjFangType.fangTypeYiPaiFa]             = 1007,
    [EMjFangType.fangTypeDuanYaoJiu]          = 1012,
    [EMjFangType.fangTypeYiBeiKou]            = 1013,
    [EMjFangType.fangTypePingHe]              = 1014,
    [EMjFangType.fangTypeHuiQuanDaiYaoJiu]    = 1015,
    [EMjFangType.fangTypeYiQiTongGuan]        = 1016,
    [EMjFangType.fangTypeSanSeTongShui]       = 1017,
    [EMjFangType.fangTypeSanSeTongKe]         = 1018,
    [EMjFangType.fangTypeSanGangZi]           = 1019,
    [EMjFangType.fangTypeDuiDuiHe]            = 1020,
    [EMjFangType.fangTypeSanAnKe]             = 1021,
    [EMjFangType.fangTypeXiaoSanYuan]         = 1022,
    [EMjFangType.fangTypeHuiYaoJiu]           = 1023,
    [EMjFangType.fangTypeQiDuiZi]             = 1024,
    [EMjFangType.fangTypeChunQuanDaiYaoJiu]   = 1025,
    [EMjFangType.fangTypeHuiYiSe]             = 1026,
    [EMjFangType.fangTypeErBeiKou]            = 1027,
    [EMjFangType.fangTypeQingYiSe]            = 1028,
    [EMjFangType.fangTypeMenQingZiMO]         = 1029,
    [EMjFangType.fangTypeYiFa]                = 1030,
    [EMjFangType.fangTypeQiangGang]           = 1031,
    [EMjFangType.fangTypeLingShangKaihua]     = 1032,
    [EMjFangType.fangTypeHaiDiLaoYue]         = 1033,
    [EMjFangType.fangTypeHeDiLaoYu]           = 1034,
    [EMjFangType.fangTypeTianHe]              = 1035,
    [EMjFangType.fangTypeDiHe]                = 1036,
    [EMjFangType.fangTypeRenHe]               = 1037,
    [EMjFangType.fangTypeDaSanYuan]           = 1038,
    [EMjFangType.fangTypeSiAnKe]              = 1039,
    [EMjFangType.fangTypeSiAnKeDan]           = 1040,
    [EMjFangType.fangTypeZiYiSe]              = 1041,
    [EMjFangType.fangTypeLvYiSe]              = 1042,
    [EMjFangType.fangTypeChunLvYiSe]          = 1043,
    [EMjFangType.fangTypeQingLaoTou]          = 1044,
    [EMjFangType.fangTypeGuoShiWuShuang]      = 1045,
    [EMjFangType.fangTypeGuoShiWuShuang13]    = 1046,
    [EMjFangType.fangTypeDaSiXi]              = 1047,
    [EMjFangType.fangTypeXiaoSiXi]            = 1048,
    [EMjFangType.fangTypeSiGangZi]            = 1049,
    [EMjFangType.fangTypeJiuLianBaoDeng]      = 1050,
    [EMjFangType.fangTypeChunaJiuLianBaoDeng] = 1051,
    [EMjFangType.fangTypeBaLianZhuang]        = 1052,
    --[EMjFangType.fangTypeLiuJuManGuan]      = 1102,
    [EMjFangType.fangTypeLiZhi]               = 1123,
    [EMjFangType.fangTypeShuangLiZhi]         = 1124,
    [EMjFangType.fangTypeKaiShuangLiZhi]      = "2003_3",
    [EMjFangType.fangTypeKaiLiZhi]            = 1125,
    [EMjFangType.fangTypeKaiYiMan]            = 1125,

    [EMjFangType.fangTypeYanFan]              = 1053, -- 燕返
    [EMjFangType.fangTypeGangZhen]            = 1054, -- 杠振
    [EMjFangType.fangTypeTuiBuDao]            = 1072, -- 推不倒
    [EMjFangType.fangTypeTaiLuo]              = 1056, -- 十二抬落
    [EMjFangType.fangTypeChiSanSe]            = 1055, -- 赤三色
    [EMjFangType.fangTypeWuMenQi]             = 1059, -- 五门齐
    [EMjFangType.fangTypeSanSeTongGuan]       = 1061, -- 三色通贯
    [EMjFangType.fangTypeSanLianKe]           = 1057, -- 三连刻
    [EMjFangType.fangTypeYiSeSanShun]         = 1060, -- 一色三顺
    [EMjFangType.fangTypeSiLianKe]            = 1062, -- 四连刻
    [EMjFangType.fangTypeYiSeSiShun]          = 1063, -- 一色四顺
    [EMjFangType.fangTypeHongKongQue]         = 1064, -- 红孔雀
    [EMjFangType.fangTypeHongYiDian]          = 1065, -- 红一点
    [EMjFangType.fangTypeHeiYiSe]             = 1066, -- 黑一色
    [EMjFangType.fangTypeDaCheLun]            = 1067, -- 大车轮
    [EMjFangType.fangTypeDaShuLin]            = 1068, -- 大数邻
    [EMjFangType.fangTypeDaZhuLin]            = 1069, -- 大竹林
    [EMjFangType.fangTypeShiShangSanNian]     = 1070, -- 石上三年
    [EMjFangType.fangTypeShiSanBuDa]          = 1071, -- 十三不搭
    [EMjFangType.fangTypeBaLianZhuang]        = 1052, -- 八连庄
    [EMjFangType.fangTypeBaiWangShi]          = 1074, -- 百万石
    [EMjFangType.fangTypeJinMenQiao]          = 1075, -- 金门桥
    [EMjFangType.fangTypeXinGanXian]          = 1076, -- 东北新干线
    [EMjFangType.fangTypeChunLvYiSe]          = 1043, -- 无发绿一色
    [EMjFangType.fangTypeDaQiXin]             = 1073, -- 大七星
}

--[[
    结算界面番型音效
]]
function SoundManager.PlayFan(role_id,skin_id, model, fan_type, quanfeng, menfeng)
    local audio_name
    if fan_type == EMjFangType.fangTypeYiPaiQuan then
        audio_name = 1000 + quanfeng
    elseif fan_type == EMjFangType.fangTypeYiPaiMen then
        audio_name = 1000 + menfeng
    else
        audio_name = fan_type_to_audio_name[fan_type]
    end
    if audio_name == nil then
        return nil
    end

    return this.PlayWithRole(role_id,skin_id,model, audio_name, SoundType.FanType)
end

local yiman_num_to_audio_name = {
    [1] = 1108,
    [2] = 1109,
    [3] = 1110,
    [4] = 1111,
    [5] = 1112,
    [6] = 1113,
}

--[[
    播放完番型后
    满贯以上音效
]]
function SoundManager.PlayManGuan(role_id,skin_id,model, win_info)
    local audio_name
    if win_info.is_liujumanguan then
        audio_name = 1102
    else
        --
        local base_a = win_info.all_fu *  (2 ^ (win_info.all_fang_num + 2))
        local isSpecialFan = false
        local special_fan_type
        if win_info.fang_info[1].fang_num >= 13 then
            isSpecialFan = true
        end
        if base_a >= GameParam.ManGuanNum or win_info.all_fang_num >= 5 then
            local all_fang_num = win_info.all_fang_num
            if all_fang_num >= 5 then
                audio_name = 1104
                --6-7跳满
                if all_fang_num >= 6 then
                    audio_name = 1105
                end
                --倍满
                if all_fang_num >= 8 then
                    audio_name = 1106
                end
                --三倍满
                if all_fang_num >= 11 then
                    audio_name = 1107
                end
                --役满（四倍满）
                if all_fang_num >= 13 then
                     --,2-6倍役满
                    local num = math.floor(all_fang_num / 13)
                    if num > 6 then
                        num = 6
                    end
                    audio_name = yiman_num_to_audio_name[num]
                    if num == 1 and not isSpecialFan then
                        --累积役满
                        audio_name = 1103
                    end
                end
            else
                if win_info.all_point >= 2000 then
                    audio_name = 1104
                end
            end
        end
    end

    if audio_name == nil then
        return this.PlayReturn()
    end

    return this.PlayWithRole(role_id,skin_id,model, audio_name, SoundType.FanType)
end

local end_type_to_audio_name = {
    [EMjGameEndType.SiFengLianDa] = 1116,
    [EMjGameEndType.SiJiaLiZhi] = 1117,
    [EMjGameEndType.SanJiaHuLe] = 1119,
    [EMjGameEndType.SiGangSanLe] = 1121,
    [EMjGameEndType.JiuZhongJiuPai] = 1122,
}

function SoundManager.PlayLiuJu(role_id,skin_id,model, end_type, is_ting)
    local audio_name
    if end_type == EMjGameEndType.HuanPai then
        if is_ting then
            audio_name = 1114
        else
            audio_name = 1115
        end
    else
        audio_name = end_type_to_audio_name[end_type]
    end
    if audio_name == nil then
        return this.PlayReturn()
    end
    return this.PlayWithRole(role_id,skin_id,model, audio_name, SoundType.FanType)
end

local action_type_to_audio_name = {

    [1] = {
        [EMjActionType.ActionLiZhi]     = {"2001_1", "2001_2"},
        [EMjActionType.ActionZuoChi]    = {"2004_1", "2004_2"},
        [EMjActionType.ActionZhongChi]  = {"2004_1", "2004_2"},
        [EMjActionType.ActionYouChi]    = {"2004_1", "2004_2"},
        [EMjActionType.ActionPeng]      = {"2005_1", "2005_2"},
        [EMjActionType.ActionAnGang]    = {"2006_1", "2006_2"},
        [EMjActionType.ActionBuGang]    = {"2006_1", "2006_2"},
        [EMjActionType.ActionMingGang]  = {"2006_1", "2006_2"},
        [EMjActionType.ActionChiHu]     = {"2008_1", "2008_2"},
        [EMjActionType.ActionZiMo]      = {"2009_1", "2009_2"},
        [EMjActionType.ActionPullNorth] = {"2007"},
        [EMjActionType.ActionXuanGaoTing] = {"1114"},
        [EMjActionType.ActionAKXuanGaoTing] = {"1114"},
        [EMjActionType.ActionYouYouXuanGaoTing] = {"1114"},
    },
    [10012] = { --这个角色没有随机
        [EMjActionType.ActionLiZhi]     = {"2001_1"},
        [EMjActionType.ActionZuoChi]    = {"2004_1"},
        [EMjActionType.ActionZhongChi]  = {"2004_1"},
        [EMjActionType.ActionYouChi]    = {"2004_1"},
        [EMjActionType.ActionPeng]      = {"2005_1"},
        [EMjActionType.ActionAnGang]    = {"2006_1"},
        [EMjActionType.ActionBuGang]    = {"2006_1",},
        [EMjActionType.ActionMingGang]  = {"2006_1"},
        [EMjActionType.ActionChiHu]     = {"2008_1"},
        [EMjActionType.ActionZiMo]      = {"2009_1"},
        [EMjActionType.ActionPullNorth] = {"2007"},
        [EMjActionType.ActionXuanGaoTing] = {"1114"},
        [EMjActionType.ActionAKXuanGaoTing] = {"1114"},
        [EMjActionType.ActionYouYouXuanGaoTing] = {"1114"},
    }
}



--10012 这个角色，不同形态不同语音，有些只有一句
--10024 这个角色，不同皮肤，有一套不一样的音效，且1002401 和1002402这两套皮肤共用用一套资源，且某些语音区分称谓

function SoundManager.GetRoleAudioHasOtherExtension(role_id,model,audio_name)
    if role_id == nil or model == nil or audio_name == nil then
        return
    end
    audio_name = tostring(audio_name)
    local sound_cfg = Configuration.special_sound_config
    if role_id == EnumDefine.SpecialRole.AURORA and model == EnumDefine.RoleModel.Black then
        local role_sound_cfg = sound_cfg[role_id].modelDef
        if role_sound_cfg[audio_name] then
            return true
        end
    end
    return false
end

--获得角色语音路径&资源名
function SoundManager.GetRoleAudioPathAndName(role_id,skin_id,model,audio_name,voiceModel)
    audio_name = tostring(audio_name)
    local suffix = nil
    local path = tostring(role_id)
    skin_id = skin_id or 0
    if role_id == EnumDefine.SpecialRole.LongGirl then
        if skin_id == 0 or skin_id == 1002404 then
            path = "10024"
        elseif skin_id == 1002401 or skin_id == 1002402 then
            path = "1002401"
        else
            path = "1002403"
        end
    elseif role_id == EnumDefine.SpecialRole.Gemini then
        if skin_id == 1004102 then
            path = "1004102"
        else
            path = "10041"
        end
    elseif role_id == EnumDefine.SpecialRole.WeiLe then
        if skin_id == 1004802 then
            path = "1004802"
        else
            path = "10048"
        end
    elseif role_id == EnumDefine.SpecialRole.LuoQiYa then
        if skin_id == 1006602 then
            path = "1006602"
        else
            path = "10066"
        end
    elseif role_id == EnumDefine.SpecialRole.CuiXiaoLin then
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local lan_code = playerModel:GetRoleAudioLanCode(role_id)
        if lan_code == "ko" then
            path = "10050_ko"
        else
            path = "10050"
        end
    elseif role_id == EnumDefine.SpecialRole.YuXiuEn then
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local lan_code = playerModel:GetRoleAudioLanCode(role_id)
        if lan_code == "ko" then
            path = "10067_ko"
        else
            path = "10067"
        end
    elseif role_id == EnumDefine.SpecialRole.QiongXian then
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local lan_code = playerModel:GetRoleAudioLanCode(role_id)
        if lan_code == "chs" or lan_code == "cn" or lan_code == "zh-hk" or lan_code == "zh" then
            path = "10065_chs"
        else
            path = "10065"
        end
    elseif role_id == EnumDefine.SpecialRole.LuoLeiLai then
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local lan_code = playerModel:GetCustomCacheVal(role_id,"new")
        if lan_code == "new" then
            path = "10044_new"
        else
            path = "10044"
        end
    elseif role_id == EnumDefine.SpecialRole.MiXiao then
        if skin_id == 1005702 then
            path = "1005703"
        else
            if voiceModel then
                path = voiceModel == 0 and "1005701" or "1005702"
            else
                path = model == 0 and "1005701" or "1005702"
            end
        end
    end

    
    local sound_cfg = Configuration.special_sound_config
    if role_id == EnumDefine.SpecialRole.AURORA and model == EnumDefine.RoleModel.Black then  --吸血鬼
        local role_sound_cfg = sound_cfg[role_id].modelDef
        if role_sound_cfg[audio_name] then
            suffix = "_1" --形态
        end
    elseif role_id == EnumDefine.SpecialRole.LongGirl then --龙女
        local role_sound_cfg = sound_cfg[role_id].callDef or {}
        local skin_sound_cfg = role_sound_cfg[skin_id]
        if skin_sound_cfg[audio_name] then
            suffix = model == EnumDefine.RoleModel.Father and "_father" or "_mother"
        end
    elseif role_id == EnumDefine.SpecialRole.RuYueLiSha then
        local role_sound_cfg = sound_cfg[role_id].skinDef or {}
        local skin_sound_cfg = role_sound_cfg[skin_id]
        if skin_sound_cfg and skin_sound_cfg[audio_name] then
            suffix = "_limbo"
        end
    elseif role_id == EnumDefine.SpecialRole.Gemini then
        local ignoreSkinDef = sound_cfg[role_id].ignoreSkinDef or {}
        if not ignoreSkinDef[skin_id] then
            local skin_sound_cfg = sound_cfg[role_id].geminiDef or {}
            if skin_sound_cfg[audio_name] and model == EnumDefine.RoleModel.White then
                suffix = "_white"
            end
        end
    end

    if suffix then
        audio_name = audio_name ..suffix
    end
    return path,audio_name
end

--判断这个role_id 的一些牌局操作语音是否只有一句
function SoundManager.IsNotSuchSound(role_id,sound_name)
    sound_name = sound_name or ""
    if role_id == EnumDefine.SpecialRole.AURORA then
        local sound_cfg = Configuration.special_sound_config
        if sound_cfg[role_id] and sound_cfg[role_id].notHave[sound_name] then
            return true
        else
            return false
        end
    else
        return false
    end
end

--其他立直类型音效
function SoundManager.GetActionLizhiExtensionAudioName(role_id)

    --这部分旧的角色因为没有开立直语音，没配
    local no_such_sound_roles = {
        [10001] = true,
        [10002] = true,
        [10003] = true,
        [10004] = true,
        [10005] = true,
        [10006] = true,
        [10007] = true,
        [10008] = true,
        [20001] = true,
        [20002] = true,
    }

    --立直扩展音效
    local action_lizhi_extension_audio_name = {
        [1] = { --针对旧角色
            [EMjLiZhiType.DoubleLiZhi]    = {"2002_1","2002_2"}, --双立直
            [EMjLiZhiType.KaiLiZhi]       = {"2003_1","2003_2"}, --开立直
            [EMjLiZhiType.DoubleKaiLiZhi] = {"2003_1","2003_2"}, --双开立直
        },
        [2] = {--针对普通角色
            [EMjLiZhiType.DoubleLiZhi]    = {"2002_1","2002_2"}, --双立直
            [EMjLiZhiType.KaiLiZhi]       = {"2003_1","2003_2"}, --开立直
            [EMjLiZhiType.DoubleKaiLiZhi] = {"2010_1","2010_2"}, --双开立直
        },
        [10012] = {--针对吸血鬼
            [EMjLiZhiType.DoubleLiZhi]    = {"2002_1"}, --双立直
            [EMjLiZhiType.KaiLiZhi]       = {"2003_1"}, --开立直
            [EMjLiZhiType.DoubleKaiLiZhi] = {"2003_4"}, --双开立直  --特殊
        },
    }
    
    if action_lizhi_extension_audio_name[role_id] then
        return action_lizhi_extension_audio_name[role_id]
    else
        if no_such_sound_roles[role_id] then
            return action_lizhi_extension_audio_name[1]
        else
            return action_lizhi_extension_audio_name[2]
        end
    end
end

--[[
    EMjActionType
    对局act的音量设置不再根据角色音量的设置，根据SoundCtrlType.OperAudio
]]
function SoundManager.PlayRoleAct(role_id,skin_id,modeGetRoleVolumel, action_type,data,is_big_hu,voiceModel,forced_lizhi_style_1,special_effect_id)
    local cfg = action_type_to_audio_name[role_id]
    if cfg == nil  then
        cfg = action_type_to_audio_name[1]
    end
    local audio_names = cfg[action_type]
    --其他立直类型音效
    if action_type == EMjActionType.ActionLiZhi then
        if data and data.li_zhi_type and data.li_zhi_type ~= EMjLiZhiType.Normal then
            local lizhi_cfg = SoundManager.GetActionLizhiExtensionAudioName(role_id)
            if lizhi_cfg then
                audio_names = lizhi_cfg[data.li_zhi_type]
            end
        end
    end

    if audio_names == nil then
        return this.PlayReturn()
    end
    local len = #audio_names
    if len <= 0 then
        return this.PlayReturn()
    end

    local idx = math.random(1, len)
    --魔法
    if action_type == EMjActionType.ActionZiMo or action_type == EMjActionType.ActionChiHu then
        local force_skill_voice_type = Configuration.GetForceSkillVoiceType(role_id, skin_id)
        if force_skill_voice_type == 1 or (force_skill_voice_type == 2 and is_big_hu) then
            idx = 1
        end

        if special_effect_id then
            local hupai_effect_cfg = Configuration.effect_config[special_effect_id]
            local only_audio_idx = hupai_effect_cfg and hupai_effect_cfg.isOnlyPlayHuPaiAudio
            if only_audio_idx and only_audio_idx ~= 0 then
                idx = only_audio_idx
            end
        end
    end

    if forced_lizhi_style_1 and action_type == EMjActionType.ActionLiZhi then
        -- forced_lizhi_style_1--强制播放立直1 
        idx = 1
    end

    local audio_name = audio_names[idx]
    --获取oper volume
    local volume,volume_id = this.GetRoleVolume(role_id,skin_id,modeGetRoleVolumel)
    this.cache_role_volume_id = volume_id
    local path,trans_audio_name = this.GetRoleAudioPathAndName(role_id,skin_id,modeGetRoleVolumel,audio_name,voiceModel)
    local audioClip = this.LoadSoundWithPath(path, trans_audio_name)
    if audioClip ~= nil then
        -- csharp.soundMgr:SetSoundVolume(SoundType.RoleAct, volume)
        local id = csharp.soundMgr:PlayAudio(audioClip, SoundType.RoleAct, false, false)
        local audioSource = FunctionUtil.GetSoundMgrAudioSourceById(id)
        audioSource.volume = volume
        return this.PlayReturn(audioClip, id)
    end
    return this.PlayReturn()
end

function SoundManager.PlayWithRole(role_id,skin_id,model,audio_name, soundType,isPre,voiceModel,showLoadingUI)
    ---由于装饰品改动雀士区分了对局内外，但是现要求龙女的称呼不区分对局内外，故在此多做一层判断

    local cache_key = string.format("%s_%s_%s",role_id,skin_id,model)
    if role_id == EnumDefine.SpecialRole.LongGirl then
        ---@type PlayerModel
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local curLongGirlInfo = playerModel:GetRoleInfoById(role_id)
        if curLongGirlInfo and curLongGirlInfo.model and curLongGirlInfo.isOwn then
            model = curLongGirlInfo.model
        end
    end

    local volume_id = nil
    local path,trans_audio_name = this.GetRoleAudioPathAndName(role_id,skin_id,model,audio_name,voiceModel)
    local audioClip = this.LoadSoundWithPath(path, trans_audio_name,showLoadingUI)
    if audioClip ~= nil then
        local volume
        if isPre then
            local all_volume_cfg_item = SoundManager.GetVolumeCfgItem(SoundCtrlType.AllSound)
            volume = all_volume_cfg_item.volume
        else
            volume,volume_id = this.GetRoleVolume(role_id,skin_id,model)
            this.cache_role_volume_id = volume_id
        end
        csharp.soundMgr:SetSoundVolume(soundType, volume)
        local id = csharp.soundMgr:PlayAudio(audioClip, soundType, false, false)
        return this.PlayReturn(audioClip, id)
    end

    return this.PlayReturn()
end

local offical_interesting_audio_name = {

   [EMjActionType.ActionOfficalEnter] = {"NB1002","NB1004","NB1006","NB1009","NB2002"},
   [EMjActionType.ActionOfficalPromotion] = {"NB1001","NB2001","NB2002","NB2003","NB2004","NB2005","NB2006","NB2007","NB2008"},
   [EMjActionType.ActionOfficalFinal] =  {"NB2009","NB1003","NB1007","NB1010","NB1011"}
}

--[[
    官方赛晋级成功（不包含最最终的夺冠的晋级成功），等待时随机播放一个音效
    [NB2009,NB1003,NB1007,NB1010,NB1011]

    官方赛决赛开始时，随机播放一个音效[NB1001，NB2001~NB2008]

    官方赛晋级成功（不包含最最终的夺冠的晋级成功），等待时随机播放一个音效 
    [NB2009,NB1003,NB1007,NB1010,NB1011]
]]
function SoundManager.PlayRandomOfficalInterestingSound(stype)
    if stype == nil then
        return this.PlayReturn()
    end
    local sound_list = offical_interesting_audio_name[stype]
    if soundList then
        LuaUtil.UpdateRandomSeed()
        local random_index = math.random(1,#sound_list)
        local sound_name   = sound_list[random_index]
        local audioClip = this.LoadSoundWithPath("interesting", sound_name)
        if audioClip ~= nil then
            local id = csharp.soundMgr:PlayAudio(audioClip, SoundType.Voice, false, false)
            return this.PlayReturn(audioClip, id)
        end
    end
    return this.PlayReturn()
end

function SoundManager.PlayWithPath(path, audio_name, soundType, loop, wait,startTime,endTime)
    if soundType == SoundType.back then
        GameHelper.StopHallBGMTimer()
    end
    local audioClip = this.LoadSoundWithPath(path, audio_name)
    if startTime == nil or endTime == nil then
        local loop_cfg = Configuration.bgm_loop_config[audio_name]
        if loop_cfg then
            startTime = loop_cfg.startTime
            endTime = loop_cfg.endTime
        else
            startTime = 0
            endTime = 0
        end
    end
    if soundType == SoundType.back and this.curloopAudio ~= nil then
        this.curloopAudio.clip = nil;
        this.curloopAudio = nil;
    end
    if audioClip ~= nil then
        local id = csharp.soundMgr:PlayAudio(audioClip, soundType, loop, wait,0,0)
        if startTime > 0 and endTime > 0 and soundType == SoundType.back then
            this.AddLoopAudio(audioClip, startTime, endTime, audioClip.length);
        end
        return this.PlayReturn(audioClip, id)
    end
    return this.PlayReturn()
end

function SoundManager.PlayWithPathByRole(path,audio_name,soundType,role_id,skin_id,model)
    local audioClip = this.LoadSoundWithPath(path, audio_name)
    if audioClip ~= nil then
        local volume,volume_id  = this.GetRoleVolume(role_id,skin_id or 0,model or 0)
        this.cache_role_volume_id = volume_id
        csharp.soundMgr:SetSoundVolume(soundType, volume)
        local id = csharp.soundMgr:PlayAudio(audioClip, soundType, false, false)
        return this.PlayReturn(audioClip, id)
    end
    return this.PlayReturn()
end

function SoundManager.PlayReturn(audioClip, id)
    return audioClip ~= nil and audioClip.length or 0, audioClip, id ~= nil and id or -1
end

--c#层暂时没有接口 就只能这样获取了
function SoundManager.getAudioSourceByAudioName(audioName)
    local allAudioSource = this.mSoundMgrGo.transform:GetComponentsInChildren(typeof(UnityEngine.AudioSource), true)
    for i = allAudioSource.Length, 1, -1 do
        local audioSource = allAudioSource[i - 1]
        if not FunctionUtil.IsNil(audioSource.clip) and audioSource.clip.name == audioName then
            return audioSource
        end
    end
    return nil
end

--c#层暂时没有接口 就只能这样获取了
function SoundManager.getAudioSourceByAudioClip(clip)
    local allAudioSource = this.mSoundMgrGo.transform:GetComponentsInChildren(typeof(UnityEngine.AudioSource), true)
    for i = allAudioSource.Length, 1, -1 do
        local audioSource = allAudioSource[i - 1]
        if not FunctionUtil.IsNil(audioSource.clip) and audioSource.clip == clip then
            return audioSource
        end
    end
    return nil
end


return SoundManager
