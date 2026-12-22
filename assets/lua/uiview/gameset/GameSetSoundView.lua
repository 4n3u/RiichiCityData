local MultiToggleComp =  require "UIView.Common.MultiToggleComp"
local UIToggleComp = require "UIView.Common.UIToggleComp"
local SimpleListView = require "UIView.Common.SimpleListView"
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local lightColor = Color.New(1, 1, 1, 1)
local greyColor = Color.New(154 / 255,144 / 255, 144 / 255, 1)

local sound_idx_to_ctrl_type = {
    [1] = SoundCtrlType.AllSound,
    [2] = SoundCtrlType.BgMusic,
    [3] = SoundCtrlType.OperAudio,
    [4] = SoundCtrlType.BgLiZhiMusic,
    [5] = SoundCtrlType.Audio,
    [6] = SoundCtrlType.Voice,
    [7] = SoundCtrlType.VoiceOut,
}

local event_toggle = {
    [1] = "total_volume_click",
    [2] = "bgm_click",
    [3] = "other_voices_click",
    [4] = "riichi_bgm_click",
    [5] = "game_voice_click",
    [6] = "sound_effect_click",
    [7] = "sound_effect_click"
}

local event_adjust = {
    [1] = "total_volume_adjust",
    [2] = "bgm_adjust",
    [3] = "other_voices_adjust",
    [4] = "riichi_bgm_adjust",
    [5] = "game_voice_adjust",
    [6] = "sound_effect_adjust",
    [7] = "sound_effect_adjust"
}


function M:ctor()
    --self.IsDestoryOnClose = false
end

function M:OnInit(viewGo)
    self.is_on_show = nil
    local sound_items = {}
    self.sound_items = sound_items
    local uiElemsBinder = self.uiElemsBinder
    for _, sound_item in ipairs(uiElemsBinder.sound_items) do
        local elemsBinder = CommonHelper.GetUIElemBinder(sound_item)
        sound_items[_] = elemsBinder
        elemsBinder.toggle_comp = UIToggleComp.new(elemsBinder.toggle, true, nil, function(is_select, idx)
            self:OnSoundToggle(is_select, idx)
        end, _)
        UITools.AddSelfOnDrag(self, elemsBinder.slider.gameObject, nil,self.OnBeginDrag,self.OnEndDrag)
        UITools.AddSelfSliderListener(self, elemsBinder.slider.gameObject, self.OnSliderChange, _)
        UITools.AddSelfLongPressHandle(self, elemsBinder.slider.gameObject, self.OnSliderLongPress, _)
    end
    self.sound_list_view = SimpleListView.new(uiElemsBinder.customRoles, uiElemsBinder.headItem, self.OnInitSoundItem, self.OnUpdateSoundItem, self)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.role_config_data = {}
    self.cur_preview_id = nil
    self.cur_check_role = nil
    self.timerTable2 = nil
    self.countDownTimer = nil
    self.ignore_change = false
    self.is_stop_role_sound = false
end

function M:OnBeginDrag()
    self.uiElemsBinder.scrollView.vertical = false
end

function M:OnEndDrag()
    self.uiElemsBinder.scrollView.vertical = true
end

function M:OnShow()
    self:UpdateSoundToggle()
    self.is_on_show = true
    self.timerTable2 = TimerTable.new()
    self:UpdataRoleShow()
    CommonHelper.GameFlowLog("aciton_audio_display")
end

function M:UpdataRoleShow()
    self.role_config_data = {}
    local volume_cfg = Configuration.role_volume_config
    for k,list in pairs(volume_cfg or {}) do
        for _,v in pairs(list or {}) do
            local item = {
                role_id = v.role_id,
                volume_id = v.volume_id,
                distinguish_model = v.distinguish_model,
                distinguish_skin = v.distinguish_skin,
                sort_id = k * _,
                name = v.name
            }
            table.insert(self.role_config_data, item)
        end
    end

    table.sort(self.role_config_data,function (a,b)
        if a.role_id == b.role_id then
           return a.sort_id < b.sort_id
        else
            return a.role_id < b.role_id
        end
    end)
    self.cur_check_role = self.role_config_data[1]
    self.ignore_change = true
    self.sound_list_view:UpdateListData(self.role_config_data)
    self.ignore_change = false
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.liZhiBGMTipsBtn, self.OnClickLiZhiBGMTipsBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.voiceTipsBtn, self.OnClickVoiceTipsBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.voiceOutTipsBtn, self.OnClickVoiceOutTipsBtn)
    Event.AddSelfListener(self, NetEvt.onTipsClose, self.OnTipsClose) 
