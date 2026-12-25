--[[
    Copyright(c) LanwuGame
    Creator     : zhuoyin
    Date        : 2020/12/31 14:28:00
    Comment: sdk 注册登录相关数据
]]
---@class SDKModel
local M = class()

--此模块使用到的事件定义
InternalEvt.SDK_GET_SESSION = "SDK_GET_SESSION"
InternalEvt.ON_TOKEN_LOGIN_EXPIRE = "ON_TOKEN_LOGIN_EXPIRE"
InternalEvt.ON_EMAIL_LOGIN_RESULT = "ON_EMAIL_LOGIN_RESULT"
InternalEvt.ON_TOKEN_LOGIN_RESULT = "ON_TOKEN_LOGIN_RESULT"
InternalEvt.ON_TOKEN_LOGIN_FAIL = "ON_TOKEN_LOGIN_FAIL"
InternalEvt.ON_TOKEN_UM_RECEIVE = "ON_TOKEN_UM_RECEIVE"

NetEvt.sendEmailCode = "sendEmailCode"
NetEvt.emailVerify = "emailVerify"
NetEvt.emailRegister = "emailRegister"
NetEvt.resetEmailPasswd = "resetEmailPasswd"
NetEvt.emailLogin = "emailLogin"
NetEvt.getLastLogin = "getLastLogin"

NetEvt.cancelAccount = "cancelAccount"
NetEvt.applyCancelAccount = "applyCancelAccount"
NetEvt.cancelAccountApply = "cancelAccountApply"

NetEvt.checkLoginQueue = "checkLoginQueue"
NetEvt.quitLoginQueue = "quitLoginQueue"

NetEvt.retrieveAccount = "retrieveAccount"
NetEvt.checkEmail = "checkEmail"

NetEvt.bindStove = "bindStove"
NetEvt.bindDiscord = "bindDiscord"
NetEvt.userDiscordInfo = "userDiscordInfo"
local _instance
local AppInfo = AppInfo
local RSP = {}

local CryptoPrefs = csharp.CryptoPrefs
local login_email_record_key = "login_email_record_key"
local agreement_popup_key = "agreement_popup_key_2022_10_31"

--[[
    record记录的格式
    last:是否是上次登录
    {name:xxx,password:xxx,last:0}
]]

local AutoLoginType = 
{
    Manual = 0,
    Auto = 1
}



local function GetEncryptDeviceID(str)
    local len = string.len(str)
    if (len % 2) ~= 0 then
        len = len + 1
    end
    local new_str = ""
    for i = 1, len, 2 do
        new_str = new_str .. string.sub(str, i, i)
    end
    local md5str = csharp.Util.md5(new_str)
    return str .. string.sub(md5str, 1, 6)
end

--初始化
function M:Init()
    _instance = self
    Event.AddSelfListener(self, InternalEvt.OnApplicationQuit, self.OnApplicationQuit)
    Event.AddSelfListener(self, InternalEvt.CMD_APPLICATION_PAUSE, self.OnApplicationPause)
    Event.AddListener(InternalEvt.CHANGE_LANGUAGE, self.OnChangeLanguage)
    self.stoveToken = nil;
    self.headers = {}
    self.specialHeaders = {}
    self.Cookie = {}
    local Cookie = self.Cookie
    Cookie.platform = Channel.current.osName --"iOS" --"Android"
    Cookie.version = AppInfo.GetFullVersion()
    Cookie.lang = LocalizationUtil.GetLanguageCode()
    Cookie.deviceid = NativeHelper.GetDeviceId()
    Cookie.channel = AppInfo.Channel
    Cookie.datatype = "0"
    self.is_first_startup = LocalizationUtil.IsFirstStartUp()
    self:UpdateHeaderCookie()
    self:LoadEmailRecord()
    ---@type PayModel

    csharp.LoginSdkManager.OnCredentialsRevokedCallback = function(result)

    end
    if AppInfo.Channel == ChannelName.steam then--初始化steam
        local isInit = SteamManager.Instance;
    elseif AppInfo.Channel == ChannelName.stove then--初始化stove
        print("StovePCSDKManager Init");
        ---@type StovePCSDKModel
        local StovePCSDK = GameModules.ModelMgr:GetModel(EModelType.StovePCSDK);
        StovePCSDK:InitSDK();
    elseif AppInfo.Channel == ChannelName.dmm then
        print("DMMPCSDKManager Init");
        ---@type DMMGamesSDKModel
        local DMMGamesSDK = GameModules.ModelMgr:GetModel(EModelType.DMMGamesSDK);
        DMMGamesSDK:InitSDK();
    elseif AppInfo.Channel == ChannelName.onestore then
        GameModules.ModelMgr:GetModel(EModelType.OneStoreSDK):InitSDK()
    elseif AppInfo.Channel == ChannelName.qooapp then
        QooappOpenSDK.Initialize(function()            
            QooappOpenSDK.Login()
        end)
    elseif AppInfo.Channel == ChannelName.epic then
        ---@type EpicSDKModel
        local epicSDK = GameModules.ModelMgr:GetModel(EModelType.EpicSDKModel)
        epicSDK:Login()
    end
    ---@type DiscordSDKModel
    self.discordSDK = GameModules.ModelMgr:GetModel(EModelType.DiscordSDKModel)
    self.discordSDK:InitSDK()
    CommonHelper.GameFlowLog("login_pull_sdk");

    --region 请求登录时的一些信息
    --账号注销申请时间
    self.accountTimeStart = 0
    --账号注销时间
    self.accountTimeEnd = 0
    self.userID = 0
    self.nickname = ""
    self.isSaveCacheInfo = false;
    --endregion
end

