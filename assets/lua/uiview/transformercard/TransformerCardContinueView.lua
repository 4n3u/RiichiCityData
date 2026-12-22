local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

---@class TransformerCardContinueViewBinder
---@field nameText UnityEngine.UI.Text
---@field descText UnityEngine.UI.Text
---@field roleIcon UnityEngine.UI.Image
---@field scoreText UnityEngine.UI.Text
---@field addPointText UnityEngine.UI.Text
---@field difficultyText UnityEngine.UI.Text
---@field levelText UnityEngine.UI.Text
---@field continueButton UnityEngine.GameObject
---@field newGameButton UnityEngine.GameObject
function M:OnBindVariable()
    ---@type TransformerCardContinueViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)

    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)

    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
end

function M:OnShow()
    local uiElemsBinder = self.uiElemsBinder

    local basicInfo = self.transformerCardModel:GetBasicInfo()

    uiElemsBinder.difficultyText.text = string.format(self.transformerCardModel:GetLanguage("t_general_difficulty"), basicInfo.difficulty)
    uiElemsBinder.levelText.text = self.transformerCardModel:GetCurLevelName()
    uiElemsBinder.scoreText.text = string.format(self.transformerCardModel:GetLanguage("t_general_totalpoint"), basicInfo.totalPoint)
    uiElemsBinder.addPointText.text = self.bagpackModel:GetItemNum(EnumDefine.ItemID.TransCard)

    local gameRoleInfo = self.transformerCardModel:GetRoleInfo()
    uiElemsBinder.roleIcon.sprite = UIHelper.LoadBigHead(gameRoleInfo.roleId, 0, nil, self.uiResLoaderCmptCache)
    local roleInfo = self.playerModel:GetRoleInfoById(gameRoleInfo.roleId)
    uiElemsBinder.nameText.text = self.playerModel:GetRoleRealName(roleInfo)
    local des = self.transformerCardModel:GetLanguage("t_char_des_" .. gameRoleInfo.talent)
    if gameRoleInfo.talentEffectCardType and gameRoleInfo.talentEffectCardType ~= EnumDefine.TransformerBattleCardType.Empty then
        local cardType = self.transformerCardModel:GetLanguage("t_card_type_name_" .. gameRoleInfo.talentEffectCardType)
        des = string.format(des, cardType)
    end
    uiElemsBinder.descText.text = des
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.newGameButton, self.OnNewGameButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.continueButton, self.OnContinueButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.closeBtn, self.OnClickClose)

    Event.AddSelfListener(self, NetEvt.transformerEndGame, self.OnTransformerEndGame)
end

function M:OnNewGameButtonClick()
    UIHelper.ShowView(UIViewDef.TransformerCardConfirm, self.transformerCardModel:GetLanguage("t_general_newgame_popup_tips"), function()
        self.transformerCardModel:transformerEndGame(EnumDefine.TransformerGameEndType.GameClose)
    end)
end

function M:OnContinueButtonClick()
    UIHelper.ShowView(UIViewDef.TransformerCardMain)
    self:Close()
end

function M:OnTransformerEndGame(type, data)
    UIHelper.ShowView(UIViewDef.TransformerCardGameEnd, data)
    self:Close()
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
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
