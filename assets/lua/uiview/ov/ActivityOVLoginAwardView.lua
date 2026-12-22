local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type OVModel
    self.ovModel = GameModules.ModelMgr:GetModel(EModelType.OVModel)
end

function M:OnShow(data)
    self:RefreshView(not data.pop)
    CommonHelper.GameFlowLog("activity_ov_log_in_activity_tab_open")
end

function M:RefreshView(isReceive)
    local uiElemsBinder = self.uiElemsBinder

    uiElemsBinder.drawButton:SetActive(isReceive)
    uiElemsBinder.getButton:SetActive(not isReceive)

    uiElemsBinder.gotTips:SetActive(isReceive)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.drawButton, self.OnDrawButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.getButton, self.OnGetButtonClick)

    Event.AddSelfListener(self, NetEvt.loginSkinReceive, self.OnLoginSkinReceive)
end

function M:OnDrawButtonClick()
    UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.OVFemalePool)
    CommonHelper.GameFlowLog("activity_ov_log_in_activity_tab_recruit")
end

function M:OnGetButtonClick()
    self.ovModel:loginSkinReceive()
    CommonHelper.GameFlowLog("activity_ov_log_in_activity_tab_reward_claim")
end

function M:OnLoginSkinReceive()
    self:RefreshView(true)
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