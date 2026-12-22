--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/3/28 14:47:37
    Comment: 語音錄音界面
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local csharp = csharp
local cache_vec2 = Vector2.New(0, 0)

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self.byte_buffer = csharp.ByteBuffer.New()
    self.samples = 0
    self.is_cancle = false
    self.record_time = 0
    self:StartRecordVoice()

    self.count_down_timer = Timer.New(self.OnCountDownTimer, 1, -1, false, self)
    self.count_down_timer:Start()

    --UpdateBeat:Add(self.OnUpdate, self)
    local volume_cfg_item = SoundManager.GetVolumeCfgItem(SoundCtrlType.AllSound)
    self.all_sound_toggle = volume_cfg_item.toggle
    if self.all_sound_toggle then
        SoundManager.DisableAllSound(true)
    end
end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.on_voice_drag, self.OnVoiceDrag)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    --UpdateBeat:Remove(self.OnUpdate, self)
    if self.all_sound_toggle then
        SoundManager.DisableAllSound(false)
    end
    self:StopRecordVoice()
    log("record_time %s", self.record_time)
    if not self.is_cancle and self.samples > 0 then
        --发送语音
        if self.record_time <= 0 then
            CommonHelper.ShowTips("vioce record too short!")
        else
            local bytes = self.byte_buffer:ToBytes()
            --Event.Brocast(InternalEvt.chat_show_voice, "", self.byte_buffer:ToBytes(), self.samples, self.channels)
            local gameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
            gameModel:ReqUserVoice(bytes, self.samples, self.channels)
        end
    end
    self.byte_buffer = nil
    self.samples = 0
    if self.count_down_timer ~= nil then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnCountDownTimer()
    if self.start_record_time == nil then
        return
    end

    local record_time = Time.realtimeSinceStartup - self.start_record_time
    local elapse_time = self.record_time + record_time
    local left_time = math.floor(60 - elapse_time)
    if left_time < 0 then
        left_time = 0
        self:Close()
        return
    end
    if left_time <= 10 then
        self.uiElemsBinder.countDownNode:SetActive(true)
        self.uiElemsBinder.countDownTxt.text = left_time
        self.uiElemsBinder.tipsTxt.gameObject:SetActive(false)
    end
    
end

function M:StartRecordVoice()
    local Microphone = csharp.Microphone
    local len = Microphone.devices.Length
    if len <= 0 then
        CommonHelper.ShowTips(i18NStr.MICROPHONE_DEVICE_NON_EXIST)
        return
    end
    for i = 1, len do
        log("device = %s", Microphone.devices[i - 1])
    end
    self.device_name = Microphone.devices[0]
    local minFreq, maxFreq = Microphone.GetDeviceCaps(self.device_name, 0, const.chat.voice_frequency)
    log("minFreq:%s,maxFreq:%s", minFreq, maxFreq)
    
    --maxFreq = 6000
    -- if minFreq == 0 and maxFreq == 0 then
    --     maxFreq = const.chat.voice_frequency
    -- end
    maxFreq = const.chat.voice_frequency
    if Microphone.IsRecording(nil) then
        CommonHelper.ShowTips(i18NStr.MICROPHONE_RECORDING_TIPS)
        return
    end
    self.start_record_time = Time.realtimeSinceStartup
    self.audioClip = Microphone.Start(Microphone.devices[0], false, 60, maxFreq)
end

function M:StopRecordVoice()
    local Microphone = csharp.Microphone
    if self.device_name == nil then
        return
    end
    if not Microphone.IsRecording(self.device_name) then
        --CommonHelper.ShowTips("NOT RECORD!")
        return
    end
    local pos = Microphone.GetPosition(self.device_name)
    log("pos ======== %s", pos)
    if pos <= 0 then
        Microphone.End(self.device_name)
        --CommonHelper.ShowTips("vioce record too short!")
        return
    end

    Microphone.End(self.device_name)
    
    local AudioHelper = csharp.AudioHelper
    --local save_file_name = string.format("riichicity_record-%s.wav", DateUtil.PrintCurDate())
    --local file_path = csharp.Application.persistentDataPath .. "/" .. save_file_name
    --AudioHelper.FromAudioClip(self.audioSource.clip, pos, true, file_path)
    local samples = pos
    local channels = self.audioClip.channels
    self.samples = self.samples + samples
    self.channels = channels
    --local bytes = AudioHelper.AudioToByte(self.audioClip, pos)
    --local bytes = AudioHelper.FromAudioClip(self.audioClip, pos, false, nil)
    local bytes = FunctionUtil.AudioClipToBytes(self.audioClip, pos)
    self.byte_buffer:WriteBytes(bytes)
    local record_time = Time.realtimeSinceStartup - self.start_record_time
    self.record_time = self.record_time + record_time
    log("StopRecordVoice %s, %s", samples, channels)
end

-- function M:OnTouchUp(pos)
--     local b, localPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.uiElemsBinder.chatVoice.transform, eventData.position)
-- end

-- function M:OnUpdate()
--     if csharp.Application.isMobilePlatform then
--         if csharp.Input.touchCount > 0 then
--             local touch = csharp.Input.GetTouch(0)
--             if touch.phase == csharp.TouchPhase.Began then
--             elseif touch.phase == csharp.TouchPhase.Moved then
--             elseif touch.phase == csharp.TouchPhase.Stationary then
--             elseif touch.phase == csharp.TouchPhase.Canceled or touch.phase == csharp.TouchPhase.Ended then
--                 self:OnTouchUp(touch.position)
--             end
--         end
--     else
--         if csharp.Input.GetMouseButtonDown(0) then
--         elseif csharp.Input.GetMouseButtonUp(0) then
--             local mousePosition = csharp.Input.mousePosition
--             self:OnTouchUp(cache_vec2:Set(mousePosition.x, mousePosition.z))
--         elseif csharp.Input.GetMouseButton(0) then
--         end
--     end
-- end

function M:OnVoiceDrag(is_cancle)
    local uiElemsBinder = self.uiElemsBinder
    if self.is_cancle ~= is_cancle then
        self.is_cancle = is_cancle
        if is_cancle then
            self:StopRecordVoice()
            uiElemsBinder.cancleNode:SetActive(true)
            uiElemsBinder.recordNode:SetActive(false)
        else
            self:StartRecordVoice()
            uiElemsBinder.cancleNode:SetActive(false)
            uiElemsBinder.recordNode:SetActive(true)
        end
    end
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
