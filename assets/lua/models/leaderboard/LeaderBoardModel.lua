--[[
    Copyright(c) HappyWoods
    Creator     : Chase.chen
    Date        : 2022/5/9 19:13:08
    Comment: 
]]
---@class LeaderBoardModel
local M = class()
local Json = require "cjson"
--网络消息
local RSP = {}

NetEvt.respRankData = "respRankData";
NetEvt.respPreWeekRankData = "respPreWeekRankData";
NetEvt.checkPreWeekRankData = "checkPreWeekRankData";
NetEvt.respRankInstances = "respRankInstances";
NetEvt.respRankInstanceItems = "respRankInstanceItems";
NetEvt.respRankGroupItems = "respRankGroupItems";
NetEvt.respRankGroupUsers = "respRankGroupUsers";
local TimerTable = require "Common/TimerTable"

--此模块使用到的事件定义

local _instance
--初始化
function M:Init()
    _instance = self
    self.rankData=nil;
    self.autoSettingRankTagData = nil;
    self.autoSettingRankData = nil;
    self.preWeekData = nil;
    self.isNewRank = false;
    self.newRankScopeValue = 20220627;--兼容旧排行榜的特出处理
end

--清理
function M:Release()
	self.rankData=nil;
    self.preWeekData = nil;
    _instance = nil
end

function M:GetNormalRankDataUserIds(type1,type2)
    local rankType
    if type1 == EnumDefine.LeaderBoardMainType.RankPlayers then
        if type2 == EnumDefine.LeaderBoardSubType.RankType1 then
            rankType = EnumDefine.LeaderBoardServerType.FourPlayers_SegmentRank
        elseif type2 == EnumDefine.LeaderBoardSubType.RankType2 then
            rankType = EnumDefine.LeaderBoardServerType.ThreePlayers_SegmentRank
        end
    --[[elseif type1 == EnumDefine.LeaderBoardMainType.ThreePlayers then
        if type2 == EnumDefine.LeaderBoardSubType.RankType1 then
            rankType = EnumDefine.LeaderBoardServerType.ThreePlayers_SegmentRank
        elseif type2 == EnumDefine.LeaderBoardSubType.RankType2 then
            rankType = EnumDefine.LeaderBoardServerType.ThreePlayers_RValueRank
        end]]
    elseif type1 == EnumDefine.LeaderBoardMainType.OneFan then
        if type2 == EnumDefine.LeaderBoardSubType.RankType2 then
            rankType = EnumDefine.LeaderBoardServerType.OneFan_Three
        elseif type2 == EnumDefine.LeaderBoardSubType.RankType1 then
            rankType = EnumDefine.LeaderBoardServerType.OneFan_Four
        end
    end
    return self.rankDataUserIds[rankType]
end

function M:GetCurImgFillAmount()
    return self.curImgFillAmount or 1
end

function M:SetCurImgFillAmount(value)
    self.curImgFillAmount = value
end

function M:TyrStartRefreshCDTimer()
    if self.fillTimerTable == nil then
        self.fillTimerTable = TimerTable.new()
    end
    self.fillTimerTable:Append(self.OnRefreshCDTimer, 0.1, -1, self)
end

function M:OnRefreshCDTimer()
    local curImgFillAmount = self:GetCurImgFillAmount()
    if curImgFillAmount >= 1 then
        self.fillTimerTable:Clear()
        self.fillTimerTable = nil
        return
    end
    self.curImgFillAmount = self.curImgFillAmount + 1/50
end

--公用方法
--%@modle_public_fun

--region-----------------------------------------REQ----------------------------
--[[--排行榜请求
{
  "kind": 5,-- 排行榜类型
  "scope": 1,--榜单周期域[1周，2月]
  "index": 0,--【0本周 -1上周】
  "skip": 0,--数据起始位置
  "limit": 30--读取多少条
}
]]
function M:getRankList(kind,scope,index,skip,limit)
    local data = {kind = kind,scope=scope,index=index,skip=skip,limit=limit}
    HttpUtil.MjGamePost("activity/readRanks", data, RSP.respRankList, data);
end

function M:checkRankList(kind,scope,index,skip,limit)
    local data = {kind = kind,scope=scope,index=index,skip=skip,limit=limit}
    HttpUtil.MjGamePost("activity/readRanks", data, RSP.respCheckRankList, data);
end

function M:readRankInstances()
    local data = {}
    HttpUtil.MjGamePost("activity/readRankInstances", data, RSP.respRankInstances, data);
end

function M:readRankInstanceItems(rankID,skip,limit)
    local data = {rankID=rankID,skip=skip,limit=limit}
    HttpUtil.MjGamePost("activity/readRankInstanceItems", data, RSP.respRankInstanceItems, data);
end

function M:readRankGroupItems(rankID,skip,limit)
    local data = {rankID=rankID,skip=skip,limit=limit}
    HttpUtil.MjGamePost("activity/readRankGroupItems", data, RSP.respRankGroupItems, data);
end

