--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/6/14 21:11:39
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local clickInfo = nil

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
end

function M:OnShow(size)
    self.timerTable = TimerTable.new()
    self.clickTimerTable = TimerTable.new()
    self:SetPlayStopBtnState(false)
    self.showVideoMemu = true
    self.uiElemsBinder.bg.sizeDelta = size
    self.uiElemsBinder.bg2.sizeDelta = size
    self.isInit = nil
    self.isResult = false
    self.isShowPaishan = true

    local paishanValue = csharp.PlayerPrefs.GetInt(PrefsKey.replay_video_show_heap_cards_setting,0)
    self.isShowPaishan = paishanValue == 1 and true or false
    self:RefershPaishanBtn()
    local handCardValue = csharp.PlayerPrefs.GetInt(PrefsKey.replay_video_show_hand_setting, 0)
    self.isShowHand = handCardValue == 1 and true or false
    self:RefershShowHandBtn()

    self:RefreshModelData()
end

function M:RefreshModelData()
    local watchSet = self.replayModel:GetWatchSet()
    watchSet[EMjSettingType.ShowHands] = self.isShowHand
    watchSet[EMjSettingType.ShowHeapCards] = self.isShowPaishan
end

function M:OnRefresh(size)
    if self.uiElemsBinder ~= nil then
        self.uiElemsBinder.bg.sizeDelta = size
        self.uiElemsBinder.bg2.sizeDelta = size
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.videoClickGo,self.OnClickVideo)
    UITools.AddSelfClickHandle(self,uiElemsBinder.playBtn,self.OnClickPlay)
    UITools.AddSelfClickHandle(self,uiElemsBinder.littlePlayBtn,self.OnClickPlay)
    UITools.AddSelfClickHandle(self,uiElemsBinder.littleStopBtn,self.OnClickStop)
    UITools.AddSelfClickHandle(self,uiElemsBinder.stopBtn,self.OnClickStop)
    UITools.AddSelfClickHandle(self,uiElemsBinder.restartBtn,self.OnRestartBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.forwardBtn1,self.OnClickNextStep)
    UITools.AddSelfClickHandle(self,uiElemsBinder.forwardBtn2,self.OnClickNextRound)
    UITools.AddSelfClickHandle(self,uiElemsBinder.backBtn1,self.OnClickPreStep)
    UITools.AddSelfClickHandle(self,uiElemsBinder.backBtn2,self.OnClickPreRound)
    UITools.AddSelfClickHandle(self,uiElemsBinder.paishanBtn,self.OnClickPaishanBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.handCardBtn,self.OnClickChekHandBtn)

    Event.AddSelfListener(self,InternalEvt.on_curroom_init,self.InitSliderData)
    Event.AddSelfListener(self,InternalEvt.on_eventIdx_change,self.OnEventIdxChange)
    Event.AddSelfListener(self,InternalEvt.ongetreplayview,self.OnGetReplayView)
    Event.AddSelfListener(self,InternalEvt.replay_showrestartbtn,self.OnShowRestartBtn)
    Event.AddSelfListener(self,InternalEvt.cur_game_end,self.OnCurGameEnd)
    Event.AddSelfListener(self, InternalEvt.playLikeEff,function()
        uiElemsBinder.animNode:Play("Emoji_AnimNode",0,0)
    end)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

--强制设置为播放状态  因为结算的时候只能是播放，不允许其他操作
function M:ForceSetPlayState()
    self:AdddTimer()
    self.isCurPlayingVideo = true
    self.uiElemsBinder.stopBtn.gameObject:SetActive(false)
    self.uiElemsBinder.playBtn.gameObject:SetActive(false)
    self.uiElemsBinder.littlePlayBtn.gameObject:SetActive(false)
    self.uiElemsBinder.littleStopBtn.gameObject:SetActive(true)
end

function M:SetPlayStopBtnState(isPlay)
    if isPlay then
        self:AdddTimer()
    else
        self:CleanTimer()
    end
    self.isCurPlayingVideo = isPlay
    self.uiElemsBinder.stopBtn.gameObject:SetActive(false)
    self.uiElemsBinder.playBtn.gameObject:SetActive(not isPlay)
    self.uiElemsBinder.littlePlayBtn.gameObject:SetActive(not isPlay)
    self.uiElemsBinder.littleStopBtn.gameObject:SetActive(isPlay)
end

function M:OnClickVideo()
    local cur_time = os.time()
    if clickInfo ~= nil and cur_time - clickInfo.time <= 0 then
        --判定为是双击事件
        self:OnDoubleClickVideo()
        clickInfo = nil
        self.clickTimerTable:Clear()
        return
    else
        clickInfo = {}
        clickInfo.time = cur_time
    end
    self.clickTimerTable:Append(function()
        self:OnSingleClickVideo()
    end,0.5,1)
end

