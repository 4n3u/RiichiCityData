--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/8/30 15:22:23
    Comment: 
]]
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.arenaMainPageInfo = "arenaMainPageInfo"
NetEvt.arenaActPointsGainConfig = "arenaActPointsGainConfig"
NetEvt.arenaUserInfo = "arenaUserInfo"
NetEvt.arenaTalentInfo = "arenaTalentInfo"
NetEvt.arenaActivateTalent = "arenaActivateTalent"
NetEvt.arenaTaskProgress = "arenaTaskProgress"
NetEvt.arenaReceiveTaskAward = "arenaReceiveTaskAward"
NetEvt.arenaInfo = "arenaInfo"
NetEvt.arenaRoomUnfinishedInfo = "arenaRoomUnfinishedInfo"
NetEvt.arenaRoomInfo = "arenaRoomInfo"
NetEvt.arenaRoomFight = "arenaRoomFight"
NetEvt.arenaRoomQuitFight = "arenaRoomQuitFight"
NetEvt.arenaMarketInfo = "arenaMarketInfo"
NetEvt.arenaMarketBuy = "arenaMarketBuy"
NetEvt.arenaHomeTalents = "arenaHomeTalents"
NetEvt.arenaHomeUnlockTalent = "arenaHomeUnlockTalent"
InternalEvt.activity_challenge_redpoint = "activity_challenge_redpoint"
local _instance
--初始化
function M:Init()
    _instance = self
    self.task_data = nil
    self.main_page_data = nil
    self.action_point_data = nil
    self.role_data = nil
    self.arena_data = {}
    self.shop_data = {}
    self.talent_story_data = {}
    self.talent_data = nil
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun
function M:GetTaskData()
    return self.task_data
end

function M:GetMainPageData()
    return self.main_page_data
end

function M:GetActionPointData()
    return self.action_point_data
end

function M:GetRoleData()
    return self.role_data
end

function M:GetArenaData(arena_type)
    return self.arena_data[arena_type]
end

function M:GetShopData(shop_type)
    return self.shop_data[shop_type]
end

function M:GetTalentStoryData()

    return self.talent_story_data
end

function M:GetTalentData()
    return self.talent_data
end

function M:GetUnFinishInfo()
    return self.unfinished_room_info
end

function M:ClearUnFinishInfo()
    self.unfinished_room_info = nil
end

--region-----------------------------------------REQ----------------------------
-- 燃魂擂台主页信息
function M:arenaMainPageInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/arenaMainPageInfo", data, RSP.arenaMainPageInfo, data)
end

