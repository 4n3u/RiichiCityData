--[[ 
--]]
require "Network/protocal"

Network = {}
local this = Network
local csharp = csharp

local MessageManager = MessageManager or require "Network/MessageManager"

this.connected = false
this.last_recv_time = 0

function Network.Start()
    logWarn("Network.Start!!")
    csharp.networkMgr:InitNet(2)

    Event.AddListener(Protocal.Connect, this.OnConnect)
    Event.AddListener(Protocal.Message, this.OnMessage)
    Event.AddListener(Protocal.Exception, this.OnException)
    Event.AddListener(Protocal.Disconnect, this.OnDisconnect)
end

function Network.Connect()
    if this.connected then
        logError("Network.Connect is connected")
        this.Close()
        this.connected = false
    end

    csharp.networkMgr:SendConnect()
end

--Socket消息--
function Network.OnSocket(key, data)
    if key == 104 then
        --Message
        this.OnMessage(data)
    else
        Event.Brocast(tostring(key), data)
    end
end

--当连接建立时--
function Network.OnConnect()
    log("Game Server connected!!")
    if not csharp.networkMgr:IsConnected() then
        logWarn("Network.OnConnect connected failed..")
        return
    end
    this.connected = true
    this.last_recv_time = os.time()
    --Event.Brocast(NetEvt.NET_STATE_CONNECTED, nil);

    --连接成功后就开启心跳
    --Event.Brocast(InternalEvt.CMD_START_HEART_BEAT)
    GameModules.ModelMgr:GetModel(EModelType.Ping):OnStartHeartBeat()
end

local function OnReconnect()
    GameModules.ModelMgr:GetModel(EModelType.Login):OnLogout()
    ServerConnecter.ReconnectGame()
end

--异常断线--
function Network.OnException()
    logWarn("OnException------->>>>")
    MessageManager.Reset()
    if this.connected then
        this.connected = false
        log("Network.OnException net close")
        --Event.Brocast(InternalEvt.CMD_NETWORK_RECONNECT)
        OnReconnect()
    end

    --Event.Brocast(NetEvt.NET_STATE_DISCONNECTED, nil);
    --Event.Brocast(InternalEvt.CMD_STOP_HEART_BEAT)
    GameModules.ModelMgr:GetModel(EModelType.Ping):OnStopHeartBeat()
end

--连接中断，或者被踢掉--
function Network.OnDisconnect()
    logWarn("OnDisconnect------->>>>")
    MessageManager.Reset()
    if this.connected then
        this.connected = false
        log("Network.OnDisconnect net close")
        --Event.Brocast(InternalEvt.CMD_NETWORK_RECONNECT)
        OnReconnect()
    end
    --Event.Brocast(NetEvt.NET_STATE_DISCONNECTED, nil);

    --连接失败后 停止心跳
    --Event.Brocast(InternalEvt.CMD_STOP_HEART_BEAT)
    GameModules.ModelMgr:GetModel(EModelType.Ping):OnStopHeartBeat()
end

-- 消息解析 -----
function Network.OnMessage(data)
    -- log('OnMessage-------->>>');
    MessageManager.Decode(data)
    this.last_recv_time = os.time()
    --Event.Brocast(NetEvt.NET_STATE_MESSAGEARRIVE, data);
end

function Network.IsConnected()
    return csharp.networkMgr:IsConnected()
end

function Network.Close()
    if this.connected then
        this.connected = false
        csharp.networkMgr:Close()
        log("Network.Close...")
    else
        logError("Network.Close is not connected")
    end
    MessageManager.Reset()

    --Event.Brocast(InternalEvt.CMD_STOP_HEART_BEAT)
    GameModules.ModelMgr:GetModel(EModelType.Ping):OnStopHeartBeat()
    GameModules.ModelMgr:GetModel(EModelType.Login):OnLogout()
end

--卸载网络监听--
function Network.Unload()
    Event.RemoveListener(Protocal.Connect)
    Event.RemoveListener(Protocal.Message)
    Event.RemoveListener(Protocal.Exception)
    Event.RemoveListener(Protocal.Disconnect)
    logWarn("Unload Network...")
end

return Network