function M:OnSingleClickVideo()
    --单击隐藏或者显示视频菜单选项
    self:CleanTimer()
    if self.showVideoMemu then
        self.showVideoMemu = false
        self:HideVideoMemu()
    else
        self.showVideoMemu = true
        self:ShowVideoMemu()
    end
end

function M:OnDoubleClickVideo()
    self:CleanTimer()
    --双击暂停或者播放
    if self.isCurPlayingVideo then
        self:ShowVideoMemu()
        self:OnClickStop()
    else
        self:OnClickPlay()
        --双击播放的时候如果打开了菜单，要激活定时关闭菜单
        if self.showVideoMemu then
            self:AdddTimer()
        end
    end
end

function M:ShowVideoMemu()
    self.uiElemsBinder.animRoot:Play("WatchingWindowOperationPanel_Open")
    self.uiElemsBinder.buttonStopView:SetActive(true)
    --如果当前是播放状态，3s后隐藏状态栏
    if self.isCurPlayingVideo then
        self:AdddTimer()
    end
end

function M:HideVideoMemu()
    self.uiElemsBinder.animRoot:Play("WatchingWindowOperationPanel_Close")
    self.uiElemsBinder.buttonStopView:SetActive(false)
end

function M:RestartTimer()
    self.timeScendNum = 4
end

function M:AdddTimer()
    self.timeScendNum = 4
    self.timerTable:Append(function()
        self.timeScendNum = self.timeScendNum - 1
        if self.timeScendNum < 0 then
            --TODO 待会要加上
            self.showVideoMemu = false
            self:HideVideoMemu()
            self:CleanTimer()
        end
    end,1,-1)
end

function M:CleanTimer()
    if self.timerTable then
        self.timerTable:Clear()
    end
end

function M:OnClose()
    self.isResult = false
    self.isShowChongbo = false
    self:CleanTimer()
    if self.clickTimerTable then
        self.clickTimerTable:Clear()
        self.clickTimerTable = nil
    end
    self.timerTable = nil
end

function M:OnClickPlay()
    if not self.replayView then
        return
    end
    if self.isShowChongbo or self.isResult then
        self:OnRestartBtn()
        return
    end
    self:SetPlayStopBtnState(true)
    Event.Brocast(InternalEvt.replay_play)
end

function M:OnClickStop()
    if not self.replayView then
        return
    end
    if self.isShowChongbo then
        self:OnRestartBtn()
        return
    end
    if self.isResult then
        CommonHelper.ShowTips(i18NStr.RANK_YAKUMAN_STOP_ERROR)
        return
    end
    self:SetPlayStopBtnState(false)
    Event.Brocast(InternalEvt.replay_stop)
end

function M:OnClickNextStep()
    if not self.replayView then
        return
    end
    local isNextResult = self.replayView:IsNextStepResult()
    if self.isShowChongbo or self.isResult then
        CommonHelper.ShowTips(i18NStr.RANK_YAKUMAN_END_ERROR)
        return
    end
    self:SetPlayStopBtnState(false)
    Event.Brocast(InternalEvt.replay_next_step)
    self.isResult = isNextResult
    if self.isResult then
        self:ForceSetPlayState()
        self.replayView:OnClickPlay()
    else
        self.replayView:OnClickStop()
    end
end

function M:OnClickNextRound()
    if not self.replayView then
        return
    end
    local isNextResult = self.replayView:IsNextRoundResult()
    if self.isShowChongbo or self.isResult then
        CommonHelper.ShowTips(i18NStr.RANK_YAKUMAN_END_ERROR)
        return
    end
    self:SetPlayStopBtnState(false)
    Event.Brocast(InternalEvt.replay_next_round)
    self.isResult = isNextResult
    if self.isResult then
        self:ForceSetPlayState()
        self.replayView:OnClickPlay()
    else
        self.replayView:OnClickStop()
    end
end

function M:OnClickPreStep()
    if not self.replayView then
        return
    end
    if self.isResult and not self.isShowChongbo then
        CommonHelper.ShowTips(i18NStr.RANK_YAKUMAN_STOP_ERROR)
        return
    end
    self:HideRestartBtn()
    self:SetPlayStopBtnState(false)
    Event.Brocast(InternalEvt.replay_pre_step)
end

function M:OnClickPreRound()
    if not self.replayView then
        return
    end
    if self.isResult and not self.isShowChongbo then
        CommonHelper.ShowTips(i18NStr.RANK_YAKUMAN_STOP_ERROR)
        return
    end
    self:HideRestartBtn()
    self:SetPlayStopBtnState(false)
    Event.Brocast(InternalEvt.replay_pre_round)
end

function M:OnRestartBtn()
    self:HideRestartBtn()
    if self.replayView then
        self.replayView.isPlaying = true
    end
    Event.Brocast(InternalEvt.replay_play)
    Event.Brocast(InternalEvt.replay_restart)
    self:SetPlayStopBtnState(true)
    self.uiElemsBinder.slider.value = 0
