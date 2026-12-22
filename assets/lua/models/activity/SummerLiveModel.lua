--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/6/2 11:35:09
    Comment: 
]]
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
InternalEvt.liveDetail = "liveDetail"
InternalEvt.liveGameAward = "liveGameAward"
InternalEvt.pointTaskDetail = "pointTaskDetail"
InternalEvt.userLiveRank = "userLiveRank"
InternalEvt.liveRank = "liveRank"
InternalEvt.userLivePoint = "userLivePoint"
InternalEvt.pushChatting = "pushChatting"
InternalEvt.pointTaskAward = "pointTaskAward"
InternalEvt.liveGiveGift = "liveGiveGift"
InternalEvt.focusLive = "focusLive"
InternalEvt.cancelFocus = "cancelFocus"
InternalEvt.userIceDetail = "userIceDetail"
InternalEvt.makeIce = "makeIce"
InternalEvt.receiveIceAward = "receiveIceAward"
InternalEvt.openIceAward = "openIceAward"
InternalEvt.liveTaskProgress = "liveTaskProgress"
InternalEvt.rankAward = "rankAward"
InternalEvt.liveRedPoint = "liveRedPoint"
InternalEvt.receiveEndAward = "receiveEndAward"
InternalEvt.liveGameRank = "liveGameRank"
InternalEvt.updateLiveGame = "updateLiveGame"
InternalEvt.summerLiveGameStart = "summerLiveGameStart"
InternalEvt.summerLiveGameExit = "summerLiveGameExit"
InternalEvt.summerLiveGameReSet = "summerLiveGameReSet"
InternalEvt.userLiveGame = "userLiveGame"

local _instance
--初始化
function M:Init()
    _instance = self
    self.last_live_id = nil
    self.summer_live_data = nil
    self.ice_data = nil
    self.live_point_reward_back_data = nil
    self.reward_base_data = nil
    self.live_point_data = nil
    self.rank_reward_data = nil
    self.game_rank_data = nil
    self.user_live_data = nil
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun


--获取夏日活动主播信息
function M:GetSummerLiveData(live_id)
    if self.summer_live_data == nil then
        return nil
    end

    log("the summer live data is %s",TableUtil.ToString(self.summer_live_data))
    return self.summer_live_data[live_id]
end

--获取粉丝排行
function M:GetFanRankData()

    return self.fan_rank_data
end

--获取主播榜
function M:GetLiveRankData()
    return self.live_rank_data
end

--获取打赏统计
function M:GetLivePointData()
    return self.live_point_data
end

--获取直播任务数据
function M:GetLiveTaskData()
    return self.live_task_data
end

--打赏回馈数据
function M:GetLivePointRewardBackData(round)

    if self.live_point_reward_back_data == nil then
        return nil,self.live_point_reward_back_full_server
    end
    return self.live_point_reward_back_data[round]
end

function M:GetPointRewardBaseData()
    return self.reward_base_data 
end

--排行奖励
function M:GetRankReward()
   return self.rank_reward_data
end

function M:GetIceData()

    return self.ice_data
end

--
--获取最后一个liveId 
function M:GetLastLiveId()
    return self.last_live_id
end

function M:SetLastLiveId(id)

    self.last_live_id = id
end

function M:SetDoneViewLiveMenu()
    csharp.PlayerPrefs.SetInt(PrefsKey.VIEW_LIVE_MENU,1)
end

function M:GetIsViewLiveMenu()
    local state = csharp.PlayerPrefs.GetInt(PrefsKey.VIEW_LIVE_MENU,0)
    return state == 1
end

function M:GetGameRankData()
    return self.game_rank_data
end

function M:GetUserLiveData()
    return self.user_live_data
end

--region-----------------------------------------REQ----------------------------

--夏日活动相关

