--[[
--  File Name: ServerConnecter.lua
--  Description: 处理连接服务器的逻辑
--  Revisions: 只管理与服务器的网络连接策略（断线重连）
--  应用层使用入口LoginServer,StopConnect,ReconnectGame 其他都是非应用层使用 
--]]
ServerConnecter = {}
local this = ServerConnecter
local csharp = csharp
local OpenEncrypt = false
local MessageManager = require "Network.MessageManager"
local RuntimePlatform = UnityEngine.RuntimePlatform
local Application = UnityEngine.Application

InternalEvt.ON_TCP_CONNECT_GAME = "ON_TCP_CONNECT_GAME"

this.Reconnect = false -- 重连
this.ForceDisconnect = false -- 强制断线

this.ConnectOutTime = 10 --单次连接超时
--this.ReceiveMsgOutTime = 2;    --单次回包超时
local connect_coroutine

local NetErrorCode = {
    ERR_WebSocketNotConnect = 1,
    ERR_SendMsg = 2,
    ERR_SocketClose = 3,
    ERR_WebSocketError = 4,
}

function ServerConnecter.LoginServer()
    if connect_coroutine ~= nil then
        logError("ServerConnecter LoginServer connect_coroutine is running...")
        coroutine.stop(connect_coroutine)
    end
    GameFrame.Packet.SizeLength = 2
    csharp.networkMgr.errorHandle = function(code)
        -- if code ~= NetErrorCode.ERR_SocketClose then
        --     logError("Network error code %s", code)
        -- end
        logError("networkMgr error :%s", code)
        CommonHelper.ActiveWaiting(false)
        csharp.networkMgr:Close()
        if connect_coroutine ~= nil then
            coroutine.stop(connect_coroutine)
            connect_coroutine = nil
        end
        GameModules.ModelMgr:GetModel(EModelType.Ping):StopHeartBeat()
        --斷線重連
        logWarn("ServerConnecter reconnect to server!")
        ServerConnecter.ReconnectGame()
    end

    --UnityEngine.Application.internetReachability
    if csharp.Application.isMobilePlatform then
        if csharp.Application.internetReachability == csharp.NetworkReachability.NotReachable then
            Event.Brocast(InternalEvt.ON_TCP_CONNECT_GAME, EnumDefine.ServerConnectState.NOTReachable)
            logWarn("LoginServer NotReachable")
            CommonHelper.ShowMessageBoxBtn1(i18NStr.NETWORK_TIPS_NOTREACHABLE, function()
                if GameModules.ProceMgr:GetCurrProceType() ~= EProceStateType.Login then
                    GameModules.ProceMgr:ChangeProce(EProceStateType.Login)
                end
            end)
            return
        end
    end
   
    CommonHelper.ActiveWaiting(true)
    connect_coroutine = coroutine.start(this.ConnectLoginCoroutine)
end

function ServerConnecter.IsConnecting( ... )
    return connect_coroutine ~= nil;
end

-- 停止连接
function ServerConnecter.StopConnect()
    logError("ServerConnecter.StopConnect")
    if connect_coroutine ~= nil then
        coroutine.stop(connect_coroutine)
        connect_coroutine = nil
        CommonHelper.ActiveWaiting(false)
        logError("ServerConnecter.StopConnect connect_coroutine is running...")
    end
    --FunctionUtil.ClearWebSocket()
    csharp.networkMgr:Close()
    GameModules.ModelMgr:GetModel(EModelType.Ping):StopHeartBeat()
end

-- 重连游戏 暂时只有心跳超时 或者网络连接后异常掉线 才会调用到
function ServerConnecter.ReconnectGame()
    --todo:其他模块是否需要感觉到已经开始重新连接?
    logError("ServerConnecter.ReconnectGame")
    if connect_coroutine ~= nil then
        logError("ServerConnecter ReconnectGame connect_coroutine is running...")
        coroutine.stop(connect_coroutine)
        connect_coroutine = nil
        CommonHelper.ActiveWaiting(false)
    end

    if csharp.networkMgr:IsConnected() then
        csharp.networkMgr:Close()
        GameModules.ModelMgr:GetModel(EModelType.Ping):StopHeartBeat()
    end

    this.LoginServer()
    -- end
