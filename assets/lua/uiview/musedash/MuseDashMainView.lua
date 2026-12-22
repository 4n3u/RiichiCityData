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
local MultiToggleComp =  require "UIView.Common.MultiToggleComp"
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local ItemType = EnumDefine.ItemType
local VirtualItemID = EnumDefine.VirtualItemID
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class MuseDashMainViewBinder
---@field image_frame_lv_tag UnityEngine.UI.Image
---@field image_cd_music UnityEngine.UI.Image
---@field text_title_score UnityEngine.UI.Text
---@field text_score UnityEngine.UI.Text
---@field stageState UnityEngine.UI.Image
---@field rankingButton UnityEngine.GameObject
---@field text_ranking UnityEngine.UI.Text
---@field text_rank_title UnityEngine.UI.Text
---@field resultLv UnityEngine.UI.Image
---@field settingButton UnityEngine.GameObject
---@field settingText UnityEngine.UI.Text
---@field progress UnityEngine.UI.Image
---@field reward1 UnityEngine.UI.Image
---@field reward2 UnityEngine.UI.Image
---@field reward3 UnityEngine.UI.Image
---@field reward4 UnityEngine.UI.Image
---@field image_schedule_frame_pop UnityEngine.GameObject
---@field text_schedule_number UnityEngine.UI.Text
---@field text_schedule_title UnityEngine.UI.Text
---@field rewardIcon UnityEngine.UI.Image
---@field text_progress_desc UnityEngine.UI.Text
---@field okButton UnityEngine.GameObject
---@field oKText UnityEngine.UI.Text
---@field musicList UnityEngine.RectTransform
---@field item UnityEngine.GameObject
---@field title UnityEngine.UI.Text
---@field homeButton UnityEngine.GameObject
---@field wanfaButton UnityEngine.GameObject
---@field backButton UnityEngine.GameObject
function M:OnBindVariable()
    ---@type MuseDashMainViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.music_list_view = SimpleListView.new(self.uiElemsBinder.musicList, self.uiElemsBinder.item, self.OnInitMusic, self.OnUpdateMusic, self)
    self.modeToggleComp = MultiToggleComp.new(self.uiElemsBinder.modeList, 1, nil, self.OnClickModeToggle, self)
    ---@type MuseDashModel
    self.museDashModel = GameModules.ModelMgr:GetModel(EModelType.MuseDashModel)
    ---@type DALLycorisModel
    self.DALLycorisModel = GameModules.ModelMgr:GetModel(EModelType.DALLycorisModel)
end

function M:OnShow(cur_select_idx,cur_select_mode)
    --self.timerTable = TimerTable.new()
    self:FilterMusic();
    self.cur_select_idx = cur_select_idx == nil and 1 or cur_select_idx;
    self.cur_select_mode = cur_select_mode == nil and 1 or cur_select_mode;
    log("cur_select_idx %s %s %s", cur_select_idx,cur_select_mode,self.cur_select_idx);
    self.music_list_view:UpdateListData(self.music_config);
    self.museDashModel:dalGameMusic()
    self.museDashModel:dalGameMusicProcess()
    self.museDashModel:dalActivityInfo();
    self.modeToggleComp:SetSelect(self.cur_select_mode)
    self:RefreshMusicInfo();
    self:PlayActMusic();
    UIHelper.ActiveView(UIViewDef.Hall,false)
    local isAlert = csharp.PlayerPrefs.GetInt("MuseDashHelperAlert",0);
    if isAlert == 0 then
        UIHelper.ShowView(UIViewDef.MuseDashHelp);
        csharp.PlayerPrefs.SetInt("MuseDashHelperAlert",1);
    end
end

function M:OnRefresh(cur_select_idx,cur_select_mode)

end

function M:FilterMusic()
    self.music_config = {};
    for i, v in ipairs(Configuration.dal_muse_game_config) do
        if i ~= 999 then
            table.insert(self.music_config, v)
        end
    end
end

