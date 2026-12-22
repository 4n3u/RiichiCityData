--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/12/9 19:12:04
    Comment: 设置的基础设置界面
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local MultiToggleComp =  require "UIView.Common.MultiToggleComp"
local UIToggleComp =  require "UIView.Common.UIToggleComp"
local DropDownListComp = require "UIView/Common/DropDownListComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local sound_idx_to_ctrl_type = {
    [1] = SoundCtrlType.AllSound,
    [2] = SoundCtrlType.BgMusic,
    [3] = SoundCtrlType.BgLiZhiMusic,
    [4] = SoundCtrlType.Audio,
    [5] = SoundCtrlType.Voice,
    [6] = SoundCtrlType.OperAudio,
}

local language_idx_to_type = {
    [1] = LanguageType.Japanese,
    [2] = LanguageType.English,
    [3] = LanguageType.ChineseTraditional,
    [4] = LanguageType.Korean,
    [5] = LanguageType.ChineseSimplified,
}

local event_toggle = {
    [1]="total_volume_click",
    [2] = "bgm_click",
    [3] = "riichi_bgm_click",
    [4] = "game_voice_click",
    [5] = "sound_effect_click",
    [6] = "other_voices_click"
}

local event_adjust = {
    [1] = "total_volume_adjust",
    [2] = "bgm_adjust",
    [3] = "riichi_bgm_adjust",
    [4] = "game_voice_adjust",
    [5] = "sound_effect_adjust",
    [6] = "other_voices_adjust"
}

function M:ctor()
    self.IsDestoryOnClose = false
end

function M:OnInit(viewGo)
    self.is_on_show = nil
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local sound_items = {}
    self.sound_items = sound_items
    local uiElemsBinder = self.uiElemsBinder
    for _, sound_item in ipairs(uiElemsBinder.sound_items) do
        local elemsBinder = CommonHelper.GetUIElemBinder(sound_item)
        sound_items[_] = elemsBinder
        elemsBinder.toggle_comp = UIToggleComp.new(elemsBinder.toggle, true, nil, function(is_select, idx)
           self:OnSoundToggle(is_select, idx)
        end, _)
        UITools.AddSelfSliderListener(self, elemsBinder.slider.gameObject, self.OnSliderChange, _)
        UITools.AddSelfLongPressHandle(self, elemsBinder.slider.gameObject, self.OnSliderLongPress, _)
    end
    local out_card_type = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetOutCardType()
    self.outcard_comp = MultiToggleComp.new(uiElemsBinder.out_card_toggle, out_card_type, nil, self.OnClickOutCardComp, self)

    local dbclick_pass_type = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetDoubleClickPassCardType()
    --过牌设置2
    self.dbclick_toggle = UIToggleComp.new(uiElemsBinder.pass_card_toggle[1], dbclick_pass_type == 1, nil, function(is_select,idx)
        self:OnClickDoublePassToggle(is_select,idx)
    end,self)

    local rclick_pass_type = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetRightClickPassCardType()

    self.rclick_toggle = UIToggleComp.new(uiElemsBinder.pass_card_toggle[2], rclick_pass_type == 1, nil,function(is_select,idx)
        self:OnClickRightPassToggle(is_select,idx)
    end,self)
    
    local select_language = LocalizationUtil.GetLanguage()
    local select_idx = 1
    for _, lan in ipairs(language_idx_to_type) do
        if lan == select_language then
            select_idx = _
            break
        end
    end
    self.language_comp = MultiToggleComp.new(uiElemsBinder.language_items, select_idx, nil, self.OnLanguageSelect, self)
    local select_wg_idx = 1
    if LocalizationUtil.GetWGTag() == 1 then
        select_wg_idx = 2
    end
    self.wg_comp = MultiToggleComp.new(uiElemsBinder.wg_toggle, select_wg_idx, nil, self.OnSelectWG, self)
    --self.language_dropdown = DropDownListComp.new(uiElemsBinder.selectLanguage, select_idx, nil, self.OnLanguageSelect)
    self.mo_qie_binder = CommonHelper.GetUIElemBinder(uiElemsBinder.moQieNode)
    local is_moqie_tips = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetMoQieTips()
    local select_mo_qie_idx = 1
    if is_moqie_tips == 1 then
        select_mo_qie_idx = 2
    end
    self.mo_qie_comp =  MultiToggleComp.new(self.mo_qie_binder.toggle_list, select_mo_qie_idx, nil, self.OnSelectMoQie, self)

    local select_frame_rate = DeviceManager.GetCurTargetFrameRate()
    self.frame_rate_comp =  MultiToggleComp.new(uiElemsBinder.frame_rates, select_frame_rate, nil, self.OnSelectFrameRate, self)
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self:UpdateSoundToggle()
    self.is_on_show = true
    --在游戏中不运行切换语言
    -- if GameModules.CtrlMgr:GetCtrl(ECtrlType.Scene):GetCurScene() == SceneType.NormalGame then
    --     self.uiElemsBinder.languageItem:SetActive(false)
    -- end
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.is_on_show = false
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickOutCardComp(idx, pre_select_idx)
    GameModules.ModelMgr:GetModel(EModelType.NormalGame):UpdateOutCardType(idx)
    if idx == 1 then
        local eventStr = UIHelper.CreateEventKey("double_tap_click");
        CommonHelper.GameFlowLog(eventStr);
    else
        local eventStr = UIHelper.CreateEventKey("single_tap_click");
        CommonHelper.GameFlowLog(eventStr);
    end
