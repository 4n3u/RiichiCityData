--[[    
    Copyright(c) LanwuGame
    Creator     : 
    Date        : 3/10/2020 6:26:23 PM
    Comment: 登录 数据管理器
]]
---@class LoginModel
local M = class()
local NativeBridge = csharp.NativeBridge
local Json = require "cjson"
local TOKEN_CACHE_TIME = 30*24*60*60--30天 缓存Token
--网络消息
local CMD = {}
local RSP = {}

-- 登录请求
NetEvt.NET_CMD_LOGIN_BACK = "NET_CMD_LOGIN_BACK"

-- 登录请求
NetEvt.forbidDomain = "forbidDomain"
NetEvt.getLobbyBgm = "getLobbyBgm"
-- 登陆返回
InternalEvt.CMD_LOGIN_CALLBACK = "CMD_LOGIN_CALLBACK"
-- GM
InternalEvt.on_change_server_ip = "on_change_server_ip"
InternalEvt.on_change_web_ip = "on_change_web_ip"

InternalEvt.on_login_load_server_data = "on_login_load_server_data"

InternalEvt.on_login_switch = "on_login_switch"
InternalEvt.on_login_tween = "on_login_tween"
InternalEvt.on_login_res_load = "on_login_res_load"

--记录上一次登录方式 LoginType 可以清除
local last_login_type_key = "last_login_type_key"

---缓存上一次登录方式 无法清除
local cache_last_login_type_key = "cache_last_login_type_key"

local cache_twitter_show_state = "cache_twitter_show_state"

--记录上一次登录的 user_name
local last_login_user_name = "last_login_user_name"



-- 快速登陆
local fastlogin = "fastlogin"
local SystemInfo = UnityEngine.SystemInfo
local _instance

function M:Init()
    _instance = self
    self.firstLogin = false
    Event.AddSelfListener(self, InternalEvt.trigger_time_event, self.OnTriggerTimeEvent)
end

function M:Release()
    _instance = nil
    self.firstLogin = false
    self.isLogin = false
    Event.RemoveSelfListener(self)
end


function M:OnTriggerTimeEvent(time)
    if time == 3600 then
        if LocalizationUtil.GetLanguage() == LanguageType.Korean then
            UIHelper.ShowView(UIViewDef.KoreanWarning);
        end
    end
end

function M:GetLastLoginType()
    local last_login_type = csharp.CryptoPrefs.GetInt(last_login_type_key, 0)
    return last_login_type
end

function M:IsGuestLogin()
    local last_login_type = self:GetLastLoginType();
    return last_login_type == EnumDefine.UserTokenType.Guest or last_login_type == EnumDefine.UserTokenType.GuestGuid;
end

--LoginType
function M:SetLastLoginType(t)
    log("LoginModel SetLastLoginType %s", t)
    csharp.CryptoPrefs.SetInt(last_login_type_key, t)
    if t ~= EnumDefine.UserTokenType.Unknown then
        csharp.CryptoPrefs.SetInt(cache_last_login_type_key, t)
    else
        for i, v in pairs(EnumDefine.UserTokenType) do
            if v ~= EnumDefine.UserTokenType.Guest
                    and v ~= EnumDefine.UserTokenType.GuestGuid
                    and v ~= EnumDefine.UserTokenType.Email
            then
                self:ClearCacheLoginToken(v)
            end
        end
    end
end

function M:CheckForbidIps()
    local unreachList = AppInfo.GetNetUnreachIpList();
    local version_data = AppInfo.GetVersionData();
    if #unreachList > 0 then
        for i, v in ipairs(unreachList) do
            local data = {domainName = v, isForbid = true}
            HttpUtil.MjGamePost("users/forbidDomain", data, nil, data);
        end
    end
    if version_data and version_data.MainlandDomain then
        local httpPre = "https://";
        local wbPre = "wss://";
        if AppInfo.Environment == EnvType.DEV then
            httpPre = "http://";
            wbPre = "ws://";
        end
        local link = httpPre..version_data.MainlandDomain.."/ping";
        if AppInfo.IsIp(version_data.MainlandDomain) then
            link = version_data.MainlandDomain.."/ping";
        end
        HttpUtil.PostByJsonNoCoroutine(link, nil, function ( request, params, params2, params3, url, with_net_error )
            local data;
            if AppInfo.CheckHttpResultInvalid(request) then
                 data = {domainName = params, isForbid = true}
            else
                 data = {domainName = params, isForbid = false}
            end
            HttpUtil.MjGamePost("users/forbidDomain", data, nil, data);
        end,{},version_data.MainlandDomain,nil,0);
    end
    if version_data and version_data.ForbidDomain then
        local last_unreach_list = version_data.ForbidDomain;
        for i, v in ipairs(last_unreach_list) do
            local httpPre = "https://";
            local wbPre = "wss://";
            if AppInfo.Environment == EnvType.DEV then
                httpPre = "http://";
                wbPre = "ws://";
            end
            local link = httpPre..v.."/ping";
            if AppInfo.IsIp(v) then
                link = v.."/ping";
            end
            HttpUtil.PostByJsonNoCoroutine(link, nil, function ( request, params, params2, params3, url, with_net_error )
                if AppInfo.CheckHttpResultInvalid(request) then

                else
                    local data = {domainName = params, isForbid = false}
                    HttpUtil.MjGamePost("users/forbidDomain", data, nil, data);
                end
            end,{},v,nil,0);
        end
    end
