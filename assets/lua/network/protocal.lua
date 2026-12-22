CMDDef = 
{
    CMDHeartbeat = 0, -- 心跳
    CMDAuth = 1, --授权
    CMDUnAuth = 2, --退出授权
    CMDDisconnect = 3, --断链指令
    CMDInRoom = 4, --进房(开桌)指令
    CMDOutRoom = 5, --出房(退桌)指令
    CMDPlaying = 6, -- 游戏指令 （游戏指令json包又subcmd）
    CMDBroadcast = 7, --服务端下行指令
    CMDRoomReconnect = 8, --服务器放假重连提示
    CMDKickOut = 9, --从房间中或者已登录被踢出
    CMDRspHeartbeat = 10, --心跳响应
    CMDRspAuth = 11, --授权响应
    CMDUnAuth = 12, --退出授权响应
    CMDRspDisconnect = 13, --断链响应
    CMDRspInRoom = 14, --进房响应
    CMDRspOutRoom = 15, --退房响应
    CMDRspPlaying = 16, -- 游戏指令响应（游戏指令json包又subcmd）
    CMDRspRoomReconnect = 18, --服务房间重连提示
    CMDInGame = 21, --房间游戏中，等待用户重连
    CMDRoomChange = 22, --换桌
}

--附带的子命令(只有CMDPlaying、CMDBroadcast指令才会有),在具体的model中定义
PlayingSubCMD = 
{

}
