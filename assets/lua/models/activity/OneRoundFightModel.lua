--[[
    Copyright(c) HappyWoods
    Creator     : chase
    Date        : 2023/07/05 10:43:08
    Comment:      樱花祭
]]
---@class OneRoundFightModel
local M = class()

--网络消息
local RSP = {}
--此模块使用到的事件定义
NetEvt.oneGameTaskAward = "oneGameTaskAward"--任务领取
NetEvt.oneGameTask = "oneGameTask"--任务领取
NetEvt.oneGameStore = "oneGameStore"--兑换商城
NetEvt.oneGameProductBuy = "oneGameProductBuy"--商城购买
NetEvt.oneGameSign = "oneGameSign"--一局战报名
NetEvt.oneGameCancel = "oneGameCancel"--一局战取消
NetEvt.readOneGame = "readOneGame"--一局战列表
NetEvt.receiveOneGameBonus = "receiveOneGameBonus"--一次奖励领取
---@class oneGameRankItem
---@field rank;
---@field userID;
---@field nickname;
---@field roleID;
---@field skinID;
---@field titleID;
---@field profileFrameID;
---@field model;       // 角色形态
---@field value;

---@class oneGameRankResult
---@field rankType;  // 1:一番劵排名 2：猫头鹰排名
---@field userRanks;
---@field selfRank;
NetEvt.oneGameRank = "oneGameRank"--一局战排行榜

---@class OneGameBonusInfo
---@field awardNum number
---@field num number
---@field startTime number
---@field endTime number




local _instance
--初始化
function M:Init()
    _instance = self
end

--清理
function M:Release()
    _instance = nil
    self.storeData = nil
    self.taskData = nil
    self.roomData = nil
    self.rankData = nil
    self.isRequesting = false
end

function M:ClearRankData()
    self.rankData = nil
end

function M:GetRoomData( id )
    if self.roomData ~= nil then
        for k,v in pairs(self.roomData) do
            if v.id == id then
                return v;
            end
        end
    else
        if not self.isRequesting then
            self:readOneGame();
        end
    end
end

function M:GetActivityData(index)
    local data=nil

    if self.roomData ~= nil then
        for k,v in pairs(self.roomData) do
            if k == index then
                data= v;
            end
        end
    else
        if not self.isRequesting then
            self:readOneGame();
        end
    end


    if data then
        return data.bonusInfo;
    else
        --测试数据
       --return {awardNum=5,num=3,startTime=CommonHelper.GetCurrSrvTime()-8400,endTime=CommonHelper.GetCurrSrvTime()+60}
    end
   return nil
end

function M:GetOneGameRemainTime(time)
    local remainTime = CommonHelper.GetRemainTime(time);
    local d,h,m,s = DateUtil.GetTimeStep(remainTime)
    if d >= 1 then
       return string.format(i18NStr.ONE_ROUND_TIME_LEFT1,d,h)
    elseif d<1 and h >= 1 then
        return string.format(i18NStr.ONE_ROUND_TIME_LEFT2,h,m);
    else
       return string.format(i18NStr.ONE_ROUND_TIME_LEFT3,m);
    end
end

--endregion--------------------------------------REQ---------------------------

function M:oneGameRank(type)
    local data = {rankType=type};
    HttpUtil.MjGamePost("lobbys/oneGameRank", data, RSP.oneGameRank, data)
end

function M:readOneGame()
    local data = {}
    self.isRequesting = true
    HttpUtil.MjGamePost("lobbys/readOneGame", data, RSP.readOneGame, data)
end

function M:oneGameTaskAward(activityId,taskId,taskdata)
    local data = { activityId = activityId,id=taskId}
    local req = { activityId = activityId,id=taskId,taskdata=taskdata}
    HttpUtil.MjGamePost("activity/oneGameTaskAward", data, RSP.oneGameTaskAward, req)
end

function M:oneGameTask( activityId )
    local data = {activityId=activityId}
    HttpUtil.MjGamePost("activity/oneGameTask", data, RSP.oneGameTask, data)
end

function M:oneGameStore(activityId)
    local data = { activityId=activityId}
    HttpUtil.MjGamePost("activity/oneGameStore", data, RSP.oneGameStore, data)
end

function M:oneGameProductBuy(activityId,id,num)
    local data = {activityId = activityId,id=id,num=num}
    HttpUtil.MjGamePost("activity/oneGameProductBuy", data, RSP.oneGameProductBuy, data)
end

function M:oneGameSign(id,errorBack,_scene,isFanquan)
    if _scene == nil then
        _scene = 0;
    end
    local data = {id = id, enterScene = _scene}
    local req_data = {id = id, errorBackFun = errorBack,isFanquan = isFanquan}
    HttpUtil.MjGamePost("lobbys/oneGameSign", data, RSP.oneGameSign, req_data)
end

function M:oneGameCancel(configID)
    local data = {configID = configID}
    HttpUtil.MjGamePost("lobbys/oneGameCancel", data, RSP.oneGameCancel, data)
end

function M:receiveOneGameBonus(index)
    if self.roomData ~= nil then
        for k,v in pairs(self.roomData) do
            if k == index then
                local data ={id=v.id}
                HttpUtil.MjGamePost("lobbys/receiveOneGameBonus", data, RSP.receiveOneGameBonus, data)
            end
        end
    end
end

--region-----------------------------------------RSP----------------------------
function RSP.oneGameRank(ret_data,req_data)
    if _instance.rankData == nil then
        _instance.rankData = {};
    end
    _instance.rankData[req_data.rankType] = ret_data.data;
    Event.Brocast(NetEvt.oneGameRank, ret_data.data, req_data)
end

function RSP.readOneGame(ret_data,req_data)
    _instance.isRequesting = false
    _instance.roomData = ret_data.data;
    Event.Brocast(NetEvt.readOneGame, ret_data.data, req_data)
end

function RSP.oneGameTask( ret_data,req_data )
    _instance.taskData = ret_data.result;
    Event.Brocast(NetEvt.oneGameTask, ret_data.result, req_data)
end

function RSP.oneGameTaskAward( ret_data,req_data  )
    Event.Brocast(NetEvt.oneGameTaskAward, ret_data.data, req_data)
end

function RSP.oneGameStore( ret_data,req_data )
    _instance.storeData = ret_data.result;
    Event.Brocast(NetEvt.oneGameStore, ret_data.data, req_data)
end

function RSP.oneGameProductBuy( ret_data,req_data  )
    Event.Brocast(NetEvt.oneGameProductBuy, ret_data.data, req_data)
end

function RSP.oneGameSign(ret_data,req_data )
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    ---@type LobbyModel
    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    lobbyModel:AddOneGameMatch(req_data.id,req_data.isFanquan)
    if not UIHelper.IsViewShow(UIViewDef.MatchingStatus) then
        UIHelper.ShowView(UIViewDef.MatchingStatus, true)
    end
    Event.Brocast(NetEvt.oneGameSign,ret_data.data,req_data)
end

function RSP.oneGameCancel( ret_data,req_data  )
    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    lobbyModel:CancelOneGameMatch(req_data)
    Event.Brocast(NetEvt.oneGameCancel,ret_data.data,req_data)
end

function RSP.receiveOneGameBonus( ret_data,req_data  )
    Event.Brocast(NetEvt.receiveOneGameBonus, ret_data.data, req_data)
end

--endregion--------------------------------------RSP----------------------------
return M