end

function M:OnGetReplayView(replayView)
    ---@type ReplayView
    self.replayView = replayView
end

function M:OnCurGameEnd()
    self.isResult = true
    self.uiElemsBinder.slider.value = 1
end

function M:OnEventIdxChange(eventPos)
    if not self.replayView then
        return
    end
    if not self.sliderMap or #self.sliderMap <= 0 then
        return
        --self:InitSliderData()
    end
    local isFind
    for id,v in pairs(self.sliderMap) do
        if eventPos == v.eventPos then
            isFind = true
            self.curEventData = v
            self.curEventData.index = id
        end
    end
    if not isFind then
        --如果是跳到被过滤的节点了，那就找一个相近的节点
        if eventPos <= self.sliderMap[1].eventPos then
            self.curEventData = self.sliderMap[1]
            self.curEventData.index = 1
        elseif eventPos >= self.sliderMap[#self.sliderMap].eventPos then
            self.curEventData = self.sliderMap[#self.sliderMap]
            self.curEventData.index = #self.sliderMap
        else
            for id,v in pairs(self.sliderMap) do
                local finded
                local preNode = self.sliderMap[id - 1]
                local nextNode = self.sliderMap[id - 1]
                if preNode then
                    if nextNode then
                        if eventPos > preNode.eventPos and eventPos < nextNode.eventPos then
                            finded = true
                        end
                    else
                        if eventPos > preNode.eventPos then
                            finded = true
                        end
                    end
                else
                    if nextNode then
                        if eventPos < nextNode.eventPos then
                            finded = true
                        end
                    else
                        finded = true
                    end
                end
                if finded then
                    self.curEventData = v
                    self.curEventData.index = id
                end
            end

        end
    end
    self:RefershSlider()
end

function M:InitSliderData()
    self.sliderMap = self.replayView:GetVideoSliderPoint()
    self.curEventData = nil
    self.uiElemsBinder.slider.value = 0
    for i=1,#self.sliderMap do
        local go = FunctionUtil.newObject(self.uiElemsBinder.point, self.uiElemsBinder.pointTrans)
        go:SetActive(true)
    end
end

function M:RefershSlider()
    if not self.curEventData then
        self.uiElemsBinder.slider.value = 0
        return
    end
    self.uiElemsBinder.slider.value = self.curEventData.index / #self.sliderMap
end

function M:OnShowRestartBtn()
    self:ShowVideoMemu()
    self.uiElemsBinder.playBtn:SetActive(false)
    self.uiElemsBinder.stopBtn:SetActive(false)
    self.uiElemsBinder.littlePlayBtn:SetActive(true)
    self.uiElemsBinder.littleStopBtn:SetActive(false)
    self:ShowRestartBtn()
end

function M:OnClickPaishanBtn()
    if not self.replayView then
        return
    end
    if self.isResult or self.isShowChongbo then
        CommonHelper.ShowTips(i18NStr.RANK_YAKUMAN_STOP_ERROR)
        return
    end
    self.isShowPaishan = not self.isShowPaishan
    csharp.PlayerPrefs.SetInt(PrefsKey.replay_video_show_heap_cards_setting,self.isShowPaishan and 1 or 0)
    self:RefershPaishanBtn()
    self:RefreshModelData()
    Event.Brocast(InternalEvt.replay_showpaishan,self.isShowPaishan)
end

function M:OnClickChekHandBtn()
    if not self.replayView then
        return
    end
    if self.isResult or self.isShowChongbo then
        CommonHelper.ShowTips(i18NStr.RANK_YAKUMAN_STOP_ERROR)
        return
    end
    self.isShowHand = not self.isShowHand
    csharp.PlayerPrefs.SetInt(PrefsKey.replay_video_show_hand_setting,self.isShowHand and 1 or 0)
    self:RefershShowHandBtn()
    self:RefreshModelData()
    Event.Brocast(InternalEvt.replay_showhandcard,self.isShowHand)
end

function M:ShowRestartBtn()
    self.isShowChongbo = true
    self.uiElemsBinder.restartBtn:SetActive(true)
end

function M:HideRestartBtn()
    self.isResult = false
    self.isShowChongbo = false
    self.uiElemsBinder.restartBtn:SetActive(false)
end

function M:RefershShowHandBtn()
    self.uiElemsBinder.handcardText.text = self.isShowHand and i18NStr.RANK_YAKUMAN_PREVIEW_HANDS_ON or i18NStr.RANK_YAKUMAN_PREVIEW_HANDS_OFF
end

function M:RefershPaishanBtn()
    self.uiElemsBinder.paishanText.text = self.isShowPaishan and i18NStr.RANK_YAKUMAN_PREVIEW_WALLS_ON or i18NStr.RANK_YAKUMAN_PREVIEW_WALLS_OFF
end

--界面销毁
function M:OnDestroy()
end

return M
