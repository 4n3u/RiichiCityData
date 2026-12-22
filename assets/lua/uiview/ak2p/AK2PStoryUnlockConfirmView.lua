local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type AK2PModel
    self.ak2pModel = GameModules.ModelMgr:GetModel(EModelType.AK2PModel)

    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)

    self.sideId = nil
end

function M:OnShow(sideId)
    self.sideId = sideId
    local fragmentCnt = self.bagpackModel:GetItemNum(EnumDefine.ItemID.AKFragment)
    self.uiElemsBinder.paymentText.text = string.format("%s/%s", fragmentCnt, 1)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.closeButton, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.noButton, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.yesButton, self.OnYesButtonClick)

    Event.AddSelfListener(self, NetEvt.akUnlockStory, self.OnAKUnlockStory)
end

function M:OnClickClose()
    self:Close()
end

function M:OnYesButtonClick()
    self.ak2pModel:akUnlockStory(self.sideId)
end

function M:OnAKUnlockStory()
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