end

function M:CacheLoginToken(loginType,token,secret,id)
    if loginType ~= nil then
        local key = "login_token_cache_"..loginType;
        local save = self:GetCacheLoginTokenData(loginType);
        if save == nil then
            local data = {token=token,time=os.time()};
            if id ~= nil then
                data.id = id;
            end
            if secret ~= nil then
                data.secret = secret;
            end
            local save = Json.encode(data)
            csharp.CryptoPrefs.SetString(key, save)
        end
    end
end

function M:ClearCacheLoginToken(loginType)
    if loginType ~= nil then
        local key = "login_token_cache_"..loginType;
        local data = csharp.CryptoPrefs.GetString(key, "");
        if data ~= "" then
            data = Json.decode(data);
            data.time = 0;
            local save = Json.encode(data)
            csharp.CryptoPrefs.SetString(key, save)
        end
    end
end

--检测登录缓存过期
function M:CheckLoginTokenNeedLogOut(type)
    local key = "login_token_cache_"..type;
    local data = csharp.CryptoPrefs.GetString(key, "");
    if data ~= "" then
        data = Json.decode(data);
        if data.time ~= nil and data.time ~= "" then
            local passTime = os.time() - tonumber(data.time);
            local remainTime = TOKEN_CACHE_TIME - passTime;
            if remainTime <= 0 then
                return true;
            end
        end
    end
    return false;
end

function M:GetCacheLoginTokenData(type)
    local key = "login_token_cache_"..type;
    local data = csharp.CryptoPrefs.GetString(key, "");
    if data ~= "" then
        data = Json.decode(data);
        if data.time ~= nil and data.time ~= "" then
            local passTime = os.time() - tonumber(data.time);
            local remainTime = TOKEN_CACHE_TIME - passTime;
            if remainTime > 0 then
                return data
            else
                return nil;
            end
        end
    end
    return nil;
end

function M:GetCacheLastLoginType()
    local last_login_type = csharp.CryptoPrefs.GetInt(cache_last_login_type_key, 0)
    return last_login_type
end

function M:GetCacheTwitterBtnState()
    local twitterShow = csharp.CryptoPrefs.GetInt(cache_twitter_show_state, 1)
    return twitterShow
end

function M:SetCacheTwitterBtnState(state)
    csharp.CryptoPrefs.SetInt(cache_twitter_show_state, state)
end

function M:IsLogin()
    return self.isLogin
end

function M:GetUserID()
    if self.login_data ~= nil then
        return self.login_data.user.id
    else
        logError("login_data is nil")
    end
end

function M:IsBindDiscord()
    return self.login_data and not FunctionUtil.IsLuaNil(self.login_data.user.discordId)
end

function M:GetDiscordId()
    if self.login_data then
        return self.login_data.user.discordId;
    end
end

function M:GetDiscordToken()
    if self.login_data then
        return self.login_data.user.discordToken;
    end
end

function M:GetDiscordInviteUrl()
    if self.login_data then
        return self.login_data.user.inviteUrl;
    end
end

function M:UnBindDiscord()
    if self.login_data then
        self.login_data.user.discordId = "";
    end
end

function M:BindDiscordID(id,url)
    if self.login_data and id then
        self.login_data.user.discordId = id;
        self.login_data.user.inviteUrl = url;
        ---@type DiscordSDKModel
        local discordSDKModel = GameModules.ModelMgr:GetModel(EModelType.DiscordSDKModel)
        discordSDKModel:updateDiscordToken();
    end
end

function M:GetUserData()
    return self.login_data.user
end

function M:GetLoginData()
    return self.login_data
end

function M:ReqLobbyBgm(requestTag)
    local url = AppInfo.GetWebUrl() .. "/users/getLobbyBgm"
    HttpUtil.PostByJson(url, {}, RSP.getLobbyBgm, nil, requestTag)
end