-- 获取段位战获取行动点配置
function M:arenaActPointsGainConfig(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/arenaActPointsGainConfig", data, RSP.arenaActPointsGainConfig, data)
end

-- 玩家角色信息
function M:arenaUserInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/arenaUserInfo", data, RSP.arenaUserInfo, data)
end

--  天赋信息
function M:arenaTalentInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/arenaTalentInfo", data, RSP.arenaTalentInfo, data)
end

--激活天赋
function M:arenaActivateTalent(activityId,talent)
    local data = {activityId = activityId,talent = talent}
    HttpUtil.MjGamePost("activity/arenaActivateTalent", data, RSP.arenaActivateTalent, data)
end

--试炼任务进度
function M:arenaTaskProgress(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/arenaTaskProgress", data, RSP.arenaTaskProgress, data)
end

-- 试炼任务领取奖励
function M:arenaReceiveTaskAward(activityId,id)
    local data = {activityId = activityId,id = id}
    HttpUtil.MjGamePost("activity/arenaReceiveTaskAward", data, RSP.arenaReceiveTaskAward, data)
end

--擂台信息 决斗/荣耀
function M:arenaInfo(activityId,a_type)
    local data = {activityId = activityId,type = a_type}
    HttpUtil.MjGamePost("activity/arenaInfo", data, RSP.arenaInfo, data)
end

--擂台战斗 断线重连
function M:arenaRoomUnfinishedInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/arenaRoomUnfinishedInfo", data, RSP.arenaRoomUnfinishedInfo, data)
end

--擂台战斗 战斗房间信息
function M:arenaRoomInfo(activityId,c_type,bossPhase)
    local data = {activityId = activityId,type = c_type,bossPhase = bossPhase}
    HttpUtil.MjGamePost("activity/arenaRoomInfo", data, RSP.arenaRoomInfo, data, true)
end

-- 擂台战斗 战斗
function M:arenaRoomFight(activityId, roomId, skill)
    local data = {activityId = activityId, roomId = roomId, skill = skill}
    HttpUtil.MjGamePost("activity/arenaRoomFight", data, RSP.arenaRoomFight, data, true, false, true)
end

--擂台战斗 退出战斗
function M:arenaRoomQuitFight(activityId, roomId)
    local data = {activityId = activityId,roomId = roomId}
    HttpUtil.MjGamePost("activity/arenaRoomQuitFight", data, RSP.arenaRoomQuitFight, data)
end

-- 商店信息 决斗/荣耀
function M:arenaMarketInfo(activityId,shop_type)
    local data = {activityId = activityId,type = shop_type}
    HttpUtil.MjGamePost("activity/arenaMarketInfo", data, RSP.arenaMarketInfo, data)
end

--商店信息 购买商品
function M:arenaMarketBuy(activityId,shop_type,id,num)
    local data = {activityId = activityId,type = shop_type,id = id,num = num}
    HttpUtil.MjGamePost("activity/arenaMarketBuy", data, RSP.arenaMarketBuy, data)
end

-- 家 获取可以解锁的剧情（天赋）
function M:arenaHomeTalents(activityId)
   local data = {activityId = activityId}
   HttpUtil.MjGamePost("activity/arenaHomeTalents", data, RSP.arenaHomeTalents, data)
end

-- 家 解锁剧情对应的天赋
function M:arenaHomeUnlockTalent(activityId,talent)
    local data = {activityId = activityId,talent = talent}
    HttpUtil.MjGamePost("activity/arenaHomeUnlockTalent", data, RSP.arenaHomeUnlockTalent, data)
end

--endregion--------------------------------------REQ----------------------------


--region-----------------------------------------RSP----------------------------
function RSP.arenaMainPageInfo(data,req_data)
    _instance.main_page_data = data.data
   
    Event.Brocast(NetEvt.arenaMainPageInfo, data.data, req_data)

    local res_data = data.data
    local redpoint_show = res_data.taskRedPoint or res_data.shopRedPoint or res_data.duelArenaRedPoint or res_data.gloryArenaRedPoint or res_data.homeRedPoint or res_data.talentRedPoint 
    Event.Brocast(InternalEvt.activity_challenge_redpoint,redpoint_show)
end

function RSP.arenaActPointsGainConfig(data,req_data)
    _instance.action_point_data = data.data
    Event.Brocast(NetEvt.arenaActPointsGainConfig, data.data, req_data)
end

function RSP.arenaUserInfo(data,req_data)

    _instance.role_data = data.data
    Event.Brocast(NetEvt.arenaUserInfo, data.data, req_data)
end

function RSP.arenaTalentInfo(data,req_data)
    _instance.talent_data = data.data
    Event.Brocast(NetEvt.arenaTalentInfo, data.data, req_data)
end

function RSP.arenaActivateTalent(data,req_data)
    Event.Brocast(NetEvt.arenaActivateTalent, data.data, req_data)
end

function RSP.arenaTaskProgress(data,req_data)

    _instance.task_data = data.data
    Event.Brocast(NetEvt.arenaTaskProgress, data.data, req_data)
end

function RSP.arenaReceiveTaskAward(data,req_data)

    Event.Brocast(NetEvt.arenaReceiveTaskAward, data.data, req_data)
end

function RSP.arenaInfo(data,req_data)
    local arena_type = req_data.type
    _instance.arena_data[arena_type] = data.data
    Event.Brocast(NetEvt.arenaInfo, data.data, req_data)
end

function RSP.arenaRoomUnfinishedInfo(data,req_data)
    if data.data ~= nil and data.data.has then
        _instance.unfinished_room_info = data.data
    else
        _instance.unfinished_room_info = nil
    end
    Event.Brocast(NetEvt.arenaRoomUnfinishedInfo, data.data, req_data)
end

function RSP.arenaRoomInfo(data,req_data)
    if GameModules.CheckHttpCode(data, true) then
        Event.Brocast(NetEvt.arenaRoomInfo, data.data, req_data)
    else
        Event.Brocast(NetEvt.arenaRoomInfo, data.data, req_data, true)
    end
end

function RSP.arenaRoomFight(data, req_data, is_net_error)
    if is_net_error or data.code ~= 0 then
        Event.Brocast(NetEvt.arenaRoomFight, data.data, req_data, true)
    else
        Event.Brocast(NetEvt.arenaRoomFight, data.data, req_data)
    end
end

function RSP.arenaRoomQuitFight(data,req_data)

    Event.Brocast(NetEvt.arenaRoomQuitFight, data.data, req_data)
end


function RSP.arenaMarketInfo(data,req_data)

    local shop_type = req_data.type
    _instance.shop_data[shop_type] = data.data
    Event.Brocast(NetEvt.arenaMarketInfo, data.data, req_data)
end

function RSP.arenaMarketBuy(data,req_data)

    Event.Brocast(NetEvt.arenaMarketBuy, data.data, req_data)
end

function RSP.arenaHomeTalents(data,req_data)

    _instance.talent_story_data = data.data
    Event.Brocast(NetEvt.arenaHomeTalents, data.data, req_data)
end

function RSP.arenaHomeUnlockTalent(data,req_data)
    Event.Brocast(NetEvt.arenaHomeUnlockTalent, data.data, req_data)
end

--endregion--------------------------------------RSP----------------------------

return M
