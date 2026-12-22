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
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
    self.musicController = nil;
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class MuseDashViewBinder
---@field simpleMusicPlayer UnityEngine.AudioSource
---@field clickLevel UnityEngine.GameObject
---@field clickLevelImg UnityEngine.UI.Image
---@field resultLevel UnityEngine.GameObject
---@field resultLevelImg UnityEngine.UI.Image
---@field ready UnityEngine.GameObject
---@field gO UnityEngine.GameObject
---@field background_1 UnityEngine.RectTransform
---@field background_2 UnityEngine.RectTransform
---@field background_3 UnityEngine.UI.Image
---@field background_4 UnityEngine.RectTransform
---@field stateImgObj UnityEngine.GameObject
---@field comboCountTxt UnityEngine.UI.Image
---@field comboCount UnityEngine.GameObject
---@field stateImg UnityEngine.UI.Image
---@field progressSlider UnityEngine.UI.Slider
---@field text_score UnityEngine.UI.Text
---@field stopButton UnityEngine.GameObject
function M:OnBindVariable()
    ---@type MuseDashViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.gameController = museDashController.new();
    ---@type MuseDashModel
    self.museDashModel = GameModules.ModelMgr:GetModel(EModelType.MuseDashModel)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(musicId,mode)
    self.timerTable = TimerTable.new()
    self.hitTimer = nil;
    self.mode = mode;
    self.musicId = musicId;
    self.config = Configuration.dal_muse_game_config[musicId]
    self:InitViewInfo();
    GameHelper.PauseHallBGM()
    --SoundManager.StopAudioByType(SoundType.back)
    if csharp.Application.platform == csharp.RuntimePlatform.Android then
        DeviceManager.ToggelFrameCheck(false,60);
    end
    self.gameController:Init(self.uiElemsBinder,self.config,mode,false,self.uiResLoaderCmptCache);
    self.timerTable:Append(self.UpdateProgress,0.05,-1,self);
    self.isShowSpeed = csharp.PlayerPrefs.GetInt(PrefsKey.dal_muse_fast_type,1);
    self.museDashModel:CheckSoundEffect();
end

function M:UpdateProgress()
    self.uiElemsBinder.progressSlider.value = self.gameController:GetProgress();
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.stopButton, self.OnClickClose)
    --UITools.AddSelfClickHandle(self,self.uiElemsBinder.image_score, self.OnClickGM)
    --UITools.AddSelfClickHandle(self,self.uiElemsBinder.tipsObj, self.OnTips)
    --Event.AddSelfListener(self, InternalEvt.CMD_LEVEL_LOADED, self.OnInnerEvtLevelLoaded)
    Event.AddSelfListener(self, InternalEvt.Music_Game_Hit, self.OnHit)
    Event.AddSelfListener(self, InternalEvt.Music_Game_ContinuousHitEnd, self.OnContinuousHitEnd)
    Event.AddSelfListener(self, InternalEvt.Music_Game_ContinuousHitStart, self.OnContinuousHitStart)
    Event.AddSelfListener(self, InternalEvt.Music_Game_Miss, self.OnMiss)
    Event.AddSelfListener(self, InternalEvt.Music_Game_End, self.OnEnd)
    Event.AddSelfListener(self, InternalEvt.Music_Game_Exit, self.OnExit)
    Event.AddSelfListener(self, InternalEvt.Music_Game_GoOn, self.OnGoOn)
    Event.AddSelfListener(self, InternalEvt.Music_Game_Restart, self.OnRestart)
    Event.AddSelfListener(self, InternalEvt.CMD_APPLICATION_PAUSE, self.OnApplicationPause)
    Event.AddSelfListener(self, InternalEvt.museDashTriggerZoomIn, self.OnMuseDashTriggerZoomIn)
    Event.AddSelfListener(self, InternalEvt.museDashTriggerZoomOut, self.OnMuseDashTriggerZoomOut)
    Event.AddSelfListener(self, InternalEvt.museDashTriggerShake, self.OnMuseDashTriggerShake)
    Event.AddSelfListener(self, NetEvt.s2c_cmd_enter_room, self.OnCMDEnterRoom)
    Event.AddSelfListener(self, InternalEvt.MusicGameGM, self.OnForceEnd)
end

function M:OnForceEnd(data)
    self.gameController:GMForceEnd( data)
end

