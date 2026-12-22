--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local MusicGameController = require "UIView/MusicGame/MusicController"
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class MusicGameViewBinder
---@field close UnityEngine.GameObject
---@field scoreTxt UnityEngine.UI.Text
---@field comboImg UnityEngine.UI.Image
---@field maxTxt UnityEngine.UI.Text
---@field modeImg UnityEngine.UI.Image
---@field result UnityEngine.GameObject
---@field levelImg UnityEngine.UI.Image
---@field tipsObj UnityEngine.GameObject
---@field levelAnim UnityEngine.Animator
---@field clearUpObj UnityEngine.GameObject
---@field allPerfectObj UnityEngine.GameObject
---@field fullComBoObj UnityEngine.GameObject

function M:OnBindVariable()
    ---@type MusicGameViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.tracksBinder = {};
    for i, v in pairs(self.uiElemsBinder.tracks) do
        self.tracksBinder[i] = CommonHelper.GetUIElemBinder(v);
    end
    ---@type MusicController
    self.gameController = MusicGameController.new();
    ---@type MusicGameModel
    self.MusicModel =  GameModules.ModelMgr:GetModel(EModelType.MusicGameModel)
end

function M:OnShow(config,mode)
    self.timerTable = TimerTable.new()
    self.config = config;
    self.mode = mode;
    self.uiElemsBinder.bgObj:SetActive(true);

    self:PlayActMusic();
    self.uiElemsBinder.scoreTxt.text = "0";
    self.uiElemsBinder.maxTxt.text = "0";
    self.uiElemsBinder.modeImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MusicGame","mode_"..self.mode);
    ---@type UnityEngine.GameObject
    self.cyrPlayEffect = nil;
    self.timerTable:Append(function()
        LoadingSceneHelper.LoadScene(SceneType.MusicGame);
    end,0.8,1);
end

function M:OnRefresh()
    self.uiElemsBinder.scoreTxt.text = "0";
    self.uiElemsBinder.maxTxt.text = "0";
    self.uiElemsBinder.modeImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MusicGame","mode_"..self.mode);
    self.MusicModel:musicGamePerformInfo(self.config.id,self.mode);
    self.gameController:Dispose();
    self.gameController:Init(self.uiElemsBinder,self.config,self.mode);
end

function M:PlayActMusic()
    SoundManager.StopAudioByType(SoundType.back)
end

function M:PlayDefaultBGM()
    GameHelper.PlayDefaultBGM()
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.close, self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.tipsObj, self.OnTips)
    --UITools.AddSelfClickHandle(self,self.uiElemsBinder.modeImg.gameObject, self.OnMode)
    Event.AddSelfListener(self, InternalEvt.CMD_LEVEL_LOADED, self.OnInnerEvtLevelLoaded)
    Event.AddSelfListener(self, InternalEvt.Music_Game_Hit, self.OnHit)
    Event.AddSelfListener(self, InternalEvt.Music_Game_Miss, self.OnMiss)
    Event.AddSelfListener(self, InternalEvt.Music_Game_End, self.OnEnd)
    Event.AddSelfListener(self, InternalEvt.Music_Game_Exit, self.OnExit)
    Event.AddSelfListener(self, InternalEvt.Music_Game_GoOn, self.OnGoOn)
    Event.AddSelfListener(self, InternalEvt.Music_Game_Restart, self.OnRestart)
    Event.AddSelfListener(self, InternalEvt.CMD_APPLICATION_PAUSE, self.OnApplicationPause)
    Event.AddSelfListener(self, InternalEvt.MusicGameGM, self.OnMusicGameGM)
    Event.AddSelfListener(self, NetEvt.s2c_cmd_enter_room, self.OnCMDEnterRoom)
    Event.AddSelfListener(self, InternalEvt.triggerLongPress, self.OnTriggerLongPress)
    Event.AddSelfListener(self, InternalEvt.cancelLongPress, self.OnCancelLongPress)
end

function M:OnTriggerLongPress(laneId)
    self.uiElemsBinder.longPressEffects[laneId]:SetActive(true);
end

function M:OnCancelLongPress(laneId)
    self.uiElemsBinder.longPressEffects[laneId]:SetActive(false);
end

function M:OnCMDEnterRoom()
    if self.timerTable ~= nil then
        self.timerTable:Clear();
        self.timerTable = nil;
    end
    self.MusicModel:Reset();
    self.gameController:Dispose();
end

function M:OnMode()
    UIHelper.ShowView(UIViewDef.MusicGameGM,self.gameController.totalMusicNode);
end

function M:OnMusicGameGM(data)
    self.gameController:GMForceEnd(data);
end

function M:OnApplicationPause(isPause)
    if self.gameController.isEnd then
        return;
    end
    if isPause then
        self:OnClickClose();
    end
end

function M:OnTips()
    if self.gameController.isStart then
        self.gameController:Pause();
    end
    UIHelper.ShowView(UIViewDef.MusicGameHelper)
end

function M:OnMusicGamePerformInfo()
    --self.uiElemsBinder.maxTxt.text = self.MusicModel.musicScoreData[self.config.id][self.mode].score;
end