end

function M:OnLanguageSelect(idx, pre_select_idx)
    LocalizationUtil.ChangeLanguage(language_idx_to_type[idx])
    local eventStr = UIHelper.CreateEventKey("language_"..string.lower(language_idx_to_type[idx]));
    CommonHelper.GameFlowLog(eventStr);
end

function M:OnSelectWG(idx, pre_select_idx)
    if idx == 2 then
        LocalizationUtil.SetWGTag(1)
        local eventStr = UIHelper.CreateEventKey("tiles_general");
        CommonHelper.GameFlowLog(eventStr);
    else
        LocalizationUtil.SetWGTag(0)
        local eventStr = UIHelper.CreateEventKey("tiles_marks");
        CommonHelper.GameFlowLog(eventStr);
    end
end

function M:OnSelectMoQie(idx, pre_select_idx)
    local is_moqie_tips = 0
    if idx == 2 then
        is_moqie_tips = 1
    end
    GameModules.ModelMgr:GetModel(EModelType.NormalGame):UpdateMoQieTips(is_moqie_tips)
end

function M:OnSelectFrameRate(idx)
    DeviceManager.SetTargetFrameRate(idx)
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
    if ctrl_type == SoundCtrlType.AllSound then
        --其他音效也跟着影响
        for _, soud_ctrl_type in ipairs(sound_idx_to_ctrl_type) do
            SoundManager.UpdateVolume(soud_ctrl_type, value)
        end
        self:SetRoleViewWithAll(value)
    else
        SoundManager.UpdateVolume(ctrl_type, value)
    end
    self:UpdateSoundToggle()
end

function M:OnSoundToggle(is_select, idx)
    local ctrl_type = sound_idx_to_ctrl_type[idx]
    if ctrl_type == SoundCtrlType.AllSound then
        --其他音效也跟着影响
        for _, soud_ctrl_type in ipairs(sound_idx_to_ctrl_type) do
            SoundManager.UpdateVolumeToggle(soud_ctrl_type, is_select)
        end
    else
        SoundManager.UpdateVolumeToggle(ctrl_type, is_select)
    end
    local eventStr = UIHelper.CreateEventKey(event_toggle[idx]);
    CommonHelper.GameFlowLog(eventStr);
    self:UpdateSoundToggle()
end

function M:UpdateSoundToggle()
    for _, ctrl_type in ipairs(sound_idx_to_ctrl_type) do
        local volume_cfg_item = SoundManager.GetVolumeCfgItem(ctrl_type)
        self.sound_items[_].toggle_comp:SetSelect(volume_cfg_item.toggle)
        self.sound_items[_].slider.value = volume_cfg_item.volume
        self.sound_items[_].slider.interactable = volume_cfg_item.toggle
    end
