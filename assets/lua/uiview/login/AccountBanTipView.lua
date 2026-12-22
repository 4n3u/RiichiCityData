--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/7/18 17:44:24
    Comment: 账号被ban提示框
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
local contact_mail = "riichicitysupport@mahjong-jp.com"

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow(ban_timestamp, ban_timestamp_start)
    local uiElemsBinder = self.uiElemsBinder
    --self.timerTable = TimerTable.new()
    uiElemsBinder.title_txt.text = i18NStr.ACCOUNT_BAN_TITLE
    if ban_timestamp == -1 then
        --永久封禁
        uiElemsBinder.contentTxt.text = DateUtil.TransDefaultTime(i18NStr.ACCOUNT_BAN_FOREVER_TIPS,ban_timestamp_start)
    else
        if ban_timestamp_start == nil then
            ban_timestamp_start = 0
        end
        --uiElemsBinder.contentTxt.text = string.format(i18NStr.ACCOUNT_BAN_TEXT, DateUtil.Date("%Y.%m.%d", ban_timestamp_start), DateUtil.Date("%Y.%m.%d", ban_timestamp))
        uiElemsBinder.contentTxt.text = DateUtil.TransDefaultTime(i18NStr.ACCOUNT_BAN_TEXT,ban_timestamp_start,ban_timestamp)
    end
    
    uiElemsBinder.contentTxt2.text = i18NStr.ACCOUNT_BAN_TO_DELETE_ACCOUNT
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.confirmBtn, self.OnClickConfirmBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.copyBtn, self.OnClickCopyBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.contentTxt2.gameObject, self.OnClickContentTxt2)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)

    Event.AddSelfListener(self, NetEvt.cancelAccountApply, self.OnCancleAccountApply)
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

function M:OnClickConfirmBtn()
    if self.ok_cb ~= nil then
        self.ok_cb()
    end
    self:Close()
end

function M:OnClickCopyBtn()
    csharp.NativeBridge.CopyTextToClipboard(contact_mail)
    CommonHelper.ShowTips(i18NStr.CONTACT_COPY_TIPS)
end

function M:OnClickContentTxt2()
    SoundManager.Play(EnumDefine.SoundName.BtnClick, SoundType.UI)
    local sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
    local login_data = sdkModel:GetLoginData()
    local deleteAccountBinder = self.deleteAccountBinder

    local contact_email = login_data.cancelContactEmail
    if login_data.user.status == EnumDefine.UserStatus.ApplyPass then
        local content = DateUtil.TransDefaultTime(i18NStr.ACCOUNT_DELETE_STAT1,login_data.cancelEndAt)
        --UIHelper.ShowView(UIViewDef.CommonPopupSmall, i18NStr.ACCOUNT_DELETE_STEP4_TITLE, content, nil, i18NStr.COMMON_NAME_OK)
        UIHelper.ShowView(UIViewDef.CommonPopupSmall, i18NStr.ACCOUNT_DELETE_STEP4_TITLE, content, i18NStr.COMMON_NAME_QUXIAO, nil, i18NStr.ACCOUNT_DELETE_CANCLE_BTN, nil, nil, function()
            GameModules.ModelMgr:GetModel(EModelType.SDK):cancelAccountApply()
        end)
    -- elseif login_data.user.status == EnumDefine.UserStatus.ApplyReject then
    --     local content = string.format(i18NStr.ACCOUNT_DELETE_STAT2, contact_email)
    --     UIHelper.ShowView(UIViewDef.CommonPopupSmall, i18NStr.ACCOUNT_DELETE_STEP4_TITLE, content, nil, i18NStr.COMMON_NAME_OK)
    else
        UIHelper.ShowView(UIViewDef.AccountDelete)
        local eventStr = UIHelper.CreateEventKey("delete_account")
        CommonHelper.GameFlowLog(eventStr)
    end
end

function M:OnCancleAccountApply(data, req_data)
    UIHelper.ShowView(UIViewDef.CommonPopupConfirm, i18NStr.ACCOUNT_DELETE_CANCLE_TITLE,i18NStr.ACCOUNT_DELETE_CANCLE_CONTENT)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    
    uiElemsBinder.confirm_txt.text = i18NStr.COMMON_NAME_YES
    
    uiElemsBinder.url_txt.text = contact_mail
end

return M
