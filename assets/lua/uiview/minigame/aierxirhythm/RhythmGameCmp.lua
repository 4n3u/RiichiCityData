
local RhythmTrack  = require "UIView/MiniGame/AierXiRhythm/RhythmTrack"
local RhythmEvent  = require "UIView/MiniGame/AierXiRhythm/RhythmEvent"
local GameCdCmp    = require "UIView/MiniGame/AierXiRhythm/GameCdCmp"

local TimerTable   = require "Common/TimerTable"
local M           = class()
local maxScore    = 100000
local feverScore  = 30

function M:ctor(go,parent,uiResLoaderCmptCache)
    self.elemsBinder             = CommonHelper.GetUIElemBinder(go)
    self.config                  = nil
    self.go                      = go
    self.parent                  = parent
    self.simpleMusicPlayer       = nil
    self.audioClip               = nil
    self.startPlayTime           = 0
    self.tracks                  = {}
    self.nodeTime                = 1.0
    self.noteSpeed               = 0
    self.audioPlayTime           = 0
    self.gameStart               = false
    self.leadInTimeLeft          = 0
    self.uiResLoaderCmptCache    = uiResLoaderCmptCache
    self.curTouchTracks          = {}
    self.curOperType             = 1
    self.hitDelta                = 0                                 --判定范围
    self.hitWindowRangeInSamples = 0
    self.isPauseState            = false
    self.isEnd                   = false
    self.delayEndTime            = 0
    self.baseNodeScore           = 1
    self.timerTable              = TimerTable.new()
    self.gameCdCmp               = nil
    self.gold_spr                = {}
    self.red_spr                 = {}
    --判定标准
    self.score_radios      = nil
    self.hold_time_percent = nil
    self.isStart           = false
    self.waitTime          = 4.2
    self.counting          = false
    --分数相关
    self.miss_count      = 0
    self.maxCombo        = 0
    self.comboNum        = 0
    self.hitLvs          = {}
    self.score           = 0
    self.isRewardProcess = false
    self.timeSpr         = {}
    self.keeping         = false
    self.bgm_length      = 0
    self.show_ui_tip     = false
    self.spineDisplay    = nil
    self.audio_volume    = 0
    self.gameOver        = false
    self.play_pv_bgm     = false
end

function M:SetSpineCmp(cmp)
    self.spineDisplay = cmp
end

function M:Init()
    local elemsBinder = self.elemsBinder
    local text_asset = csharp.ResourceMgr:LoadText("MusicGame/AierXi","chart",true)
    self.config = Json.decode(text_asset.text)
    for k,go in pairs(elemsBinder.tracks or {}) do
        local track = RhythmTrack.new(go,k,self,self.uiResLoaderCmptCache)
    table.insert(self.tracks,track)
    end

    local audio_volume = SoundManager.GetVolume(SoundCtrlType.BgMusic)
    local start_pos = self.tracks[1]:GetStartLocalPos()
    local end_pos = self.tracks[1]:GetEndLocalPos()
    self.noteSpeed               = (end_pos - start_pos).magnitude / self.nodeTime
    self.gameCdCmp               = GameCdCmp.new(elemsBinder.cdNode,self)
    self.simpleMusicPlayer       = elemsBinder.audioSource
    self.feverPlayer             = elemsBinder.audioSource2

    self.hitDelta                = 0                                           --800ms
    self.hitWindowRangeInSamples = 500
    self.simpleMusicPlayer.volume = audio_volume
    self.feverPlayer.volume = audio_volume

    self.audio_volume = audio_volume


    self.score_radios =  {
        {
            min = 180,
            max = 300,
            radio = 0.5,
        },
        {
            min = 0,
            max = 180,
            radio = 1,
        },
    }

    self.hold_time_percent = {
        20,
        50,
        70,
        90,
        100,
    }

    --准备好spr
    self.red_spr[1] = self.uiResLoaderCmptCache:LoadAtlasSpr("AierXiRhythmGame","center_item_f_icon_click_red")
    self.red_spr[2] = self.uiResLoaderCmptCache:LoadAtlasSpr("AierXiRhythmGame","center_item_f_icon_click_red_2")

    self.gold_spr[1] = self.uiResLoaderCmptCache:LoadAtlasSpr("AierXiRhythmGame","center_item_j_icon_click_yellow_1")
    self.gold_spr[2] = self.uiResLoaderCmptCache:LoadAtlasSpr("AierXiRhythmGame","center_item_j_icon_click_yellow")

    for i = 1,3 do
        self.timeSpr[i] = self.uiResLoaderCmptCache:LoadAtlasSpr("AierXiRhythmPause","center_image_"..i)
    end

    self.audioClip               = SoundManager.GetSound("bgm_mg_skin_1003406_1")
    self.bgm_length              = self.audioClip.length

    SoundManager.PauseAudioByType(SoundType.back,true)
