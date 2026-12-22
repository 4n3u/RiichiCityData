--[[
    Copyright(c) LanwuGame
    Creator     : lgb
    Date        : 2020/9/25 14:21:27
    Comment: 房间暂停流程（在程序切换至后台时、切换至此流程、这样可以不处理暂停时间收到的消息、避免在暂停时
    其他的玩家同步消息过多而表现混乱）
]]
local ProceRoomPause = class()

function ProceRoomPause:Init()
end

function ProceRoomPause:OnEnter()
    log("ProceRoomPause:OnEnter")
end

function ProceRoomPause:OnExit()
    log("ProceRoomPause:OnExit")
end

function ProceRoomPause:Release()

end

return ProceRoomPause
