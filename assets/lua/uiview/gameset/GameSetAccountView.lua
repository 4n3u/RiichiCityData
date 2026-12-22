local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local Vector2 = UnityEngine.Vector2

local function setNodeActive(node, active)
    if FunctionUtil.IsNil(node) then
        return
    end
    if node.SetActive ~= nil then
        node:SetActive(active)
    elseif not FunctionUtil.IsNil(node.gameObject) then
        node.gameObject:SetActive(active)
    end
end

function M:ctor()
    --self.IsDestoryOnClose = false
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type DiscordSDKModel
    self.discordSDKModel = GameModules.ModelMgr:GetModel(EModelType.DiscordSDKModel)
    ---@type LoginModel
    self.loginModel = GameModules.ModelMgr:GetModel(EModelType.Login)
    ---@type SDKModel
    self.sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
end

function M:OnShow(fromType)
    self.fromType = fromType
    self:RefreshBindInfo()
    self:RefreshAccount()
    self:RefreshDMMVisibility()
    self.isBindingDiscord = false
    CommonHelper.GameFlowLog("aciton_account_display")
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.exitAccountBtn, self.OnClickSwitchAccount)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.messageBindBtn, self.OnClickMailboxBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.messageStoveBindBtn, self.OnClickStoveboxBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.messageDiscordBindBtn, self.OnClickDiscordBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.cancelAccountBtn, self.OnClickDeleteAccount)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.cancelDeleteBtn, self.OnClickCancelDeleteBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.tipsBtn, self.OnClickTipsBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.checkBtn, self.OnClickCheckBtn)

    Event.AddSelfListener(self, NetEvt.bindEmail, self.OnBindEmail)
    Event.AddSelfListener(self, NetEvt.bindStove, self.OnBindStove)
    Event.AddSelfListener(self, NetEvt.applyCancelAccount, self.OnApplyCancelAccount)
    Event.AddSelfListener(self, NetEvt.cancelAccountApply, self.OnCancleAccountApply)
    Event.AddSelfListener(self, NetEvt.cmd_cancel_apply, self.OnCMDCancelApply)
    Event.AddSelfListener(self, NetEvt.bindDiscord, self.RefreshBindInfo)
    Event.AddSelfListener(self, NetEvt.cmd_discord_unbind, self.RefreshBindInfo)
    Event.AddSelfListener(self, NetEvt.userDiscordInfo, self.OnUserDiscordInfo)
    Event.AddSelfListener(self, NetEvt.NET_CMD_LOGIN_BACK, self.OnLoginCallBack)
    Event.AddSelfListener(self, NetEvt.onTipsClose, self.OnTipsClose)
end

--取消订阅事件
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.is_on_show = nil
end

function M:OnDestroy()

end

function M:OnLoginCallBack()
    if self.isBindingDiscord then
        self.sdkModel:userDiscordInfo()
    end
end

function M:OnUserDiscordInfo()
    if self.isBindingDiscord then
        local data = self.loginModel:GetUserData()
        log("OnUserDiscordInfo %s ", data.inviteUrl)
        if not FunctionUtil.IsLuaNil(data.discordId) and not FunctionUtil.IsLuaNil(data.inviteUrl) then
            CommonHelper.OpenURL(data.inviteUrl)
        end
    end
    self:RefreshBindInfo()
end