function M:readRankGroupUsers(rankID,skip,limit,groupID)
    local data = {rankID=rankID,skip=skip,limit=limit,groupID=groupID}
    print("readRankGroupUsers ",rankID,groupID);
    HttpUtil.MjGamePost("activity/readRankGroupUsers", data, RSP.respRankGroupUsers, data);
end


--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------
--[[
data:
	kind: 当前榜单类型
	scope: 当前榜单周期域
	items: 榜单项
		rank: 排名，从1开始
		userID: 用户ID
		nickname: 用户昵称
		roleID: 角色ID
		skinID: 皮肤ID
		titleID: 称号ID
		level: 段位等级(作用于段位榜单)
		value: 榜单值. 段位榜为pt值, R值榜为R值，一番榜为 第一名回数
		alphaValue: 目前只用于段位榜单，用于记录pt值的上线(升级值)
	selfItem: 当前用户所在榜单值，rank < 0则不在榜单中，结构同items子项
]]
function RSP.respRankList( data, req_data )
	Configuration.filter_role_list(data.data.items, 10001)
	Configuration.filter_skin_list(data.data.items, 0)
	Configuration.filter_title_list(data.data.items, 0)
	local kind = req_data.kind;
	if _instance ~= nil then
		if _instance.rankData == nil then
			_instance.rankData = {};
		end
		if req_data.index == 0 then
			_instance.rankData[kind] = data.data;
            if _instance.rankDataUserIds == nil then
                _instance.rankDataUserIds = {};
            end
            _instance.rankDataUserIds[kind] = {}
            for i,data in pairs(data.data.items)do
                table.insert(_instance.rankDataUserIds[kind],data.userID)
            end
		else
			_instance.preWeekData = data.data;
		end
	end
	print("respRankList ",Json.encode(data),Json.encode(req_data));
	if req_data.index == 0 then
		Event.Brocast(NetEvt.respRankData, data.data, req_data);
	else
		Event.Brocast(NetEvt.respPreWeekRankData, data.data, req_data);
	end
end

function RSP.respCheckRankList( data, req_data )
--	print("respCheckRankList ",Json.encode(data),Json.encode(req_data));
	Event.Brocast(NetEvt.checkPreWeekRankData, data.data, req_data);
end

--[[
{
    "code": 0,
    "message": "ok",
    "data": [
        {
            "gameScope": {
                "allLevels": false,
                "levels": [
                  {
                    "stageType": 1,
                    "round": 1,
                  }
                ],
                "playerCount": 0
            },
            "rankID": "cdcdaua3a4ck7p6ncmh0:cdcdaua3a4ck7p6ncmhg",
            "scope": 1,
            "settlmentCount": 0,
            "settlmentKind": 1,
            "showCount": 100,
            "subRanks": [],
            "tabIcon": "icon",
            "tabName": "tab-cn",
            "title": "title-cn",
            "titleBg": "bg"
        },
        {
            "gameScope": {
                "allLevels": true,
                "levels": [],
                "playerCount": 0
            },
            "rankID": "cdcf1bi3a4cjvo4nvbc0:cdcf1bi3a4cjvo4nvbcg",
            "scope": 2,
            "settlmentCount": 0,
            "settlmentKind": 2,
            "showCount": 100,
            "subRanks": [
                {
                    "rankID": "cdcf1bi3a4cjvo4nvbc0:cdcf1bi3a4cjvo4nvbcg_g",
                    "showCount": 100
                }
            ],
            "tabIcon": "",
            "tabName": "gg",
            "title": "gg",
            "titleBg": ""
        }
    ]
}
]]
function RSP.respRankInstances( data, req_data )
	print("respRankInstances ",Json.encode(data),Json.encode(req_data));
    _instance.autoSettingRankTagData = data.data;
	Event.Brocast(NetEvt.respRankInstances, data.data, req_data);
end

function RSP.respRankInstanceItems( data, req_data )
	print("respRankInstanceItems ",Json.encode(data),Json.encode(req_data));
    if _instance.autoSettingRankData == nil then
        _instance.autoSettingRankData = {};
    end
    _instance.autoSettingRankData[req_data.rankID] = data.data;
	Event.Brocast(NetEvt.respRankInstanceItems, data.data, req_data);
end

function RSP.respRankGroupUsers( data, req_data )
	print("respRankGroupUsers ",Json.encode(data),Json.encode(req_data),req_data.rankID,req_data.groupID);
    _instance.autoSettingRankData[req_data.rankID].groupData[req_data.groupID] = data.data;
	Event.Brocast(NetEvt.respRankGroupUsers, data.data, req_data);
end

function RSP.respRankGroupItems( data, req_data )
	print("respRankGroupItems ",Json.encode(data),Json.encode(req_data));
    if _instance.autoSettingRankData == nil then
        _instance.autoSettingRankData = {};
    end
    _instance.autoSettingRankData[req_data.rankID] = {data=data.data,groupData={}};
    
	Event.Brocast(NetEvt.respRankGroupItems, data.data, req_data);
end




--endregion--------------------------------------RSP----------------------------
return M