function M:liveRedPoint(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/liveRedPoint", data, RSP.liveRedPoint, data)
end

function M:liveDetail(activityId,liveId,lang,includeChatWords)
    --直播间详情
    local data = {activityId = activityId,liveId = liveId,lang = lang,includeChatWords = includeChatWords}
    HttpUtil.MjGamePost("activity/liveDetail", data, RSP.liveDetail, data)
end

function M:liveTaskProgress(activityId)
    --直播任务
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/liveTaskProgress", data, RSP.liveTaskProgress, data)
end

function M:liveGameAward(activityId,index)
    --直播任务奖励
    local data = {activityId = activityId,index = index}
    HttpUtil.MjGamePost("activity/liveGameAward", data, RSP.liveGameAward, data)
end

function M:pointTaskDetail(activityId,round)
    -- 打赏回馈详情
    local data = {activityId = activityId,round = round}
    HttpUtil.MjGamePost("activity/pointTaskDetail", data, RSP.pointTaskDetail, data)
end

function M:userLiveRank(activityId,start,limit)
    --粉丝榜
    local data = {activityId = activityId,start = start,limit = limit}
    HttpUtil.MjGamePost("activity/userLiveRank", data, RSP.userLiveRank, data)
end

function M:liveRank(activityId)
    -- 主播总榜
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/liveRank", data, RSP.liveRank, data)
end

function M:userLivePoint(activityId)
    -- 用户打赏信息
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/userLivePoint", data, RSP.userLivePoint, data)
end

function M:pushChatting(activityId,liveId,word,userId,lang)
    -- 发送弹幕
    local data = {activityId = activityId,liveId = liveId,word = word,lang = lang}
    local data2 = {activityId = activityId,liveId = liveId,word = word,userId = userId,lang = lang}
    HttpUtil.MjGamePost("activity/pushChatting", data, RSP.pushChatting, data2)
end

function M:pointTaskAward(activityId,awardIndex,isFull,round,truelyIdx)
    -- 领取打赏奖励
    local data = {activityId = activityId,awardIndex = awardIndex,isFull = isFull}
    local data2 = {activityId = activityId,awardIndex = awardIndex,isFull = isFull,round = round,truelyIdx = truelyIdx}
    HttpUtil.MjGamePost("activity/pointTaskAward", data, RSP.pointTaskAward, data2)
end

function M:liveGiveGift(activityId,liveId,giftId,num)
    -- 赠送礼物
    local data = {activityId = activityId,liveId = liveId,giftId = giftId,num = num}
    HttpUtil.MjGamePost("activity/liveGiveGift", data, RSP.liveGiveGift, data)
end

function M:focusLive(activityId,liveId)
    -- 关注直播间
    local data = {activityId = activityId,liveId = liveId}
    HttpUtil.MjGamePost("activity/focusLive", data, RSP.focusLive, data)
end

function M:cancelFocus(activityId,liveId)
    -- 取消关注直播间
    local data = {activityId = activityId,liveId = liveId}
    HttpUtil.MjGamePost("activity/cancelFocus", data, RSP.cancelFocus, data)
end

function M:userIceDetail(activityId)
    -- 用户冰淇淋进度
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/userIceDetail", data, RSP.userIceDetail, data)
end

function M:makeIce(activityId,useIceCoupon)
    -- 冰淇淋加工
    local data = {activityId = activityId,useIceCoupon = useIceCoupon}
    HttpUtil.MjGamePost("activity/makeIce", data, RSP.makeIce, data)
end

--领取冰激凌
function M:receiveIceAward(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/receiveIceAward", data, RSP.receiveIceAward, data)
end

function M:openIceAward(activityId,num)
    ----领取冰淇淋奖励
    local data = {activityId = activityId,num = num}
    HttpUtil.MjGamePost("activity/openIceAward", data, RSP.openIceAward, data)
end

function M:rankAward(activityId)

    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/rankAward", data, RSP.rankAward, data)
end

function M:receiveEndAward(activityId)

    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/receiveEndAward", data, RSP.receiveEndAward, data)
end

function M:liveGameRank(activityId)

    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/liveGameRank", data, RSP.liveGameRank, data)
end

function M:updateLiveGame(activityId,point)
    local header_str = {"h","e","l","l","o","w","o","r","l","d"}
    local end_str = {"x","d","H","A","X","U","@","%","@","{"}
    local str1 = ""
    local str2 = ""
    for k,v in pairs(header_str) do
        local w = math.random(1,#header_str)
        str1 = str1..header_str[w]
    end
    for k,v in pairs(end_str) do
        local w = math.random(1,#end_str)
        str2 = str2..end_str[w]
    end
    local base64str = FunctionUtil.BytesToBase64String(str1..point)
    local data = {activityId = activityId,score = base64str..str2}
    HttpUtil.MjGamePost("activity/updateLiveGame", data, RSP.updateLiveGame, data)
end

function M:userLiveGame(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/userLiveGame", data, RSP.userLiveGame, data)

end

--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------

function RSP.liveDetail(data,req_data)

    log("the live Detail is %s",TableUtil.ToString(data))

    if _instance.summer_live_data == nil then
        _instance.summer_live_data = {}
    end
    local liveId = data.data.liveId
    if req_data.includeChatWords == false then
        local re_data = data.data 
        if _instance.summer_live_data[liveId] then
            local old_barrage = _instance.summer_live_data[liveId].chatwords or {}
            re_data.chatwords = old_barrage
        end
        _instance.summer_live_data[liveId] = re_data
    else
        _instance.summer_live_data[liveId] = data.data
    end
    Event.Brocast(InternalEvt.liveDetail, data.data, req_data)
end


function RSP.liveTaskProgress(data,req_data)

    _instance.live_task_data = data.data

    Event.Brocast(InternalEvt.liveTaskProgress, data.data, req_data)
end

function RSP.liveGameAward(data,req_data)

    Event.Brocast(InternalEvt.liveGameAward, data.data, req_data)
end

function RSP.pointTaskDetail(data,req_data)
    local round = req_data.round
    if _instance.live_point_reward_back_data == nil then
        _instance.live_point_reward_back_data = {}
    end
    _instance.live_point_reward_back_full_server = data.data.fullTaskResult
    _instance.live_point_reward_back_data[round] = data.data.userTaskList

    --基本信息
    _instance.reward_base_data = {}
    _instance.reward_base_data.point = data.data.point
    _instance.reward_base_data.level = data.data.level
    _instance.reward_base_data.nextLevelPoint = data.data.nextLevelPoint
    Event.Brocast(InternalEvt.pointTaskDetail, data.data, req_data)
end

function RSP.userLiveRank(data,req_data)
    _instance.fan_rank_data = data.data
    Event.Brocast(InternalEvt.userLiveRank, data.data, req_data)
end


function RSP.liveRank(data,req_data)
    _instance.live_rank_data = data.data
    Event.Brocast(InternalEvt.liveRank, data.data, req_data)
end

function RSP.userLivePoint(data,req_data)

    _instance.live_point_data = data.data
    Event.Brocast(InternalEvt.userLivePoint, data.data, req_data)
end


function RSP.pushChatting(data,req_data)
    local liveId = req_data.liveId
    local live_data = _instance:GetSummerLiveData(liveId)
    local item = { userId =req_data.userId ,word = data.word}
    if live_data then
        table.insert(live_data.chatwords,item)
    end
    Event.Brocast(InternalEvt.pushChatting, data.data, req_data)
end

function RSP.pointTaskAward(data,req_data)

    Event.Brocast(InternalEvt.pointTaskAward, data.data, req_data)
end

function RSP.liveGiveGift(data,req_data)

    Event.Brocast(InternalEvt.liveGiveGift, data.data, req_data)
end

function RSP.focusLive(data,req_data)

    local liveId = req_data.liveId
    local live_data = _instance:GetSummerLiveData(liveId)
    if live_data then
        live_data.isFocus = true
    end
    Event.Brocast(InternalEvt.focusLive, data.data, req_data)
end

function RSP.cancelFocus(data,req_data)

    local liveId = req_data.liveId
    local live_data = _instance:GetSummerLiveData(liveId)
    if live_data then
        live_data.isFocus = false
    end
    Event.Brocast(InternalEvt.cancelFocus, data.data, req_data)
end

function RSP.userIceDetail(data,req_data)

    _instance.ice_data = data.data
    Event.Brocast(InternalEvt.userIceDetail, data.data, req_data)
end

function RSP.makeIce(data,req_data)

    Event.Brocast(InternalEvt.makeIce, data.data, req_data)
end

function RSP.receiveIceAward(data,req_data)

    Event.Brocast(InternalEvt.receiveIceAward, data.data, req_data)
end

function RSP.openIceAward(data,req_data)

    Event.Brocast(InternalEvt.openIceAward, data, req_data)
end

function RSP.rankAward(data,req_data)

    _instance.rank_reward_data = data.list
    Event.Brocast(InternalEvt.rankAward, data.list, req_data)
end

function RSP.liveRedPoint(data,req_data)
    local net_data = data.data
    Event.Brocast(InternalEvt.liveRedPoint, net_data, req_data)
end

function RSP.receiveEndAward(data,req_data)
    Event.Brocast(InternalEvt.receiveEndAward,data.awards)
end

function RSP.updateLiveGame(data,req_data)
    Event.Brocast(InternalEvt.updateLiveGame,data.data,req_data)
end

function RSP.userLiveGame(data,req_data)
    _instance.user_live_data = data.data
    Event.Brocast(InternalEvt.userLiveGame,data.data,req_data)
end

function RSP.liveGameRank(data,req_data)
    _instance.game_rank_data = data.data
    Event.Brocast(InternalEvt.liveGameRank,data.data)
end

--endregion--------------------------------------RSP----------------------------
return M
