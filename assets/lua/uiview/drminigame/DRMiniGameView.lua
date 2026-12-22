--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local MusicController = require "UIView/DRMiniGame/DRMiniGameMusicController"
local TimerTable = require "Common/TimerTable"
---@class DRMiniGameView
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DRMiniGameViewBinder
---@field btn_pauseObj UnityEngine.GameObject
---@field monster_blood_love_Img UnityEngine.UI.Image
---@field self_blood_love_Img UnityEngine.UI.Image
---@field scoreTxt UnityEngine.UI.Text
---@field monsterIcon UnityEngine.Component
---@field selfIcon UnityEngine.UI.Image
---@field btn_explodeObj UnityEngine.GameObject
---@field startPoint UnityEngine.RectTransform
---@field topPoint UnityEngine.RectTransform
---@field endPoint UnityEngine.RectTransform
---@field icon_point UnityEngine.RectTransform
---@field node UnityEngine.GameObject
---@field nodeNormalObj UnityEngine.GameObject
---@field nodeBreakObj UnityEngine.GameObject
---@field nodeAimObj UnityEngine.GameObject
---@field comboObj UnityEngine.GameObject
---@field missObj UnityEngine.GameObject
---@field hitActionObj UnityEngine.GameObject
---@field comboCountTxt UnityEngine.UI.Text
---@field comboAnimator UnityEngine.Animator
---@field missAnimator UnityEngine.Animator
---@field bearBossFight UnityEngine.GameObject
---@field startGameImg UnityEngine.UI.Image
---@field lastHitImg UnityEngine.UI.Image
---@field startObj UnityEngine.GameObject
---@field lastHitObj UnityEngine.GameObject
---@field breakObj UnityEngine.GameObject
---@field gameOverObj UnityEngine.GameObject
---@field tempoDownObj UnityEngine.GameObject
---@field tempoUpObj UnityEngine.GameObject
---@field mahjongList UnityEngine.GameObject[]

---@class BearBossFightBinder
---@field bossImg UnityEngine.UI.Image
---@field progressValImg UnityEngine.UI.Image
---@field progressFullObj UnityEngine.GameObject
---@field progressValObj UnityEngine.GameObject
---@field timeImg UnityEngine.UI.Image
---@field hitCountObj UnityEngine.GameObject
---@field hitCountTxt UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type DRMiniGameViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.timerTable = TimerTable.new();
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local startPos = self.uiElemsBinder.startPoint.localPosition;
    local topPoint = self.uiElemsBinder.topPoint.localPosition;
    local endPoint = self.uiElemsBinder.endPoint.localPosition;
    ---@type BearBossFightBinder
    self.bossFightBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.bearBossFight)
    self.musicController = MusicController.new();
    self.musicController:Init(self,startPos,topPoint,endPoint)
    self.breakBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.breakObj);
    UpdateBeat:Add(self.OnUpdate, self)
    ---@type DRLinkageModel
    self.drModel = GameModules.ModelMgr:GetModel(EModelType.DRLinkageModel)
end

function M:ShowBreak()
    local uiCamera = GameModules.UIMgr:GetCamera()
    self.share_texture = csharp.ScreenCaptureComp.CaptureWithCamera(uiCamera, DeviceManager.GetScreenWidth(), DeviceManager.GetScreenHeight())
    for i, v in pairs(self.breakBinder.imgs) do
        v.texture = self.share_texture;
    end
    self.uiElemsBinder.breakObj:SetActive(true);
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    SoundManager.AddSound("DRMusicGame_1");
    SoundManager.AddSound("DRMusicGame_2");
    SoundManager.AddSound("DRMusicGame_3");
    local startPos = self.uiElemsBinder.startPoint.localPosition;
    local topPoint = self.uiElemsBinder.topPoint.localPosition;
    local endPoint = self.uiElemsBinder.endPoint.localPosition;
    self.musicController:Init(self,startPos,topPoint,endPoint)
    self:InitView();
    self:PlayActMusic();
    local showHelper = csharp.CryptoPrefs.GetInt("DRMiniGameShowHelper", 0);
    if showHelper == 0 then
        self.musicController:Start(true);
        UIHelper.ShowView(UIViewDef.DRMiniGameHelp,true);
        csharp.CryptoPrefs.SetInt("DRMiniGameShowHelper", 1);
    else
        self.musicController:Start(false);
    end
    self.uiElemsBinder.btn_explodeObj:SetActive(csharp.Application.isMobilePlatform)
    self.mods = self.drModel:GetDrMusicEnableMods();
    self:CheckModsShow();
end

function M:CheckModsShow()
    if #self.mods > 0 then
        self.uiElemsBinder.modDescObj:SetActive(true);
        local mod_state = "";
        for i, v in pairs(self.mods) do
            mod_state = mod_state .. i18NStr["dr_music_rule_2"..v];
            if i < #self.mods then
                mod_state = mod_state .. " + ";
            end
        end
        self.uiElemsBinder.modDescTxt.text = mod_state;
        self.uiElemsBinder.point_bgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DRMiniGame", "bottom_rbi_point_red_bg");
    else
        self.uiElemsBinder.modDescObj:SetActive(false);
        self.uiElemsBinder.point_bgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DRMiniGame", "bottom_rbi_point_bg");
    end
