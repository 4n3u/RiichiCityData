local CommonConfirmView = require "UIView/Common/CommonConfirmView"

---@class ReconnectConfirmView:CommonConfirmView
local M = class(CommonConfirmView)

function M:OnShow(...)
    self.viewCanvas.sortingLayerID = UnityEngine.SortingLayer.NameToID("MASK")
    self.viewCanvas.sortingOrder = -GameModules.UIMgr:GetStartOrder()
    self.super.OnShow(self, ...)
    self:StoveHandle();
end

function M:StoveHandle()
    if AppInfo.Channel == ChannelName.stove then
        local sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
        sdkModel:SetSaveCacheInfo(false);
        if sdkModel.login_data ~= nil and sdkModel:CheckLoginTypes(EnumDefine.UserTokenType.Stove) == false then
            self.toggle_params.call_back = function(isSelect)
                sdkModel:SetSaveCacheInfo(isSelect);
            end
            self.uiElemsBinder.toggleNode:SetActive(true);
            self.uiElemsBinder.toggleTxt.text = i18NStr.PC_CLOSE_DOUBLECHECK_USER_TEXT;
        else
            sdkModel:SetSaveCacheInfo(true);
            self.uiElemsBinder.toggleNode:SetActive(false);
        end

    else
        self.uiElemsBinder.toggleNode:SetActive(false);
    end
end

return M
