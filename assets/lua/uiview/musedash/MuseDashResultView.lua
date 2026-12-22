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
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local UIViewBase = require "Modules/UIView/UIViewBase"
local stageLevelConfig = {
    "center_icon_easy",
    "center_icon_normal",
    "center_icon_hard",
}
local roleAudios = {8001,8005,8007};
local roleId = 10060;
local skinId = 1006001;
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class MuseDashResultViewBinder
---@field text_perfectplus UnityEngine.UI.Text
---@field text_perfect UnityEngine.UI.Text
---@field text_great UnityEngine.UI.Text
---@field text_good UnityEngine.UI.Text
---@field text_miss UnityEngine.UI.Text
---@field resultLv UnityEngine.UI.Image
---@field musicIcon UnityEngine.UI.Image
---@field text_maxcombo UnityEngine.UI.Text
---@field text_score UnityEngine.UI.Text
---@field text_music UnityEngine.UI.Text
---@field stageMode UnityEngine.UI.Image
---@field playLv UnityEngine.UI.Image
---@field rankingButton UnityEngine.GameObject
---@field rank_title UnityEngine.UI.Text
---@field rank_number UnityEngine.UI.Text
---@field choseButton UnityEngine.GameObject
---@field againButton UnityEngine.GameObject
---@field closeText UnityEngine.UI.Text
---@field againText UnityEngine.UI.Text
function M:OnBindVariable()
    ---@type MuseDashResultViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type MuseDashModel
    self.museDashModel = GameModules.ModelMgr:GetModel(EModelType.MuseDashModel)
    self.prefabLoader = PrefabLoader.new()
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(data)
    self.res_data = data;
    self.musicId = data.musicId
    self.mode = data.mode
    self.museDashModel:DalGameMusicResult(data.musicId,data.mode,self:GetDataVerify(data));
    self.museDashModel:ClearRank();
    local scoreStr = "%s (<color=#5792fd>Late</color>: %s / <color=#f98f61>Fast</color>: %s)"
    self.uiElemsBinder.text_score.text = data.score;
    self.uiElemsBinder.text_good.text = string.format(scoreStr,data.goodCount.count,data.goodCount.late,data.goodCount.fast);
    self.uiElemsBinder.text_great.text = string.format(scoreStr,data.greatCount.count,data.greatCount.late,data.greatCount.fast);
    self.uiElemsBinder.text_perfect.text = string.format(scoreStr,data.perfectCount.count,data.perfectCount.late,data.perfectCount.fast);
    self.uiElemsBinder.text_perfectplus.text = data.fullPerfectCount;
    self.uiElemsBinder.text_miss.text = data.missCount;
    self.uiElemsBinder.text_maxcombo.text = "MAX COMBO: "..data.maxCombo;
    self.uiElemsBinder.resultLv.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MuseDashResult", "center_icon_score_"..data.resultLv.res)
    self.uiElemsBinder.resultLv:SetNativeSize();
    self.uiElemsBinder.playLv.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MuseDashResult", self.museDashModel:GetConfigByPlayLv(data.playLv))
    self.uiElemsBinder.playLv:SetNativeSize();
    self.uiElemsBinder.stageMode.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MuseDashResult", stageLevelConfig[data.mode])
    self.uiElemsBinder.stageMode:SetNativeSize();
    self.uiElemsBinder.text_music.text = i18NStr["act_dal_event_mg_song_name_"..data.musicId]
    self.uiElemsBinder.musicIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MuseDashResult", "center_icon_"..self.musicId)
    self.uiElemsBinder.musicIcon:SetNativeSize();
    SoundManager.Play("se_event_dal_mg_data_show",SoundType.UI);
    self:ShowRole();
    self.eventKey = self.musicId.."_"..self.mode
end

function M:PlayRandomAudio()
    local audio_res = roleAudios[math.random(1,#roleAudios)]
    SoundManager.PlayWithRole(roleId,skinId,0,audio_res,SoundType.Voice)
end

function M:ShowRole()
    local resName = CommonHelper.GetSpineResName(roleId,skinId,0)
    if self.roleGo ~= nil then
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
    end
    local role_prfab = self.prefabLoader:Load(EResType.Spine, resName)
    self.roleGo = FunctionUtil.newObject(role_prfab, self.uiElemsBinder.roleNode)
    self:PlayRandomAudio();
end

function M:GetDataVerify(data)
    return data.musicId.."_"..data.mode.."_"..data.score.."_"..data.maxCombo.."_"..data.fullPerfectCount.."_"..data.perfectCount.count.."_"..data.greatCount.count.."_"..data.goodCount.count.."_"..data.missCount
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.againButton, self.OnClickAgain)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.choseButton, self.OnClickChose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.rankingButton, self.OnClickRanking)
    Event.AddSelfListener(self,NetEvt.dalGameMusicResult,self.OnDalGameMusicResult)
    self.uiElemsBinder.animEvent.luaFunc = function(index)
        if index == 1 then
            SoundManager.Play(self.res_data.resultLv.audio,SoundType.UI);
        elseif index == 2 then
            if self.res_data.playLv == 2 then
                SoundManager.Play("se_event_dal_mg_data_fc",SoundType.UI);
            elseif self.res_data.playLv == 3 then
                SoundManager.Play("se_event_dal_mg_data_ap",SoundType.UI);
            elseif self.res_data.playLv == 4 then
                SoundManager.Play("se_event_dal_mg_data_apPlus",SoundType.UI);
            end
        end
    end
end

---@param data DALGameMusicResult
function M:OnDalGameMusicResult(data)
    if data.rank == 0 then
        self.uiElemsBinder.rank_number.text = i18NStr.act_dal_event_mg_rank_text_out;
    else
        self.uiElemsBinder.rank_number.text = data.rank;
    end
    self.uiElemsBinder.newScore:SetActive(data.isNew);
end

function M:OnClickAgain()
    self:Close();
    Event.Brocast(InternalEvt.Music_Game_Restart);
    CommonHelper.GameFlowLog("activity_dal_musicGame_end_btn_again_click",self.eventKey)
end

function M:OnClickChose()
    UIHelper.HideView(UIViewDef.MuseDash);
    self.museDashModel:dalGameMusic();
    self.museDashModel:dalGameMusicProcess();
    UIHelper.ShowView(UIViewDef.MuseDashMain,self.musicId,self.mode)
    self:Close();
    CommonHelper.GameFlowLog("activity_dal_musicGame_end_btn_back_click",self.eventKey)
end

function M:OnClickRanking()
    UIHelper.ShowView(UIViewDef.MuseDashRank,self.musicId,self.mode);
    CommonHelper.GameFlowLog("activity_dal_musicGame_end_btn_rank_click",self.eventKey)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.roleGo ~= nil then
        FunctionUtil.destroy(self.roleGo)
        self.roleGo = nil
    end
end

--界面销毁
function M:OnDestroy()
    self.res_data = nil;
    if self.prefabLoader ~= nil then
        self.prefabLoader:UnLoadAll()
        self.prefabLoader = nil
    end
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