function M:SupportDiscordSDK()
    return DiscordSDKManager ~= nil;
end

function M:SetSaveCacheInfo(state)
    print("SetSaveCacheInfo ",state);
    self.isSaveCacheInfo = state;
end

function M:OnApplicationPause(isPause)
    if self.discordSDK then
        self.discordSDK:OnApplicationPause(isPause);
    end
end

function M:OnApplicationQuit()
    print("OnApplicationQuitstove ",self.isSaveCacheInfo);
    if AppInfo.Channel == ChannelName.stove then--初始化stove
        if self.isSaveCacheInfo == false and self:CheckLoginTypes(EnumDefine.UserTokenType.Stove) == false then
            self:ClearLoginInfo();
        end
        local StovePCSDK = GameModules.ModelMgr:GetModel(EModelType.StovePCSDK);
        StovePCSDK:UnInit();
    end
    if self.discordSDK then
        self.discordSDK:Disconnect();
    end
end

function M:OnChangeLanguage()
    if ChannelName.qooapp == AppInfo.Channel then
        QooappOpenSDK.SetLan(LocalizationUtil.GetLanguageCode2())
    end
end

function M:GetStoveToken()
    return self.stoveToken
end

--清理
function M:Release()
    if AppInfo.Channel == ChannelName.stove then--初始化stove
        print("StovePCSDKManager Release");
        ---@type StovePCSDKModel
        local StovePCSDK = GameModules.ModelMgr:GetModel(EModelType.StovePCSDK);
        StovePCSDK:UnInit();
    end
    Event.RemoveSelfListener(self);
    if self.cancel_account_timer ~= nil then
        self.cancel_account_timer:Stop()
        self.cancel_account_timer = nil
    end
    _instance = nil
end

function M:OnUpdateLanguage()
    if self.Cookie ~= nil then
        self.Cookie.lang = LocalizationUtil.GetLanguageCode()
        self:UpdateHeaderCookie()
    end
end

--[[
    登出的时候清理下
]]
function M:OnLogout()
    self.headers = {}
    self.specialHeaders = {}
    self.Cookie = {}
    local Cookie = self.Cookie
    Cookie.platform = Channel.current.osName --"iOS" --"Android"
    Cookie.version = AppInfo.GetFullVersion()
    Cookie.lang = LocalizationUtil.GetLanguageCode()
    Cookie.deviceid = NativeHelper.GetDeviceId()
    Cookie.channel = AppInfo.Channel
    Cookie.datatype = "0"
end

function M:ClearLoginInfo()
    local loginModel = GameModules.ModelMgr:GetModel(EModelType.Login)
    for i, v in pairs(EnumDefine.UserTokenType) do
        if v ~= EnumDefine.UserTokenType.Unknown and v ~= EnumDefine.UserTokenType.Email then
            loginModel:ClearCacheLoginToken(v);
        end
    end
    CryptoPrefs.SetString(login_email_record_key, "")
    CryptoPrefs.SetInt("last_login_type_key", 0)
end

function M:LoadEmailRecord()
    --获取存储的登录记录
    local function parseJson()
        local login_record_str = CryptoPrefs.GetString(login_email_record_key, "")
        log("login_record_str %s", login_record_str)
        if login_record_str == nil or login_record_str == "" then
            self.login_record = {}
        else
            self.login_record = Json.decode(login_record_str)
        end
    end

    if not xpcall(parseJson, logError) then
        logError("login parse error")
        self.login_record = {}
        CommonHelper.ShowTips("get login record failed!")
    end
end

function M:SaveEmailRecord(email, password)
    local email_data = {email = email, password = password}
    self.login_record[1] = email_data

    CryptoPrefs.SetString(login_email_record_key, Json.encode(self.login_record))
end

function M:GetEmailRecord()
    return self.login_record
end

function M:IsFirstStartUp()
    return self.is_first_startup
end

function M:IsAgreementPopup()
    return CryptoPrefs.GetInt(agreement_popup_key, 0) == 0
end

function M:SaveAgreementPopup()
    CryptoPrefs.SetInt(agreement_popup_key, 1)
end

--local aes_key = "sf4gj5/d7k8OrLgMvkyhye=="
local aes_key = "sf4gj5/d7k8OrLgM"
local function GetEncryptStr(str)
    -- body
    --local encrypt_str = csharp.UEncrypt.AESEncryptByStr(str, aes_key)
    --local decrypt_str = csharp.UEncrypt.AESDecryptByStr(encrypt_str, aes_key)
    --logWarn("%s:  %s", encrypt_str, decrypt_str)
    --return encrypt_str
    return csharp.Util.md5(str)
end

function M:GetRecords()
    return self.login_record
end

function M:GetReqHeader(type)
    if type == 1 then
        return self.specialHeaders
    else
        return self.headers
    end
end

function M:UpdateHeaderCookie()
    self.Cookie.sid = self.session
    self.Cookie.datatype = "0";
    self.headers["Cookies"] = Json.encode(self.Cookie)
    self.Cookie.datatype = "1";
    self.specialHeaders["Cookies"] = Json.encode(self.Cookie);
end

function M:GetLoginData()
    return self.login_data
end

function M:IsCompleteGuide()
    return self.login_data.newGuidanceStage == 0
end

function M:GetGuideCache()
    local select = self.login_data.newGuidanceUserType or 0
    local stage = self.login_data.newGuidanceStage or 1
    local subSelect = self.login_data.newGuidanceStoryType or 1
    return {select = select,stage = stage,subSelect = subSelect }
end

function M:SetNewRoleState( ... )
    self.login_data.isCompleteNewRole = true
end

