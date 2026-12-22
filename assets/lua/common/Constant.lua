--[[
--  Description: 常量定义
    NetEvt 网络消息事件枚举
    InternalEvt 模块通信事件枚举

--]]
--网络消息， 用C2S_  S2C_ 作为前缀区分属于c2s/s2c
NetEvt = {
    --------网络状态----------
    -- 网络消息到达
    NET_CMD_PING_BACK = "NET_CMD_PING_BACK",
    -- 心跳回包
    NET_CMD_HINTMSG = "NET_CMD_HINTMSG",
}

--游戏内部消息, 具体定义在各个模块的model中
InternalEvt = {}


-- 设备类型
const = {}
const.os_type = {
    default = 0,
    android = 1,
    ios = 2,
    win = 3,
    webgl = 4,
    mac = 5,
    linux=6,
}

const.os_type_name = {
    [const.os_type.default] = "default",
    [const.os_type.android] = "android",
    [const.os_type.ios] = "ios",
    [const.os_type.win] = "pc",
    [const.os_type.webgl] = "WebGL",
    [const.os_type.mac] = "mac",
    [const.os_type.linux] = "linux",
}

const.chat = {
    voice_frequency = 22050,--44100,
}

const.android_request_code = {
    micro_phone_permission = 100001,
}

GM = {
    varibleType=-1,
    tableType = -1,
}