end


function M:PlayMainBgm()
    self.audioClip               = SoundManager.GetSound("bgm_mg_skin_1003406_all")
    self.simpleMusicPlayer.clip  = self.audioClip
    self.simpleMusicPlayer.loop  = true
    self.simpleMusicPlayer:Stop()
    self.simpleMusicPlayer:Play()
end

function M:PlayGameBgm()
    self.audioClip               = SoundManager.GetSound("bgm_mg_skin_1003406_1")
    self.simpleMusicPlayer.clip  = self.audioClip
    self.simpleMusicPlayer.loop  = false
    self.simpleMusicPlayer:Stop()
    self.simpleMusicPlayer:Play()
end


function M:PlayFvBgm()
    self.simpleMusicPlayer:Stop()
    self.audioClip = SoundManager.GetSound("bgm_mg_skin_1003406_2")
    self.feverPlayer.clip  = self.audioClip
    self.feverPlayer.loop  = false
    self.feverPlayer:Stop()
    self.feverPlayer:Play()
end


function M:InitEvent()
    
end


function M:StopBgm()
   
    self.simpleMusicPlayer:Stop()
end


function M:StartGame()
    local rawEvents, tapCount, holdCount = self:GetAllEvents()
    local evtCount = #rawEvents
    for i = 1, evtCount do
        local event = rawEvents[i];
        local belong_track_idx = 1
        if event.lane == 3 then
            belong_track_idx = 2
        end
        local evntCmp = RhythmEvent.new(event)
        self.tracks[belong_track_idx]:PushEvent(evntCmp)
    end
    -- 211 59 
    self.baseNodeScore = math.ceil(maxScore / (tapCount + holdCount * 2)) --31 * 

    self.startPlayTime = UnityEngine.Time.time
    self:StopBgm()
    SoundManager.Play("se_event_dal_mg_pauseGo",SoundType.UI)
    csharp.Input.multiTouchEnabled = true
    UpdateBeat:Add(self.OnUpdate, self)
end

function M:GameOver()
    local elemsBinder = self.elemsBinder
    self.isPauseState = true
    self.isRewardProcess = false
    self.isStart = false
    self.gameOver = true
    self.gameCdCmp:SetActive(false)
    elemsBinder.animator:Play("AierXiRhythmGameMainPanel")
    --这里播放结束动画表现
    local great_score = 0
    local perfect_score = 0

    for _,v in pairs(self.hitLvs or {}) do   
        if _ == 1 then
            great_score = v
        else
            perfect_score = perfect_score + v
        end
    end
    local game_end_data = {
        score   = self.score,
        combo   = self.maxCombo,
        miss    = self.miss_count,
        perfect = perfect_score,
        great   = great_score,
    }
    Event.Brocast(InternalEvt.aierxi_music_game_end)
    UIHelper.ShowView(UIViewDef.AierXiRhythmGameEnd,game_end_data)
end

function M:Pause()
    self.isPauseState = true
    self.simpleMusicPlayer:Pause()
    self.feverPlayer:Pause()
    if self.isRewardProcess then
        self.gameCdCmp:Pause()
    end
end

function M:KeepGoing()
    self.waitTime = 4.2
    self.keeping = true
    SoundManager.Play("se_event_dal_mg_pauseGo",SoundType.UI)
end