--是否完成新角色界面引导
function M:IsCompleteNewRole( ... )
    if self.login_data.isCompleteNew then
        return self.login_data.isCompleteNewRole
    end
    return true
end

--是否完成了送礼物
function M:IsCompleteSendGift()
    return self.login_data.isCompleteGive
end

function M:GetCountryCode()
    if self.login_data == nil then
        return EnumDefine.CountryCode.OTHER
    end
    local country = self.login_data.country
    if country == nil or country == "" then
        return EnumDefine.CountryCode.OTHER
    end
    local code = EnumDefine.CountryCode[string.upper(country)]
    if code == nil then
        code = EnumDefine.CountryCode.OTHER
    end
    return code
end

function M:GetCountry()
    if self.login_data == nil then
        return
    end
    return self.login_data.country
end

function M:GetIsTaiwanStageSelect()
    return self.login_data.taiwanStageSelect
end

function M:SetTaiwanStageSelect(flag)
    self.login_data.taiwanStageSelect = flag
end

function M:SetGameFaverTag(tag)
    self.login_data.gameFavorTag = tag
end

function M:GetGameFaverTag()
    return self.login_data.gameFavorTag
end

function M:GetIPCountry()
    if self.login_data == nil then
        return
    end
    return self.login_data.ipCountry
end

function M:GetIPCountryCode()
    if self.login_data == nil then
        return EnumDefine.CountryCode.OTHER
    end
    local country = self.login_data.ipCountry
    if country == nil or country == "" then
        return EnumDefine.CountryCode.OTHER
    end
    local code = EnumDefine.CountryCode[string.upper(country)]
    if code == nil then
        code = EnumDefine.CountryCode.OTHER
    end
    return code
end

local ONE_DAY = 24 * 3600
--[[
    是否首日注册用户
]]
function M:IsFirstDayRegist()
    local data = self.login_data
    if data.regist_elapse_time > ONE_DAY then
        return false
    end

    local elapse_time = Time.realtimeSinceStartup - data.recv_time
    elapse_time = elapse_time + data.regist_elapse_time
    if elapse_time > ONE_DAY then
        return false
    end

    return true
end

function M:GetCurrentServerTime()
    local data = self.login_data
    if data.serverTime ~= nil then
        local elapse_time = Time.realtimeSinceStartup - data.recv_time
        return data.serverTime + elapse_time
    end
    return os.time()
end

function M:OnAccountDeleteUpdate(result)
    if result and result.user.status == EnumDefine.UserStatus.ApplyPass then
        self.accountTimeStart = result.cancelCreateAt
        self.accountTimeEnd = result.cancelEndAt
        self.userID = result.user.id
        self.nickname = result.user.nickname
    else
        self.accountTimeStart = 0
        self.accountTimeEnd = 0
    end
end

function M:bindStove()
    ---@type StovePCSDKModel
    local StovePCSDK = GameModules.ModelMgr:GetModel(EModelType.StovePCSDK);
    local data = { tokenID = StovePCSDK:GetToken()};
    HttpUtil.MjGamePost("users/bindStove", data, RSP.bindStove, data)
end

function M:bindDiscord(token)
    local data = { accessToken = token};
    HttpUtil.MjGamePost("users/bindDiscord", data, RSP.bindDiscord, data)
end

function M:userDiscordInfo()
    HttpUtil.MjGamePost("users/userDiscordInfo", data, RSP.userDiscordInfo, data)
end

--region 邮箱注册登录
function M:sendEmailCode(email, codeType)
    local data = {email = email, codeType = codeType, lang = LocalizationUtil.GetLanguageCode()}
    HttpUtil.MjGamePost("users/sendEmailCode", data, RSP.sendEmailCode, data, true)
end

function M:emailVerify (email, code, codeType)
    local data = {email = email, code = code, codeType = codeType}
    HttpUtil.MjGamePost("users/emailVerify ", data, RSP.emailVerify, data)
end

function M:emailRegister (email, code, passwd)
    local data = {email = GetEncryptDeviceID(email), code = code, passwd = GetEncryptStr(passwd)}
    data.adjustId = AdjustAdapter.GetAdid()
    HttpUtil.MjGamePost("users/emailRegister ", data, RSP.emailRegister , {email = email, src_passwd = passwd})
end

function M:resetEmailPasswd (email, code, passwd)
    local data = {email = email, code = code, passwd = GetEncryptStr(passwd)}
    HttpUtil.MjGamePost("users/resetEmailPasswd ", data, RSP.resetEmailPasswd, {email = email, src_passwd = passwd})
end

function M:emailLogin (email, passwd)
    CommonHelper.ActiveWaiting(true)
    local data = {email = GetEncryptDeviceID(email), passwd = GetEncryptStr(passwd)}
    if Channel.current.ostype ~= const.os_type.ios then
        local guid;
        local orinGuid;
        if Channel.current.ostype == const.os_type.android then
            orinGuid = self:GetAdId();
        else
            orinGuid = CommonHelper.GetUniqueDeviceId();
        end
        guid = GetEncryptDeviceID(orinGuid);
        data.guid = guid
        if Channel.current.ostype == const.os_type.android or Channel.current.ostype == const.os_type.linux or Channel.current.ostype == const.os_type.mac then
            data.guidV1 = GetEncryptDeviceID(NativeHelper.GetDeviceId().."_"..orinGuid);
        end
    end
    data.adjustId = AdjustAdapter.GetAdid()
    HttpUtil.MjGamePost("users/emailLogin ", data, RSP.emailLogin , {email = email, src_passwd = passwd}, true)
end

function M:getLastLogin()
    local data = {adid=AdjustAdapter.GetAdid()}
    HttpUtil.MjGamePost("users/getLastLogin ", data, RSP.getLastLogin , data);