end

function M:OnClickDoublePassToggle(is_select,idx)
    local set_type = is_select and 1 or 0
    GameModules.ModelMgr:GetModel(EModelType.NormalGame):UpdateDoubleClickPassCardType(set_type)
    if is_select then
        local eventStr = UIHelper.CreateEventKey("double_draw_discard");
        CommonHelper.GameFlowLog(eventStr);
    end
end

function M:OnClickRightPassToggle(is_select,idx)
    local set_type = is_select and 1 or 0
    GameModules.ModelMgr:GetModel(EModelType.NormalGame):UpdateRightClickPassCardType(set_type)
    if is_select then
        local eventStr = UIHelper.CreateEventKey("right_draw_discard");
        CommonHelper.GameFlowLog(eventStr);
    end
end


--统一设置角色音量
function M:SetRoleViewWithAll(value)

    local role_config = Configuration.role_config
    for k, item_info in pairs(role_config) do
        if item_info and item_info.id then
            SoundManager.UpdateRoleVolume(item_info.id, value)
        end
    end
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.item_names[1].text = i18NStr.SET_TOTAL_NAME
    uiElemsBinder.item_names[2].text = i18NStr.SET_BGM_NAME
    uiElemsBinder.item_names[3].text = i18NStr.SET_LIZHI_BGM_NAME
    uiElemsBinder.item_names[4].text = i18NStr.SET_AUDIO_NAME
    uiElemsBinder.item_names[5].text = i18NStr.SET_VOICE_NAME
    uiElemsBinder.item_names[6].text = i18NStr.SET_OUT_CARD_NAME
    uiElemsBinder.item_names[7].text = i18NStr.SET_LANGUAGE_NAME
    uiElemsBinder.item_names[8].text = i18NStr.SET_WG_NAME
    uiElemsBinder.item_names[9].text = i18NStr.SET_OPER_AUDIO_NAME
    uiElemsBinder.item_names[10].text = i18NStr.SET_OPER_AUDIO_TIPS
    uiElemsBinder.frameRateName.text = i18NStr.SET_FRAME_RATE_NAME
    
    local out_card_toggle_names = {[1] = i18NStr.SET_DOUBLE_CLICK, [2] = i18NStr.SET_SINGLE_CLICK}
    self.outcard_comp:UpdateName(out_card_toggle_names)

    local language_names = {[1] = i18NStr.SET_LAN_JAPAN, [2] = i18NStr.SET_LAN_ENGLISH, [3] = i18NStr.SET_LAN_CHINESE,[4]=i18NStr.SET_LAN_KOREA,[5]=i18NStr.SET_LAN_CHINESESIMPLE}
    self.language_comp:UpdateName(language_names)
    --self.language_dropdown:UpdateNames(language_names)
    self.wg_comp:UpdateName({[1] = i18NStr.SET_UNUSE_MARKS, [2] = i18NStr.SET_USE_MARKS})

    self.dbclick_toggle:UpdateName({[1]=i18NStr.DOUBLE_CLICK_PASS,[2]=i18NStr.DOUBLE_CLICK_PASS})
    self.rclick_toggle:UpdateName({[1]=i18NStr.RIGHT_CLICK_PASS,[2]=i18NStr.RIGHT_CLICK_PASS})

    local mo_qie_binder = self.mo_qie_binder
    mo_qie_binder.name.text = i18NStr.SET_MOQIE_NAME
    mo_qie_binder.tips1.text = i18NStr.SET_MOQIE_TIPS1
    mo_qie_binder.tips2.text = i18NStr.SET_MOQIE_TIPS2
    self.mo_qie_comp:UpdateName({i18NStr.SET_MOQIE_1, i18NStr.SET_MOQIE_2})

    self.frame_rate_comp:UpdateName({i18NStr.SET_FRAME_RATE_1, i18NStr.SET_FRAME_RATE_2})
end

return M
