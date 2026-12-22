--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/05/11 17:27:18
    Comment:      pause view
]]
local UIViewBase    = require "Modules/UIView/UIViewBase"
local RhythmGame    = require "UIView/MiniGame/AierXiRhythm/RhythmGameCmp"
local EffectNode    = require "UIView/MiniGame/AierXiRhythm/EffectNode"
local HeartProgress = require "UIView/MiniGame/AierXiRhythm/HeartProgress"
local SpineDisplay  = require "UIView/MiniGame/AierXiRhythm/SpineDisplay"
local AddScoreCmp   = require "UIView/MiniGame/AierXiRhythm/AddScoreCmp"

local M             = class(UIViewBase)

InternalEvt.aierxi_music_game_ctrl         = "aierxi_music_game_ctrl"
InternalEvt.aierxi_music_game_miss         = "aierxi_music_game_miss"
InternalEvt.aierxi_music_game_hit          = "aierxi_music_game_hit"
InternalEvt.aierxi_music_game_long_hit_on  = "aierxi_music_game_long_hit_on"
InternalEvt.aierxi_music_game_long_hit_off = "aierxi_music_game_long_hit_off"
InternalEvt.aierxi_music_game_addition     = "aierxi_music_game_addition"
InternalEvt.aierxi_music_game_end          = "aierxi_music_game_end"
InternalEvt.aierxi_heart_progress_change   = "aierxi_heart_progress_change"
InternalEvt.aierxi_music_game_over         = "aierxi_music_game_over"
InternalEvt.aierxi_music_game_tap          = "aierxi_music_game_tap"

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.rhythmGame           = RhythmGame.new(uiElemsBinder.rhythmNode,self,self.uiResLoaderCmptCache)
    self.missEffect           = EffectNode.new(uiElemsBinder.missNode,self)
    self.greatEffect          = EffectNode.new(uiElemsBinder.greatNode,self)
    self.perfectEffect        = EffectNode.new(uiElemsBinder.perfectNode,self)
    self.comboEffect          = EffectNode.new(uiElemsBinder.comboNode,self)
    self.spineDisplay         = SpineDisplay.new(uiElemsBinder.skeletonGo,self)
    self.addScoreCmp          = AddScoreCmp.new(uiElemsBinder.addSoreNode,self)
    self.curLv                = 1
    self.heartProgress        = HeartProgress.new(uiElemsBinder.heartBar,self,self.uiResLoaderCmptCache)
    uiElemsBinder.animRoot:SetActive(false)
end

function M:OnShow(restart)
    local uiElemsBinder = self.uiElemsBinder
    self.rhythmGame:SetSpineCmp(self.spineDisplay)
    self.rhythmGame:Init()
    self.rhythmGame:PlayMainBgm()
    uiElemsBinder.exitBtn:SetActive(true)
    uiElemsBinder.pauseBtn:SetActive(false)
    Event.Brocast(InternalEvt.on_aierxi_ur_game_state,true)
    if restart then
        self:OnClickStartGame()
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.exitBtn, self.OnClickExit)
    UITools.AddSelfClickHandle(self, uiElemsBinder.pauseBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.startGameBtn, self.OnClickStartGame)
    Event.AddSelfListener(self,InternalEvt.aierxi_music_game_ctrl,self.OnAierXiMusicGameCtrl)
    Event.AddSelfListener(self,InternalEvt.aierxi_music_game_hit,self.OnGameHit)
    Event.AddSelfListener(self,InternalEvt.aierxi_music_game_end,self.OnGameEnd)
    Event.AddSelfListener(self,InternalEvt.aierxi_music_game_addition,self.OnGameAddition)
    Event.AddSelfListener(self,InternalEvt.aierxi_music_game_miss,self.OnGameMiss)
    Event.AddSelfListener(self,InternalEvt.aierxi_heart_progress_change,self.OnHeartChange)
    Event.AddSelfListener(self,InternalEvt.aierxi_music_game_over,self.OnGameOver)
    Event.AddSelfListener(self,InternalEvt.aierxi_music_game_long_hit_on,self.OnLongHitOn)
    Event.AddSelfListener(self,InternalEvt.aierxi_music_game_long_hit_off,self.OnLongHitOFF)
    Event.AddSelfListener(self,InternalEvt.aierxi_music_game_tap,self.OnGameTap)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end


function M:OnAierXiMusicGameCtrl(ctrl_id)

    if ctrl_id == 0 then
        --继续
        self.rhythmGame:KeepGoing()
    end

    if ctrl_id == 1 then
        --重开
        --从新开始
        UIHelper.HideView(UIViewDef.AierXiRhythmGameMain)
        UIHelper.ShowView(UIViewDef.AierXiRhythmGameMain,true)
    end

    if ctrl_id == 2 then
        --退出
        self:Close()
    end