function M:OnExit()
    self:Close();
end

function M:OnGoOn()
    if self.gameController.isStart then
        self.gameController:GoOn();
    end
end

function M:OnRestart()
    self:OnRefresh();
end

function M:OnEnd(data)
    self.uiElemsBinder.fullComBoObj:SetActive(false);
    self.uiElemsBinder.allPerfectObj:SetActive(false);
    self.uiElemsBinder.clearUpObj:SetActive(false);
    self.timerTable:Append(function()
        self.uiElemsBinder.allPerfectObj:SetActive(false)
        self.uiElemsBinder.fullComBoObj:SetActive(false)
        self.uiElemsBinder.clearUpObj:SetActive(false)
        UIHelper.ShowView(UIViewDef.MusicGameFinalResult,data);
    end,2,1,self);

    if data.isAF then
        self.uiElemsBinder.allPerfectObj:SetActive(true);
        SoundManager.Play("musicgame_AP", SoundType.UIBg);
        if data.mode == 1 then
            CommonHelper.GameFlowLog("activity_2anniv_mg_easy_AP_display",data.config.id)
        else
            CommonHelper.GameFlowLog("activity_2anniv_mg_hard_AP_display",data.config.id)
        end
    elseif data.isFC then
        self.uiElemsBinder.fullComBoObj:SetActive(true);
        SoundManager.Play("musicgame_FC", SoundType.UIBg);
        if data.mode == 1 then
            CommonHelper.GameFlowLog("activity_2anniv_mg_easy_FC_display",data.config.id)
        else
            CommonHelper.GameFlowLog("activity_2anniv_mg_hard_FC_display",data.config.id)
        end
    else
        self.uiElemsBinder.clearUpObj:SetActive(true);
        SoundManager.Play("musicgame_LC", SoundType.UIBg);
        if data.mode == 1 then
            CommonHelper.GameFlowLog("activity_2anniv_mg_easy_claar_display",data.config.id)
        else
            CommonHelper.GameFlowLog("activity_2anniv_mg_hard_claar_display",data.config.id)
        end
    end

end

--{lv=lv,score=self.score,combo=self.comboNum}
function M:OnHit(data)
    if data.lv ~= nil then
        local tra = self.uiElemsBinder.result.transform;
        tra:DOKill();
        self.uiElemsBinder.result:SetActive(true);
        self.uiElemsBinder.levelAnim:Play("LevelZiti1",0,0);
        self.uiElemsBinder.levelImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MusicGame","level_"..data.lv);
        tra:DOMove(tra.position,1):OnComplete(function()
            self.uiElemsBinder.result:SetActive(false);
        end);
        if data.laneID ~= nil then
            if self.cyrPlayEffect ~= nil then
                self.cyrPlayEffect:SetActive(false);
            end
            if data.lv == 1 then
                self.cyrPlayEffect = self.uiElemsBinder.perfectEffects[data.laneID];
                --SoundManager.Play("musicgame_perfect", SoundType.UIBg);
            else
                self.cyrPlayEffect = self.uiElemsBinder.greatEffects[data.laneID];
                --SoundManager.Play("musicgame_great", SoundType.UIBg);
            end
            self.cyrPlayEffect:SetActive(true)
            self.cyrPlayEffect.transform:DOMove(self.cyrPlayEffect.transform.position,0.8):OnComplete(function()
                self.cyrPlayEffect:SetActive(false);
            end);
        end
    end

    self.uiElemsBinder.scoreTxt.text = data.combo;
    self.uiElemsBinder.maxTxt.text = data.score;
end

function M:OnMiss()
    --self.uiElemsBinder.result.transform:DOKill();
    --self.uiElemsBinder.result:SetActive(true);
    self.uiElemsBinder.scoreTxt.text = "0";
end

function M:OnInnerEvtLevelLoaded(level)
    if level ~= SceneType.MusicGame then
        return;
    end
    self.uiElemsBinder.bgObj:SetActive(false);
    GameModules.UIMgr:CloseAllBut(UIViewDef.MusicGame.viewName,UIViewDef.MatchingStatus.viewName);
    Event.Brocast(InternalEvt.hideMatchStatusView);
    self.gameController:Init(self.uiElemsBinder,self.config,self.mode);
    self:PlayActMusic();
    local isAlert = csharp.PlayerPrefs.GetInt("MusicGameHelperAlert",0);
    if isAlert == 0 then
        self.gameController:Pause();
        UIHelper.ShowView(UIViewDef.MusicGameHelper);
        csharp.PlayerPrefs.SetInt("MusicGameHelperAlert",1);
    end
end

function M:OnClickClose()
    if self.gameController.isStart then
        self.gameController:Pause();
    end
    UIHelper.ShowView(UIViewDef.MusicGamePause);
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear();
        self.timerTable = nil;
        GameModules.ProceMgr:ChangeProce(EProceStateType.Hall,UIViewDef.MusicGameChooseMusic,{musicId=self.config.id,mode=self.mode});
        self.gameController:Dispose();
    end
    self.MusicModel:Reset();
    self:PlayDefaultBGM();
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

--界面销毁
function M:OnDestroy()
end

return M
