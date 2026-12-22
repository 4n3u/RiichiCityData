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
local SimpleListView = require "UIView/Common/SimpleListView"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local MusicConfigList = {};
local switchTime = 0.5;
function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class MusicGameChooseMusicViewBinder
---@field close UnityEngine.GameObject
---@field tips UnityEngine.GameObject
---@field leftMusicObj UnityEngine.GameObject
---@field rightMusicObj UnityEngine.GameObject
---@field listRTran UnityEngine.RectTransform
---@field musicItem UnityEngine.GameObject
---@field rankButtonObj UnityEngine.GameObject
---@field startButtonObj UnityEngine.GameObject
---@field musicTagImg UnityEngine.UI.Image
---@field companyTxt UnityEngine.UI.Text
---@field volTxt UnityEngine.UI.Text
---@field musicIconImg UnityEngine.UI.Image
---@field musciTitleImg UnityEngine.UI.Image
---@field scoreTitleTxt UnityEngine.UI.Text
---@field scoreTxt UnityEngine.UI.Text
---@field comboTypeImg UnityEngine.UI.Image
---@field comboValTxt UnityEngine.UI.Text
---@field musicSelectFXObj UnityEngine.GameObject
---@field animRoot UnityEngine.Animator
---@field StartTextTxt UnityEngine.UI.Text
---@field starObj UnityEngine.GameObject
---@field scorelevelImg UnityEngine.UI.Image
---@field audioProgress UnityEngine.UI.Image
---@field koreographer SonicBloom.Koreo.Koreographer
---@field simplePlayer SonicBloom.Koreo.Players.SimpleMusicPlayer
---@field audioSource UnityEngine.AudioSource

function M:OnBindVariable()
    ---@type MusicGameChooseMusicViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.musicList = SimpleListView.new(self.uiElemsBinder.listRTran, self.uiElemsBinder.musicItem, self.OnInitMusicItem, self.OnUpdateMusicItem,self);
    self.tab_list = MultiToggleComp.new(self.uiElemsBinder.ModeList, EnumDefine.MusicGameMode.Easy, nil, self.OnSelectTab, self)
    ---@type MusicGameModel
    self.MusicModel =  GameModules.ModelMgr:GetModel(EModelType.MusicGameModel)
    self.kgys = {};
end

function M:PlaySelectMusic()
    local config = MusicConfigList[self.curSelectIndex];
    if self.kgys[config.config] == nil then
        self.kgys[config.config] = csharp.ResourceMgr:LoadScriptObject("MusicGame",config.config.."_easy");
    end
    self.uiElemsBinder.simplePlayer:Stop();
    self.uiElemsBinder.simplePlayer:LoadSong(self.kgys[config.config], 0, false);
    self.uiElemsBinder.audioSource.volume = SoundManager.GetVolume(SoundCtrlType.BgMusic);
    self.uiElemsBinder.simplePlayer:Play();
end

function M:OnShow(data)
    self.preSwitchTime = 0;
    self.timerTable = TimerTable.new()
    if #MusicConfigList == 0 then
        for i, v in pairs(Configuration.music_game_list_config) do
            table.insert(MusicConfigList, v)
        end
    end
    self.curSelectIndex = 1;
    self.selectMode = EnumDefine.MusicGameMode.Easy;
    if data ~= nil then
        if data.musicId ~= nil then
            for i, v in pairs(MusicConfigList) do
                if v.id == data.musicId then
                    self.curSelectIndex = i;
                end
            end
        end
        if data.mode ~= nil then
            self.selectMode = data.mode;
        end
    end
    self.preSelectIndex = self.curSelectIndex;
    self.tab_list:SetSelect(self.selectMode)
    self.musicList:UpdateListData(MusicConfigList);
    self:ShowCurMusicInfo();
    self:CheckArrowVisible();
    self.uiElemsBinder.animRoot:Play("MusicGameChooseMusic_Into",0,0);
    self:PlayActMusic();
end

function M:OnSelectTab(idx)
    self.selectMode = idx;
    local config = MusicConfigList[self.curSelectIndex];
    if self.MusicModel.musicScoreData[config.id] ~= nil and self.MusicModel.musicScoreData[config.id][self.selectMode] ~= nil then
        self:RefreshMusicScore();
    else
        self.MusicModel:musicGamePerformInfo(config.id, self.selectMode);
    end