end

function M:OnTipsClose(go)
    self:OnEndDrag()
end

function M:OnClickLiZhiBGMTipsBtn(go)
    self:OnBeginDrag()
    UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr.SETTINGS_AUDIO_MUSIC_RIICHI_TIPS, go.transform.position)
end

function M:OnClickVoiceTipsBtn(go)
    self:OnBeginDrag()
    UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr.SETTINGS_AUDIO_CHAR_TABLE_TIPS, go.transform.position)
end

function M:OnClickVoiceOutTipsBtn(go)
    self:OnBeginDrag()
    UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr.SETTINGS_AUDIO_CHAR_OTHER_TIPS, go.transform.position)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.is_on_show = nil
    self.isToggleCloseType = nil
    self:StopCountDownTimer()
    if self.timerTable2 then
        self.timerTable2:Clear()
        self.timerTable2 = nil
    end

end

--界面销毁
function M:OnDestroy()
end


function M:OnSliderLongPress(go,idx)
    if not self.is_on_show then
        return
    end
    local eventStr = UIHelper.CreateEventKey(event_adjust[idx]);
    CommonHelper.GameFlowLog(eventStr);
end

function M:OnSliderChange(go, value, idx)
    if not self.is_on_show then
        return
    end

    local ctrl_type = sound_idx_to_ctrl_type[idx]
    local allVolume_cfg_item = SoundManager.GetVolumeCfgItem(SoundCtrlType.AllSound)
    if ctrl_type == SoundCtrlType.AllSound then
        --其他音效也跟着影响
        for _, soud_ctrl_type in ipairs(sound_idx_to_ctrl_type) do
            if soud_ctrl_type == SoundCtrlType.AllSound then
                SoundManager.UpdateVolume(ctrl_type, value)
            else
                SoundManager.UpdateGameVolume(soud_ctrl_type, value)
            end
        end
        self:SetRoleViewWithAll(value)
    else
        SoundManager.UpdateVolume(ctrl_type, value)
    end
    self:UpdateSoundToggle()
end

function M:OnSoundToggle(is_select, idx)
    local ctrl_type = sound_idx_to_ctrl_type[idx]
    local allVolume_cfg_item = SoundManager.GetVolumeCfgItem(SoundCtrlType.AllSound)
    local volume_cfg_item = SoundManager.GetVolumeCfgItem(ctrl_type)
    local eventStr = UIHelper.CreateEventKey(event_toggle[idx]);
    CommonHelper.GameFlowLog(eventStr);
    SoundManager.UpdateVolumeToggle(ctrl_type, is_select)
    if ctrl_type == SoundCtrlType.AllSound then
        --其他音效也跟着影响
        for _, soud_ctrl_type in ipairs(sound_idx_to_ctrl_type) do
            SoundManager.UpdateVolumeToggle(soud_ctrl_type, is_select)
        end
        self:UpdataRoleShow()
        
    else
        --如果开关打开开关发现总开关是关闭的，那么打开总开关。
        if allVolume_cfg_item.toggle == false and is_select == true then
            SoundManager.UpdateVolumeToggle(SoundCtrlType.AllSound, true)
        end
        --如果关闭开关发现总开关是开启的，那么关闭总开关。
        if allVolume_cfg_item.toggle == true and is_select == false then
            local isOtherAllClose = true
            for _, ctrl_type in ipairs(sound_idx_to_ctrl_type) do
                local volume_cfg_item = SoundManager.GetVolumeCfgItem(ctrl_type)
                if ctrl_type ~= SoundCtrlType.AllSound and volume_cfg_item.toggle == true then
                    isOtherAllClose = false
                    break
                end
            end
            if isOtherAllClose then
                SoundManager.UpdateVolumeToggle(SoundCtrlType.AllSound, false)
            end
        end
        SoundManager.UpdateVolumeToggle(ctrl_type, is_select)
    end
    self:UpdateSoundToggle()
    if ctrl_type == SoundCtrlType.Voice or ctrl_type == SoundCtrlType.VoiceOut then 
        self.sound_list_view:ReloadDatas()
    end
