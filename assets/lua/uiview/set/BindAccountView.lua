--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/3/7 17:20:08
    Comment: 账号绑定
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder 
    self.deleteAccountBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.deleteAccount)
    self.bindAccountBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.bindAccount)
    self.redeemBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.redeem)
    self:ApplyChannelVisibility()
end

function M:OnShow()
    self:ApplyChannelVisibility()
    self:RefreshBindInfo()
    self:RefreshAccount()
end

function M:ApplyChannelVisibility()
    local hideEmailBind = AppInfo.Channel == ChannelName.dmm
    self.bindAccountBinder.gameObject:SetActive(not hideEmailBind)
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    local bindAccountBinder = self.bindAccountBinder
    UITools.AddSelfClickHandle(self, bindAccountBinder.bindAccountBtn, self.OnClickBindAccount)

    local deleteAccountBinder = self.deleteAccountBinder
    UITools.AddSelfButtonClick(self, deleteAccountBinder.btn, self.OnClickDeleteAccount)
    UITools.AddSelfButtonClick(self, deleteAccountBinder.cancleDelete, self.OnClickCancleDeleteAccount)
    UITools.AddSelfButtonClick(self, deleteAccountBinder.tipsBtn, self.OnClickTipsBtn)

    Event.AddSelfListener(self, NetEvt.bindEmail, self.OnBindEmail)
    --Event.AddSelfListener(self, NetEvt.cancelAccount, self.OnCancleAccount)
    Event.AddSelfListener(self, NetEvt.applyCancelAccount, self.OnApplyCancelAccount)
    Event.AddSelfListener(self, NetEvt.cancelAccountApply, self.OnCancleAccountApply)
    Event.AddSelfListener(self, NetEvt.cmd_cancel_apply, self.OnCMDCancelApply)
    -- bindEmail

    local redeemBinder = self.redeemBinder
    UITools.AddSelfButtonClick(self, redeemBinder.redeemBtn, self.OnClickRedeem)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

--点击绑定账号
function M:OnClickBindAccount()
    UIHelper.ShowView(UIViewDef.EmailBind)
end

function M:OnClickDeleteAccount()
    UIHelper.ShowView(UIViewDef.AccountDelete)
    -- UIHelper.ShowView(UIViewDef.CommonConfirm, i18NStr.DELETE_ACCOUNT_TIPS, function()
    --     UIHelper.ShowView(UIViewDef.DeleteAccount)
    -- end, nil, nil, i18NStr.DELETE_ACCOUNT_BTN_ZHUXAIO, i18NStr.DELETE_ACCOUNT_BTN_QUXIAO)
    local eventStr = UIHelper.CreateEventKey("delete_account");
    CommonHelper.GameFlowLog(eventStr)
end

function M:OnClickCancleDeleteAccount()
    GameModules.ModelMgr:GetModel(EModelType.SDK):cancelAccountApply()
    --
end

function M:OnClickTipsBtn()
    local sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
    local login_data = sdkModel:GetLoginData()
    local contact_email = login_data.cancelContactEmail
    if login_data.user.status == EnumDefine.UserStatus.ApplyPass then
        local content = DateUtil.TransDefaultTime(i18NStr.ACCOUNT_DELETE_STAT1,login_data.cancelEndAt)
        UIHelper.ShowView(UIViewDef.CommonPopupSmall, i18NStr.ACCOUNT_DELETE_STEP4_TITLE, content, i18NStr.COMMON_NAME_QUXIAO, nil, i18NStr.ACCOUNT_DELETE_CANCLE_BTN, nil, nil, function()
            GameModules.ModelMgr:GetModel(EModelType.SDK):cancelAccountApply()
        end)
    elseif login_data.user.status == EnumDefine.UserStatus.ApplyReject then
        local content = string.format(i18NStr.ACCOUNT_DELETE_STAT2, contact_email)
        UIHelper.ShowView(UIViewDef.CommonPopupSmall, i18NStr.ACCOUNT_DELETE_STEP4_TITLE, content, nil, i18NStr.COMMON_NAME_OK)
    end
end