end

function M:OnClickMusic(go,itemInfo)
    if os.time() - self.preSwitchTime < switchTime then
        return;
    end
    if self.curSelectIndex == itemInfo.data_idx then
        return;
    end
    self.curSelectIndex = itemInfo.data_idx;
    self.musicList:ReloadDatas();
    --self:ShowCurMusicInfo();
    self:CheckArrowVisible();
    self.uiElemsBinder.animRoot:Play("ChooseMusic_Switch",0,0);
    --self.uiElemsBinder.starObj:SetActive(false);
    self.timerTable:Append(self.ShowCurMusicInfo,0.5,1,self);
    self.preSwitchTime = os.time();
end

function M:OnInitMusicItem(item_info)
    UITools.AddSelfClickHandle(self,item_info.itemGo, self.OnClickMusic,item_info)
end

---@class MusicGameChooseMusicItemInfo
---@field icon UnityEngine.UI.Image
---@field select UnityEngine.GameObject
---@field anim UnityEngine.Animator
function M:OnUpdateMusicItem(item_info, data, data_idx)
    ---@type MusicGameChooseMusicItemInfo
    local elemsBinder = item_info.elemsBinder
    local icon = "MusicBtn_"..data.name;
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MusicGameChooseMusic", icon)
    if self.curSelectIndex == data_idx then
        elemsBinder.select:SetActive(true);
        elemsBinder.anim.enabled = true;
        elemsBinder.anim:Play("MusicIcon");
        self.uiElemsBinder.musicSelectFXObj.transform.position = elemsBinder.icon.transform.position;
    else
        elemsBinder.anim.enabled = false;
        elemsBinder.select:SetActive(false);
    end
end

function M:ShowCurMusicInfo()
    local config = MusicConfigList[self.curSelectIndex];
    local icon = "MusicIcon_"..config.name;
    self.uiElemsBinder.musicIconImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MusicGameChooseMusic", icon);
    self.uiElemsBinder.musicIconImg:SetNativeSize();
    self.uiElemsBinder.musciTitleImg.sprite = LocalizationUtil.GetLanSprite("MusicTitle_"..config.name,"MusicGameChooseMusic",self.uiResLoaderCmptCache);
    self.uiElemsBinder.musciTitleImg:SetNativeSize();
    self.uiElemsBinder.musicTagImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MusicGameChooseMusic", "MusicTag_"..config.name);
    self.uiElemsBinder.musicTagImg:SetNativeSize();
    if self.MusicModel.musicScoreData[config.id] ~= nil and self.MusicModel.musicScoreData[config.id][self.selectMode] ~= nil then
        self:RefreshMusicScore();
    else
        self.MusicModel:musicGamePerformInfo(config.id, self.selectMode);
    end
    self.uiElemsBinder.companyTxt.text = i18NStr["act_2anniv_mg_song_desc_"..config.id.."2"];
    self.uiElemsBinder.volTxt.text = i18NStr["act_2anniv_mg_song_desc_"..config.id.."1"];
    self:PlaySelectMusic();
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.close, self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.tips, self.OnTips)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.rankButtonObj, self.OnClickRank)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.startButtonObj, self.OnClickStart)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.leftMusicObj, self.OnClickLeft)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.rightMusicObj, self.OnClickRight)
    Event.AddSelfListener(self, NetEvt.musicGamePerformInfo, self.OnMusicGamePerformInfo)
end

function M:OnTips()
    UIHelper.ShowView(UIViewDef.MusicGameHelper)
end

