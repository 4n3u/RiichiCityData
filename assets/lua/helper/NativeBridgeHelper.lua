--[[
    native方法通信的类。
    对应NativeBridge
]]
--BridgeSDK --BridgeSDK sdk 的一些回掉方法

BridgeSDK = {}
local BridgeSDK = BridgeSDK
--登录回调处理
local LoginHandler = {}

function BridgeSDK.LoginCallback(result)
    log("login call back %s", result)
    local parseJson = function(json)
        local data = Json.decode(json)
        local platform = data.platform

        log("parse platform %s", platform)
        local callback = LoginHandler[platform]

        if callback then
            -- 防止重复登陆
            local loginModel = GameModules.ModelMgr:GetModel(EModelType.Login)
            local isLogin = loginModel:IsLogin()
            -- 账号绑定
            local binding = loginModel:GetBidingAccount()
            if binding then
                data.binding = binding
            end

            if not isLogin or data.Logout or data.binding then
                -- 清除上一次的缓存
                --log("login xianyu callback")
                log("login callback")
                callback(data)
                if data.binding then
                    loginModel:SetBindingAccount(false)
                end
            end
        else
            logError("callback is empty")
        end
    end
    --parseJson(result) pcall(parseJson, result)
    if not xpcall(parseJson, logError, result) then
        logError("login result is empty")
        Event.Brocast(InternalEvt.CMD_LOGIN_CALLBACK, "授权失败")
    end
end

function BridgeSDK.PayCallback()
end

function BridgeSDK.ShareCallback()
end

--千羽登录
function LoginHandler.qy(result)
    local errmsg
    if result.openid and result.token then
        -- 附加数据
        local extra = {}
        --extra.gender = result.gender or ""
        extra.nickname = result.nickname or ""
        extra.appId = result.appId or ""
        local extra_info = Json.encode(extra)
        local loginModel = GameModules.ModelMgr:GetModel(EModelType.Login)
        loginModel:OnSDKLoginBack(result.openid, result.token, extra_info, result)

        ServerConnecter.LoginServer()
    else
        errmsg = result.errmsg
    end

    Event.Brocast(InternalEvt.CMD_LOGIN_CALLBACK, result.errmsg)
end

--[[
    封装一些和native交互的方法
]]
NativeHelper = {}

function NativeHelper.GetDeviceId()
    return csharp.SystemInfo.deviceUniqueIdentifier
    --return csharp.NativeBridgeInst:GetDeviceId()
end