function M:OnClickModeToggle(idx)
    self.cur_select_mode = idx;
    self:RefreshMusicInfo();
end

function M:RefreshMusicInfo()
    local data = self.museDashModel:GetMusicScoreData(self.cur_select_idx,self.cur_select_mode)
    if data then
        self.uiElemsBinder.text_score.text = data.maxScore;
        if data.rank == 0 then
            self.uiElemsBinder.text_ranking.text = i18NStr.act_dal_event_mg_rank_text_out;
        else
            self.uiElemsBinder.text_ranking.text = data.rank;
        end
        local config = self.museDashModel:GetConfigByRating(data.maxRating+1);
        if config and data.rank > 0 then
            self.uiElemsBinder.resultLv.gameObject:SetActive(true)
            self.uiElemsBinder.resultLv.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MuseDashMain", "center_icon_score_"..config.res)
            self.uiElemsBinder.resultLv:SetNativeSize();
        else
            self.uiElemsBinder.resultLv.gameObject:SetActive(false)
        end
        local playLvRes = self.museDashModel:GetConfigByPlayLv(data.achievement)
        if playLvRes and data.rank > 0 then
            self.uiElemsBinder.stageState.gameObject:SetActive(true)
            self.uiElemsBinder.stageState.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MuseDashMain", playLvRes)
            self.uiElemsBinder.stageState:SetNativeSize();
        else
            self.uiElemsBinder.stageState.gameObject:SetActive(false)
        end
    else
        self.uiElemsBinder.text_score.text = "0";
        self.uiElemsBinder.text_ranking.text = "0";
        self.uiElemsBinder.resultLv.gameObject:SetActive(false)
        self.uiElemsBinder.stageState.gameObject:SetActive(false)
    end
    local modeRes = "center_image_frame_easy";
    if self.cur_select_mode == 2 then
        modeRes = "center_image_frame_normal"
    elseif self.cur_select_mode == 3 then
        modeRes = "center_image_frame_hard"
    end
    self.uiElemsBinder.image_frame_lv_tag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MuseDashMain", modeRes)
    local name = self.music_config[self.cur_select_idx].name;
    if not SoundManager.IsPlayActBgMusic(name) then
        SoundManager.Play(name,SoundType.back,true);
    end
    self.uiElemsBinder.image_cd_music.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MuseDashMain", "center_image_cd_music_"..self.music_config[self.cur_select_idx].id)
end

function M:OnInitMusic(item_info)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.detailBinder = CommonHelper.GetUIElemBinder(elemsBinder.detail)
    elemsBinder.simpleBinder = CommonHelper.GetUIElemBinder(elemsBinder.simple)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickMusic, item_info)
end

