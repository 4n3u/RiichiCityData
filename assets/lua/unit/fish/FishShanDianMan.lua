local TimerTable = require "Common/TimerTable"
local FishBase = require "Unit/Fish/FishBase"
local Time = Time
--Vector3重用
local cache_vec3 = Vector3.New(0, 0, 0)
local type_FishBehaviour = typeof(FishBehaviour)

local M = class(FishBase)

function M:Init(cfgID, srvData)
    return self.super.Init(self, cfgID, srvData)
end

function M:StopMove(flag)
    --logError("FishShanDianMan StopMove %s", flag)
    self.super.StopMove(self, flag)
end

function M:Release()
    --logError("FishShanDianMan Release")
    return self.super.Release(self)
end

function M:BeKill(isKillerExist, isKillBySelf)
    --logError("FishShanDianMan BeKill")
    return self.super.BeKill(self, isKillerExist, isKillBySelf)
end

return M