end

function M:OnRefresh()
    self.musicController:Dispose();
    local startPos = self.uiElemsBinder.startPoint.localPosition;
    local topPoint = self.uiElemsBinder.topPoint.localPosition;
    local endPoint = self.uiElemsBinder.endPoint.localPosition;
    self.musicController:Init(self,startPos,topPoint,endPoint)
end

function M:InitView()
    self.uiElemsBinder.missObj:SetActive(false);
    self.uiElemsBinder.comboObj:SetActive(false);
    self.uiElemsBinder.lastHitObj:SetActive(false);
    self.uiElemsBinder.breakObj:SetActive(false);
    self.uiElemsBinder.gameOverObj:SetActive(false);
    self.uiElemsBinder.tempoDownObj:SetActive(false);
    self.uiElemsBinder.tempoUpObj:SetActive(false);
    self.uiElemsBinder.bearBossFight:SetActive(false);
    self.uiElemsBinder.btn_explodeObj:SetActive(csharp.Application.isMobilePlatform)
end

function M:PlayStart()
    self:InitView();
    self.uiElemsBinder.startObj:SetActive(true)
    self.timerTable:Append(function()
        self.uiElemsBinder.startObj:SetActive(false)
    end,1,1);
    SoundManager.PlayWithPath("drmusic", "HS_SE_030", SoundType.UIBg, false)
end

function M:PlayGameOver()
    self.uiElemsBinder.gameOverObj:SetActive(true)
    self.timerTable:Append(function()
        self.uiElemsBinder.gameOverObj:SetActive(false)
    end,1,1);
end

function M:PlayLastHit()
    SoundManager.PlayWithPath("drmusic", "HS_SE_030", SoundType.UIBg, false)
    self.uiElemsBinder.lastHitObj:SetActive(true)
    self.timerTable:Append(function()
        self.uiElemsBinder.lastHitObj:SetActive(false)
    end,1,1);
end

function M:PlayTempoUp()
    SoundManager.PlayWithPath("drmusic", "HS_SE_030", SoundType.UIBg, false)
    self.uiElemsBinder.tempoUpObj:SetActive(true)
    self.timerTable:Append(function()
        self.uiElemsBinder.tempoUpObj:SetActive(false)
    end,1,1);
end

function M:PlayTempoDown()
    SoundManager.PlayWithPath("drmusic", "HS_SE_030", SoundType.UIBg, false)
    self.uiElemsBinder.tempoDownObj:SetActive(true)
    self.timerTable:Append(function()
        self.uiElemsBinder.tempoDownObj:SetActive(false)
    end,1,1);
end

function M:PlayBreak()
    self:ShowBreak();
    self.timerTable:Append(function()
        self.uiElemsBinder.breakObj:SetActive(false)
    end,3.1,1);
end

function M:PlayActMusic()
    SoundManager.StopAudioByType(SoundType.back)
end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, InternalEvt.drMusicGameExit, self.OnDrMusicGameExit)
    Event.AddSelfListener(self, InternalEvt.drMusicGameRestart, self.OnDrMusicGameRestart)
    Event.AddSelfListener(self, InternalEvt.drMusicGameStart, self.OnDrMusicGameStart)
    Event.AddSelfListener(self, InternalEvt.drMusicGameContinue, self.OnDrMusicGameContinue)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.btn_pauseObj, self.OnClickPause)
    --UITools.AddSelfClickHandle(self,self.uiElemsBinder.btn_explodeObj, self.OnClickExplode)
    --UITools.AddSelfClickHandle(self,self.uiElemsBinder.hitActionObj, self.OnHitAction)
    UIEventListener.AddEventListener(self.uiElemsBinder.btn_explodeObj,UIEventType.CLICK_DOWN,self.OnClickExplode,self)
    UIEventListener.AddEventListener(self.uiElemsBinder.hitActionObj,UIEventType.CLICK_DOWN,self.OnHitAction,self)
    UITools.AddSelfClickHandle(self,self.bossFightBinder.bossHit, self.OnHitBoss)
end

function M:OnDrMusicGameExit()
    self:Close();
    UIHelper.ShowView(UIViewDef.DRMiniGameEntrance)
end

function M:OnDrMusicGameRestart()
    self:InitView();
    self.musicController:ReStart();
end

function M:OnDrMusicGameStart()
    self:PlayStart();
    self.musicController:Continue(false);
end

function M:OnDrMusicGameContinue()
    self.musicController:Continue();
end

function M:OnHitAction()
    log("OnHitAction");
    if csharp.Application.isMobilePlatform then
        self.musicController:OnHitAction(false,1);
    end
end

function M:OnHitBoss()
    self.musicController:OnHitBoss();
end

function M:OnClickPause()
    self.musicController:Pause();
    UIHelper.ShowView(UIViewDef.DRMiniGamePause)
end

function M:OnClickExplode()
    self.musicController:OnHitAction(false,0);
end

function M:OnUpdate()
    self.musicController:OnUpdate();
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear();
        self.timerTable = nil;
    end
    self.share_texture = nil;
    self.musicController:Dispose();
    SoundManager.PlayBgMusic(EnumDefine.SoundName.DylinkageBgm)
    UpdateBeat:Remove(self.OnUpdate, self)
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