function M:OnMuseDashTriggerZoomIn()
    self.uiElemsBinder.centerAnim:Play("MuseDash_Center_ZoomIn",0,0);
end

function M:OnMuseDashTriggerZoomOut()
    self.uiElemsBinder.centerAnim:Play("MuseDash_Center_ZoomOut",0,0);
end

function M:OnMuseDashTriggerShake()
    self.uiElemsBinder.shakeAnim:Play("Root_Shake",0,0);
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    if self.gameController.isStart then
        self.gameController:Pause();
    end
    UIHelper.ShowView(UIViewDef.MuseDashPause,self.musicId,self.mode);
end

function M:OnClickGM()
    UIHelper.ShowView(UIViewDef.MusicGameGM,self.gameController.totalMusicNode);
end

function M:OnContinuousHitEnd()
    self.uiElemsBinder.continueHit:SetActive(false)
end

function M:OnContinuousHitStart(value)
    self.uiElemsBinder.continueHit:SetActive(true)
    self.uiElemsBinder.hitCount.text = value
    self.uiElemsBinder.continueHitAnim:Play("ContinueHit",0,0);
end

function M:CheckComboState(combo)
    if combo >= 5 then
        if combo > 100 then
            if self.uiElemsBinder.bubbleEffectA.activeSelf then
                self.uiElemsBinder.bubbleEffectA:SetActive(false);
            end
            if self.uiElemsBinder.bubbleEffectB.activeSelf == false then
                self.uiElemsBinder.bubbleEffectB:SetActive(true);
            end
            if self.uiElemsBinder.comboCount.activeSelf then
                self.uiElemsBinder.comboCount:SetActive(false);
            end
            if self.uiElemsBinder.comboCount2.activeSelf == false then
                self.uiElemsBinder.comboCount2:SetActive(true);
                self.uiElemsBinder.stateImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MuseDash", "top_item_combo_more_image_combo_gold")
            end
        else
            if self.uiElemsBinder.bubbleEffectA.activeSelf == false then
                self.uiElemsBinder.bubbleEffectA:SetActive(true);
            end
            if self.uiElemsBinder.bubbleEffectB.activeSelf then
                self.uiElemsBinder.bubbleEffectB:SetActive(false);
            end
            if self.uiElemsBinder.comboCount.activeSelf == false then
                self.uiElemsBinder.comboCount:SetActive(true);
                self.uiElemsBinder.stateImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MuseDash", "top_item_combo_normal_image_combo_purple")
            end
            if self.uiElemsBinder.comboCount2.activeSelf then
                self.uiElemsBinder.comboCount2:SetActive(false);
            end
        end
    else
        if self.uiElemsBinder.bubbleEffectA.activeSelf then
            self.uiElemsBinder.bubbleEffectA:SetActive(false);
        end
        if self.uiElemsBinder.bubbleEffectB.activeSelf then
            self.uiElemsBinder.bubbleEffectB:SetActive(false);
        end
        if self.uiElemsBinder.comboCount.activeSelf == false then
            self.uiElemsBinder.comboCount:SetActive(true);
            self.uiElemsBinder.stateImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MuseDash", "top_item_combo_normal_image_combo_purple")
        end
        if self.uiElemsBinder.comboCount2.activeSelf then
            self.uiElemsBinder.comboCount2:SetActive(false);
        end
    end
end

---lv=lv,score=0,combo=0
function M:OnHit(data)
    self.uiElemsBinder.text_score.text = data.score;
    self:CheckComboState(data.combo);
    if self.uiElemsBinder.comboCount.activeSelf then
        self.uiElemsBinder.comboCountTxt.text = data.combo;
        self.uiElemsBinder.comboCountAnim:Play("ComboCount",0,0);
    elseif self.uiElemsBinder.comboCount2.activeSelf then
        self.uiElemsBinder.comboCountTxt2.text = data.combo;
        self.uiElemsBinder.comboCountAnim2:Play("ComboCount",0,0);
    end
    self.uiElemsBinder.clickLevel:SetActive(true);
    self.uiElemsBinder.clickLevelAnim:Play("clickLevel",0,0);
    local lv = math.abs(data.lv)
    local imgRes = "center_judgmentresults_up_image_tips_good";
    if lv == 2 then
        imgRes = "center_judgmentresults_up_image_tips_great";
    elseif lv == 3 then
        imgRes = "center_judgmentresults_up_image_tips_perfect";
    elseif lv == 4 then
        imgRes = "center_judgmentresults_up_image_tips_perfectplus";
    end
    self.uiElemsBinder.clickLevelImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MuseDash",imgRes);
    self.uiElemsBinder.clickLevelImg:SetNativeSize();

    if lv < 4 then
        if self.isShowSpeed == 1 then
            self.uiElemsBinder.speedResult:SetActive(true);
            if data.lv > 0 then
                self.uiElemsBinder.speedResultImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MuseDash","center_judgmentresults_up_image_tips_fast");
            else
                self.uiElemsBinder.speedResultImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MuseDash","center_judgmentresults_up_image_tips_late");
            end
            self.uiElemsBinder.speedResultImg:SetNativeSize();
        end
    else
        self.uiElemsBinder.speedResult:SetActive(false);
    end

    if self.hitTimer then
        self.timerTable:Stop(self.hitTimer);
        self.hitTimer = nil;
    end
    self.hitTimer = self.timerTable:Append(function()
        self.uiElemsBinder.clickLevel:SetActive(false);
    end,0.5,1)