end

function RSP.bindStove(data, req_data)
    if data.code == 0 then
        _instance:UpdateLoginTypes(EnumDefine.UserTokenType.Stove);
    end
    Event.Brocast(NetEvt.bindStove, data, req_data)
end

function RSP.bindDiscord(data, req_data)
    ---@type LoginModel
    local loginModel = GameModules.ModelMgr:GetModel(EModelType.Login)
    loginModel:BindDiscordID(data.data.discordId);
    Event.Brocast(NetEvt.bindDiscord, data, req_data)
    if not FunctionUtil.IsLuaNil(data.data.awards) and #data.data.awards > 0 then
        CommonHelper.ShowReward(data.data.awards);
    end
    if not FunctionUtil.IsLuaNil(data.data.discordId) and not FunctionUtil.IsLuaNil(data.data.inviteUrl) then
        CommonHelper.OpenURL(data.data.inviteUrl);
    end
end

function RSP.userDiscordInfo(data,req_data)
    ---@type LoginModel
    local loginModel = GameModules.ModelMgr:GetModel(EModelType.Login)
    loginModel:BindDiscordID(data.data.discordId,data.data.inviteUrl);
    Event.Brocast(NetEvt.userDiscordInfo, data, req_data)
end

function RSP.sendEmailCode(data, req_data)
    --GameModules.CheckHttpCode(data, true)
    Event.Brocast(NetEvt.sendEmailCode, data, req_data)
end

function RSP.emailVerify(data, req_data)
    Event.Brocast(NetEvt.emailVerify, data, req_data)
end

function RSP.emailRegister(data, req_data)
    Event.Brocast(NetEvt.emailRegister, data, req_data)
end

function RSP.resetEmailPasswd(data, req_data)
    Event.Brocast(NetEvt.resetEmailPasswd, data, req_data)
end

function RSP.getLastLogin(data)
    Event.Brocast(NetEvt.getLastLogin,data.data)
end

function RSP.emailLogin(data, req_data)
    ---@type SDKModel
    local sdkModel = GameModules.ModelMgr:GetModel(EModelType.SDK)
    sdkModel:OnAccountDeleteUpdate(data.data)
    local self = _instance
    CommonHelper.ActiveWaiting(false)
    if GameModules.CheckHttpCode(data, true) then
        local is_account_ban = false
        local banUntil = data.data.banUntil
        if banUntil ~= nil then
            if banUntil == -1 or (banUntil > 0 and data.data.banUntil > data.data.serverTime) then
                is_account_ban = true
            end
        end
        if is_account_ban then
            if banUntil ~= -1 and (data.data.violationAction == EnumDefine.ViolationAction.Cheat or data.data.violationAction == EnumDefine.ViolationAction.PartnerCheat) then
                UIHelper.ShowView(UIViewDef.CreditSystemHangUpBig, nil, banUntil)
            else
                UIHelper.ShowView(UIViewDef.AccountBanTip, data.data.banUntil, data.data.banStartAt)
            end
            self:SetLoginDataInBan(data.data)
            Event.Brocast(InternalEvt.ON_EMAIL_LOGIN_RESULT, false)
        else
            self:OnLoginSuccess(data.data)
            --记录下上次登录的邮箱
            self:SaveEmailRecord(req_data.email, req_data.src_passwd)
            Event.Brocast(InternalEvt.ON_EMAIL_LOGIN_RESULT, true)
        end
    else
        if data.code == ErrorCode.ErrorAccountBan then
            self:SetLoginDataInBan(data.data)
            UIHelper.ShowView(UIViewDef.AccountBanTip, data.data.banUntil, data.data.banStartAt)
        elseif data.code == ErrorCode.ErrUserLimitKoreaLogin then--韩国地区限制登录
            UIHelper.ShowView(UIViewDef.Prompt,i18NStr.LOGIN_STOVE_LIMIT,nil,function()
                csharp.Application.OpenURL("https://www.onstove.com/ko/download")
            end,nil,i18NStr.LOGIN_STOVE_DOWNLOAD,false);
        elseif data.code == ErrorCode.ErrUserLimitIpLogin then--IP地区限制登录
            UIHelper.ShowView(UIViewDef.Contact,false,i18NStr.LOG_ERROR_IP_OVERLIMIT_TITLE,i18NStr.LOG_ERROR_IP_OVERLIMIT_TEXT,2);
        end
        Event.Brocast(InternalEvt.ON_EMAIL_LOGIN_RESULT, false)
    end
end

--endregion

--[[
    取消排队
]]
function M:CancelQueue(id,token)
    local data = {userID=id,waitToken=token}
    HttpUtil.MjGamePost("users/quitLoginQueue", data, RSP.quitLoginQueue, data)
end

--[[
    查询排队信息
]]
function M:CheckQueue(id,token)
    local data = {userID=id,waitToken=token}
    HttpUtil.MjGamePost("users/checkLoginQueue", data, RSP.checkLoginQueue, data)
end

function M:retrieveAccount(content,type)
    HttpUtil.MjGamePost("users/retrieveAccount", {content = content}, RSP.retrieveAccount, {content = content,type=type}, true)
end

function M:checkEmail(content,email)
    HttpUtil.MjGamePost("users/checkEmail", {content = content,mail = email}, RSP.checkEmail, {content = content,mail = email})
end

--[[
    登录后请求信息,是否是新号
]]
function M:loginPreInfo()
    HttpUtil.MjGamePost("users/loginPreInfo", nil, RSP.loginPreInfo, nil, true)
end

--[[
    注销账号
]]
function M:cancelAccount()
    HttpUtil.MjGamePost("users/cancelAccount", nil, RSP.cancelAccount, nil, true)
