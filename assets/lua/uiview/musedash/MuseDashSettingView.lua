--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local museDashController = require "UIView/MuseDash/MuseDashController"
local MultiToggleComp =  require "UIView.Common.MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local tab_clolors = {
    Color.New(153 / 255, 114 / 255, 224 / 255, 1),
    Color.New(255 / 255, 255 / 255, 1, 1),
}
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class MuseDashSettingViewBinder
---@field closeButton UnityEngine.GameObject
---@field operator_title UnityEngine.UI.Text
---@field text_intro_1 UnityEngine.UI.Text
---@field text_intro_2 UnityEngine.UI.Text
---@field text_voice_title UnityEngine.UI.Text
---@field text_latefast_title UnityEngine.UI.Text
---@field item2 UnityEngine.GameObject
---@field item1 UnityEngine.GameObject
---@field tips UnityEngine.GameObject
---@field text_offset_title UnityEngine.UI.Text
---@field addOffsetOneButton UnityEngine.GameObject
---@field addOffsetOneDotButton UnityEngine.GameObject
---@field reduceOffsetOneDotButton UnityEngine.GameObject
---@field reduceOffsetOneButton UnityEngine.GameObject
---@field reduceSpeedOneButton UnityEngine.GameObject
---@field reduceSpeedOneDotButton UnityEngine.GameObject
---@field addSpeedOneDotButton UnityEngine.GameObject
---@field addSpeedOneButton UnityEngine.GameObject
---@field text_speed_title UnityEngine.UI.Text


function M:OnBindVariable()
    ---@type MuseDashSettingViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local audioType = csharp.PlayerPrefs.GetInt(PrefsKey.dal_muse_audio_type,1);
    local operatorType = csharp.PlayerPrefs.GetInt(PrefsKey.dal_muse_operator_type,1);
    local fastType = csharp.PlayerPrefs.GetInt(PrefsKey.dal_muse_fast_type,1);
    self.pageTabs = MultiToggleComp.new(self.uiElemsBinder.pageTabs, 1, tab_clolors, self.OnClickPageTabs, self)
    self.audioToggle = MultiToggleComp.new(self.uiElemsBinder.audioToggle, audioType, nil, self.OnClickAudioToggle, self)
    self.fastShowToggle = MultiToggleComp.new(self.uiElemsBinder.fastShowToggle, fastType, nil, self.OnClickFastShowToggle, self)
    self.operatorToggle = MultiToggleComp.new(self.uiElemsBinder.operatorToggle, operatorType, nil, self.OnClickOperatorToggle, self)
    self.simulatorBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.simulatorArea)
end

function M:OnShow(bgMusicName)
    self.timerTable = TimerTable.new()
    self.hitTimer = nil;
    self.cur_select_page = 1;
    self.bgMusicName = bgMusicName
    local audioType = csharp.PlayerPrefs.GetInt(PrefsKey.dal_muse_audio_type,1);
    local operatorType = csharp.PlayerPrefs.GetInt(PrefsKey.dal_muse_operator_type,1);
    local fastType = csharp.PlayerPrefs.GetInt(PrefsKey.dal_muse_fast_type,1);
    self.audioToggle:SetSelect(audioType)
    self.operatorToggle:SetSelect(operatorType)
    self.fastShowToggle:SetSelect(fastType)
    self.timerTable:Append(self.SimulatePlay,0.5,1,self);
    self:ShowAjustView();
    SoundManager.StopAudioByType(SoundType.back)
end

function M:ShowAjustView()
    self.offset = csharp.PlayerPrefs.GetFloat(PrefsKey.dal_muse_offset,0);
    self.speed = csharp.PlayerPrefs.GetFloat(PrefsKey.dal_muse_speed,70);
    self.uiElemsBinder.text_speed_number.text = self.speed/10;
    self.uiElemsBinder.text_offset_number.text = self.offset/10;
end

function M:SimulatePlay()
    if self.gameController == nil then
        self.gameController = museDashController.new();
    end
    self.gameController:Dispose();
    self.config = Configuration.dal_muse_game_config[999]
    self.gameController:Init(self.simulatorBinder,self.config,1,true,self.uiResLoaderCmptCache);
end

function M:SimulateEnd()
    if self.gameController then
        self.gameController:Dispose();
    end
    self:SaveAjustData();
end

function M:RefreshPageView()
    for i, v in pairs(self.uiElemsBinder.pageViews) do
        if i ~= self.cur_select_page then
            v:SetActive(false)
        else
            v:SetActive(true)
        end
    end
end

function M:OnClickPageTabs(idx)
    self.cur_select_page = idx;
    if self.cur_select_page == 1 then
        self:SimulatePlay();
    else
        self:SimulateEnd();
    end
    self:RefreshPageView();
end
function M:OnClickAudioToggle(idx)
    csharp.PlayerPrefs.SetInt(PrefsKey.dal_muse_audio_type, idx)
