--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/5/10 12:42:59
    Comment: 房间相关的管理
]]
local M = class()

NetEvt.CMDRoomReconnect = "CMDRoomReconnect"
NetEvt.CMDRoomReconnectFailed = "CMDRoomReconnectFailed"
NetEvt.CMDInGame = "CMDInGame"

--网络消息
local CMD = {}

--此模块使用到的事件定义

local _instance
--初始化
function M:Init()
    _instance = self
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun

function M:ReqInRoom(classify_id)
    log("ReqInRoom %s", classify_id)
    MessageManager.SendData(CMDDef.CMDInRoom, {classify_id = classify_id})
end

function M:ReqOutRoom()
    MessageManager.SendData(CMDDef.CMDOutRoom)
end

function M:ReqReconnect()
    MessageManager.SendData(CMDDef.CMDRoomReconnect)
end

function M:IsInGameData()
    return self.in_game_data ~= nil and not FunctionUtil.IsLuaNil(self.in_game_data.room_id)
end

function M:ClearInGameData()
    self.in_game_data = nil
end

--region --------CMD -----------------
function CMD.CMDRspInRoom(data)
    if GameModules.CheckErrorCodeOK(data.code) then
    else
        logWarn("CMDRspInRoom %s", data.message)
        CommonHelper.ShowTips(GameModules.ErrorCodeMsg(data.code))
    end
end

function CMD.CMDRspOutRoom(data)
    if GameModules.CheckErrorCodeOK(data.code) then
    else
        logWarn("CMDRspOutRoom %s", data.message)
        CommonHelper.ShowTips(GameModules.ErrorCodeMsg(data.code))
    end
end

function CMD.CMDRspRoomReconnect(data)
    local hadRoom = _instance and _instance:IsInGameData()
    if _instance ~= nil then
        _instance:ClearInGameData()
    end
    if GameModules.CheckErrorCodeOK(data.code) then
    else
        logWarn("CMDRspRoomReconnect %s", data.message)
        CommonHelper.ShowTips(GameModules.ErrorCodeMsg(data.code))
        if hadRoom then
            Event.Brocast(NetEvt.CMDRoomReconnectFailed, data)
        end
    end
end

--[[
    "classify_id":"xxxx",
    "room_type": "NLH",
    "room_id": "234234"
]]
function CMD.CMDInGame(data)
    --todo:先简单的直接重连进房间
    local self = _instance
    self.in_game_data = data
    --self:ReqReconnect()
    log("CMDInGame CMDInGame")
    Event.Brocast(NetEvt.CMDInGame, data)
end

function CMD.CMDRoomChange(data)
    
end

--[[
    断线后重新登录会收到此消息
]]
function CMD.CMDRoomReconnect(data)
    local self = _instance
    self.room_reconnect_data = data
    Event.Brocast(NetEvt.CMDRoomReconnect, data)
end

--endregion

MessageManager.RegistCMDByName(CMD)
return M