function RSP.getLobbyBgm(request, requestTag)
    local bgmName
    if GameModules.CheckHttpReq(request, false) then
        local ok, response = pcall(Json.decode, request.downloadHandler.text)
        if ok and type(response) == "table" and response.code == 0
            and type(response.data) == "string" and response.data ~= "" then
            bgmName = response.data
        end
    end
    request:Dispose()
    Event.Brocast(NetEvt.getLobbyBgm, requestTag, bgmName)
end

--[[
    sdk登录的回调,没有快速登录所以渠道号都是ChannelCode
    (快速登录都是走的InitFastLogin，游戏自己处理，没有使用sdk)
]]
function M:OnSDKLoginBack(data, session)
    self.login_data = data
    self.login_session = session
    if data and data.user and data.user.nickname then
        csharp.CryptoPrefs.SetString(last_login_user_name, data.user.nickname)
    end
    self:CheckForbidIps();
    if self:IsBindDiscord() then
        ---@type DiscordSDKModel
        local discordSDK = GameModules.ModelMgr:GetModel(EModelType.DiscordSDKModel)
        discordSDK:TrySilentLogin(data.user.discordToken);
    end
end

--开始登入 == 账号密码验证
function M:SendLogin()
    --self:InitFastLoginAccount(true)
    CommonHelper.ActiveWaiting(true)
    local uid = self.login_data.user.id
    local ostype = Channel.current.ostype
    local send_data = {}
    send_data.sid = self.login_session
    send_data.uid = tostring(uid)
    send_data.platform = Channel.current.osName
    send_data.lang = LocalizationUtil.GetLanguageCode()
    send_data.version = AppInfo.GetFullVersion()
    
    log("login send_data %s", TableUtil.ToString(send_data))
    MessageManager.SendData(CMDDef.CMDAuth, send_data)
end

--[[
    断开连接
]]
function M:ReqDisconnect()
    MessageManager.SendData(CMDDef.CMDDisconnect)
end
--------------------------------------------------------------

--公用方法
--%@modle_public_fun
function M:OnLogout()
    self.firstLogin = false
    self.isLogin = false
end

function M:LogoutGame()
    if self.isLogin then
        ServerConnecter.StopConnect()
    end
    CommonHelper.ActiveWaiting(false)
    if GameModules.ProceMgr:GetCurrProceType() ~= EProceStateType.Login then
        GameModules.ProceMgr:ChangeProce(EProceStateType.Login)
    end
end
--region-----------------------------------------C2S----------------------------

function CMD.CMDRspAuth(data)
    CommonHelper.ActiveWaiting(false)
    if GameModules.CheckErrorCodeOK(data.code) then
        Event.Brocast(NetEvt.NET_CMD_LOGIN_BACK, nil)
        _instance.isLogin = true
    else
          --登出
          ServerConnecter.StopConnect()
          Event.Brocast(InternalEvt.CMD_LOGIN_CALLBACK)

          CommonHelper.ShowMessageBoxBtn1(GameModules.ErrorCodeMsg(data.code), function()
              --如果不在登陆场景，重连登陆不上，就跳转到登陆界面，响应所有包
              local CurScene = GameModules.CtrlMgr:GetCtrl(ECtrlType.Scene):GetCurScene()
              if CurScene ~= SceneType.Main then
                  --Data.Clear()
                  LoadingSceneHelper.LoadScene(SceneType.Main)
              end
          end)
    end
end

--[[
    type： 踢出类型
    1: 用户登录踢出(挤下线)
    2: 房间踢出
    reason: 踢出原因(暂时针对type为2有效)
    1: 金币不足被踢出房间
    2: 托管超时被踢出房间
    3: 系统异常（例如 服务重启，重置房间，踢出全部残留用户）
]]
function CMD.CMDKickOut(data)
    --CommonHelper.ShowTips(data.message)
    _instance.isLogin = false
    ServerConnecter.StopConnect()
    local error_msg
    if data.type == 1 then
        --error_msg = i18NStr.LOGIN_KICK_OUT_1
        error_msg = i18NStr[string.format("LOGIN_KICK_OUT_1_%s", data.reason)]
    else
        error_msg = i18NStr[string.format("LOGIN_KICK_OUT_2_%s", data.reason)]
    end
    CommonHelper.ActiveWaiting(false)
    CommonHelper.ShowMessageBoxBtn1(error_msg, function()
        if GameModules.ProceMgr:GetCurrProceType() ~= EProceStateType.Login then
            GameModules.ProceMgr:ChangeProce(EProceStateType.Login)
        end
    end)
end

--endregion--------------------------------------C2S----------------------------

--region-----------------------------------------S2C----------------------------

--endregion--------------------------------------S2C----------------------------

MessageManager.RegistCMDByName(CMD)
return M
