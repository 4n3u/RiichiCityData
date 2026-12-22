--[[
    Description: 鱼对象生成器，用来控制生成不同的鱼
    qianyu
]]
local FishBase = require "Unit/Fish/FishBase"
local FishShanDianMan = require "Unit/Fish/FishShanDianMan"
local ZhaDanHeTun = require "Unit/Fish/ZhaDanHeTun"
local FishQiLin = require "Unit/Fish/FishQiLin"
local FishDragon = require "Unit/Fish/FishDragon"

local FishFactroy = {}
local this = FishFactroy

-- 鱼的id对应的控制脚本
local fishID2FishClass = {
    [28] = FishShanDianMan,
    [88] = FishShanDianMan,
    [30] = ZhaDanHeTun,
    [32] = FishQiLin, --麒麟
    [90] = ZhaDanHeTun,
    [36] = FishDragon,
}

function FishFactroy.Create(fishData)
    local tmpFishClass = fishID2FishClass[fishData.id]
    tmpFishClass = tmpFishClass or FishBase
    local tmpFishInstance = tmpFishClass.new()
    local tmpIsSucceed = tmpFishInstance:Init(fishData.id, fishData)

    return tmpIsSucceed, tmpFishInstance
end

return FishFactroy
