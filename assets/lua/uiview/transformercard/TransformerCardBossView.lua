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
    local nodeInfo = self.transformerCardModel:GetCurNodeInfo()
    local basicInfo = self.transformerCardModel:GetBasicInfo()
    self.uiElemsBinder.bossDescText.text = self.transformerCardModel:GetEnemyDesc(nodeInfo.modeEffectId, nodeInfo.type)
    self.uiElemsBinder.bossNameText.text = self.transformerCardModel:GetEnemyName(nodeInfo.modeEffectId, nodeInfo.type, basicInfo.mode)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandleSafe(self, self.ViewGo, self.OnClickClose)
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