end

-- 连接登录服务器的协程 -----
function ServerConnecter.ConnectLoginCoroutine()
    local timeout = 0
    CommonHelper.ActiveWaiting(true)
    Event.Brocast(InternalEvt.ON_TCP_CONNECT_GAME, EnumDefine.ServerConnectState.START)
    -- 获取登陆地址
    local address = AppInfo.GetGameAdress()
    --暂时热更处理
    -- if AppInfo.UpdateMode and AppInfo.Environment == EnvType.PROD and Application.platform == RuntimePlatform.IPhonePlayer then
    --     address = string.format("wss://%s/ws", AppInfo.GameAddress)
    -- end
    csharp.networkMgr.isEncrypt = false

    for i = 1, 2 do
        timeout = 0

        if csharp.networkMgr:IsConnected() then
            --Event.Brocast(NetEvt.NET_STATE_DISCONNECTED);
            logError("ServerConnecter ConnectLoginCoroutine net is connected..")
            csharp.networkMgr:Close()
            coroutine.wait(1)
        end
        print("login address ", address)
        csharp.networkMgr:SendConnect(address)
        coroutine.step()
        --10s 没连接上 当做超时
        while (csharp.networkMgr:IsConnected() == false and timeout < this.ConnectOutTime) do
            timeout = timeout + Time.deltaTime
            coroutine.step()
        end

        if csharp.networkMgr:IsConnected() then
            -- while (timeout < this.ReceiveMsgOutTime and (not LoginModel.account.isLogin)) do
            --     timeout = timeout + Time.deltaTime;
            --     coroutine.step();
            -- end
            -- if LoginModel.account.isLogin then
            --     return;
            -- end
            CommonHelper.ActiveWaiting(false)
            Event.Brocast(InternalEvt.ON_TCP_CONNECT_GAME, EnumDefine.ServerConnectState.CONNECTED)
            timeout = 0
            if OpenEncrypt then
                log("加密")
                --因为是携程 并且socket是异步的，可能此时已经关闭了。
                if csharp.networkMgr:IsConnected() then
                    MessageManager.SendClientKey()
                else
                    logWarn("Network is closed")
                    connect_coroutine = nil
                    return
                end
            end
            csharp.networkMgr.isEncrypt = OpenEncrypt
            --Event.Brocast(NetEvt.NET_STATE_CONNECTED, nil);
            -- 网络已经连接成功， 后续也只会关注，网络异常掉线消息
            --通知进行后续登录操作
            --Event.Brocast(NetEvt.NET_CMD_LOGIN, nil)
            GameModules.ModelMgr:GetModel(EModelType.Login):SendLogin()
            GameModules.ModelMgr:GetModel(EModelType.Ping):StartHeartBeat()
            connect_coroutine = nil
            return
        else
            logError("ServerConnecter is timeout %s",address)
        end
    end

    -- login step 1 fail
    --没有连接成功或者没有登录成功
    CommonHelper.ActiveWaiting(false)
    Event.Brocast(InternalEvt.ON_TCP_CONNECT_GAME, EnumDefine.ServerConnectState.CONNECTE_FAILED)
    csharp.networkMgr:Close()

    CommonHelper.ShowMessageBoxBtn1(i18NStr.NETWORK_TIPS_NOTREACHABLE, function()
        if GameModules.ProceMgr:GetCurrProceType() ~= EProceStateType.Login then
            GameModules.ProceMgr:ChangeProce(EProceStateType.Login)
        end
    end)
    logError("login step 1 fail %s",address)
    connect_coroutine = nil
end

--MessageManager发送消息时候失败
function ServerConnecter.OnMessageSendError()
   if connect_coroutine == nil then
        --没有重连则继续重连
        log("OnMessageSendError reconnect game")
        ServerConnecter.ReconnectGame()
   end 
end

return ServerConnecter
