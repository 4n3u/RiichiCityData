--[[
    Copyright(c) HappyWoods
    Creator     : Jack
    Date        : 2024/2/27 16:26:10
    Comment:  抽卡-泡面场景上的skip按钮界面
]]
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
end

function M:OnShow(clickSkipCallBack, clickMaskCallBack, selfp)
    self.clickSkipCallBack = clickSkipCallBack
    self.clickMaskCallBack = clickMaskCallBack
    self.selfp = selfp
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.skipBtn, self.OnClickSkip)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.maskObj, self.OnClickMask)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

function M:OnClickSkip()
    local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    shopModel:SetSkipThisRound(true)
    if self.clickSkipCallBack then
        self.clickSkipCallBack(self.selfp)
    end
end

function M:OnClickMask()
    if self.clickMaskCallBack then
        self.clickMaskCallBack(self.selfp)
    end
end

function M:OnClickClose()
    UIHelper.ShowView(UIViewDef.ReconnectConfirm,i18NStr.PC_CLOSE_DOUBLECHECK_TEXT, function()
        UnityEngine.Application.Quit()
    end)
end

return M