function M:GetAllEvents()

    local config = self.config
    local taps = config.taps
    local holds = config.holds
    local events = {}
    for i,v in ipairs(taps or {}) do
        table.insert(events,v)
    end

    for i,v in ipairs(holds or {}) do
       table.insert(events,v)
    end

    table.sort(events,function (a,b)
        local timea = self:GetRealTime(a)
        local timeb = self:GetRealTime(b)
        return timea < timeb;
    end)

    return events,#taps,#holds
end

function M:GetDelayedSampleTime()
    return (self.audioPlayTime - self.leadInTimeLeft) * 1000
end

function M:GetPercentMissLongTouch()
    return 0.2
end

function M:GetRealTime(evt)
    return evt.hitMs
end

function M:GetNodeSpeed()
    return self.noteSpeed 
end

function M:OnUpdate()
    local elemsBinder = self.elemsBinder

    if self.gameOver then
        return
    end

    if self.keeping then
        if self.waitTime > 0 then
            self.waitTime = Mathf.Max(self.waitTime - Time.deltaTime,0)
            if not elemsBinder.countDownNode.activeSelf then
                elemsBinder.countDownNode:SetActive(true)
            end
        else
            if elemsBinder.countDownNode.activeSelf then
                elemsBinder.countDownNode:SetActive(false)
            end
            --
            self.simpleMusicPlayer:Play()
            self.feverPlayer:Play()
            if self.isRewardProcess then
                self.gameCdCmp:KeepGoing()
            end
            self.keeping = false
            self.isPauseState = false
            self.startPlayTime = UnityEngine.Time.time 
            self.isStart = true
            self.spineDisplay:KeepGoing()
        end
        return
    end

    if self.isPauseState then
        return
    end

  
    if self.isRewardProcess then
        self:CheckInput()
        return
    end

    if self.isStart then
        local delta = UnityEngine.Time.time - self.startPlayTime
        local isEnd = true
        self.startPlayTime = UnityEngine.Time.time
        self.audioPlayTime = self.audioPlayTime + delta
        for i, track in ipairs(self.tracks) do
            track:OnUpdate(delta)
        end

        if self:CheckEnd(delta) == false then
            isEnd = false
        end

        if isEnd then
            --进入奖励阶段
            self.isRewardProcess = true
            self.gameCdCmp:SetActive(true)
            local max_count = math.max(self.hitLvs[2] or 0,30) 
            self.gameCdCmp:SetMaxCount(max_count)
            self.gameCdCmp:Start()
            local elemsBinder = self.elemsBinder
            elemsBinder.feverNode:SetActive(false)
            for k,track in pairs(self.tracks or {}) do
                track:SetActive(false)
            end
            elemsBinder.animator:Play("Fever")
            self:Dispose()         
        end

        if self.bgm_length - self.audioPlayTime  <= 0 then
            if self.play_pv_bgm == false then
                self.play_pv_bgm = true
                --这里
                self:PlayFvBgm()
            end
        end


        
        self:CheckInput()

        if  self.bgm_length - self.audioPlayTime  <= 3 then
            if self.show_ui_tip == false then
                --展示ui提示
                self.show_ui_tip = true
                local elemsBinder = self.elemsBinder
                elemsBinder.feverNode:SetActive(false)
                elemsBinder.feverNode:SetActive(true)
            end
        end
    else
        
        if self.waitTime > 0 then
            self.waitTime = Mathf.Max(self.waitTime - Time.deltaTime,0)
            if not elemsBinder.countDownNode.activeSelf then
                elemsBinder.countDownNode:SetActive(true)
            end
        else
            if elemsBinder.countDownNode.activeSelf then
                elemsBinder.countDownNode:SetActive(false)
            end
            self.isStart = true
            self:PlayGameBgm()
            self.startPlayTime = UnityEngine.Time.time
        end
    end
end

function  M:FadeFvBgm()
    csharp.Util.DOTweenFloatTo(function(x)
        self.feverPlayer.volume = x
    end,self.audio_volume,0,3):OnComplete(function ()
    end)
end

function M:OnTriggerInValidTouch(trackId)

    log("int valid touch %s",trackId)
end

