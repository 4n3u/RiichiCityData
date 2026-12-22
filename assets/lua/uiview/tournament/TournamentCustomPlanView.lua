--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/3/23 10:33:59
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)
local get_time_desc = function(timestamp)
    return os.date("%Y-%m-%d", timestamp)
end

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    self.matchID = nil
    self.call_back = nil
    self.plan_list_view = SimpleListView.new(uiElemsBinder.contentRtf, uiElemsBinder.planItem, self.OnInitPlanItem, self.OnUpdatePlanItem, self)
end

function M:OnShow(call_back)
    self.call_back = call_back
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    self.matchID = cur_enter_build_data.matchID
    self.matchModel:selfTableConfigList(self.matchID)
    local list_data = self.matchModel:GetTableConfigs()
    if list_data then
        self:OnSelfTableConfigList()
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cancelBtn, self.OnClickCancel)

    Event.AddSelfListener(self, NetEvt.selfTableConfigList, self.OnSelfTableConfigList)
    Event.AddSelfListener(self, NetEvt.delSelfTableConfig, self.OnDelSelfTableConfig)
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

    self:OnClickClose()
end

function M:OnClickCancel()
    self:OnClickClose()
end

function M:OnInitPlanItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.RemoveSelfClickHandle(self, elemsBinder.importBtn)
    UITools.RemoveSelfClickHandle(self, elemsBinder.deleteBtn)
    UITools.AddSelfClickHandle(self, elemsBinder.importBtn, self.OnClickItemImport, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.deleteBtn, self.OnClickItemDelete, item_info)

end

function M:OnUpdatePlanItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.name.text = data.name
    elemsBinder.time.text = get_time_desc(data.saveTime)
    elemsBinder.importTxt.text = i18NStr.CUSTOM_MATCH_PLAN_SELECT_EDIT_INPUT
    elemsBinder.deleteTxt.text = i18NStr.CUSTOM_MATCH_PLAN_SELECT_EDIT_DELETE
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    if data.playerCount ~= nil and data.playerCount ~= cur_enter_build_data.matchInfo.playerCount then
        elemsBinder.importBtnAnim:SetState(EnumDefine.ButtonState.Gray);
    else
        elemsBinder.importBtnAnim:SetState(EnumDefine.ButtonState.Normal);
    end
end

function M:OnClickItemImport(go,item_info)
    local data = item_info.data
    if data and self.call_back then
        local cur_enter_build_data = self.matchModel:GetCurBuildData()
        if data.playerCount ~= nil and data.playerCount == cur_enter_build_data.matchInfo.playerCount then
            self.call_back(data.configID)
            self:OnClickClose()
        end
    end
end

function M:OnClickItemDelete(go,item_info)

    local data = item_info.data
    if data and self.matchID then
        self.matchModel:delSelfTableConfig(self.matchID,data.configID)
    end
end

function M:OnSelfTableConfigList(data,req_data)
    local list_data = self.matchModel:GetTableConfigs() or {}
    self.plan_list_view:UpdateListData(list_data)
    local is_empty = #list_data <= 0 
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.notEmpty:SetActive(not is_empty)
    uiElemsBinder.empty:SetActive(is_empty)
end

function M:OnDelSelfTableConfig(data,req_data)

    self:OnSelfTableConfigList()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.cancelText.text = i18NStr.COMMON_NAME_NO
    uiElemsBinder.okText.text = i18NStr.COMMON_NAME_YES
    uiElemsBinder.subTitle.text = i18NStr.CUSTOM_MATCH_PLAN_SELECT_INFO
    uiElemsBinder.titleTxt.text = i18NStr.CUSTOM_MATCH_PLAN_SELECT_TITLE
    uiElemsBinder.emptyTxt.text = i18NStr.CUSTOM_MATCH_PLAN_SELECT_NOPLAN
end

return M
