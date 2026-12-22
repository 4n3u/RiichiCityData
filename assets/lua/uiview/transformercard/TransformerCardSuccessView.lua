local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)

    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
end

function M:OnShow(data)
    local uiElemsBinder = self.uiElemsBinder

    uiElemsBinder.levelNameText.text = self.transformerCardModel:GetCurLevelName()

    uiElemsBinder.targetScoreText.text = data.targetPoint
    uiElemsBinder.currentScoreText.text = data.globalTotalPoint
    uiElemsBinder.stepCntText.text = data.actionTimes

    uiElemsBinder.addPointText.text = string.format(self.transformerCardModel:GetLanguage("t_coin") .. " +%s", data.addSyncPoint)

    local roleInfo = self.transformerCardModel:GetRoleInfo()

    UIHelper.LoadRoleImg(roleInfo.roleId, 0, nil, self.uiResLoaderCmptCache, uiElemsBinder.roleImg, EnumDefine.ShowRolePanel.Role)

    local user_base_data = self.playerModel:GetHomeUserBaseData(4)
    uiElemsBinder.roleNameText.text = user_base_data.nickname
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.continueButton, self.OnContinueButtonClick)
end

function M:OnContinueButtonClick()
    self:Close()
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