end

function M:UpdateSoundToggle()
    local allVolume_cfg_item = SoundManager.GetVolumeCfgItem(SoundCtrlType.AllSound)
    for _, ctrl_type in ipairs(sound_idx_to_ctrl_type) do
        --如果全局音量是flase或者0，那么其他音量都不可拖动，开关打开但是标志为静音
        if ctrl_type ~= SoundCtrlType.AllSound and (allVolume_cfg_item.toggle == false) then
            local volume_cfg_item = SoundManager.GetVolumeCfgItem(ctrl_type)
            self.sound_items[_].toggle_comp:SetSelect(volume_cfg_item.toggle)
            self:SetSoundImg(self.sound_items[_],0,volume_cfg_item.toggle)
            self.sound_items[_].slider.value = volume_cfg_item.volume
        else
            local volume_cfg_item = SoundManager.GetVolumeCfgItem(ctrl_type)
            self.sound_items[_].toggle_comp:SetSelect(volume_cfg_item.toggle)
            self.sound_items[_].slider.value = volume_cfg_item.volume
            self:SetSoundImg(self.sound_items[_],volume_cfg_item.volume,volume_cfg_item.toggle)
        end
    end
end

function M:SetSoundImg(soundItem,value,toggle)
    local spriteResName = ""
    soundItem.fillImg.color = lightColor
    soundItem.slider.interactable = toggle
    if value == 0 or toggle == false then
        spriteResName = "set_sound_icon_0"
        soundItem.fillImg.color = greyColor
    elseif value <= 1/3 then
        spriteResName = "set_sound_icon_1"
    elseif value <= 2/3 then
        spriteResName = "set_sound_icon_2"
    elseif value <= 1 then
        spriteResName = "set_sound_icon_3"
    end
    if soundItem.curVoiceImgRes and soundItem.curVoiceImgRes == spriteResName then
        return
    end
    soundItem.curVoiceImgRes = spriteResName
    soundItem.voiceImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("SetAndHelp", spriteResName)
end

--统一设置角色音量
function M:SetRoleViewWithAll(value)
    local volume_cfg = Configuration.role_volume_config
    for k, item_info in pairs(volume_cfg or {}) do
        local volume_id = item_info.volume_id
        if volume_id then
            SoundManager.UpdateRoleVolume(volume_id, value)
        end
    end
    self:UpdataRoleShow()
end

----

function M:OnInitSoundItem(item_info)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.toggle_comp = UIToggleComp.new(elemsBinder.toggle, true, nil, function(is_select, item_info)
        self:OnRoleSoundToggle(is_select, item_info)
    end, item_info)
    UITools.AddSelfSliderListener(self, elemsBinder.slider.gameObject, self.OnRoleSliderChange,item_info)
    return item_info
end

function M:OnUpdateSoundItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local model = #data.distinguish_model > 0 and data.distinguish_model[1] or 0
    local skin_id = #data.distinguish_skin > 0 and data.distinguish_skin[1] or 0
    elemsBinder.roleHead.sprite = UIHelper.LoadHeadSimple(data.role_id, skin_id,model, self.uiResLoaderCmptCache)
    elemsBinder.roleNameText.text = i18NStr[data.name]
    local all_volume_cfg_item = SoundManager.GetVolumeCfgItem(SoundCtrlType.AllSound)
    local volume_cfg_item = SoundManager.GetRoleVolumeCfgItem(data.volume_id)
    local isOpen = volume_cfg_item.toggle and all_volume_cfg_item.toggle
    elemsBinder.toggle_comp:SetSelect(isOpen)
    elemsBinder.slider.interactable = isOpen
    elemsBinder.voiceOffFlag:SetActive(not isOpen)
    elemsBinder.slider.value = volume_cfg_item.volume

    if isOpen then
        if volume_cfg_item.volume <= 0 then
            elemsBinder.normal1:SetActive(false)
            elemsBinder.normal2:SetActive(true)
        else
            elemsBinder.normal1:SetActive(true)
            elemsBinder.normal2:SetActive(false)
        end
    end

end