end

function RSP.loginPreInfo(data, req_data)
    if GameModules.CheckHttpCode(data, true) then

    end
end

function RSP.cancelAccount(data, req_data)
    if GameModules.CheckHttpCode(data, true) then
        ServerConnecter.StopConnect()
        GameModules.ModelMgr:GetModel(EModelType.Login):SetLastLoginType(EnumDefine.UserTokenType.Unknown)
        GameModules.ProceMgr:ChangeProce(EProceStateType.Login)
        Event.Brocast(NetEvt.cancelAccount)
    end
end

function RSP.quitLoginQueue( data, req_data )
    Event.Brocast(NetEvt.quitLoginQueue)
end

function RSP.checkLoginQueue( data, req_data )
    Event.Brocast(NetEvt.checkLoginQueue,data.data)
end

function RSP.retrieveAccount( data, req_data )
    Event.Brocast(NetEvt.retrieveAccount,data,req_data)
end

function RSP.checkEmail( data, req_data )
    Event.Brocast(NetEvt.checkEmail,data.data,req_data)
end
--[[01
    新的注销账号
]]
function M:applyCancelAccount(isRecharge, bindEmail, contactEmail, reason)
    local data = {isRecharge = isRecharge, bindEmail = bindEmail, contactEmail = contactEmail, reason = reason, lang = LocalizationUtil.GetLanguageCode()}
    HttpUtil.MjGamePost("users/applyCancelAccount", data, RSP.applyCancelAccount, data, true)
end

function RSP.applyCancelAccount(data, req_data)
    if GameModules.CheckHttpCode(data, true) then
        if _instance ~= nil then
            local login_data = _instance.login_data
            login_data.user.status = data.data.status
            login_data.cancelEndAt = data.data.cancelEndAt
            login_data.recv_cancel_time = Time.realtimeSinceStartup
            login_data.cancelContactEmail = data.data.cancelContactEmail
        end
       
        Event.Brocast(NetEvt.applyCancelAccount, data.data, req_data)
    end
end

function M:cancelAccountApply()
    HttpUtil.MjGamePost("users/cancelAccountApply", nil, RSP.cancelAccountApply, nil, true)
end

function RSP.cancelAccountApply(data, req_data)
    if GameModules.CheckHttpCode(data, true) then
        if _instance ~= nil then
            local login_data = _instance.login_data
            login_data.user.status = data.status
            if data.status == EnumDefine.UserStatus.ApplyPass then
                login_data.cancelEndAt = data.cancelEndAt
                login_data.recv_cancel_time = Time.realtimeSinceStartup
                -- if self.cancel_account_timer ~= nil then
                --     self.cancel_account_timer:Stop()
                --     self.cancel_account_timer = nil
                -- end
                -- if data.cancelEndAt ~= nil and data.cancelEndAt > 0 then
                --     data.recv_cancel_time = Time.realtimeSinceStartup
                --     local cancel_time = data.cancelEndAt - data.serverTime
                --     if cancel_time > 0 then
                --         self.cancel_account_timer = Timer.New(function()
                --             local loginModel = GameModules.ModelMgr:GetModel(EModelType.Login)
                --             if loginModel:IsLogin() then
                --                 loginModel:LogoutGame()
                --             end
                --         end, cancel_time, 1, true)
                --         self.cancel_account_timer:Start()
                --     end
                -- end
            end
        end
        Event.Brocast(NetEvt.cancelAccountApply, data, req_data)
    end
end

function M:OnCmdCancelApply()
    if self.login_data ~= nil then
        self.login_data.user.status = EnumDefine.UserStatus.Normarl
    end
end

--[[
    账号被ban后也要存一下login_data 方便后续注销
]]
function M:SetLoginDataInBan(data)
    self.login_data = data
    if data.cancelEndAt ~= nil then
        data.recv_cancel_time = Time.realtimeSinceStartup
    end
    local Cookie = self.Cookie
    Cookie.uid = data.user.id
    Cookie.platform = Channel.current.osName --"iOS" --"Android"
    Cookie.version = AppInfo.GetFullVersion()
    Cookie.lang = LocalizationUtil.GetLanguageCode()
    Cookie.region = "cn"
    
    if Cookie.deviceid == nil or Cookie.deviceid == "" or Cookie.deviceid == "n/a" then
        local tokenID = csharp.PlayerPrefs.GetString("tokenID")
        Cookie.deviceid = "webgl-" .. tokenID
    end
    self:UpdateHeaderCookie()
    local loginModel = GameModules.ModelMgr:GetModel(EModelType.Login)
    loginModel:OnSDKLoginBack(data, self.session)
    GameModules.ModelMgr:GetModel(EModelType.Player):OnSDKLoginBack(data, self.session)
end

--获取玩家注册天数
function M:GetRegisterDays()
    if self.login_data ~= nil then
        local srvTime = CommonHelper.GetCurrSrvTime();
        local diff = srvTime - self.login_data.user.registerAt;
        return math.ceil(diff / ONE_DAY);
    end
    return 1;
end

function M:CheckLoginTypes(token_type)
    if self.login_data ~= nil then
        for i, v in pairs(self.login_data.tokenTypes) do
            if v == token_type then
                return true
            end
        end
    end
    return false;
end

function M:UpdateLoginTypes(token_type)
    if self.login_data ~= nil then
        table.insert(self.login_data.tokenTypes, token_type);
    end
end

