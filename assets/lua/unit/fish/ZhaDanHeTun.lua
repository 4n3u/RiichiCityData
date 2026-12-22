--[[
    Copyright(c) LanwuGame
    Creator     : zhuoyin
    Date        : 2020/8/19 11:41:27
    Comment: 炸弹河豚
]]
local TimerTable = require "Common/TimerTable"
local FishBase = require "Unit/Fish/FishBase"
local Time = Time
local Ease = csharp.Ease
--Vector3重用
local cache_vec3 = Vector3.New(0, 0, 0)
local type_FishBehaviour = typeof(FishBehaviour)

local M = class(FishBase)

function M:Init(cfgID, srvData)
    local success = self.super.Init(self, cfgID, srvData)
    if success then
        if srvData.change_id ~= nil then
            self:ChangeState(srvData.change_id)
        end
    end
    return success
end

function M:StopMove(flag)
    --logError("FishShanDianMan StopMove %s", flag)
    self.super.StopMove(self, flag)
end

function M:Release()
    --logError("FishShanDianMan Release")
    if self.tweenScale ~= nil then
        self.tweenScale:Kill()
        self.tweenScale = nil
    end
    return self.super.Release(self)
end

function M:BeKill(isKillerExist, isKillBySelf)
    --logError("FishShanDianMan BeKill")
    return self.super.BeKill(self, isKillerExist, isKillBySelf)
end

--[[
    炸弹河豚变身(变大)
    S2C.fish_change
]]
function M:OnFishChange(data)
    self:ChangeState(data.change_id)
end

function M:ChangeState(change_id)
    if change_id == 1 then
        local tweenScale = self.fishTrans:DOScale(Vector3(1, 1, 1), 1)
        self.tweenScale = tweenScale
        tweenScale:SetEase(Ease.OutElastic)
        tweenScale:OnComplete(
            function()
                self.tweenScale = nil
            end
        )
    elseif change_id == 2 then
        local tweenScale = self.fishTrans:DOScale(Vector3(1.5, 1.5, 1.5), 1)
        self.tweenScale = tweenScale
        tweenScale:SetEase(Ease.OutElastic)
        tweenScale:OnComplete(
            function()
                self.tweenScale = nil
            end
        )
    end
end


return M