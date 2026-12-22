--[[
    %@des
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

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class MusicGameFinalResultViewBinder
---@field perfectValTxt UnityEngine.UI.Text
---@field greatValTxt UnityEngine.UI.Text
---@field missValTxt UnityEngine.UI.Text
---@field maxComboTxt UnityEngine.UI.Text
---@field nickNameTxt UnityEngine.UI.Text
---@field modeTxt UnityEngine.UI.Text
---@field newScoreObj UnityEngine.GameObject
---@field finalScoreTxt UnityEngine.UI.Text
---@field musicIconImg UnityEngine.UI.Image
---@field rankButtonObj UnityEngine.GameObject
---@field restartButtonObj UnityEngine.GameObject
---@field closeObj UnityEngine.GameObject
---@field tipsObj UnityEngine.GameObject
---@field restartTextTxt UnityEngine.UI.Text
---@field sLevelImg UnityEngine.UI.Image
---@field resStateImg UnityEngine.UI.Image
---@field comboPercent UnityEngine.UI.Image
function M:OnBindVariable()
    ---@type MusicGameFinalResultViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------
--    data.config = self.config;
--    data.mode = self.mode;
--    data.maxCombo = self.maxCombo;
--    data.perfectCount = self.hitLvs[1] == nil or 0 and self.hitLvs[1];
--    data.greatCount = self.hitLvs[2] == nil or 0 and self.hitLvs[2];
--    data.missCount = self.missCount;
--    data.score = self.score;
function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type MusicGameModel
    self.MusicModel =  GameModules.ModelMgr:GetModel(EModelType.MusicGameModel)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(data)
    self.data = data;
    self.uiElemsBinder.newScoreObj:SetActive(false);
    --self.timerTable = TimerTable.new()
    self.uiElemsBinder.finalScoreTxt.text = data.score;
    self.uiElemsBinder.greatValTxt.text = data.greatCount;
    self.uiElemsBinder.perfectValTxt.text = data.perfectCount;
    self.uiElemsBinder.missValTxt.text = data.missCount;
    self.uiElemsBinder.maxComboTxt.text = data.maxCombo;
    self.uiElemsBinder.comboPercent.fillAmount = data.maxCombo/data.config.mode[self.data.mode].node_count;
    local iconRes = "center_changpian_"..data.config.name;
    self.uiElemsBinder.musicIconImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MusicGameFinalResult", iconRes);
    self.uiElemsBinder.musicIconImg:SetNativeSize();
    self.MusicModel:musicGameResult(data.config.id,data.mode,data.score,data.maxCombo,data.perfectCount);
    self.uiElemsBinder.nickNameTxt.text = i18NStr["act_2anniv_mg_song_name_"..self.data.config.id];
    if self.data.mode == 1 then
        self.uiElemsBinder.modeTxt.text = i18NStr["act_2naaiv_mg_btn_easy"];
    else
        self.uiElemsBinder.modeTxt.text = i18NStr["act_2naaiv_mg_btn_hard"];
    end
    local lv = self.MusicModel:GetRate(data.score,data.config.score);
    local rateImg = "score_level_"..lv;
    self.uiElemsBinder.sLevelImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MusicGameFinalResult",rateImg);
    self.uiElemsBinder.sLevelImg:SetNativeSize();
    local resImg = "";
    if data.isAF then
        self.uiElemsBinder.resStateImg.gameObject:SetActive(true);
        resImg = "center_fenshu_icon_ap";
    elseif data.isFC then
        self.uiElemsBinder.resStateImg.gameObject:SetActive(true);
        resImg = "center_fenshu_icon_fc";
    else
        self.uiElemsBinder.resStateImg.gameObject:SetActive(false);
    end
    if resImg ~= "" then
        self.uiElemsBinder.resStateImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("MusicGameChooseMusic",resImg);
        self.uiElemsBinder.resStateImg:SetNativeSize();
    end

end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.closeObj, self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.tipsObj, self.OnTips)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.rankButtonObj, self.OnRank)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.restartButtonObj, self.OnRestart)
    Event.AddSelfListener(self, NetEvt.musicGameResult, self.OnMusicGameResult)
end

function M:OnTips()
    UIHelper.ShowView(UIViewDef.MusicGameHelper)
end

function M:OnMusicGameResult(data)
    if data.oldMaxScore < self.data.score then
        self.uiElemsBinder.newScoreObj:SetActive(true);
    end
end

function M:OnRank()
    UIHelper.ShowView(UIViewDef.MusicGameRank,self.data.config.id,self.data.mode);
end

function M:OnRestart()
    self:Close();
    UIHelper.ShowView(UIViewDef.MusicGame,self.data.config,self.data.mode);
    if self.data.mode == 1 then
        CommonHelper.GameFlowLog("activity_2anniv_mg_easy_end_again_click",self.data.config.id)
    else
        CommonHelper.GameFlowLog("activity_2anniv_mg_hard_end_again_click",self.data.config.id)
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
    UIHelper.HideView(UIViewDef.MusicGame);
end

function M:OnClose()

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