--[[
    data:tokenLoginResult 
]]
function M:OnLoginSuccess(data)
    self.login_data = data
    if data.serverTime ~= nil and data.user.registerAt ~= nil then
        data.recv_time = Time.realtimeSinceStartup
        data.regist_elapse_time = data.serverTime - data.user.registerAt
    else
        data.recv_time = Time.realtimeSinceStartup
        data.regist_elapse_time = ONE_DAY + 100
    end
    --打开台湾段位战
    --改为本地读取
    -- GameParam.IsOpenTaiWanMatch = self.login_data.gameFavorTag == 1
    local settingModel = GameModules.ModelMgr:GetModel(EModelType.SettingModel)
    GameParam.IsOpenTaiWanMatch = settingModel:GetTwRankStateOpen()
    -- if self.cancel_account_timer ~= nil then
    --     self.cancel_account_timer:Stop()
    --     self.cancel_account_timer = nil
    -- end
    -- if data.cancelEndAt ~= nil and data.cancelEndAt > 0 then
    --     data.recv_cancel_time = Time.realtimeSinceStartup
    --     local cancel_time = data.cancelEndAt - data.serverTime
    --     if cancel_time > 0 then
    --         self.cancel_account_timer = Timer.New(function()
    --             local loginModel = GameModules.ModelMgr:GetModel(EModelType.Login)
    --             if loginModel:IsLogin() then
    --                 loginModel:LogoutGame()
    --             end
    --         end, cancel_time, 1, true)
    --         self.cancel_account_timer:Start()
    --     end
    -- end
    
    local Cookie = self.Cookie
    Cookie.uid = data.user.id
    Cookie.platform = Channel.current.osName --"iOS" --"Android"
    Cookie.version = AppInfo.GetFullVersion()
    Cookie.lang = LocalizationUtil.GetLanguageCode()
    Cookie.region = "cn"
    
    if Cookie.deviceid == nil or Cookie.deviceid == "" or Cookie.deviceid == "n/a" then
        local tokenID = csharp.PlayerPrefs.GetString("tokenID")
        Cookie.deviceid = "webgl-" .. tokenID
    end
    self:UpdateHeaderCookie()
    local creditSystemModel = GameModules.ModelMgr:GetModel(EModelType.CreditSystemModel)
    creditSystemModel:SetData(data.violationAction ~= 0, data.honorRed)
    local loginModel = GameModules.ModelMgr:GetModel(EModelType.Login)
    loginModel:OnSDKLoginBack(data, self.session)
    GameModules.ModelMgr:GetModel(EModelType.Player):OnSDKLoginBack(data, self.session)
    GameModules.ModelMgr:GetModel(EModelType.SrvTime):AdjustSrvTime(data.serverTime)
    ServerConnecter.LoginServer()
    LogUtil.SetUID(data.user.id)
    local userid = tostring(data.user.id);
    if data.init then--如果是刚开始注册的账号
        LocalizationUtil.CheckConfigByLangauge();
        CommonHelper.AdjustTrackEvent("pglv5g");--注册账号埋点
    end
    CommonHelper.AdjustTrackEvent("qhwr7f");--登录埋点
    if Channel.current.ostype == const.os_type.android or Channel.current.ostype == const.os_type.ios then
        if Channel.current.ostype == const.os_type.android then
            self:ReqAdId();
        end
    else
        local uid = CommonHelper.GetUniqueDeviceId();
        CommonHelper.GameFlowLog("login_main_guest_device_id", uid, NativeHelper.GetDeviceId(), userid);
    end
end

function M:GameLog(uid)
    ---@type LoginModel
    local loginModel = GameModules.ModelMgr:GetModel(EModelType.Login)
    local lastLoginType = loginModel:GetLastLoginType();
    CommonHelper.GameFlowLog("login_main_guest_device_id_android", uid, lastLoginType, G_LOG_UID);
end

function M:TryGetAdjustId()
    for i = 1, 5 do
        local uid = AdjustAdapter.GetAdid();
        if uid ~= nil and uid ~= "" then
            logError("OnLoginSuccess %s %s",i,uid);
            self:GameLog(uid);
            return;
        end
        coroutine.wait(1);
    end
end

function M:GetAdId()
    return CommonHelper.GetAndroidUniqueDeviceId();
end

function M:ReqAdId()
    coroutine.start(self.TryGetAdjustId,self);
end

