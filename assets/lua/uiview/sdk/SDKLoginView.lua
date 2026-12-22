--[[
    Copyright(c) LanwuGame
    Creator     : zhuoyin
    Date        : 2020/12/31 14:28:00
    Comment: sdk登录界面
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.recordListView = UIListView.new(uiElemsBinder.recordList, self.OnInitRecordItem, self.OnUpdateRecordIItem, self)
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder

    local sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
    self.sdkModel = sdkModel
    local last_record = sdkModel:GetLastRecord()
    if last_record ~= nil then
        uiElemsBinder.phoneNum.text = last_record.name
        uiElemsBinder.password.text = last_record.password
    end

    uiElemsBinder.closeBtn:SetActive(AppInfo.GM)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.loginBtn, self.OnClickLogin)
    UITools.AddSelfClickHandle(self, uiElemsBinder.registBtn, self.OnClickRegist)
    UITools.AddSelfClickHandle(self, uiElemsBinder.forgotBtn, self.OnClickForgot)
    UITools.AddSelfClickHandle(self, uiElemsBinder.dropdown, self.OnClickDropDown)
    UITools.AddSelfClickHandle(self, uiElemsBinder.recordRoot, self.OnClickRecordBg)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)

    Event.AddSelfListener(self, InternalEvt.SDK_LOGIN_RESULT, self.OnSdkLoginResult)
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
    self:Close()
end

function M:OnClickLogin()
    local uiElemsBinder = self.uiElemsBinder
    local nameStr = uiElemsBinder.phoneNum.text
    local passwordStr = uiElemsBinder.password.text
    if nameStr == nil or nameStr == "" then
        CommonHelper.ShowTips("用户名为空！")
        return
    end
    if passwordStr == nil or passwordStr == "" then
        CommonHelper.ShowTips("密码为空！")
        return
    end

    self.sdkModel:ReqLogin(nameStr, passwordStr)
end

function M:OnClickRegist()
    UIHelper.ShowView(UIViewDef.SDKPhoneRegist)
    self:Close()
end

function M:OnClickForgot()
    UIHelper.ShowView(UIViewDef.SDKModifyPassword)
end

function M:OnSdkLoginResult(data)
    local loginModel = GameModules.ModelMgr:GetModel(EModelType.Login)
    loginModel:OnSDKLoginBack(data.data.id, data.data.token, Json.encode({appId = "6030"}) , data.data)
    ServerConnecter.LoginServer()
    --loginModel:SendLogin()
end

function M:OnInitRecordItem(itemGo, params)
    local item_info = {}
    item_info.elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    UITools.AddClick(itemGo, function()
        --
        self.uiElemsBinder.recordRoot:SetActive(false)
        self.uiElemsBinder.phoneNum.text = item_info.data.name
        self.uiElemsBinder.password.text = item_info.data.password
    end)
    UITools.AddClick(item_info.elemsBinder.clear, function()
        self.sdkModel:ClearRecord(item_info.data)
        self.sdkModel:SaveRecord()
        self:UpdateRecordList()
    end)
    return item_info
end

function M:OnUpdateRecordIItem(item_info, data, data_idx, params)
    item_info.data = data
    item_info.data_idx = data_idx
    local elemsBinder = item_info.elemsBinder
    elemsBinder.name.text = data.name

end

function M:UpdateRecordList()
    local records = self.sdkModel:GetRecords()
    self.recordListView:UpdateListData(records, true)
end

function M:OnClickDropDown()
    local records = self.sdkModel:GetRecords()
    if records == nil or #records <= 0 then
        return
    end
    self.uiElemsBinder.recordRoot:SetActive(true)
    self:UpdateRecordList()
end

function M:OnClickRecordBg()
    self.uiElemsBinder.recordRoot:SetActive(false)
end

return M
