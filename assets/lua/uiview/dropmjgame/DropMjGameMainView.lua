local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DropMjGameMainBinder
---@field backButton UnityEngine.GameObject
---@field ruleButton ButtonAnimation
---@field normalButton ButtonAnimation
---@field ranksButton ButtonAnimation
---@field scoreText UnityEngine.UI.Text
---@field rewardPerview UnityEngine.GameObject
---@field rewardPerviewNode UnityEngine.GameObject
---@field moneyBtn UnityEngine.GameObject
---@field animRoot UnityEngine.Animator
---@field gameTypeText UnityEngine.UI.Text
---@field scoreBg UnityEngine.UI.Image
---@field endlessButton UnityEngine.GameObject
---@field restarButton UnityEngine.GameObject
---@field switchScoreTypeBtn UnityEngine.GameObject
function M:OnBindVariable()
    ---@type DropMjGameMainBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type DropMjGameModel
    self.dropMjGameModel = GameModules.ModelMgr:GetModel(EModelType.DropMjGameModel)
end

function M:OnShow(data)
    self.uiElemsBinder.animRoot:Update(0)

    DropMjGameHelper.PlayActivityBgMusic()

    self:SwitchGameType(false)

    self.dropMjGameModel:mjTetrisInfo()
end

function M:RefreshView()
    local score
    if self.data then
        score = self.isEndless and self.data.endlessScore or self.data.score
    else
        score = 0
    end
    self.uiElemsBinder.scoreText.text = score
end

function M:SwitchGameType(isEndless)
    if isEndless == nil then
        isEndless = not self.isEndless
    end
    self.isEndless = isEndless

    self.uiElemsBinder.endlessBg:SetActive(isEndless)
    self.uiElemsBinder.normalBg:SetActive(not isEndless)

    self:RefreshView()
end

function M:GetRecoverDataData()
    local recoverData = nil
    local data = self.data
    local endlessCurData = data ~= nil and data.endlessCurData or nil
    if endlessCurData ~= nil and endlessCurData ~= "" then
        recoverData = {
            gameData = Json.decode(endlessCurData),
            round = data.endlessCurGameNum,
            score = data.endlessCurTotalScore,
            isCuoHu = data.endlessCuoHu,
    }
end
    return recoverData
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.backButton, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.ruleButton, self.OnRuleBtnClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.switchScoreTypeBtn, self.OnSwitchScoreTypeBtnClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.ranksButton, self.OnRanksButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.normalButton, self.OnNormalButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.endlessButton, self.OnEndlessButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.restartButton, self.OnRestartButtonClick)

    Event.AddSelfListener(self, NetEvt.mjTetrisInfo, self.OnMjTetrisInfo)
    Event.AddSelfListener(self, NetEvt.mjTetrisClear, self.OnMjTetrisClear)
end

function M:OnClickClose()
    UIHelper.ShowView(UIViewDef.LeisureGames, EnumDefine.LeisureGameModeType.DropMjGame)
    self:Close()
end

function M:OnRuleBtnClick()
    UIHelper.ShowView(UIViewDef.DropMjGameHelp)
end

function M:OnSwitchScoreTypeBtnClick()
    self:SwitchGameType()
end

function M:OnRanksButtonClick()
    UIHelper.ShowView(UIViewDef.DropMjGameRank, self.isEndless)
end

function M:OnNormalButtonClick()
    UIHelper.ShowView(UIViewDef.DropMjGame, EnumDefine.DropMjGameType.Normal)
end

function M:OnEndlessButtonClick()
    UIHelper.ShowView(UIViewDef.DropMjGame, EnumDefine.DropMjGameType.Endless, self:GetRecoverDataData())
end

function M:OnRestartButtonClick()
    local recoverData = self:GetRecoverDataData()
    if not recoverData then
        return
    end

    CommonHelper.ShowConfirm(i18NStr.Mahjong_Meldscape_tip_001,function()
        self.dropMjGameModel:mjTetrisClear()
    end)
end

function M:OnMjTetrisInfo(data)
    self.data = data
    self:RefreshView()
end

function M:OnMjTetrisClear()
    if self.data then
        self.data.endlessCurData = nil
    end
    self:OnEndlessButtonClick()
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    GameHelper.PlayDefaultBGM()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)

    local isEngLan = LocalizationUtil.GetLanguage() == LanguageType.English
    local sizeIndex = isEngLan and 2 or 1
    self.uiElemsBinder.gameType.sizeDelta = self.uiElemsBinder.gameTypeBgSize[sizeIndex]
end

return M