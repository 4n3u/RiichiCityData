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

local M = class(UIViewBase)
local reward_progress = {
    [1] = "25%",
    [2] = "50%",
    [3] = "75%",
    [4] = "100%"
}
function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DRMiniGameEntranceViewBinder
---@field titleImg UnityEngine.UI.Image
---@field bestScoreDescTxt UnityEngine.UI.Text
---@field bestScoreTxt UnityEngine.UI.Text
---@field jumpButtonObj UnityEngine.GameObject
---@field leaderboardButtonObj UnityEngine.GameObject
---@field text_startImg UnityEngine.UI.Image
---@field awardSliderSld UnityEngine.UI.Slider
---@field backBtnObj UnityEngine.GameObject
---@field helpBtnObj UnityEngine.GameObject
---@field tipsBtnObj UnityEngine.GameObject
---@field countTxt UnityEngine.UI.Text
---@field dialogObj UnityEngine.GameObject
function M:OnBindVariable()
    ---@type DRMiniGameEntranceViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    ---@type DRLinkageModel
    self.drModel = GameModules.ModelMgr:GetModel(EModelType.DRLinkageModel)
    self.rewardsBinder = {};
    for i, v in pairs(self.uiElemsBinder.rewardList) do
        self.rewardsBinder[i] = CommonHelper.GetUIElemBinder(v);
        UITools.AddSelfClickHandle(self,self.rewardsBinder[i].iconImg.gameObject, self.OnClickReward,i);
    end
end

function M:OnClickReward(go,index)
    local game_enter_data = self.drModel.drGameInfoData;
    if game_enter_data then
        local data = game_enter_data.progressList[index];
        if data.status == EnumDefine.TaskStatus.Finish then
            self.drModel:drReceiveTaskAward(data.id,1,{})
            return;
        end
        local progress = reward_progress[index]
        UIHelper.ShowView(UIViewDef.RewardPackagePreview,data,progress,go.transform.position)
    end
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    self.drModel:drGameInfo();
end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.drGameInfo, self.ShowGameInfo)
    Event.AddSelfListener(self, NetEvt.drReceiveTaskAward, self.OnDrReceiveTaskAward)
    Event.AddSelfListener(self, InternalEvt.drMusicGameRefreshModRedPoint, self.OnRefreshModRedPoint)

    UITools.AddSelfClickHandle(self,self.uiElemsBinder.backBtnObj, self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.tipsBtnObj, self.OnTips)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.helpBtnObj, self.OnHelp)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.modsObj, self.OnMode)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.jumpButtonObj, self.OnStart)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.leaderboardButtonObj, self.OnLeaderboard)
end

function M:OnRefreshModRedPoint()
    self.uiElemsBinder.modRedPointObj:SetActive(self.drModel:DrMusicCheckModRedPoint());
    local mods = self.drModel:GetDrMusicEnableMods();
    if #mods > 0 then
        self.uiElemsBinder.modelDisable:SetActive(false);
        self.uiElemsBinder.modelEnable:SetActive(true);
    else
        self.uiElemsBinder.modelDisable:SetActive(true);
        self.uiElemsBinder.modelEnable:SetActive(false);
    end
end

function M:OnDrReceiveTaskAward(data,ret_data)
    --local game_enter_data = self.drModel.drGameInfoData
    --for i, v in pairs(game_enter_data.progressList) do
    --    if v.id == ret_data.id then
    --        CommonHelper.ShowReward(v.awardList);
    --        break;
    --    end
    --end
    self.drModel:drGameInfo();
end

function M:RefreshView()
    local game_enter_data = self.drModel.drGameInfoData;
    for i, v in pairs(self.rewardsBinder) do
        local data = game_enter_data.progressList[i];
        local icon = "reward_progress_award_icon";
        v.redPointObj:SetActive(false);
        if data.status == EnumDefine.TaskStatus.Finish then
            icon = "reward_progress_award_icon_selected";
            v.redPointObj:SetActive(true);
        elseif data.status == EnumDefine.TaskStatus.Received then
            icon = "reward_progress_award_icon_received";
        end
        v.iconImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DRMiniGameEntrance", icon);
        v.iconImg:SetNativeSize();
    end

    --修改进度显示
    local precent = math.min(game_enter_data.allTimes / game_enter_data.progressList[4].awardTimes,1)
    precent = math.min(precent,1)
    if precent > 0 and precent < 0.0001 then
        precent = 0.0001
    end

    self.uiElemsBinder.awardSliderSld.value = precent;

    local show_precent = precent * 100
    if  show_precent > 0 and show_precent <= 0.01 then
        show_precent = 0.01
    else
        show_precent = CommonHelper.keepDecimalTest(precent * 100)
    end
    --self.uiElemsBinder.allSeverTextTxt.text = show_precent.."%"
    self.uiElemsBinder.bestScoreTxt.text = game_enter_data.score;
    self:OnRefreshModRedPoint();
end

function M:ShowGameInfo(data,req_data)
    self:RefreshView();
end

function M:OnLeaderboard()
    UIHelper.ShowView(UIViewDef.DRMiniGameRanking)
end

function M:OnStart()
    Event.Brocast(InternalEvt.cancelAllMatch);
    self:Close();
    UIHelper.ShowView(UIViewDef.DRMiniGame)
end

function M:OnClickClose()
    self:Close();
end

function M:OnTips()
    UIHelper.ShowView(UIViewDef.DRLinkageRule,5)
end

function M:OnHelp()
    UIHelper.ShowView(UIViewDef.DRMiniGameHelp)
end

function M:OnMode()
    UIHelper.ShowView(UIViewDef.DRMiniGameMod)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