function M:OnUpdateMusic(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    item_info.elemsBinder.detail:SetActive(data_idx == self.cur_select_idx)
    item_info.elemsBinder.simple:SetActive(data_idx ~= self.cur_select_idx)
    if data_idx == self.cur_select_idx then
        item_info.elemsBinder.rect.sizeDelta = Vector2(790,286)
        elemsBinder.detailBinder.text_title.text = i18NStr["act_dal_event_mg_song_name_"..data_idx]
        elemsBinder.detailBinder.text_bpm.text = "BPM: "..data.bpm
        elemsBinder.detailBinder.image_music.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MuseDashMain", "left_item2_image_music_"..data.id)
    else
        item_info.elemsBinder.rect.sizeDelta = Vector2(790,186)
        elemsBinder.simpleBinder.text_title.text = i18NStr["act_dal_event_mg_song_name_"..data_idx]
        elemsBinder.simpleBinder.image_music.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MuseDashMain", "center_image_cd_music_"..data.id)
    end
    for i = 1, 3 do
        local _data = self.museDashModel:GetMusicScoreData(data_idx,i)
        local lv = 0;
        if _data then
            lv = _data.achievement;
        end
        elemsBinder.detailBinder["level"..i].sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MuseDashMain", "left_item1_icon_achievement_"..lv)
        elemsBinder.detailBinder["level"..i]:SetNativeSize();
        elemsBinder.simpleBinder["level"..i].sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MuseDashMain", "left_item1_icon_achievement_"..lv)
        elemsBinder.simpleBinder["level"..i]:SetNativeSize();
    end

end

function M:OnClickMusic(go, item_info)
    if self.cur_select_idx == item_info.data.id then
        return
    end
    self.cur_select_idx = item_info.data.id;
    self.music_list_view:ReloadDatas();
    self:RefreshMusicInfo();
end

---@param data commonGameInfo
function M:RefreshProgress(data)
    local maxTimes = data.progressList[#data.progressList].awardTimes
    local progress = Mathf.Clamp(data.allTimes / maxTimes, 0, 1)
    self.uiElemsBinder.progress.fillAmount = progress;
    for i, v in ipairs(data.progressList) do
        local item = self.uiElemsBinder["reward"..i];
        self:UpdateProgressItem(item, v,i)
    end
end

function M:UpdateProgressItem(item, data,i)
    local status = data.status
    local img = "center_icon_gift_available"
    self.uiElemsBinder.redList[i]:SetActive(status == EnumDefine.TaskStatus.Finish);
    if status ~= EnumDefine.TaskStatus.Finish and status ~= EnumDefine.TaskStatus.Received then
        img = "center_icon_gift_close"
    elseif status == EnumDefine.TaskStatus.Received then
        img = "center_icon_gift_open"
    else

    end
    item.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MuseDashMain", img);
    item:SetNativeSize();
end

function M:RefreshLevelState()

end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.homeButton, self.OnClickHome)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.backButton, self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.settingButton, self.OnClickSetting)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.wanfaButton, self.OnClickHelp)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.rankingButton, self.OnClickRanking)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.okButton, self.OnClickGoToPlay)

    Event.AddSelfListener(self,NetEvt.dalGameMusicProcess, self.OnDalGameMusicProcess)
    Event.AddSelfListener(self,NetEvt.dalGameMusic, self.OnDalGameMusic)
    Event.AddSelfListener(self,NetEvt.dalGameMusicRankAll, self.OnDalGameMusicRankAll)
    Event.AddSelfListener(self,NetEvt.dalGameMusicProgressReceive, self.OnDalGameMusicProgressReceive)

    for i = 1, 4 do
        UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder["reward"..i].gameObject, self.OnProgressItemClick, i)
    end
    self.uiElemsBinder.rayCastMask.onPointEvent = function()
        if  self.uiElemsBinder.image_schedule_frame_pop.activeSelf  then
            self.uiElemsBinder.image_schedule_frame_pop:SetActive(false)
        end
    end
end

function M:OnProgressItemClick(go, idx)
    if self.museDashModel.musicProgressData == nil then
        return;
    end

    local data = self.museDashModel.musicProgressData.progressList[idx];
    if data.status == EnumDefine.TaskStatus.Finish then
        self.museDashModel:dalGameMusicProgressReceive(data.id,2);
        CommonHelper.GameFlowLog("activity_dal_musicGame_main_btn_item_claim",idx)
    else
        self:ShowRewardTips(idx)
    end
end

