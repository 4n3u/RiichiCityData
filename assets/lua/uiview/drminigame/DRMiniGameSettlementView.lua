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

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DRMiniGameSettlementViewBinder
---@field countTxt UnityEngine.UI.Text
---@field backBtnObj UnityEngine.GameObject
---@field helpBtnObj UnityEngine.GameObject
---@field tipsBtnObj UnityEngine.GameObject
---@field titleImg UnityEngine.UI.Image
---@field scoreDescTxt UnityEngine.UI.Text
---@field pic_new_recordObj UnityEngine.GameObject
---@field scoreTxt UnityEngine.UI.Text
---@field hitCountTxt UnityEngine.UI.Text
---@field comboCountTxt UnityEngine.UI.Text
---@field btn_restartObj UnityEngine.GameObject
---@field btn_rankingObj UnityEngine.GameObject
function M:OnBindVariable()
    ---@type DRMiniGameSettlementViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    ---@type DRLinkageModel
    self.drModel = GameModules.ModelMgr:GetModel(EModelType.DRLinkageModel)
end

function M:OnShow(data)
    self.data = data;
    --self.timerTable = TimerTable.new()
    self.uiElemsBinder.hitCountTxt.text = data.bossHitCount;
    self.uiElemsBinder.comboCountTxt.text = data.maxCombo;
    self.uiElemsBinder.scoreTxt.text = data.totalScore;
    if self.drModel.drGameInfoData.score < data.totalScore then
        self.drModel.drGameInfoData.score = data.totalScore
        self.uiElemsBinder.pic_new_recordObj:SetActive(true)
        self.drModel:DrMusicModUnlockCheck(data.totalScore)
    else
        self.uiElemsBinder.pic_new_recordObj:SetActive(false)
        self.drModel:DrMusicModUnlockCheck(self.drModel.drGameInfoData.score)
    end
    self.drModel:drGameResult(nil,data.totalScore);
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.backBtnObj, self.OnClickClose)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.helpBtnObj, self.OnClickHelp)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.btn_rankingObj, self.OnClickRank)
    UITools.AddSelfClickHandle(self,self.uiElemsBinder.btn_restartObj, self.OnClickRestart)
end

function M:OnClickRank()
    UIHelper.ShowView(UIViewDef.DRMiniGameRanking);
end

function M:OnClickRestart()
    self:Close();
    UIHelper.ShowView(UIViewDef.DRMiniGame);
end

function M:OnClickClose()
    self:Close();
end

function M:OnClickHelp()
    UIHelper.ShowView(UIViewDef.DRMiniGameHelp)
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
