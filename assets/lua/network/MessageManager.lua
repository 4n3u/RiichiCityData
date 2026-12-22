--[[
--]]
--local sproto = require "3rd/sproto/sproto"
local print_r = require "3rd/sproto/print_r"
require "Network.protocal"
local Json = Json
local csharp = csharp
local CMDDef = CMDDef
local Time = Time

MessageManager = {}
local this = MessageManager

--协议处理
local CMD = {}
--local PlayingC2S = {}
local PlayingS2C = {}
local RspPlaying = {}
local BroadcastS2C = {}

local session_index = 1
local version = 1

local last_recv_time

function this.GetLastRecvTime()
    return last_recv_time
end

function this.ResetLastRecvTime()
    last_recv_time = Time.realtimeSinceStartup
end

--打印网络数据 发送和接受的数据
local is_log_message_data = true
function this.SetLogMessage(b)
    is_log_message_data = b
end

local function SendMsg(cmd, jsonStr)
    if not csharp.networkMgr:IsConnected() then
        logWarn("MessageManager.SendMsg networkd is not connected")
        --检测是否在重连中，如果没有则尝试重连（由于WebSocketChannel.cs不能更新，只能热更处理）
        ServerConnecter.OnMessageSendError()
        return
    end
    session_index = session_index + 1
    if is_log_message_data and cmd ~= CMDDef.CMDHeartbeat then
        log("SendMsg.%s %s", cmd, jsonStr)
    end
    csharp.networkMgr:SendJsonStr(version, session_index, cmd, jsonStr)
end

local traceback = traceback
local xpcall = xpcall
local function OnRecvMsg(wpacket)
    -- if #data <= 0 then
    --     return
    -- end
    -- 在房间切到后台，将消息抛掉
    --local applicationPause = Data.common.applicationPause and CurScene == SceneType.Room
    --- 解密 DESstart---
    --if OpenEncrypt then
    --    data = UEncrypt.DirectDESDecrypt(data)
    --end
    --- 解密 end---
    --local type, tag, result = host:dispatch(data)
    
    last_recv_time = Time.realtimeSinceStartup
    -- 可以在gm中动态打开这块log
    if is_log_message_data and wpacket.cmd ~= CMDDef.CMDRspHeartbeat then
        log("OnRecvMsg.%s %s version=%s", wpacket.cmd, wpacket.bodyStr, wpacket.version)
    end

    local handle = CMD[wpacket.cmd]
    if handle ~= nil then
        local data
        local bodyStr = wpacket.bodyStr
        if bodyStr ~= nil then
            data = Json.decode(bodyStr)
        end
        xpcall(handle, logError, data)
    else
        logWarn("MessageManager.OnRecvMsg unhandle proto %s", wpacket.cmd)
    end

    wpacket:Dispose()
end

local function PlayingHandle(data)
    local cmd = data.cmd
    local handle = PlayingS2C[cmd]
    if handle == nil then
        logWarn("PlayingHandle handle is nil cmd:%s,data:%s", cmd, TableUtil.ToString(data))
    else
        handle(data)
    end
end

local function RspPlayingHandle(data)
    local cmd = data.cmd
    local handle = RspPlaying[cmd]
    if handle == nil then
        logWarn("RspPlayingHandle handle is nil cmd:%s, data:%s", cmd, TableUtil.ToString(data))
    else
        handle(data)
    end
end

local function BroadcastHandle(data)
    local cmd = data.cmd
    local handle = BroadcastS2C[cmd]
    if handle == nil then
        logWarn("BroadcastHandle handle is nil cmd:%s, data:%s", cmd, TableUtil.ToString(data))
    else
        handle(data)
    end
end

--一些带有SubCmd处理方法,一般就是固定的几个
local cmd_handles=
{
    [CMDDef.CMDPlaying] = PlayingHandle,
    [CMDDef.CMDRspPlaying] = RspPlayingHandle,
    [CMDDef.CMDBroadcast] = BroadcastHandle,
}

local function RegistCMD(handlers)
    -- body
    for protocmd, handle in pairs(handlers) do
        if CMD[protocmd] ~= nil then
            logError("RegistCMD only can regist once %s", protocmd)
        else
            CMD[protocmd] = handle
        end
    end
end

RegistCMD(cmd_handles)

function this:Init()
    is_log_message_data = AppInfo.Environment ~= EnvType.PROD
    session_index = 1
    csharp.networkMgr.msgHandle = OnRecvMsg
    last_recv_time = Time.realtimeSinceStartup
    --MessageManager.RegistCMD(cmd_handles)
end

--注册一次
function this.RegistCMD(handlers)
    RegistCMD(handlers)
end

function this.RegistCMDByName(handlers)
    for name, handle in pairs(handlers) do
        local protocmd = CMDDef[name]
        if protocmd ~= nil then
            if CMD[protocmd] ~= nil then
                logError("RegistCMDByName only can regist once %s", protocmd)
            else
                CMD[protocmd] = handle
            end
        else
            logError("RegistCMDByName protocmd is nil name:%s", name)
        end
        
    end
end

--注册游戏指令
-- function this.RegistCMDPlaying(c2s_handler, s2c_handler)
--     for protoname, handle in pairs(c2s_handler) do
--         if PlayingC2S[protoname] ~= nil then
--             logError("RegistCMDPlaying c2s only can regist once %s", protoname)
--         else
--             PlayingC2S[protoname] = handle
--         end
--     end

--     for protoname, handle in pairs(s2c_handler) do
--         if PlayingS2C[protoname] ~= nil then
--             logError("RegistCMDPlaying s2c only can regist once %s", protoname)
--         else
--             PlayingS2C[protoname] = handle
--         end
--     end
-- end

function this.RegistCMDPlaying(s2c_handler)
    for protoname, handle in pairs(s2c_handler) do
        if PlayingS2C[protoname] ~= nil then
            logError("RegistCMDPlaying s2c only can regist once %s", protoname)
        else
            if handle == nil then
                logError("RegistCMDPlaying handle is nil")
            end
            PlayingS2C[protoname] = handle
        end
    end
end

--注册广播
function this.RegistCMDBroadcast(s2c_handler)
    for protoname, handle in pairs(s2c_handler) do
        if BroadcastS2C[protoname] ~= nil then
            logError("RegistCMDBroadcast s2c only can regist once %s", protoname)
        else
            if handle == nil then
                logError("RegistCMDBroadcast handle is nil")
            end
            BroadcastS2C[protoname] = handle
        end
    end

end

--only for test
function this.GetCMD()
    return CMD
end
-- function this.GetPlayingC2S()
--     return PlayingC2S
-- end
function this.GetPlayingS2C()
    return PlayingS2C
end


function this.Reset()
end

function this.SendData(cmd, data)
    local jsonStr
    if data ~= nil then
        jsonStr = Json.encode(data)
    else
        jsonStr = Json.encode({cmd = cmd})
    end
    SendMsg(cmd, jsonStr)
end

function this.SendPlayingData(cmd, data)
    local jsonStr
    if data ~= nil then
        jsonStr = Json.encode({cmd = cmd, data = data})
    else
        jsonStr = Json.encode({cmd = cmd})
    end
    SendMsg(CMDDef.CMDPlaying, jsonStr)
end

this.SendMsg = SendMsg

-- TODO callback和超时回调，callback的过程中，调用waiting panel
-- Message Decoders ---------------------------------


--region -----------------------------------C2S process -----------------------


--endregion
--region -----------------------------------------S2C PROCESS -----------------

--endregion
return this