function M:ShowRewardTips(index)
    self.curRewardTipsIndex = index
    local uiElemsBinder = self.uiElemsBinder

    local data = self.museDashModel.musicProgressData.progressList[index]
    local award = data.awardList[1]
    local itemId = award.itemId
    local cfg = Configuration.item_config[itemId]

    local iconComp = uiElemsBinder.rewardIcon
    iconComp.sprite = UIHelper.LoadItemIcon(cfg, 0, self.uiResLoaderCmptCache)
    iconComp:SetNativeSize()

    local itemType = cfg.type
    local scale = 1
    if itemType == ItemType.Tablecloth then
        scale = 0.96
    elseif itemType == ItemType.SpecialEffect or itemType == ItemType.LiZhiEffect then
        scale = 0.96
    elseif itemType == ItemType.TableEdge then
        scale = 0.75
    elseif itemType == ItemType.SceneEffect or itemType == ItemType.HallBg then
        scale = 0.96
    else
        scale = 0.7
    end
    iconComp.transform.localScale = Vector3.one * scale

    local isCanEquip = CommonHelper.IsEquip(itemType)
    local count = award.count
    local numStr = (isCanEquip or count <= 0) and "" or count
    if itemId == VirtualItemID.Coin or itemId == VirtualItemID.Ticket or itemId == VirtualItemID.OutfitTokens then
        if numStr ~= "" then
            numStr = FormatUtil.FormatAmout7(numStr)
        end
    end
    uiElemsBinder.rewardTipsNumTxt.text = numStr

    uiElemsBinder.text_schedule_number.text = index * 25 .. "%"
    uiElemsBinder.image_schedule_frame_pop:SetActive(true)
    uiElemsBinder.image_schedule_frame_pop.transform.position = uiElemsBinder["reward"..index].transform.position
    CommonHelper.GameFlowLog("activity_dal_musicGame_main_btn_item_click",index)
end

function M:OnClickRanking()
    UIHelper.ShowView(UIViewDef.MuseDashRank,self.cur_select_idx,self.cur_select_mode)
    CommonHelper.GameFlowLog("activity_dal_musicGame_main_btn_rank_click",self.cur_select_idx.."_"..self.cur_select_mode)
end

function M:OnDalGameMusicProcess(ret_data, req_data)
    self:RefreshProgress(ret_data);
end

function M:OnDalGameMusicProgressReceive(ret_data, req_data)
    local id = req_data.id
    print(TableUtil.ToStr(self.museDashModel.musicProgressData),id);
    CommonHelper.ShowReward(self.museDashModel.musicProgressData.progressList[id].awardList)
end

function M:OnDalGameMusic(ret_data, req_data)
    self.music_list_view:ReloadDatas();
    self:RefreshMusicInfo();
end

function M:OnDalGameMusicRankAll(ret_data, req_data)

end

function M:PlayActMusic()
    SoundManager.StopAudioByType(SoundType.back)
end

function M:PlayDefaultBGM()
    GameHelper.PlayDefaultBGM()
end

function M:OnClickClose()
    UIHelper.ActiveView(UIViewDef.Hall,true)
    UIHelper.ShowView(UIViewDef.DALLinkageMain)
    self:Close()
    CommonHelper.GameFlowLog("activity_dal_musicGame_main_btn_back_click")
end

function M:OnClickHome()
    UIHelper.ActiveView(UIViewDef.Hall,true)
    if not UIHelper.IsViewShow(UIViewDef.DALLinkageMain) then
        GameHelper.PlayDefaultBGM();
    end
    UIHelper.HideView(UIViewDef.DALLinkageMain)
    self:Close()
    CommonHelper.GameFlowLog("activity_dal_musicGame_main_btn_home_click")
end

function M:OnClickHelp()
    UIHelper.ShowView(UIViewDef.MuseDashHelp)
    CommonHelper.GameFlowLog("activity_dal_musicGame_main_btn_info_click")
end

function M:OnClickGoToPlay()
    self:Close();
    Event.Brocast(InternalEvt.cancelAllMatch);
    UIHelper.HideView(UIViewDef.DALLinkageMain)
    UIHelper.ShowView(UIViewDef.MuseDash,self.cur_select_idx,self.cur_select_mode)
    CommonHelper.GameFlowLog("activity_dal_musicGame_main_btn_start_click",self.cur_select_idx.."_"..self.cur_select_mode)
end

function M:OnClickSetting()
    UIHelper.ShowView(UIViewDef.MuseDashSetting,self.music_config[self.cur_select_idx].name)
    CommonHelper.GameFlowLog("activity_dal_musicGame_main_btn_set_click")
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.museDashModel:Reset();
    ---@type DALLycorisModel
    local DALLycorisModel = GameModules.ModelMgr:GetModel(EModelType.DALLycorisModel)
    DALLycorisModel:dalActivityInfo()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