function M:CheckEnd(delta)
    for i,track in ipairs(self.tracks or {}) do
        if track:CheckEnd(delta) == false then
            return false
        end
    end

    if self.isEnd == false and self:IsAudioPlayEnd() then
        self.isEnd = true
    end

    if self.isEnd then
        self.delayEndTime = self.delayEndTime + delta
        if self.delayEndTime >= 1 then
            return true
        end
    end
    return false
end


function M:CheckHitLv(hitOffset)

    local calhit = math.abs(hitOffset)
    local hitTime = calhit
    local hits = self.score_radios
    for i, v in pairs(hits) do
        local min = v.min
        local max = v.max
        if hitTime >= min and hitTime <= max then
            if hitOffset >= 0 then
                return i
            else
                return -i
            end
        end
    end
    return 0
end

function M:CheckLongHitLv(percent)
    local hold_tap_percents = self.hold_time_percent
    if percent > 1 then
        return #hold_tap_percents - 1
    end

    for i, v in pairs(hold_tap_percents) do
        if percent * 100 <= v then
            return i - 1
        end
    end
    return 0
end

function M:GetLastHitLv(touchLv,hitLv)

    local realLv = math.abs(touchLv)
    if realLv == 1 then
        return touchLv
    elseif realLv == 2 then
        if hitLv == 1 then
            return hitLv
        else
            return touchLv
        end
    elseif realLv == 3 then
        return hitLv
    elseif realLv == 4 then
        if hitLv == 3 then
            return 4
        else
            return hitLv
        end
    end
end

function M:CheckInput()

    if UnityEngine.Application.platform ~= UnityEngine.RuntimePlatform.Android and UnityEngine.Application.platform ~= UnityEngine.RuntimePlatform.IPhonePlayer then
        local track = nil
        if csharp.Input.GetKeyDown(csharp.KeyCode.F)  then --左
            if self.isRewardProcess then
                local offset = self.gameCdCmp:ReduceOne()
                self.score = self.score + feverScore * offset
                Event.Brocast(InternalEvt.aierxi_music_game_addition,1,self.score,feverScore * offset)
            else
                Event.Brocast(InternalEvt.aierxi_music_game_tap,1)
                track = self.tracks[1]
                track:OnCheckAreaDown()
                track:TriggerLight()  
            end
        end

        if csharp.Input.GetKeyDown(csharp.KeyCode.J) then --右
            if self.isRewardProcess then
               local offset = self.gameCdCmp:ReduceOne()
                self.score = self.score + feverScore * offset
                Event.Brocast(InternalEvt.aierxi_music_game_addition,2,self.score,feverScore * offset)
            else
                Event.Brocast(InternalEvt.aierxi_music_game_tap,2)
                track = self.tracks[2]
                track:OnCheckAreaDown()
                track:TriggerLight()
            end
        end

        if csharp.Input.GetKeyUp(csharp.KeyCode.F)  then --左
            if self.isRewardProcess then

            else
                track = self.tracks[1]
                if track then
                    track:OnCheckAreaUp()
                    track:TriggerNormal()
                end
            end
        end
        if csharp.Input.GetKeyUp(csharp.KeyCode.J)  then 
            if self.isRewardProcess then
        
            else
                track = self.tracks[2]
                if track then
                    track:OnCheckAreaUp()
                    track:TriggerNormal()
                end
            end
        end

        if self.isRewardProcess then
            if csharp.Input.GetMouseButtonDown(0) or csharp.Input.GetMouseButtonDown(1) then
                local mousePosition = csharp.Input.mousePosition
                local dir = self:CheckPointClick(1,mousePosition)
                local trackId = 1
                if dir == -1 then
                    trackId = 2
                end
                local offset = self.gameCdCmp:ReduceOne()
                self.score = self.score + feverScore * offset
                Event.Brocast(InternalEvt.aierxi_music_game_addition,trackId,self.score,feverScore * offset)
            end
        end
    end

    --移动端
    if csharp.Application.isMobilePlatform then
        if csharp.Input.touchCount > 0 then
            local count = csharp.Input.touchCount
            for i = 0, count - 1 do
                local touch = csharp.Input.GetTouch(i)
                if touch.phase == csharp.TouchPhase.Began then
                    local track
                    local trackId = 0
                    if self:CheckPointClick(self.curOperType,touch.position) == 1 then--左
                        track = self.tracks[1]
                        trackId = 1
                    else
                        track = self.tracks[2]
                        trackId = 2
                    end

                    if self.isRewardProcess then
                        local offset = self.gameCdCmp:ReduceOne()
                        self.score = self.score + feverScore * offset
                        Event.Brocast(InternalEvt.aierxi_music_game_addition,trackId,self.score,feverScore * offset)
                    else
                        if not self.curTouchTracks[track.trackId] then
                            Event.Brocast(InternalEvt.aierxi_music_game_tap,trackId)
                            track:OnCheckAreaDown()
                            track:TriggerLight()
                            self.curTouchTracks[track.trackId] = touch.fingerId
                        end
                    end                    
                elseif touch.phase == csharp.TouchPhase.Ended then
                    if self.isRewardProcess then

                    else
                        for i, v in pairs(self.curTouchTracks) do
                            if touch.fingerId == v then
                                local track = self.tracks[i]
                                track:OnCheckAreaUp()
                                track:TriggerNormal()
                                self.curTouchTracks[i] = nil
                            end
                        end
                    end
                end
            end
        end
    end
