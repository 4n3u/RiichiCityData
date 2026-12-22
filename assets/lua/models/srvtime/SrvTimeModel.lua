local SrvTimeModel = class()

local os = os
local Time = Time

local _instance
function SrvTimeModel:Init()
    _instance = self

    self.lastSyncSrvTime = os.time()
    self.localTimeAtLastSync = Time.realtimeSinceStartup
    self.timeDiff = 0
end

function SrvTimeModel:Release()
    _instance = nil
end

function SrvTimeModel:SetDiff(diff)
    self.timeDiff = diff
end

-- 初始服务器时间
function SrvTimeModel:InitSrvTime(serverTime)
    self.lastSyncSrvTime = serverTime
    self.localTimeAtLastSync = Time.realtimeSinceStartup
end

-- 校正服务器时间
function SrvTimeModel:AdjustSrvTime(srvTime)
    self.lastSyncSrvTime = srvTime
    self.localTimeAtLastSync = Time.realtimeSinceStartup
    print("AdjustSrvTime ",srvTime);
end

--获取当前同步后的时间秒-----
function SrvTimeModel:GetCurrentTime()
    local tmpCurrTime = self.lastSyncSrvTime + Time.realtimeSinceStartup- self.localTimeAtLastSync

    return tmpCurrTime
end

function SrvTimeModel:GetRemainTime(endTime)
    return endTime - self:GetCurrentTime()
end

-- 客户端向服务端请求同步时间
function SrvTimeModel:SendMsg_ServerTimeRequest()
    local msg = {}
    msg.client_time = math.ceil(Time.realtimeSinceStartup * 1000)
    msg.client_time_s = tostring(os.time())
    MessageManager.SendData("req_server_time", msg)
end

return SrvTimeModel