function M:RefreshBindInfo()
    self:ApplyChannelVisibility()
    if AppInfo.Channel == ChannelName.dmm then
        return
    end
    local bindAccountBinder = self.bindAccountBinder
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local user_data =  self.playerModel:GetUserData()
    local tip = ""
    if user_data.email ~= "" then

        local began = string.sub(user_data.email,1,3)
        local atIdx = string.find(user_data.email,"@")
        local endstr = string.sub(user_data.email,atIdx,#user_data.email)
        tip = string.format("<color=#ff6d15>%s</color>", began.."***"..endstr)   
        tip = string.format(i18NStr.CUR_ACCTOUN_HAS_BIND,tip)
    else
        tip  = i18NStr.CUR_ACCTOUN_NOT_BIND
    end
    bindAccountBinder.accountTip.text = tip
    bindAccountBinder.bindAccountBtn.gameObject:SetActive(user_data.email == "")
end

function M:RefreshAccount()
    local deleteAccountBinder = self.deleteAccountBinder
    deleteAccountBinder.title.text = i18NStr.SET_DELETE_ACCOUNT_TITLE
   
    deleteAccountBinder.btnTxt.text = i18NStr.SET_DELETE_ACCOUNT_BTN

    local sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
    local login_data = sdkModel:GetLoginData()
    local deleteAccountBinder = self.deleteAccountBinder
    if login_data.user.status == EnumDefine.UserStatus.ApplyPass then
        deleteAccountBinder.btn.gameObject:SetActive(false)
        deleteAccountBinder.cancleDelete.gameObject:SetActive(true)
        deleteAccountBinder.tips.text = i18NStr.SET_DELETE_ACCOUNT_TIPS2
    else
        deleteAccountBinder.btn.gameObject:SetActive(true)
        deleteAccountBinder.cancleDelete.gameObject:SetActive(false)
        deleteAccountBinder.tips.text = i18NStr.SET_DELETE_ACCOUNT_TIPS
    end
    if login_data.user.status == EnumDefine.UserStatus.ApplyPass or login_data.user.status == EnumDefine.UserStatus.ApplyReject then
        deleteAccountBinder.tipsBtn.gameObject:SetActive(true)
    else
        deleteAccountBinder.tipsBtn.gameObject:SetActive(false)
    end
end

function M:OnBindEmail(data,req_data)
    self:RefreshBindInfo()
    local eventStr = UIHelper.CreateEventKey("bind_email");
    CommonHelper.GameFlowLog(eventStr);
end

function M:OnCancleAccount()
    self:RefreshAccount()
end

function M:OnApplyCancelAccount(data, req_data)
    self:RefreshAccount()
end

function M:OnCancleAccountApply(data, req_data)
    self:RefreshAccount()
    UIHelper.ShowView(UIViewDef.CommonPopupConfirm, i18NStr.ACCOUNT_DELETE_CANCLE_TITLE,i18NStr.ACCOUNT_DELETE_CANCLE_CONTENT)
end

function M:OnCMDCancelApply(data)
    self:RefreshAccount()
end

function M:OnClickRedeem()
    UIHelper.ShowView(UIViewDef.RedeemCode)
end

function M:OnClose()
end

function M:UpdateLanguage()
    self:ApplyChannelVisibility()
    local uiElemsBinder = self.uiElemsBinder

    local bindAccountBinder = self.bindAccountBinder
    bindAccountBinder.title.text = i18NStr.EMAIL_CONFIG
    bindAccountBinder.BtnTxt.text = i18NStr.BIND_NOW

    local redeemBinder = self.redeemBinder
    redeemBinder.title.text = i18NStr.SET_REDEEM_TITLE
    redeemBinder.tips.text = i18NStr.SET_REDEEM_TIPS
    redeemBinder.btnTxt.text = i18NStr.SET_REDEEM_BTN

    local deleteAccountBinder = self.deleteAccountBinder
    deleteAccountBinder.cancleBtnTxt.text = i18NStr.ACCOUNT_DELETE_CANCLE_BTN
end

--界面销毁
function M:OnDestroy()
end

return M