function M:RefreshMusicScore()
    local config = MusicConfigList[self.curSelectIndex];
    if self.MusicModel.musicScoreData[config.id] ~= nil then
        ---@type musicGamePerformInfo
        local data = self.MusicModel.musicScoreData[config.id][self.selectMode];
        local score = data.score;
        local totalNode = config.mode[self.selectMode].node_count;
        self.uiElemsBinder.scoreTxt.text = score;
        self.uiElemsBinder.comboValTxt.text = data.combo;
        self.uiElemsBinder.comboValTxt.gameObject:SetActive(false);
        self.uiElemsBinder.comboTypeImg.gameObject:SetActive(false);
        local rate = self.MusicModel:GetRate(score,config.score);
        if score > 0 then
            self.uiElemsBinder.starObj:SetActive(true);
            local img = "score_level_"..rate;
            self.uiElemsBinder.scorelevelImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MusicGameFinalResult", img);
            self.uiElemsBinder.scorelevelImg:SetNativeSize();
            local resImg = "";
            if totalNode <= data.perfectCount then
                self.uiElemsBinder.comboTypeImg.gameObject:SetActive(true);
                resImg = "center_fenshu_icon_ap";
            elseif totalNode <= data.combo then
                self.uiElemsBinder.comboTypeImg.gameObject:SetActive(true);
                resImg = "center_fenshu_icon_fc";
            else
                self.uiElemsBinder.comboValTxt.gameObject:SetActive(true);
            end
            if resImg ~= "" then
                self.uiElemsBinder.comboTypeImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MusicGameChooseMusic", resImg);
                self.uiElemsBinder.comboTypeImg:SetNativeSize();
            end
        else
            self.uiElemsBinder.comboValTxt.gameObject:SetActive(true);
            self.uiElemsBinder.starObj:SetActive(false);
        end
    else
        self.uiElemsBinder.comboValTxt.gameObject:SetActive(true);
        self.uiElemsBinder.scoreTxt.text = 0;
        self.uiElemsBinder.comboValTxt.text = 0;
    end
end

function M:OnMusicGamePerformInfo()
    self:RefreshMusicScore();
end

function M:OnClickRight()
    if os.time() - self.preSwitchTime < switchTime then
        return;
    end
    self.curSelectIndex = self.curSelectIndex + 1;
    if self.curSelectIndex > #MusicConfigList then
        self.curSelectIndex = #MusicConfigList;
    end
    self.timerTable:Append(self.ShowCurMusicInfo,0.5,1,self);
    self:CheckArrowVisible();
    self.musicList:ReloadDatas();
    self.uiElemsBinder.animRoot:Play("ChooseMusic_Switch",0,0);
    self.preSwitchTime = os.time();
end

function M:OnClickLeft()
    if os.time() - self.preSwitchTime < switchTime then
        return;
    end
    self.curSelectIndex = self.curSelectIndex - 1;
    if self.curSelectIndex < 1 then
        self.curSelectIndex = 1;
    end
    self.timerTable:Append(self.ShowCurMusicInfo,0.5,1,self);
    self:CheckArrowVisible();
    self.musicList:ReloadDatas();
    self.uiElemsBinder.animRoot:Play("ChooseMusic_Switch",0,0);
    self.preSwitchTime = os.time();
end

function M:CheckArrowVisible()
    if self.curSelectIndex <= 1 then
        self.uiElemsBinder.leftMusicObj:SetActive(false);
    else
        self.uiElemsBinder.leftMusicObj:SetActive(true);
    end
    if self.curSelectIndex >= #MusicConfigList  then
        self.uiElemsBinder.rightMusicObj:SetActive(false);
    else
        self.uiElemsBinder.rightMusicObj:SetActive(true);
    end
end

function M:OnClickRank()
    local config = MusicConfigList[self.curSelectIndex];
    UIHelper.ShowView(UIViewDef.MusicGameRank,config.id,self.selectMode);
end

function M:EnterGame()
    local config = MusicConfigList[self.curSelectIndex];
    UIHelper.ShowView(UIViewDef.MusicGame,config,self.selectMode);
    self:Close()
    self.MusicModel:Reset();
end

--ok_cb, cancle_cb, close_cb, ok_txt, cancle_txt, hide_close_btn,hide_cancel)
function M:OnClickStart()
    self.lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    if self.lobbyModel:IsMatching() then
        UIHelper.ShowView(UIViewDef.CommonConfirm, i18NStr.act_2anniv_mg_tips_ingame_desc2, function()

        end,function()
            Event.Brocast(InternalEvt.cancelAllMatch);
            self:EnterGame();
        end,nil,i18NStr.act_2anniv_mg_tips_ingame_btn2,i18NStr.act_2anniv_mg_tips_ingame_btn1,true,false);
        return
    end
    self:EnterGame();
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
end

function M:PlayActMusic()
    SoundManager.StopAudioByType(SoundType.back)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear();
        self.timerTable = nil;
    end
    self.uiElemsBinder.simplePlayer:Stop();
    if UIHelper.IsViewShow(UIViewDef.MusicGameRewardProgress) == false then
        GameHelper.PlayDefaultBGM();
    end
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
