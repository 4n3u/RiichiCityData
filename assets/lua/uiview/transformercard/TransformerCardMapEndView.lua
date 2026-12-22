local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type TransformerCardModel
    self.transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)
end

function M:OnShow()
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.nextLevelButton, self.OnNextLevelButtonClick)
    UITools.AddSelfClickHandleSafe(self, self.uiElemsBinder.backButton, self.OnBackButtonClick)
end

function M:OnNextLevelButtonClick()
    self.transformerCardModel:transformerEndGame(EnumDefine.TransformerGameEndType.NextLevel)
    self:Close()
end

function M:OnBackButtonClick()
    self.transformerCardModel:transformerEndGame(EnumDefine.TransformerGameEndType.GameClose)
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