function M:ReqInitSession()
    if self.is_req_init_session then
        return
    end
    --CommonHelper.ActiveWaiting(true)
    self.is_req_init_session = true
    --local web_url = AppInfo.GetWebUrl()
    --local init_session_url = string.format("%s/users/initSession", web_url)
    --log("ReqInitSession %s", init_session_url)

    HttpUtil.MjGamePost("users/initSession", nil, function(ret_data, req_data, is_net_error)
        self.is_req_init_session = false
        if not is_net_error then
            --local ret_txt = request.downloadHandler.text
            --local ret_data = Json.decode(ret_txt)
            --log("intiserssion ret = %s", TableUtil.ToString(ret_data))
            if ret_data.code ~= nil and ret_data.code == 0 then
                _instance.session = ret_data.data
                self.Cookie.sid = self.session
                self.Cookie.version = AppInfo.GetFullVersion()
                self:UpdateHeaderCookie()
               Event.Brocast(InternalEvt.SDK_GET_SESSION, true, ret_data.data)
            elseif ret_data.code == ErrorCode.ErrWillStop or ret_data.code == ErrorCode.ErrRepairing or ret_data.code == ErrorCode.ErrStopService then
                --不需要提示
                Event.Brocast(InternalEvt.SDK_GET_SESSION, false, ret_data.data)
            else
                local tipsStr = string.format("get session failed %s, code:%s", ret_data.message, ret_data.code)
                logError(tipsStr)
                CommonHelper.ShowTips(i18NStr.SDK_GET_SESSION_FAILED)
                Event.Brocast(InternalEvt.SDK_GET_SESSION, false, ret_data.data)
                --UIHelper.HideView(UIViewDef.NoticeMain)
                CommonHelper.GameFlowLog("event_init_session_error", 2)
            end
        else
            --CommonHelper.ShowTips(i18NStr.SDK_CONNECT_SRV_FAILED)
            Event.Brocast(InternalEvt.SDK_GET_SESSION, false)
            --尝试ping一下服务器能否ping通过
            local req_url = string.format("%s/%s", AppInfo.GetWebUrl(), "ping")
            HttpUtil.GetByJson(req_url, nil, function(request)
                if request.result == csharp.UnityWebRequest.Result.ConnectionError or request.result == csharp.UnityWebRequest.Result.ProtocolError  or request.result == csharp.UnityWebRequest.Result.DataProcessingError then
                    --local ret_txt = request.downloadHandler.text
                    --local ret_data = Json.decode(ret_txt)
                    CommonHelper.GameFlowLog("event_init_session_error", 1)
                end
            end)
        end
    end, nil, true, true, true)

    -- HttpUtil.PostByJson(init_session_url, nil, function(request)
    --     self.is_req_init_session = false
    --     CommonHelper.ActiveWaiting(false)
    --     if not request.isHttpError and not request.isNetworkError then
    --         local ret_txt = request.downloadHandler.text
    --         local ret_data = Json.decode(ret_txt)
    --         log("intiserssion ret = %s", TableUtil.ToString(ret_data))
    --         if ret_data.code ~= nil and ret_data.code == 0 then
    --             _instance.session = ret_data.data
    --             self.Cookie.sid = self.session
    --             self.Cookie.version = AppInfo.GetFullVersion()
    --             self:UpdateHeaderCookie()
    --            Event.Brocast(InternalEvt.SDK_GET_SESSION, true, ret_data.data)
    --         else
    --             local tipsStr = string.format("get session failed %s, code:%s", ret_data.message, ret_data.code)
    --             logError(tipsStr)
    --             CommonHelper.ShowTips(i18NStr.SDK_GET_SESSION_FAILED)
    --             Event.Brocast(InternalEvt.SDK_GET_SESSION, false, ret_data.data)
    --             --UIHelper.HideView(UIViewDef.NoticeMain)
    --         end
    --     else
    --         CommonHelper.ShowTips(i18NStr.SDK_CONNECT_SRV_FAILED)
    --         Event.Brocast(InternalEvt.SDK_GET_SESSION, false)
    --     end
    -- end,
    -- nil,
    -- nil, true)
end

function M:CheckNewAccount(token, login_type, tokenSecret,userId,callBack)
    local send_data = {}
    send_data.logCreate = false
    send_data.tokenType = login_type
    send_data.orinToken = token
    local guid;
    if login_type == EnumDefine.UserTokenType.Guest or login_type == EnumDefine.UserTokenType.GuestGuid then
        token = GetEncryptDeviceID(token)
    end
    if Channel.current.ostype ~= const.os_type.ios then
        local orinGuid;
        if Channel.current.ostype == const.os_type.android then
            orinGuid = self:GetAdId();
        else
            orinGuid = CommonHelper.GetUniqueDeviceId();
        end
        guid = GetEncryptDeviceID(orinGuid);
        send_data.guid = guid
        if Channel.current.ostype == const.os_type.android or Channel.current.ostype == const.os_type.linux or Channel.current.ostype == const.os_type.mac then
            send_data.guidV1 = GetEncryptDeviceID(NativeHelper.GetDeviceId().."_"..orinGuid);
        end
    end
    send_data.tokenValue = token
    send_data.tokenSecret = tokenSecret
    send_data.adjustId = AdjustAdapter.GetAdid()
    HttpUtil.MjGamePost("users/tokenLogin", send_data, function(ret_data, req_data, is_net_error)
        if not is_net_error then
            if ret_data.code ~= nil and ret_data.code == ErrorCode.ErrUserNotMatch then
                if callBack ~= nil then
                    callBack(true);
                end
            else
                if callBack ~= nil then
                    callBack(false);
                end
            end
        end
        Event.Brocast(InternalEvt.ON_TOKEN_LOGIN_RESULT, false);
    end,send_data, true, true, true);
end

