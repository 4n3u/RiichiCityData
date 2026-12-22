--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/3/23 10:33:59
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local goods_id = 15002
function M:ctor()
end

function M:OnInit(viewGo)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.rec_state = EnumDefine.TaskStatus.Todo 
    self.activity_id = nil
end

function M:OnShow(activity_data)
    if activity_data then
        self.activity_id = activity_data.activityId
    else
        return 
    end
    self.rec_state = self.activityModel:GetBindMailRewardState()
    if self.rec_state then
        self:RefreshBindState()
    end
    self.activityModel:emailAwardProgress(self.activity_id)
    GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskActionServer.BindEmail)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.goBtn, self.OnClickGo)
    UITools.AddSelfClickHandle(self, uiElemsBinder.recBtn, self.OnClickRec)
    UITools.AddSelfClickHandle(self, uiElemsBinder.item1.gameObject, self.OnClickGoods)
    Event.AddSelfListener(self, NetEvt.bindEmail, self.OnBindEmail)
    Event.AddSelfListener(self, NetEvt.receiveEmailAward, self.OnReceiveEmailAward)
    Event.AddSelfListener(self, NetEvt.emailAwardProgress, self.OnEmailAwardProgress)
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

function M:RefreshBindState()
    local uiElemsBinder = self.uiElemsBinder
    local bind_txt = ""
    if self.rec_state ==  EnumDefine.TaskStatus.Received then
        bind_txt = i18NStr.SETTINGS_ACCOUNT_EMAIL_TEXT5
    elseif self.rec_state ==  EnumDefine.TaskStatus.Finish then
        bind_txt = i18NStr.SETTINGS_ACCOUNT_EMAIL_TEXT4
    else
        bind_txt = i18NStr.SETTINGS_ACCOUNT_EMAIL_TEXT3
    end
    local go_state = self.rec_state ~= EnumDefine.TaskStatus.Finish  and self.rec_state ~= EnumDefine.TaskStatus.Received
    uiElemsBinder.goBtn:SetActive(go_state)
    uiElemsBinder.recBtn:SetActive(self.rec_state == EnumDefine.TaskStatus.Finish)
    uiElemsBinder.doneBtn:SetActive(self.rec_state == EnumDefine.TaskStatus.Received)
    uiElemsBinder.recMask:SetActive(self.rec_state == EnumDefine.TaskStatus.Received)

    uiElemsBinder.bindState.text = bind_txt
end

function M:OnClickGo()
    UIHelper.ShowView(UIViewDef.EmailBind)
end

function M:OnClickRec()

    self.activityModel:receiveEmailAward(self.activity_id)
end

function M:OnClickGoods(go,idx)
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = goods_id, num = 1}, go.transform.position)
end

function M:OnBindEmail()

    self.activityModel:emailAwardProgress(self.activity_id)
end

function M:OnReceiveEmailAward(data,req_data)

    self.rec_state = self.activityModel:GetBindMailRewardState() or EnumDefine.TaskStatus.Todo
    --展示
    local awards = {}
    awards[1] = {itemID = goods_id, num = 1}
    CommonHelper.ShowReward(awards)
    --重新请求数据
    self.activityModel:activityList()
    self.activityModel:emailAwardProgress(self.activity_id)
end

function M:OnEmailAwardProgress(data,req_data)
    self.rec_state = self.activityModel:GetBindMailRewardState() or EnumDefine.TaskStatus.Todo
    self:RefreshBindState()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.goodsName.text = i18NStr["item_name_"..goods_id]
    uiElemsBinder.doneTxt.text = i18NStr.WELFARE_RECEIVED_BTN
    uiElemsBinder.recTxt.text = i18NStr.WELFARE_RECEIVE_BTN
    uiElemsBinder.goTxt.text = i18NStr.BIND_NOW
end

return M
