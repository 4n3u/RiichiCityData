--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/3/23 10:33:59
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    self.matchID = nil
    self.tableConfigs = nil
end

function M:OnShow(matchID,tableConfigs)
    self.matchID = matchID
    self.tableConfigs = tableConfigs
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cancleBtn, self.OnClickCancel)
    Event.AddSelfListener(self, NetEvt.addSelfTableConfig, self.OnAddSelfTableConfig)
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

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOk()
    local uiElemsBinder = self.uiElemsBinder
    local input_str = uiElemsBinder.inputField.text
    if input_str == "" then
        return 
    end
    if self.matchID == nil or self.tableConfigs == nil then
        return 
    end
    self.matchModel:addSelfTableConfig(self.matchID,self.tableConfigs,input_str)
end

function M:OnClickCancel()
    self:OnClickClose()
end

function M:OnAddSelfTableConfig()
    self:OnClickClose()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.titleTxt.text = i18NStr.CUSTOM_MATCH_PLAN_SELECT_SAVE_TITLE
    uiElemsBinder.cancelTxt.text = i18NStr.COMMON_NAME_NO
    uiElemsBinder.okTxt.text = i18NStr.COMMON_NAME_YES
    uiElemsBinder.placeholder.text = i18NStr.CUSTOM_MATCH_PLAN_SELECT_SAVE_INFO
end

return M