function M:ReqTokenLogin(token, login_type, tokenSecret,userId)
    local send_data = {}
    send_data.logCreate = true
    send_data.tokenType = login_type
    send_data.orinToken = token
    local guid;
    if login_type == EnumDefine.UserTokenType.Guest or login_type == EnumDefine.UserTokenType.GuestGuid then
        token = GetEncryptDeviceID(token)
    end
    if Channel.current.ostype ~= const.os_type.ios then
        local orinGuid;
        if Channel.current.ostype == const.os_type.android then
            orinGuid = self:GetAdId();
        else
            orinGuid = CommonHelper.GetUniqueDeviceId();
        end
        guid = GetEncryptDeviceID(orinGuid);
        send_data.guid = guid
        if Channel.current.ostype == const.os_type.android or Channel.current.ostype == const.os_type.linux or Channel.current.ostype == const.os_type.mac then
            send_data.guidV1 = GetEncryptDeviceID(NativeHelper.GetDeviceId().."_"..orinGuid);
        end
    end
    send_data.tokenValue = token
    send_data.tokenSecret = tokenSecret
    send_data.adjustId = AdjustAdapter.GetAdid()
    if AppInfo.Channel == ChannelName.dmm then
        send_data.guid = userId;
    end
    --CommonHelper.ActiveWaiting(true)
    --local web_url = AppInfo.GetWebUrl()
    --local token_login_url = string.format("%s/users/tokenLogin", web_url)

    HttpUtil.MjGamePost("users/tokenLogin", send_data, function(ret_data, req_data, is_net_error)
        self:OnAccountDeleteUpdate(ret_data.data)
        local is_success = false
        if not is_net_error then
            --local ret_txt = request.downloadHandler.text
            --local ret_data = Json.decode(ret_txt)
            --log("ReqTokenLogin ret = %s, login_type:%s", ret_txt, login_type)
            if ret_data.code ~= nil and ret_data.code == 0 then
                local is_account_ban = false
                local banUntil = ret_data.data.banUntil
                if banUntil ~= nil then
                    if banUntil == -1 or (banUntil > 0 and ret_data.data.banUntil > ret_data.data.serverTime) then
                        is_account_ban = true
                    end
                end
                if is_account_ban then
                    if banUntil ~= -1 and (ret_data.data.violationAction == EnumDefine.ViolationAction.Cheat or ret_data.data.violationAction == EnumDefine.ViolationAction.PartnerCheat) then
                        UIHelper.ShowView(UIViewDef.CreditSystemHangUpBig, nil, banUntil)
                    else
                        UIHelper.ShowView(UIViewDef.AccountBanTip, ret_data.data.banUntil, ret_data.data.banStartAt)
                    end
                    self:SetLoginDataInBan(ret_data.data)
                    Event.Brocast(InternalEvt.ON_TOKEN_LOGIN_FAIL)
                else
                    self:OnLoginSuccess(ret_data.data)
                    is_success = true
                    local loginModel = GameModules.ModelMgr:GetModel(EModelType.Login)
                    loginModel:CacheLoginToken(login_type, token, tokenSecret,userId)
                end
            elseif ret_data.code == ErrorCode.ErrTokenExpired then
                --token过期，客户端重新拉起登录
                Event.Brocast(InternalEvt.ON_TOKEN_LOGIN_EXPIRE, login_type)
            elseif ret_data.code == ErrorCode.ErrorAccountBan then
                self:SetLoginDataInBan(ret_data.data)
                UIHelper.ShowView(UIViewDef.AccountBanTip, ret_data.data.banUntil, ret_data.data.banStartAt)
                Event.Brocast(InternalEvt.ON_TOKEN_LOGIN_FAIL)
            elseif ret_data.code == ErrorCode.ErrUserNotExist then
                CommonHelper.ShowTips(i18NStr["error_code_"..ret_data.code])
                --103
            elseif ret_data.code == ErrorCode.ErrorDeviceDisable then
                UIHelper.ShowView(UIViewDef.Contact,false,i18NStr.LOG_ERROR_IP_OVERLIMIT_TITLE,i18NStr.REGISTER_ERROR_IP_OVERLIMIT,2);
            elseif ret_data.code == ErrorCode.ErrorLoginInQueue then--需排队登录
                -- ret_data.data.loginQueue = {};
                -- ret_data.data.loginQueue.checkInterval = 5;
                -- ret_data.data.loginQueue.waitRank = 50;
                -- ret_data.data.loginQueue.waitCnt = 500;
                -- ret_data.data.loginQueue.waitToken = "dddddddd";
                UIHelper.ShowView(UIViewDef.LoginQueue, ret_data.data,send_data)
            elseif ret_data.code == ErrorCode.ErrUserLimitKoreaLogin then--韩国地区限制登录
                UIHelper.ShowView(UIViewDef.Prompt,i18NStr.LOGIN_STOVE_LIMIT,nil,function()
                    csharp.Application.OpenURL("https://www.onstove.com/ko/download")
                end,nil,i18NStr.LOGIN_STOVE_DOWNLOAD,false);
            elseif ret_data.code == ErrorCode.ErrUserLimitIpLogin then--IP地区限制登录
                UIHelper.ShowView(UIViewDef.Contact,false,i18NStr.LOG_ERROR_IP_OVERLIMIT_TITLE,i18NStr.LOG_ERROR_IP_OVERLIMIT_TEXT,2);
            elseif ret_data.code == 141 then --推特登录提示
                UIHelper.ShowView(UIViewDef.Contact,false,i18NStr.account_security_remind_twitter_login_title,i18NStr.account_security_remind_twitter_login_fail_desc)
            else
                local tipsStr = string.format("login failed %s, code:%s", ret_data.message,ret_data.code )

                if ret_data.code == 108 and i18NStr["error_code_"..ret_data.code] and i18NStr["error_code_"..ret_data.code] ~= "" then
                    CommonHelper.ShowTips(i18NStr["error_code_"..ret_data.code])
                    logError(tipsStr)
                elseif ret_data.code == ErrorCode.ErrWillStop or  ret_data.code == ErrorCode.ErrStopService then
                    --不用tips
                else
                    if i18NStr["error_code_"..ret_data.code] and i18NStr["error_code_"..ret_data.code] ~= "" then
                        tipsStr = i18NStr["error_code_"..ret_data.code]
                        CommonHelper.ShowTips(tipsStr)
                    else
                        CommonHelper.ShowTips(tipsStr)
                        logError(tipsStr)
                    end

                end

                --UIHelper.HideView(UIViewDef.NoticeMain)
                Event.Brocast(InternalEvt.ON_TOKEN_LOGIN_FAIL)
            end
        else
            --logError(string.format("ReqTokenLogin 连接服务器失败! %s", request.error))
            --CommonHelper.ShowTips(i18NStr.SDK_CONNECT_SRV_FAILED)
        end
        Event.Brocast(InternalEvt.ON_TOKEN_LOGIN_RESULT, is_success)
    end, send_data, true, true, true)
end

--公用方法
--%@modle_public_fun
return M
