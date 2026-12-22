local UIToggleComp = require "UIView.Common.UIToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type OVModel
    self.ovModel = GameModules.ModelMgr:GetModel(EModelType.OVModel)

    self.data = nil
end

function M:OnShow(data)
    self.ovModel:loginSkinPage()
    CommonHelper.GameFlowLog("activity_ov_log_in_popup_open")
end

function M:RefreshView()
    local uiElemsBinder = self.uiElemsBinder

    local isReceive = self.data.isReceive
    uiElemsBinder.checkButton:SetActive(isReceive)
    uiElemsBinder.drawButton:SetActive(isReceive)
    uiElemsBinder.getButton:SetActive(not isReceive)

    uiElemsBinder.gotTips:SetActive(isReceive)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.closeButton, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.checkButton, self.OnCheckButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.drawButton, self.OnDrawButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.getButton, self.OnGetButtonClick)

    Event.AddSelfListener(self, NetEvt.loginSkinPage, self.OnLoginSkinPage)
    Event.AddSelfListener(self, NetEvt.loginSkinReceive, self.OnLoginSkinReceive)

    self.notShowToggle = UIToggleComp.new(uiElemsBinder.notShowToggle, false, nil, function(isSelect)
        self.ovModel:SetNotShowLoginAwardPop(isSelect)
    end, self)
end

function M:OnClickClose()
    self:Close()
end

function M:OnCheckButtonClick()
    UIHelper.ShowView(UIViewDef.RoleSkin, 2001202, 20012, 0)
    CommonHelper.GameFlowLog("activity_ov_log_in_popup_skin_preview")
end

function M:OnDrawButtonClick()
    UIHelper.ShowView(UIViewDef.Draw,nil,nil,EnumDefine.CardPoolType.OVFemalePool)
    CommonHelper.GameFlowLog("activity_ov_log_in_popup_recruit")
end

function M:OnGetButtonClick()
    self.ovModel:loginSkinReceive()
    CommonHelper.GameFlowLog("activity_ov_log_in_popup_reward_claim")
end

function M:OnLoginSkinReceive()
    if self.data then
        self.data.isReceive = true
        self:RefreshView()
    else
        self.ovModel:loginSkinPage()
    end
end

function M:OnLoginSkinPage(data)
    self.data = data
    self:RefreshView()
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