end

function M:OnMiss()
    self.uiElemsBinder.comboCountTxt.text = 0;
    self:CheckComboState(0);
    self.uiElemsBinder.clickLevelImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MuseDash","center_judgmentresults_up_image_tips_miss");
    self.uiElemsBinder.clickLevelImg:SetNativeSize();
    self.uiElemsBinder.clickLevel:SetActive(true);
    self.uiElemsBinder.speedResult:SetActive(false);
    if self.hitTimer then
        self.timerTable:Stop(self.hitTimer);
        self.hitTimer = nil;
    end
    self.hitTimer = self.timerTable:Append(function()
        self.uiElemsBinder.clickLevel:SetActive(false);
    end,0.5,1)
end

function M:ShowResult(data)
    self.uiElemsBinder.resultLevel:SetActive(true);
    self.uiElemsBinder.resultLevels[data.playLv]:SetActive(true);
    if data.playLv == 1 then
        SoundManager.Play("se_event_dal_mg_end_clear",SoundType.UI);
    elseif data.playLv == 2 then
        SoundManager.Play("se_event_dal_mg_end_fc",SoundType.UI);
    elseif data.playLv == 3 then
        SoundManager.Play("se_event_dal_mg_end_ap",SoundType.UI);
    elseif data.playLv == 4 then
        SoundManager.Play("se_event_dal_mg_end_apPlus",SoundType.UI);
    end
    self.timerTable:Append(function()
        self.uiElemsBinder.resultLevel:SetActive(false);
        self.uiElemsBinder.resultLevels[data.playLv]:SetActive(false);
        UIHelper.ShowView(UIViewDef.MuseDashResult,data);
    end,2,1)
end

function M:OnEnd(data)
    self:ShowResult(data)
end

function M:OnExit()
    self:Close();
    UIHelper.ShowView(UIViewDef.MuseDashMain,self.musicId,self.mode);
end

function M:OnGoOn()
    if self.gameController.isStart then
        self.gameController:GoOn();
    end
end

function M:OnRestart()
    self:OnRefresh();
end

function M:OnGameEnd()

end

function M:InitViewInfo()
    self.uiElemsBinder.continueHit:SetActive(false)
    self.uiElemsBinder.text_score.text = 0;
    self.uiElemsBinder.comboCountTxt.text = 0;
    self:CheckComboState(0);
    self.uiElemsBinder.clickLevel:SetActive(false);
    self.uiElemsBinder.progressSlider.value = 0;
end

function M:OnRefresh()
    self:InitViewInfo()
    --self.MusicModel:musicGamePerformInfo(self.config.id,self.mode);
    self.gameController:Dispose();
    self.gameController:Init(self.uiElemsBinder,self.config,self.mode,false,self.uiResLoaderCmptCache);
end

function M:OnApplicationPause()
    if self.gameController.isStart then
        self.gameController:Pause();
    end
    UIHelper.ShowView(UIViewDef.MuseDashPause,self.musicId,self.mode);
end
function M:OnCMDEnterRoom(data)
    --if data.is_host then
    --    self.gameController:Start();
    --end
end


function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear();
        self.timerTable = nil;
        self.hitTimer = nil;
        self.gameController:Dispose();
        self.gameController = nil;
    end
    DeviceManager.ToggelFrameCheck(true);
    --GameHelper.PlayDefaultBGM()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
