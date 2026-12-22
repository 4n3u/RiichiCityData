--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/10/12 12:19:13
    Comment: 
]]
local UIToggleComp = require "UIView/Common/UIToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    ---@type StarActivityModel
    self.starActivityModel = GameModules.ModelMgr:GetModel(EModelType.StarActivityModel)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    local uiElemsBinder = self.uiElemsBinder
    self.toggle1 = UIToggleComp.new(uiElemsBinder.toogleList[1], true,nil,function(is_select,idx) self:OnSelectToogle(is_select,1) end)
    self.toggle2 = UIToggleComp.new(uiElemsBinder.toogleList[2], false,nil,function(is_select,idx) self:OnSelectToogle(is_select,2) end)
    self.toggle3 = UIToggleComp.new(uiElemsBinder.toogleList[3], false,nil,function(is_select,idx) self:OnSelectToogle(is_select,3) end)
    self.toggle4 = UIToggleComp.new(uiElemsBinder.toogleList[4], false,nil,function(is_select,idx) self:OnSelectToogle(is_select,4) end)
end

---@param data ExTeamGameData
function M:OnShow(data)
    self.exTeamGameData = data
    self.curSelectIdx = 1
    self.uiElemsBinder.iconNumText1.text = 1000
    self.uiElemsBinder.iconNumText2.text = 5000
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okbtn, self.OnClickOkbtn)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnSelectToogle(is_select,idx)
    self.curSelectIdx = idx
    self:CancleAllToogel()
    if not is_select then
        self["toggle"..self.curSelectIdx]:SetSelect(true)
        return
    end
    self["toggle"..self.curSelectIdx]:SetSelect(is_select)
end

function M:CancleAllToogel()
    self.toggle1:SetSelect(false)
    self.toggle2:SetSelect(false)
    self.toggle3:SetSelect(false)
    self.toggle4:SetSelect(false)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickOkbtn()
    local isRaceEnd = self.starActivityModel:CheckIsActivityEnd(1,true,true)
    if isRaceEnd then
        return
    end
    local hasNumOrigin = self.bagpackModel:GetItemNum(EnumDefine.ItemID.FLHSHelp)
    if hasNumOrigin < 1000 then
        CommonHelper.ShowTips(i18NStr.FLKZ_SCHEDULE_PREDICTION_FAIL)
        return
    end
    CommonHelper.GameFlowLog("activity_furinkazan_schedule_pop_up_predict")
    self.starActivityModel:exTeamGuess(self.exTeamGameData.id,self.curSelectIdx)
    CommonHelper.ShowTips(i18NStr.FLKZ_SCHEDULE_PREDICTION_SUCCESS)
    self:OnClickClose()
end

function M:OnClickClose()
    if self.close_cb ~= nil then
        self.close_cb()
    end
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    self.toggle1:UpdateName({string.format(i18NStr.FLKZ_SCHEDULE_POP_UP_SELECT,1),string.format(i18NStr.FLKZ_SCHEDULE_POP_UP_SELECT,1)})
    self.toggle2:UpdateName({string.format(i18NStr.FLKZ_SCHEDULE_POP_UP_SELECT,2),string.format(i18NStr.FLKZ_SCHEDULE_POP_UP_SELECT,2)})
    self.toggle3:UpdateName({string.format(i18NStr.FLKZ_SCHEDULE_POP_UP_SELECT,3),string.format(i18NStr.FLKZ_SCHEDULE_POP_UP_SELECT,3)})
    self.toggle4:UpdateName({string.format(i18NStr.FLKZ_SCHEDULE_POP_UP_SELECT,4),string.format(i18NStr.FLKZ_SCHEDULE_POP_UP_SELECT,4)})
end

return M