end

function M:CheckPointClick(curOperType,point)
    local screen_wid = UnityEngine.Screen.width
    local screen_hei = UnityEngine.Screen.height
    if point.x < screen_wid / 2 then--左
        return 1
    else
        return -1
    end
end


function M:IsAudioPlayEnd()
    return self.leadInTimeLeft <= 0 and self.isPauseState == false and self.simpleMusicPlayer.isPlaying==false and (self.simpleMusicPlayer.time >= self.simpleMusicPlayer.clip.length or self.simpleMusicPlayer.time <= 0)
end

function M:OnHit(lv,trackId,nodeType,hitOffset,position)
    
    self.comboNum = self.comboNum + 1
    local hitLv = math.abs(lv)
    if self.hitLvs[hitLv] == nil then
        self.hitLvs[hitLv] = 0
    end
    self.hitLvs[hitLv] = self.hitLvs[hitLv] + 1

    local baseScore = self.baseNodeScore
    if nodeType == 1 then
        baseScore = self.baseNodeScore * 2
    end
    local totalScore = baseScore * self.score_radios[hitLv].radio
    local addScore =  math.ceil(totalScore)
    self.score = math.min(self.score + addScore,maxScore)
    if self.maxCombo < self.comboNum then
        self.maxCombo = self.comboNum
    end

    Event.Brocast(InternalEvt.aierxi_music_game_hit,{lv= hitLv,addScore = addScore,score = self.score,combo = self.comboNum,trackId = trackId,hitOffset = hitOffset,position=position})
end

function M:OnLongHitStart(trackId)
    --长按开始
    Event.Brocast(InternalEvt.aierxi_music_game_long_hit_on,trackId)
end

function M:OnLongHitCancel(trackId)
    --长按结束
    Event.Brocast(InternalEvt.aierxi_music_game_long_hit_off,trackId)
end


function M:OnLongHitting(trackId)
    
end

function M:OnMiss()
    self.miss_count = self.miss_count + 1
    if self.comboNum > self.maxCombo then
        self.maxCombo = self.comboNum
    end
    self.comboNum = 0
    Event.Brocast(InternalEvt.aierxi_music_game_miss)
end

function M:Dispose()
    for _,track in pairs(self.tracks or {}) do
        track:Dispose()
    end
    self.tracks = {}
    self.delayEndTime = 0
end

function M:GetRedSpr(dir)
    
    return self.red_spr[dir]
end

function M:GetGoldSpr(dir)
    
    return self.gold_spr[dir]
end

function M:Destroy()
    if self.gameCdCmp then
        self.gameCdCmp:Destroy()
    end
    self.gameCdCmp = nil
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    csharp.Input.multiTouchEnabled = false
    UpdateBeat:Remove(self.OnUpdate, self)
end


return M