end

function M:OnClickExit()
    self:OnAierXiMusicGameCtrl(2)
end


function M:OnClickClose(go)
    if go then
        self.rhythmGame:Pause()
        self.spineDisplay:Pause()
        UIHelper.ShowView(UIViewDef.AierXiRhythmGamePause)
        return
    end

    local uiElemsBinder  = self.uiElemsBinder
    if uiElemsBinder.exitBtn.activeSelf then
        self:OnClickExit()
    else
        if uiElemsBinder.countDownNode.activeSelf == false then
            self.rhythmGame:Pause()
            self.spineDisplay:Pause()
            UIHelper.ShowView(UIViewDef.AierXiRhythmGamePause)
        end
    end
end

function M:OnClickStartGame()
    local uiElemsBinder  = self.uiElemsBinder
    uiElemsBinder.startGameBtn:SetActive(false)
    uiElemsBinder.animRoot:SetActive(true)
    uiElemsBinder.shadow:SetActive(false)
    uiElemsBinder.exitBtn:SetActive(false)
    uiElemsBinder.pauseBtn:SetActive(true)
    self.rhythmGame:StartGame()
end

function M:OnGameHit(data)
    local uiElemsBinder = self.uiElemsBinder
    if data.lv == 1 then
        --great
        self.greatEffect:Play()
        self.missEffect:SetActive(false)
        self.perfectEffect:SetActive(false)
        self.heartProgress:AddPersent(1)
    end
    if data.lv == 2 then
        --Perfect
        self.missEffect:SetActive(false)
        self.greatEffect:SetActive(false)
        self.perfectEffect:Play()
        self.heartProgress:AddPersent(1)
    end

    if data.combo > 0 then
        self.comboEffect:Play(data.combo)
    end

    if data.addScore > 0 then
        self.addScoreCmp:Play(data.addScore)
    end
    uiElemsBinder.score.text = data.score
end

function M:OnLongHitOn(trackId)
    self.spineDisplay:TriggerLong(trackId)
end

function M:OnLongHitOFF(trackId)
    self.spineDisplay:CancelLong(trackId)
    self.spineDisplay:TriggerTap(trackId)
end

function M:OnGameTap(trackId)
    self.spineDisplay:TriggerTap(trackId)
end

function M:OnGameOver()
    --整体游戏结束
    self.rhythmGame:GameOver()
    self.rhythmGame:FadeFvBgm()
end

function M:OnHeartChange(precent)
    
    local lv = 0
    if precent >= 70 then
        lv = 3
    end

    if precent >= 40 and precent <= 69 then
        lv = 2
    end

    if precent <= 39 then
        lv = 1
    end

    if  lv > self.curLv then
        --做表现
        local old_lv = self.curLv
        self.curLv = lv
        self.heartProgress:SetLv(lv)
        self.spineDisplay:TriggerFade(old_lv,self.curLv)
    end
end

function M:OnGameMiss()
    self.greatEffect:SetActive(false)
    self.perfectEffect:SetActive(false)
    self.missEffect:Play()
end

function M:OnGameEnd()
    local uiElemsBinder = self.uiElemsBinder
    self.spineDisplay:TriggerFade(3,4)
    self.heartProgress:SetActive(false)
    uiElemsBinder.animRoot:SetActive(false)
    uiElemsBinder.scoreBg:SetActive(false)
    uiElemsBinder.pauseBtn:SetActive(false)
end

function M:OnGameAddition(trackId,score,addScore)
    local uiElemsBinder = self.uiElemsBinder
    self.spineDisplay:TriggerTap(trackId)    
    self.addScoreCmp:Play(addScore)
    uiElemsBinder.score.text =score
end

function M:OnExit()

end

function M:Restart()

end

function M:OnClose()
    
    local hallView = UIHelper.FindView(UIViewDef.Hall)
    if hallView == nil then
        return
    end
    local childView = hallView:GetChildView(UISubViewDef.HallViewLC.viewName)
    if childView and childView.isHideView then
        hallView.uiElemsBinder.hallAnimator:Play("HallPanel_NormalOut",0,1)
    end
    Event.Brocast(InternalEvt.on_aierxi_ur_game_state,false)
    SoundManager.PauseAudioByType(SoundType.back,false)
end

--界面销毁
function M:OnDestroy()
    if self.rhythmGame then
        self.rhythmGame:Destroy()
    end
    if self.heartProgress then
        self.heartProgress:Destroy()
    end

    self.missEffect:Destroy()
    self.greatEffect:Destroy()
    self.perfectEffect:Destroy()
    self.spineDisplay:Destroy()
    self.comboEffect:Destroy()
    self.addScoreCmp:Destroy()
    self.heartProgress = nil
    self.rhythmGame    = nil
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.startTxt.text = i18NStr.modeling_game_btn_001
end

return M