end
function M:OnClickFastShowToggle(idx)
    csharp.PlayerPrefs.SetInt(PrefsKey.dal_muse_fast_type, idx)
end
function M:OnClickOperatorToggle(idx)
    csharp.PlayerPrefs.SetInt(PrefsKey.dal_muse_operator_type, idx)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.closeButton, self.OnClickClose)
    Event.AddSelfListener(self, InternalEvt.Music_Game_Hit, self.OnHit)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.addOffsetOneButton, self.OnClickAddOffsetOneButton)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.addOffsetOneDotButton, self.OnClickAddOffsetOneDotButton)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.reduceOffsetOneButton, self.OnClickReduceOffsetOneButton)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.reduceOffsetOneDotButton, self.OnClickReduceOffsetOneDotButton)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.addSpeedOneButton, self.OnClickAddSpeedOneButton)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.addSpeedOneDotButton, self.OnClickAddSpeedOneDotButton)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.reduceSpeedOneButton, self.OnClickReduceSpeedOneButton)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.reduceSpeedOneDotButton, self.OnClickReduceSpeedOneDotButton)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.tips, self.OnShowTips)
end

function M:OnHit(data)
    self.simulatorBinder.image_tap:SetActive(true);
    self.simulatorBinder.image_tap.transform.position = data.position;
    local time= math.floor(data.hitOffset*10*60)/10;--换算成帧数
    self.simulatorBinder.hitOffset.text = tostring(-time);
    if self.hitTimer then
        self.timerTable:Stop(self.hitTimer);
        self.hitTimer = nil;
    end
    self.hitTimer = self.timerTable:Append(function()
        self.simulatorBinder.image_tap:SetActive(false);
    end,0.5,1)
end

function M:UpdateSpeed()
    self.gameController:UpdateNodeTime(self.speed/10)
end

function M:UpdateHitDelta()
    local hitDelta = self.offset/60;
    self.gameController:UpdateHitDelta(hitDelta/10)
end

function M:OnClickAddOffsetOneButton()
    self.offset = self.offset + 10;
    if self.offset > 200 then
        self.offset = 200
    end
    self.uiElemsBinder.text_offset_number.text = self.offset/10;
    self:SaveAjustData();
end

function M:OnClickAddOffsetOneDotButton()
    self.offset = self.offset + 1;
    if self.offset > 200 then
        self.offset = 200
    end
    self.uiElemsBinder.text_offset_number.text = self.offset/10;
    self:SaveAjustData();
end

function M:OnClickReduceOffsetOneButton()
    self.offset = self.offset - 10;
    if self.offset < -200 then
        self.offset = -200
    end
    self.uiElemsBinder.text_offset_number.text = self.offset/10;
    self:SaveAjustData();
end

function M:OnClickReduceOffsetOneDotButton()
    self.offset = self.offset - 1;
    if self.offset < -200 then
        self.offset = -200
    end
    self.uiElemsBinder.text_offset_number.text = self.offset/10;
    self:SaveAjustData();
end

function M:OnClickAddSpeedOneButton()
    self.speed = self.speed + 10;
    if self.speed > 120 then
        self.speed = 120
    end
    self.uiElemsBinder.text_speed_number.text = self.speed/10;
    self:SaveAjustData();
end

function M:OnClickAddSpeedOneDotButton()
    self.speed = self.speed + 1;
    if self.speed > 120 then
        self.speed = 120
    end
    self.uiElemsBinder.text_speed_number.text = self.speed/10;
    self:SaveAjustData();
end

function M:OnClickReduceSpeedOneButton()
    self.speed = self.speed - 10;
    if self.speed < 10 then
        self.speed = 10
    end
    self.uiElemsBinder.text_speed_number.text = self.speed/10;
    self:SaveAjustData();
end
function M:OnClickReduceSpeedOneDotButton()
    self.speed = self.speed - 1;
    if self.speed < 10 then
        self.speed = 10
    end
    self.uiElemsBinder.text_speed_number.text = self.speed/10;
end

function M:OnShowTips(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.act_dal_event_mg_set_text_time_info, pos)
end

function M:SaveAjustData()
    csharp.PlayerPrefs.SetFloat(PrefsKey.dal_muse_offset, self.offset)
    csharp.PlayerPrefs.SetFloat(PrefsKey.dal_muse_speed, self.speed)
end

function M:OnClickClose()
    self:Close()
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self:SimulateEnd();
    self.gameController = nil;
    if self.timerTable then
        self.timerTable:Clear();
        self.timerTable = nil;
        self.hitTimer = nil;
    end
    if not SoundManager.IsPlayActBgMusic(self.bgMusicName) then
        SoundManager.Play(self.bgMusicName,SoundType.back,true);
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.pageTabs:UpdateName({i18NStr.act_dal_event_mg_set_title_note,i18NStr.act_dal_event_mg_set_title_game})
    self.operatorToggle:UpdateName({i18NStr.act_dal_event_mg_set_text_mode_LR,i18NStr.act_dal_event_mg_set_text_mode_UD})
end

return M