function M:OnRoleSliderChange(go,val,item_info)

    if self.ignore_change then
        return
    end

    local data = item_info.data
    SoundManager.UpdateRoleVolume(data.volume_id,val)
    if val <= 0 then
        item_info.elemsBinder.normal2:SetActive(true)
        item_info.elemsBinder.normal1:SetActive(false)
    else
        item_info.elemsBinder.normal2:SetActive(false)
        item_info.elemsBinder.normal1:SetActive(true)
    end

    if self.is_stop_role_sound == false then
        SoundManager.StopAudioByType(SoundType.Voice)
        SoundManager.StopAudioByType(SoundType.Chat)
        self.is_stop_role_sound = true
    end
    local set_val = SoundManager.GetRoleVolumeByCtrlId(data.volume_id)
    local set_sound_type = SoundType.Voice
    local scene_type = SoundManager.GetSoundSceneType()
    if scene_type == 2 then
        set_sound_type = SoundType.Chat
    end
    csharp.soundMgr:SetSoundVolume(set_sound_type, set_val)
    if self.cur_preview_id ~= data.volume_id or self.cur_preview_id == nil then
      self.cur_preview_id = data.volume_id
      self.cur_check_role = data
      self:PlayRoleVolumePreview(data)
    end
end


function M:PlayRoleVolumePreview(data)
    local model = 0
    local skin_id = 0
    if #data.distinguish_model > 0 then
        model = data.distinguish_model[1]
    end
    if #data.distinguish_skin > 0 then
        skin_id = data.distinguish_skin[1]
    end
    self:StopCountDownTimer()

    local set_sound_type = SoundType.Voice
    local scene_type = SoundManager.GetSoundSceneType()
    if scene_type == 2 then
        set_sound_type = SoundType.Chat
    end
    local len = SoundManager.PlayWithRole(data.role_id,skin_id,model,6010,set_sound_type)
    self.countDownTimer = self.timerTable2:Append(function ()
     self.cur_preview_id = nil
    end,len,1)
end

function M:OnRoleSoundToggle(is_select, item_info)
    local all_volume_cfg_item = SoundManager.GetVolumeCfgItem(SoundCtrlType.AllSound)
    if is_select and (all_volume_cfg_item.toggle == false ) then --or all_volume_cfg_item.volume <= 0
        item_info.elemsBinder.toggle_comp:SetSelect(false)
        return
    end
    item_info.elemsBinder.slider.interactable = is_select
    SoundManager.UpdateRoleVolumeToggle(item_info.data.volume_id, is_select)
    if is_select == false then
        local eventStr = UIHelper.CreateEventKey("close_"..item_info.data.volume_id);
        CommonHelper.GameFlowLog(eventStr);
    end
    item_info.elemsBinder.voiceOffFlag:SetActive(not is_select)
end

function M:StopCountDownTimer()
    if self.countDownTimer then
        self.countDownTimer:Stop()
        self.countDownTimer = nil
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder, self.uiResLoaderCmptCache)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.lan_Text[1].text = i18NStr.SETTINGS_AUDIO_OVERALL
    uiElemsBinder.lan_Text[2].text = i18NStr.SETTINGS_AUDIO_OVERALL_OVERALLVOLUME
    uiElemsBinder.lan_Text[3].text = i18NStr.SETTINGS_AUDIO_MUSIC
    uiElemsBinder.lan_Text[4].text = i18NStr.SETTINGS_AUDIO_MUSIC_LOBBY
    uiElemsBinder.lan_Text[5].text = i18NStr.SETTINGS_AUDIO_MUSIC_MATCH
    uiElemsBinder.lan_Text[6].text = i18NStr.SETTINGS_AUDIO_MUSIC_RIICHI
    uiElemsBinder.lan_Text[7].text = i18NStr.SETTINGS_AUDIO_MUSIC_SOUNDEFFECT
    uiElemsBinder.lan_Text[8].text = i18NStr.SETTINGS_AUDIO_CHAR
    uiElemsBinder.lan_Text[9].text = i18NStr.SETTINGS_AUDIO_CHAR_TABLE
    uiElemsBinder.lan_Text[10].text = i18NStr.SETTINGS_AUDIO_CHAR_OTHER
    uiElemsBinder.lan_Text[11].text = i18NStr.SETTINGS_AUDIO_CHAR_CUSTOM
    uiElemsBinder.lan_Text[12].text = i18NStr.SETTINGS_AUDIO_CHAR_CUSTOM_TIPS
end

return M