function M:RefreshBindInfo()
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local user_data = self.playerModel:GetUserData()
    local tip = ""
    if user_data.email ~= "" then
        local began = string.sub(user_data.email, 1, 3)
        local atIdx = string.find(user_data.email, "@")
        local endstr = string.sub(user_data.email, atIdx, #user_data.email)
        tip = string.format("<color=#38C1E9>%s</color>", began .. "***" .. endstr)
        tip = i18NStr.SETTINGS_ACCOUNT_EMAIL_TEXT2 .. tip
    else
        tip = i18NStr.SETTINGS_ACCOUNT_EMAIL_TEXT1
    end
    self.uiElemsBinder.messageText.text = tip
    self.uiElemsBinder.messageBindBtn.gameObject:SetActive(user_data.email == "")
    if AppInfo.Channel == ChannelName.stove then
        self.uiElemsBinder.titleStove:SetActive(true)
        self.uiElemsBinder.messageStoveBoxShow:SetActive(true)
        ---@type StovePCSDKModel
        local stovePCSDKModel = GameModules.ModelMgr:GetModel(EModelType.StovePCSDK)
        local loginData = self.sdkModel:GetLoginData()
        local stoveGuid = (loginData.stoveGuid == nil or loginData.stoveGuid == "") and stovePCSDKModel:GetStoveUserId() or loginData.stoveGuid

        if self.sdkModel:CheckLoginTypes(EnumDefine.UserTokenType.Stove) then
            self.uiElemsBinder.messageStoveText.text = string.format(i18NStr.STOVE_ACCOUNT_DISPLAY, stoveGuid)
            self.uiElemsBinder.messageStoveBindBtn.gameObject:SetActive(false)
        else
            self.uiElemsBinder.messageStoveText.text = i18NStr.STOVE_CONFIG_TIPS
            self.uiElemsBinder.messageStoveBindBtn.gameObject:SetActive(true)
        end
    else
        self.uiElemsBinder.titleStove:SetActive(false)
        self.uiElemsBinder.messageStoveBoxShow:SetActive(false)
    end
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data = activityModel:GetActivityData(EnumDefine.ActivityType.DiscordBind)
    if activity_data == nil then
        self.uiElemsBinder.discordTitle:SetActive(false)
        self.uiElemsBinder.messageDiscordShow:SetActive(false)
    end
    local state = self.loginModel:IsBindDiscord()
    self.uiElemsBinder.messageDiscordBindBtn:SetActive(state == false)
    if state then
        self.uiElemsBinder.messageDiscordText.text = i18NStr.disord_link_text1 .. " " .. self.loginModel:GetDiscordId()
    else
        self.uiElemsBinder.messageDiscordText.text = i18NStr.disord_link_text
    end
    self:RefreshDMMVisibility()
end

function M:RefreshAccount()
    self.uiElemsBinder.cancelAccountText.text = i18NStr.SETTINGS_ACCOUNT_DELETION
    local sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
    local login_data = sdkModel:GetLoginData()
    local uidStr = string.format("<color=#38C1E9>%s</color>", " UID: " .. login_data.user.id)
    self.uiElemsBinder.singleMgrText.text = i18NStr.SETTINGS_ACCOUNT_LOGOUT_TEXT .. uidStr
    if login_data.user.status == EnumDefine.UserStatus.ApplyPass then
        self.uiElemsBinder.cancelAccountBtn.gameObject:SetActive(false)
        self.uiElemsBinder.cancelDeleteBtn.gameObject:SetActive(true)
        self.uiElemsBinder.cancelAccountText.text = i18NStr.SET_DELETE_ACCOUNT_TIPS2
    else
        self.uiElemsBinder.cancelAccountBtn.gameObject:SetActive(true)
        self.uiElemsBinder.cancelDeleteBtn.gameObject:SetActive(false)
        self.uiElemsBinder.cancelAccountText.text = i18NStr.SETTINGS_ACCOUNT_DELETION_TEXT
    end
    if login_data.user.status == EnumDefine.UserStatus.ApplyPass or login_data.user.status == EnumDefine.UserStatus.ApplyReject then
        self.uiElemsBinder.tipsBtn.gameObject:SetActive(true)
    else
        self.uiElemsBinder.tipsBtn.gameObject:SetActive(false)
    end
    self:RefreshDMMVisibility()
end

function M:CacheDMMNodes()
    local messageBindBtn = self.uiElemsBinder.messageBindBtn
    local exitAccountBtn = self.uiElemsBinder.exitAccountBtn
    local checkBtn = self.uiElemsBinder.checkBtn

    self.dmmNodeCache = {
        bindEmailTitle = self.uiElemsBinder.DMMtitle,
        bindEmailBox = self.uiElemsBinder.messageBoxShow,
        bindEmailRow = self.uiElemsBinder.messageBoxShow,
        bindEmailButton = messageBindBtn.gameObject,
        exitButtonRoot =  exitAccountBtn.gameObject ,
        checkButton =  checkBtn.transform ,
        checkButtonPos =  Vector2.New(checkBtn.transform.anchoredPosition.x, checkBtn.transform.anchoredPosition.y) ,
        exitButtonPos =  Vector2.New(exitAccountBtn.transform.anchoredPosition.x, exitAccountBtn.transform.anchoredPosition.y) ,
    }

    return self.dmmNodeCache
end

function M:RefreshDMMVisibility()
    local isDMM = AppInfo.Channel == ChannelName.dmm
    if not isDMM then
        return;
    end
    local cache = self:CacheDMMNodes()

    setNodeActive(cache.bindEmailTitle, not isDMM)
    setNodeActive(cache.bindEmailBox, not isDMM)
    setNodeActive(cache.bindEmailRow, not isDMM)
    setNodeActive(cache.bindEmailButton, not isDMM)
    setNodeActive(cache.exitButtonRoot, not isDMM)

    if not FunctionUtil.IsNil(cache.checkButton) and cache.checkButtonPos ~= nil then
        local targetPos = cache.checkButtonPos
        if isDMM and cache.exitButtonPos ~= nil then
            targetPos = cache.exitButtonPos
        end
        cache.checkButton.anchoredPosition = Vector2.New(targetPos.x, targetPos.y)
    end
end

function M:OnClickDeleteAccount()
    UIHelper.ShowView(UIViewDef.AccountDelete)
    local eventStr = UIHelper.CreateEventKey("delete_account")
    CommonHelper.GameFlowLog(eventStr)
    CommonHelper.GameFlowLog("setting_account_delete", self.fromType)
end

function M:OnClickCheckBtn()
    UIHelper.ShowView(UIViewDef.PersonalAccountInfo)
end

function M:OnClickCancelDeleteBtn()
    GameModules.ModelMgr:GetModel(EModelType.SDK):cancelAccountApply()
end

function M:OnClickSwitchAccount()
    CommonHelper.GameFlowLog("setting_account_logout", self.fromType)
    UIHelper.ShowView(UIViewDef.CommonConfirm, i18NStr.SET_CHANGE_ACCOUNT_TIPS, function()
        Event.Brocast(InternalEvt.on_skill_mahjong_exit_login)
        SoundManager.StopAudioByType(SoundType.Voice)
        ServerConnecter.StopConnect()
        GameModules.ModelMgr:GetModel(EModelType.Login):SetLastLoginType(EnumDefine.UserTokenType.Unknown)
        GameModules.ProceMgr:ChangeProce(EProceStateType.Login)
    end, nil, nil, i18NStr.COMMON_NAME_QUEREN, i18NStr.COMMON_NAME_QUXIAO)

--[[    CommonHelper.ShowMessageBoxBtn2(i18NStr.SET_CHANGE_ACCOUNT_TIPS, nil, function()
        ServerConnecter.StopConnect()
        GameModules.ModelMgr:GetModel(EModelType.Login):SetLastLoginType(EnumDefine.UserTokenType.Unknown)
        GameModules.ProceMgr:ChangeProce(EProceStateType.Login)
    end)]]
    local pre_proce_type = GameModules.ProceMgr:GetCurrProceType()
    if pre_proce_type == EProceStateType.Hall then
        CommonHelper.GameFlowLog("mainpage_logout")
    end
end

function M:OnBindEmail(data, req_data)
    self:RefreshBindInfo()
    local eventStr = UIHelper.CreateEventKey("bind_email")
    CommonHelper.GameFlowLog(eventStr)
end

function M:OnBindStove()
    CommonHelper.ShowTips(i18NStr.STOVE_CONFIG_CONFIRM_TIPS)
    self:RefreshBindInfo()
end

function M:OnCancleAccount()
    self:RefreshAccount()
end

function M:OnApplyCancelAccount(data, req_data)
    self:RefreshAccount()
end

function M:OnCancleAccountApply(data, req_data)
    self:RefreshAccount()
    UIHelper.ShowView(UIViewDef.CommonPopupConfirm, i18NStr.ACCOUNT_DELETE_CANCLE_TITLE, i18NStr.ACCOUNT_DELETE_CANCLE_CONTENT)
end

function M:OnCMDCancelApply(data)
    self:RefreshAccount()
end

function M:OnClickRedeem()
    UIHelper.ShowView(UIViewDef.RedeemCode)
end

function M:OnClose()
    self.isBindingDiscord = false;
end

function M:OnClickStoveboxBtn()
    ---@type StovePCSDKModel
    local stovePCSDKModel = GameModules.ModelMgr:GetModel(EModelType.StovePCSDK)
    local content = string.format(i18NStr.STOVE_CONFIG_CONFIRM, stovePCSDKModel:GetStoveUserId())
    CommonHelper.ShowMessageBoxBtn2(content, nil, function()
        local sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
        sdkModel:bindStove()
    end)
end

function M:OnClickDiscordBtn()
    self.discordSDKModel:bindDiscord()
    self.isBindingDiscord = true
    CommonHelper.GameFlowLog("discord_account_bind")
end

function M:OnClickMailboxBtn()
    UIHelper.ShowView(UIViewDef.EmailBind)
    CommonHelper.GameFlowLog("aciton_account_link_email")
end

function M:OnTipsClose(go)
    self.uiElemsBinder.scrollView.vertical = true
end

function M:OnClickTipsBtn()
    self.uiElemsBinder.scrollView.vertical = false
    local sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
    local login_data = sdkModel:GetLoginData()
    local contact_email = login_data.cancelContactEmail
    if login_data.user.status == EnumDefine.UserStatus.ApplyPass then
        local content = DateUtil.TransDefaultTime(i18NStr.ACCOUNT_DELETE_STAT1, login_data.cancelEndAt)
        UIHelper.ShowView(UIViewDef.CommonPopupSmall, i18NStr.ACCOUNT_DELETE_STEP4_TITLE, content, i18NStr.COMMON_NAME_QUXIAO, nil, i18NStr.ACCOUNT_DELETE_CANCLE_BTN, nil, nil, function()
            GameModules.ModelMgr:GetModel(EModelType.SDK):cancelAccountApply()
        end, function() self:OnTipsClose() end)
    elseif login_data.user.status == EnumDefine.UserStatus.ApplyReject then
        local content = string.format(i18NStr.ACCOUNT_DELETE_STAT2, contact_email)
        UIHelper.ShowView(UIViewDef.CommonPopupConfirm, i18NStr.ACCOUNT_DELETE_STEP4_TITLE, content, nil, i18NStr.COMMON_NAME_OK, function() self:OnTipsClose() end)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder, self.uiResLoaderCmptCache)

    uiElemsBinder.lan_text[1].text = i18NStr.SETTINGS_ACCOUNT_LOGOUT
    uiElemsBinder.lan_text[2].text = i18NStr.SETTINGS_ACCOUNT_LOGOUT_BTN
    uiElemsBinder.lan_text[3].text = i18NStr.SETTINGS_ACCOUNT_EMAIL
    uiElemsBinder.lan_text[4].text = i18NStr.SETTINGS_ACCOUNT_EMAIL_BTN
    uiElemsBinder.lan_text[5].text = i18NStr.SETTINGS_ACCOUNT_DELETION
    uiElemsBinder.lan_text[6].text = i18NStr.SETTINGS_ACCOUNT_DELETION_BTN
    uiElemsBinder.lan_text[7].text = i18NStr.ACCOUNT_DELETE_CANCLE_BTN
    uiElemsBinder.lan_text[8].text = i18NStr.SET_ACCOUNT_INFO_VIEW
    uiElemsBinder.lan_text[9].text = i18NStr.STOVE_CONFIG
    uiElemsBinder.lan_text[10].text = i18NStr.STOVE_CONFIG_BUTTON
    uiElemsBinder.lan_text[11].text = i18NStr.disord_link
    uiElemsBinder.lan_text[12].text = i18NStr.disord_link_btn
end

return M
