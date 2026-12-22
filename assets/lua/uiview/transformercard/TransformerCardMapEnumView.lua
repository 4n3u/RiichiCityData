local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
end

function M:OnShow()
    local uiElemsBinder = self.uiElemsBinder
    local basicInfo = self.transformerCardModel:GetBasicInfo()
    uiElemsBinder.titleText.text = self.transformerCardModel:GetCurLevelName()
    uiElemsBinder.scoreText.text = string.format(self.transformerCardModel:GetLanguage("t_general_totalpoint"), basicInfo.totalPoint)
    uiElemsBinder.addPointText.text = self.bagpackModel:GetItemNum(EnumDefine.ItemID.TransCard)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeButton, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.continueButton, self.OnContinueButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.backHomeButton, self.OnBackHomeButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.gameOverButton, self.OnGameOverButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.levelsButton, self.OnLevelsButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.illustrateButton, self.OnIllustrateButtonClick)
end

function M:OnContinueButtonClick()
    self:Close()
end

function M:OnBackHomeButtonClick()
    self.transformerCardModel:BackToHome()
    self.transformerCardModel:transformerUserQuit()
end

function M:OnGameOverButtonClick()
    if not self.transformerCardModel:IsCanChooseOrDiscard() then
        CommonHelper.ShowTips(self.transformerCardModel:GetLanguage("t_gameplay_tips_4"))
        return
    end

    self.transformerCardModel:transformerEndGame(EnumDefine.TransformerGameEndType.GameClose)
    self:Close()
end

function M:OnLevelsButtonClick()
    self.uiElemsBinder.animRootObj:SetActive(false)
    UIHelper.ShowView(UIViewDef.TransformerCardLevels, function()
        self.uiElemsBinder.animRootObj:SetActive(true)
    end)
end

function M:OnIllustrateButtonClick()
   --TODO
end

function M:OnClickClose()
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
