--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/9/3 14:45:11
    Comment: 比赛
]]
---@class MatchModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.createSelfBuild   = "createSelfBuild"
NetEvt.readSelfList      = "readSelfList"
NetEvt.enterSelfBuild    = "enterSelfBuild"
NetEvt.readySelfBuild    = "readySelfBuild"
NetEvt.leaveSelfBuild    = "leaveSelfBuild"
NetEvt.collectSelfBuild  = "collectSelfBuild"
NetEvt.changeSelfCfg     = "changeSelfCfg"
NetEvt.resetSelfMatch    = "resetSelfMatch"
NetEvt.getSelfManageInfo = "getSelfManageInfo"
NetEvt.kickSelfUser      = "kickSelfUser"

NetEvt.getSelfRank      = "getSelfRank"
NetEvt.selfRankDetailV2 = "selfRankDetailV2"
NetEvt.selfTeamDetail   = "selfTeamDetail"

NetEvt.readOfficialMatch = "readOfficialMatch"
NetEvt.signOfficialMatch = "signOfficialMatch"
NetEvt.readyOfficialNext = "readyOfficialNext"

NetEvt.selfIdentityInfo = "selfIdentityInfo"
NetEvt.manageSelfUser   = "manageSelfUser"
NetEvt.allocateSelfUser = "allocateSelfUser"
NetEvt.clearSelfPaiPu   = "clearSelfPaiPu"
NetEvt.controlSelfRoom  = "controlSelfRoom"
NetEvt.setRankType      = "setRankType"
NetEvt.exportSelfRank   = "exportSelfRank"

--大奖赛
NetEvt.readTimingMatch = "readTimingMatch"
NetEvt.signTimingMatch = "signTimingMatch"
NetEvt.readyTimingNext = "readyTimingNext"
NetEvt.timingRank      = "timingRank"
NetEvt.lastTimingRank  = "lastTimingRank"
---
NetEvt.cancelMatchReady      = "cancelMatchReady"
NetEvt.addClientRobot        = "addClientRobot"
NetEvt.addSelfTableConfig    = "addSelfTableConfig"
NetEvt.delSelfTableConfig    = "delSelfTableConfig"
NetEvt.updateSelfTableConfig = "updateSelfTableConfig"
NetEvt.getSelfTableConfig    = "getSelfTableConfig"
NetEvt.selfTableConfigList   = "selfTableConfigList"

--自动包名官方赛
InternalEvt.auto_sign_office_match = "auto_sign_office_match"
--自建赛搜索
InternalEvt.on_self_build_search = "on_self_build_search"
--界面关闭， 部分跳转过来的界面需要恢复背景音乐
InternalEvt.on_tournament_office_close = "on_tournament_office_close"

InternalEvt.cancelAllMatch          = "cancelAllMatch"
InternalEvt.hideMatchStatusView     = "hideMatchStatusView"
InternalEvt.showMatchStatusView     = "showMatchStatusView"
InternalEvt.cancleTaiwanMajongStage = "cancleTaiwanMajongStage"
InternalEvt.checkExraCloseMatch     = "checkExraCloseMatch"
InternalEvt.cancelSeventeenStage    = "cancelSeventeenStage"

--新加
NetEvt.readSelfTeamConfig = "readSelfTeamConfig"
NetEvt.addSelfTeamConfig  = "addSelfTeamConfig"
NetEvt.selfTeamDetail     = "selfTeamDetail"
NetEvt.getSelfMatchRule   = "getSelfMatchRule"
NetEvt.selfMatchRuleByID  = "selfMatchRuleByID"
NetEvt.selfRemindPrepare  = "selfRemindPrepare"
NetEvt.delSelfBuild       = "delSelfBuild"
NetEvt.selfOnlineInfo     = "selfOnlineInfo"


local _instance
--初始化
function M:Init()
    _instance                       = self
    self.cur_select_idx             = 1
    self.isKickout                  = false
    self.table_configs              = {}
    self.catch_rules                = {}
    self.show_office_matching_scene = true
    self.be_delete_data             = nil
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun
function M:GetShowOfficeMatchingScene()
    return self.show_office_matching_scene
end

function M:SetShowOfficeMatchingScene(flag)
    self.show_office_matching_scene = flag
end

function M:SetCurSelectIdx(idx)
    self.cur_select_idx = idx
end

function M:GetCurSelectIdx()
    return self.cur_select_idx
end

function M:GetBuildListData()
    return self.build_list_data
end

function M:GetMyBuildListData()
    return self.my_build_list
end

function M:GetRecommonBuildListData()
    return self.recommon_build_list or {}
end

function M:IsBuildListDataEnd()
    return self.is_build_data_end
end

function M:ClearBuildListData()
    self.build_list_data = nil
    self.is_build_data_end = false
end

function M:GetCurBuildData()
    return self.cur_enter_build_data
end

function M:GetCurBuildUserData()
    return self.cur_build_users_data
end

function M:GetOfficeListData()
    return self.office_list_data
end

function M:GetGrandPrixData( ... )
    return self.grandprix_list_data
end

function M:GetGrandPrixLastRankData( ... )
    return self.grandPrixLastRankData;
end

--记录临时结束信息
function M:SetTempRoomOverData(data)
    self.temp_room_over_data = data
end

function M:GetTempRoomOverData()
   return self.temp_room_over_data
end

function M:GetBuildIdentityData(matchID)
    if self.build_user_identity_list == nil then
        return
    end
    return self.build_user_identity_list[matchID]
end

--获取报名的大奖赛数据
function M:GetGrandPrixDataByOfficialId(officialID)
     if self.grandprix_list_data ~= nil then
        for k,v in pairs(self.grandprix_list_data) do
            if officialID == v.officialID then
                return v;
            end
        end
    end
end

--是否有大奖赛报名
function M:GetGrandPrixSignState( ... )
    if self.grandprix_list_data ~= nil then
        local serverTime = CommonHelper.GetCurrSrvTime();
        for k,v in pairs(self.grandprix_list_data) do
            if serverTime < v.startTime then
                if v.isSign == true then
                    return true;
                end
            end
        end
    end
    return false;
end

function M:GetRuleInfo()

    local datas = {
        title = i18NStr.TOURNAMENT_NAME_1,
        tabs = {i18NStr.HELP_TOURNAMENT_TAB3_2,i18NStr.HELP_TOURNAMENT_TAB4,i18NStr.ai_study_ctounament_discription_tab},
        contents = {
            {
              {
                content = i18NStr.HELP_TOURNAMENT_TAB3_TEXT
              }
            },
            {
                {
                    title = i18NStr.HELP_TOURNAMENT_TAB4_TITLE1,
                },
                {
                    content = i18NStr.HELP_TOURNAMENT_TAB4_TITLE1_TEXT,
                },
                {
                    title = i18NStr.HELP_TOURNAMENT_TAB4_TITLE2,
                },
                {
                    content = i18NStr.HELP_TOURNAMENT_TAB4_TITLE2_TEXT,
                },
                {
                    title = i18NStr.HELP_TOURNAMENT_TAB4_TITLE3,
                },
                {
                    content = i18NStr.HELP_TOURNAMENT_TAB4_TITLE3_TEXT,
                },
                {
                    title = i18NStr.HELP_TOURNAMENT_TAB4_TITLE4,
                },
                {
                    content = i18NStr.HELP_TOURNAMENT_TAB4_TITLE4_TEXT,
                },
                {
                    title = i18NStr.HELP_TOURNAMENT_TAB4_TITLE5,
                },
                {
                    content = i18NStr.HELP_TOURNAMENT_TAB4_TITLE5_TEXT,
                },
                {
                    title = i18NStr.HELP_TOURNAMENT_TAB4_TITLE6,
                },
                {
                    content = i18NStr.HELP_TOURNAMENT_TAB4_TITLE6_TEXT,
                },
            },
            {
                {
                    content = i18NStr.ai_study_ctounament_discription_text
                }
            }
        }
    }
    return datas
end

--大奖赛是否30min内马上开始
function M:GetGrandPrixSignStartWarning( ... )
     if self.grandprix_list_data ~= nil then
        local serverTime = CommonHelper.GetCurrSrvTime();
        for k,v in pairs(self.grandprix_list_data) do
            if serverTime < v.startTime then
                if v.isSign == true then
                    if v.startTime > serverTime and v.startTime - serverTime <= 30*60 then
                        return true,v.startTime;
                    end
                end
            end
        end
    end
    return false;
end

function M:GetBuildIdentityDataList()
    local data = self:GetBuildIdentityData(self.cur_enter_build_data.matchID)
    if data ~= nil then
        local identity_list = {
            [1] = {},
            [2] = {},
            [3] = {}
        }
        --identity
        --EnumDefine.SelfIdentity.Invite
        for _, d in ipairs(data) do
            table.insert(identity_list[d.identity], d)
        end
        return identity_list
    end
end


function M:GetTableConfigs()

    return self.table_configs
end

function M:GetCurMatchTabType()
    if self.curTabType == nil then
        self.curTabType = 1
    end
    return self.curTabType
end

function M:SetCurMatchTabType(curTabType)
    self.curTabType = curTabType
end

function M:GetCatchRule(player_count,mode)
    local key = self:GetCacheKey(player_count,mode)
    return self.catch_rules[key]
end

function M:GetCacheKey(player_count,game_mode)
    if game_mode == nil then
        game_mode = 0
    end
    local key = string.format("%s_%s",player_count,game_mode)
    return key
end

function M:GetLastCreateRule()
    local last_time = -1
    local last_rule = nil
    local rule_4 = self.catch_rules["4_0"]
    local rule_3 = self.catch_rules["3_0"]
    local rule_2 = self.catch_rules["2_1"]
    local rule_4_1 = self.catch_rules["4_3"]

    if rule_4_1 then
        last_rule = rule_4_1
    end
    if rule_2 then
        last_rule = rule_2
    end

    if rule_3  then
        last_rule = rule_3
    end

    if rule_4 then
        last_rule = rule_4
    end  
    return last_rule
end


function M:SetCacheMatchBeDel(data)
    self.be_delete_data = data
end

function M:GetCacheMatchBeDel(data)
    return self.be_delete_data
end

function M:PopDelTip()
    local data = self.be_delete_data
    if data == nil then
        return
    end
    local name = data.selfName or ""
    local msg = string.format(i18NStr.TOURNAMENT_DELETE_SUCCESS_TIPS,name)
    UIHelper.ShowView(UIViewDef.CommonConfirm,msg,nil,nil,nil,nil,nil,false,true)
    self.be_delete_data = nil
end
--region-----------------------------------------REQ----------------------------
--[[
    struct MatchInfo {
        0 require string name;                                          // 比赛名称
        1 require long startTime;                                       // 赛事开始时间
        2 require long endTime;                                         // 赛事结束时间
        3 require string briefIntroduction;                             // 简介               
        4 require bool isPublic;                                        // 是否公开
        5 require int enterRulesType;                                   // 进入规则类型 1:无限制 2：密码进入 3：审核进入
        6 require string enterPassWord;                                 // 进入密码 
        7 require int matchRulesType;                                   // 匹配规则类型 1：随机匹配 2：指定匹配 3：高级匹配
        8 require int playerCount;                                      // 玩家数量    
        9 require int round;                                            // 回合类型 1：东风战 2：东南战 3：一局
        10 require int operFixedTime;                                   // 操作固定时间
        11 require int operVarTime;                                     // 操作异变时间
        12 require bool isConvenientTips;                               // 是否存在便捷提示         
        13 require long initialPoints;                                  // 初始点数 
        14 require long fristReqPoints;                                 // 一位必要点数(该选项代表在有南入/西入规则下，首位需要达到多少分值)
        15 require bool isNanXiRu;                                      // 是否能南入或者西入
        16 require bool isKnock;                                        // 是否击飞
        17 require vector<PenaltyInfo> penaltyInfo;                     // 罚符信息
        18 require vector<int> orderPoints;                             // 顺位马
        19 require bool isTopReward;                                    // 是否有头名赏
        20 require bool isYiFa;                                         // 是否有一发规则 
        21 require int numRedCard;                                      // 赤宝牌数量
        22 require bool isGangLiDora;                                   // 是否有杠里宝
        23 require bool isGangDora;                                     // 是否有杠宝
        24 require bool isLiDora;                                       // 是否允许翻里宝
        25 require bool isGangOpen;                                     // 是否有杠完即开规则
        26 require bool isNineCards;                                    // 九种九牌流局是否开启
        27 require bool isFourWinds;                                    // 四风连打流局是否开启
        28 require bool isFourGang;                                     // 四杠散了流局是否开启
        29 require bool isFourRiichi;                                   // 四家立直流局（对应三人玩法，为三家立直）是否开启
        30 require bool isThreeHe;                                      // 三家和了流局（对应三人玩法，一炮双响）是否开启
        31 require bool isLastHeEnd;                                    // 是否和牌终局
        32 require bool isLastTingEnd;                                  // 是否听牌终局
        33 require bool isQieShang;                                     // 是否有切上满贯玩法
        34 require bool isCutOff;                                       // 是否允许头跳
        35 require bool isAddUpYakuman;                                 // 是否累计役满
        36 require bool isMultipleYakuman;                              // 是否计算多倍役满
        37 require bool isGangPay;                                      // 是否有大明杠包牌规则
        38 require bool isPayYakuman;                                   // 是否有役满包牌规则
        39 require bool isQiangGang;                                    // 国士是否允许抢杠 
        40 require bool isRenHe;                                        // 是否能人和
        41 require bool isOfficial;                                     // 是否官方赛事
        42 require int  type;                                           // 赛事类型
        43 require long minimumPoints;                                  // 返点
    };
]]
function M:createSelfBuild(info)
    HttpUtil.MjGamePost("lobbys/createSelfBuild", {info = info}, RSP.createSelfBuild,info,true)
    CommonHelper.GameLogEvent(EnumDefine.LogEventID.CreateBuild)
end

--[[
    读取自建赛列表MatchTagType
]]
function M:readSelfList(tagType, id, skip, limit, name,search)
    if not search then
        self.build_list_data = nil
    end
    local data = {tagType = tagType, id = id , skip = skip, limit = limit, name = name}
    HttpUtil.MjGamePost("lobbys/readSelfList", data, RSP.readSelfList, data)
end

function M:readSelfListContinue(tagType)
    local skip = 0
    if self.build_list_data ~= nil then
        skip = #self.build_list_data
    end
    local data = {tagType = tagType, skip = skip, limit = 20}
    HttpUtil.MjGamePost("lobbys/readSelfList", data, RSP.readSelfList, data)
end

--[[
    进入自建赛
    is_from_room:客戶端用到,根據此標記顯示不同的密碼錯誤提示
]]
function M:enterSelfBuild(id, password, is_from_room)
    local data = {id = id , password = password}
    HttpUtil.MjGamePost("lobbys/enterSelfBuild", data, RSP.enterSelfBuild, {id = id , password = password, is_from_room = is_from_room}, true)
end

function M:addClientRobot( index )
    local data = {}
    HttpUtil.MjGamePost("users/addClientRobot", data, RSP.addClientRobot, {table_idx=index}, true)
end

--[[
    准备自建赛
]]
function M:readySelfBuild(matchID, isCancel)
    local data = {matchID = matchID , isCancel = isCancel}
    HttpUtil.MjGamePost("lobbys/readySelfBuild", data, RSP.readySelfBuild, data)
end

--[[
    离开自建赛
]]
function M:leaveSelfBuild(matchID)
    local data = {matchID = matchID}
    HttpUtil.MjGamePost("lobbys/leaveSelfBuild", data, RSP.leaveSelfBuild, data)
end

--[[
    收藏自建赛
]]
function M:collectSelfBuild(matchID, isCancel)
    local data = {matchID = matchID, isCancel = isCancel}
    HttpUtil.MjGamePost("lobbys/collectSelfBuild", data, RSP.collectSelfBuild, data)
end

--[[Def
    改变自建赛配置
]]
function M:changeSelfCfg(Info, matchID)
    local data = {matchID = matchID, Info = Info}
    HttpUtil.MjGamePost("lobbys/changeSelfCfg", data, RSP.changeSelfCfg, data,true)
end

--[[
    重置自建赛
]]
function M:resetSelfMatch(matchID)
    local data = {matchID = matchID}
    HttpUtil.MjGamePost("lobbys/resetSelfMatch", data, RSP.resetSelfMatch, data)
end

--[[
    自建赛管理信息
]]
function M:getSelfManageInfo(matchID)
    local data = {matchID = matchID}
    HttpUtil.MjGamePost("lobbys/getSelfManageInfo", data, RSP.getSelfManageInfo, data)
end

function M:kickSelfUser(userID, matchID)
    local data = {userID = userID, matchID = matchID}
    HttpUtil.MjGamePost("lobbys/kickSelfUser", data, RSP.kickSelfUser, data)
end

-- --废弃
-- function M:getSelfRank(classifyID, matchID)
--     local data = {classifyID = classifyID, matchID = matchID}
--     HttpUtil.MjGamePost("stats/getSelfRank", data, RSP.getSelfRank, data)
-- end

function M:getSelfRank(classifyID,matchID,isTeamMatch,isUserRankType,rankType,continuousX)
    local data = {classifyID = classifyID, matchID = matchID,isTeamMatch = isTeamMatch,isUserRankType = isUserRankType, rankType = rankType,continuousX = continuousX}
    HttpUtil.MjGamePost("stats/getSelfRankV2", data, RSP.getSelfRank, data)
end

function M:selfRankDetailV2(classifyID, userID , teamID,matchID)
    local data = {classifyID = classifyID, userID = userID , teamID = teamID,matchID = matchID}
    HttpUtil.MjGamePost("stats/selfRankDetailV2", data, RSP.selfRankDetailV2, data)
end

function M:selfTeamDetail(classifyID, userID ,matchID, teamID)
    local data = {classifyID = classifyID, userID = userID ,matchID = matchID, teamID = teamID}
    HttpUtil.MjGamePost("stats/selfTeamDetail", data, RSP.selfTeamDetail, data)
end

--官方賽
function M:readOfficialMatch(lang)
    local data = {lang = lang}
    HttpUtil.MjGamePost("lobbys/readOfficialMatch", data, RSP.readOfficialMatch)
end

function M:signOfficialMatch(officialID, isCancel)
    local data = {officialID = officialID, isCancel = isCancel}
    HttpUtil.MjGamePost("lobbys/signOfficialMatch", data, RSP.signOfficialMatch, data)
    if isCancel then
        CommonHelper.GameLogClickBtn(EnumDefine.LogBtnID.CancleOffice, officialID)
    else
        CommonHelper.GameLogClickBtn(EnumDefine.LogBtnID.StartOffice, officialID)
    end
    
end

function M:readyOfficialNext(officialID, matchID, matchStage)
    local data = {officialID = officialID, matchID = matchID, matchStage = matchStage}
    HttpUtil.MjGamePost("lobbys/readyOfficialNext", data, RSP.readyOfficialNext, data)
end

--[[
    自建赛 人员管理信息
]]
function M:selfIdentityInfo(matchID)
    local data = {matchID = matchID}
    HttpUtil.MjGamePost("lobbys/selfIdentityInfo", data, RSP.selfIdentityInfo, data)
end

function M:manageSelfUser(userType, matchID, isReset, usersID, isAdd)
    local data = {userType = userType, matchID = matchID, isReset = isReset, usersID = usersID, isAdd = isAdd}
    HttpUtil.MjGamePost("lobbys/manageSelfUser", data, RSP.manageSelfUser, data, true)
end

function M:allocateSelfUser(usersID, matchID, table_idx, initPoints)
    local data = {usersID = usersID, matchID = matchID, table_idx = table_idx, initPoints = initPoints}
    HttpUtil.MjGamePost("lobbys/allocateSelfUser", data, RSP.allocateSelfUser, data, true)
end

function M:clearSelfPaiPu(roomID, matchID, isClear, paiPuId)
    local data = {roomID = roomID, matchID = matchID, isClear = isClear, paiPuId = paiPuId}
    HttpUtil.MjGamePost("lobbys/clearSelfPaiPu", data, RSP.clearSelfPaiPu, data)
end

--[[
    type:1:暂停  2:再开 3:终止
]]
function M:controlSelfRoom(type, roomID, matchID)
    local data = {type = type, roomID = roomID, matchID = matchID}
    HttpUtil.MjGamePost("lobbys/controlSelfRoom", data, RSP.controlSelfRoom, data)
end

--[[
    设置自建赛排名方式
    rankType:1：合计总分。2：获取一位分数
]]
function M:setRankType(matchID, rankType, continuousX)
    local data = {matchID = matchID, rankType = rankType, continuousX = continuousX}
    HttpUtil.MjGamePost("lobbys/setRankType", data, RSP.setRankType, data)
end


function M:exportSelfRank(email,matchID,classifyID,lang,matchName,continuousMax,format)

    local data = {email = email, matchID = matchID,classifyID = classifyID,lang = lang,matchName = matchName,continuousMax = continuousMax,format = format}
    HttpUtil.MjGamePost("stats/exportSelfRank", data, RSP.exportSelfRank, data)
end

--大奖赛
function M:readTimingMatch( )
    local data = {}
    HttpUtil.MjGamePost("lobbys/readTimingMatch", data, RSP.readTimingMatch)
end

--报名大奖赛
function M:signTimingMatch(timingID,isCancel,signItemID,errorBack)
    local data = {timingID=timingID,isCancel=isCancel,signItemID=signItemID}
    local req_data = {timingID=timingID,isCancel=isCancel,signItemID=signItemID,errorBackFun =errorBack }
    HttpUtil.MjGamePost("lobbys/signTimingMatch", data, RSP.signTimingMatch,req_data)
end

function M:readyTimingNext(timingID,matchID)
    local data = {timingID=timingID,matchID=matchID}
    HttpUtil.MjGamePost("lobbys/readyTimingNext", data, RSP.readyTimingNext)
end

function M:timingRank( timingID,matchID )
    local data = {timingID=timingID,matchID=matchID}
    HttpUtil.MjGamePost("lobbys/timingRank", data, RSP.timingRank)
end

function M:lastTimingRank( timingID )
    local data = {timingID=timingID}
    HttpUtil.MjGamePost("lobbys/lastTimingRank", data, RSP.lastTimingRank)
end

function M:addSelfTableConfig(matchID,tableConfigs,name)
    local param = tableConfigs
    if #tableConfigs <= 0 then
        param = Json.null
    end
    local data = {matchID = matchID,tableConfigs = param ,name = name}
    HttpUtil.MjGamePost("lobbys/addSelfTableConfig", data, RSP.addSelfTableConfig,data)
end

function M:delSelfTableConfig(matchID,configID)
    local data = {matchID = matchID,configID = configID}
    HttpUtil.MjGamePost("lobbys/delSelfTableConfig", data, RSP.delSelfTableConfig,data)
end

function M:updateSelfTableConfig(matchID,configID,tableConfigs,name)
    local data = {matchID = matchID,configID = configID,tableConfigs = tableConfigs,name = name}
    HttpUtil.MjGamePost("lobbys/updateSelfTableConfig", data, RSP.updateSelfTableConfig,data)
end

function M:getSelfTableConfig(matchID,configID,importWay)
    local data = {matchID = matchID,configID = configID,importWay = importWay}
    HttpUtil.MjGamePost("lobbys/getSelfTableConfig", data, RSP.getSelfTableConfig,data)
end

function M:selfTableConfigList(matchID)
    local data = {matchID = matchID}
    HttpUtil.MjGamePost("lobbys/selfTableConfigList", data, RSP.selfTableConfigList,data)
end

function M:addSelfTeamConfig(matchID,teamList)
    local data = {matchID = matchID,teamList = teamList}
    HttpUtil.MjGamePost("lobbys/addSelfTeamConfig", data, RSP.addSelfTeamConfig,data)
end

function M:readSelfTeamConfig(matchID)
    local data = {matchID = matchID}
    HttpUtil.MjGamePost("lobbys/readSelfTeamConfig", data, RSP.readSelfTeamConfig,data)
end

function M:getSelfMatchRule()
    local data = {}
    HttpUtil.MjGamePost("lobbys/getSelfMatchRule", data, RSP.getSelfMatchRule,data)
end

function M:startMortalAIGame(activityId )
    local data={activityId=activityId}
    HttpUtil.MjGamePost("lobbys/startMortalAIGame",data,RSP.startMortalAIGame,data)
end

--自建赛开赛通知
function M:PopMatchStartNotice(data)
    local tip = i18NStr.CUSTOM_MATCH_PREPARE_TIPS
    UIHelper.ShowView(UIViewDef.CommonConfirm,tip,nil,nil,nil,nil,nil,false,true,nil,nil,true)
end

function M:selfMatchRuleByID(matchID)
    local data = {matchID = matchID}
    HttpUtil.MjGamePost("lobbys/selfMatchRuleByID",data,RSP.selfMatchRuleByID,data)
end

function M:selfRemindPrepare(matchID,userIDs)
    local data = {matchID = matchID,userIDs =userIDs }
    HttpUtil.MjGamePost("lobbys/selfRemindPrepare",data,RSP.selfRemindPrepare,data)
end

function M:delSelfBuild(matchID)
    local data = {matchID = matchID}
    HttpUtil.MjGamePost("lobbys/delSelfBuild",data,RSP.delSelfBuild,data)
end


function M:selfOnlineInfo(matchID)
    local data = {matchID = matchID}
    HttpUtil.MjGamePost("lobbys/selfOnlineInfo",data,RSP.selfOnlineInfo,data)
end


--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------
function RSP.createSelfBuild(ret_data,req_data)

    Event.Brocast(NetEvt.createSelfBuild, ret_data)
    if GameModules.CheckHttpCode(ret_data,false) then
        CommonHelper.GameLogEvent(EnumDefine.LogEventID.CreateBuildSuccess)
    end
end

function RSP.readSelfList(ret_data, req_data)
    local self = _instance
    local tagType = req_data.tagType

    if tagType == EnumDefine.MatchTagType.SelfBuild and req_data.id == nil and req_data.name == nil then
        if req_data.skip == 0 then
            self.build_list_data = ret_data.data
        else
            if self.build_list_data == nil then
                self.build_list_data = ret_data.data
            else
                for _, info in ipairs(ret_data.data) do
                    table.insert(self.build_list_data, info)
                end
            end
        end
        
        self.is_build_data_end = req_data.limit > #ret_data.data
        -- self.is_build_data_end = true
    elseif tagType == EnumDefine.MatchTagType.My and req_data.id == nil and req_data.name == nil then
        self.my_build_list = ret_data.data
    elseif tagType == EnumDefine.MatchTagType.Find then

    elseif tagType == EnumDefine.MatchTagType.Recommend and req_data.id == nil and req_data.name == nil then
        self.recommon_build_list = ret_data.data
    end
    Event.Brocast(NetEvt.readSelfList, tagType, ret_data.data, req_data)
end

--[[
       struct EnterSelfInfo {
        0 require int rank;                     // 自建赛排名
        1 require int roomSize;                 // 自建赛参加的房间数量
        2 require int lateTotalScore;           // 最近的得分总和
        3 require vector<int> lateRoomRank;     // 最近房间排名列表
        4 require MatchInfo matchInfo;          // 自建赛信息 
        5 require int onlineSize;               // 在线人数
    }
]]
function RSP.enterSelfBuild(ret_data, req_data)
    local self = _instance
    if ret_data.code ~= 0 then
        --提示錯誤碼
        --207密碼錯誤
        if ret_data.code == 207 and req_data.is_from_room then
            --提示密碼已經變更
            if req_data.password ~= nil and req_data.password ~= "" then
                --變更密碼
                CommonHelper.ShowTips(i18NStr.TOURNAMENT_ERROR_PASSWORD_CHANGE)
            else
                --新加密碼
                CommonHelper.ShowTips(i18NStr.TOURNAMENT_ERROR_PASSWORD_CHANGE2)
            end
            return
        end

        local msg = i18NStr["error_code_" .. ret_data.code]
        if msg ~= nil then
            CommonHelper.ShowTips(msg)
        else
            logError("http_error_code_cfg is nil ret_data:%s", TableUtil.ToString(ret_data))
        end
        return
    end
    self.cur_enter_build_data = ret_data.data

    Event.Brocast(NetEvt.enterSelfBuild, ret_data.data, req_data)
end

function RSP.addClientRobot( ret_data, req_data )
    Event.Brocast(NetEvt.addClientRobot, ret_data.data, req_data)
end

function RSP.readySelfBuild(ret_data, req_data)
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    local self = _instance
    Event.Brocast(NetEvt.readySelfBuild, ret_data.data, req_data)
end

function RSP.leaveSelfBuild(ret_data, req_data)
    Event.Brocast(NetEvt.leaveSelfBuild, req_data.matchID)
end

function RSP.collectSelfBuild(ret_data, req_data)
    local self = _instance
    self.cur_enter_build_data.isCollect = not req_data.isCancel
    Event.Brocast(NetEvt.collectSelfBuild, req_data.matchID, req_data)
end

function RSP.changeSelfCfg(ret_data, req_data)

    if GameModules.CheckHttpCode(ret_data,false) then
        local self = _instance
        self.cur_enter_build_data.match_info = req_data.Info
    end

    Event.Brocast(NetEvt.changeSelfCfg,ret_data)
end

function RSP.resetSelfMatch(ret_data, req_data)
    Event.Brocast(NetEvt.resetSelfMatch)
end

function RSP.getSelfManageInfo(ret_data, req_data)
    local self = _instance
    self.cur_build_users_data = ret_data.data
    Event.Brocast(NetEvt.getSelfManageInfo, ret_data.data)
end

function RSP.kickSelfUser(ret_data, req_data)
    local self = _instance
    Event.Brocast(NetEvt.kickSelfUser, ret_data.data, req_data)
end

function RSP.getSelfRank(ret_data, req_data)
    local self = _instance
    self.cur_build_rank_data = ret_data.data
    Event.Brocast(NetEvt.getSelfRank, ret_data.data, req_data)
end

function RSP.selfRankDetailV2(ret_data, req_data)
    local self = _instance
    Event.Brocast(NetEvt.selfRankDetailV2, ret_data.data)
end

function RSP.selfTeamDetail(ret_data, req_data)
    local self = _instance
    Event.Brocast(NetEvt.selfTeamDetail, ret_data.data)
end


function  RSP.readOfficialMatch(ret_data)
    local self = _instance
    self.office_list_data = ret_data.data
    Event.Brocast(NetEvt.readOfficialMatch, ret_data.data)
end

---------大奖赛-------------
--[[
        0  require  int                                 matchJoinNum;  // 比赛的人数
        1  require  int                                 signNum;       // 已经报名的人数
        2  require  bool                                isSign;        // 玩家是否报名
        3  require  string                              officialID;    // 官方赛ID
        4  require int                                 qualifiedNum;  // 每局晋级人数
        5  require int                                 matchStage;    // 官方赛阶段（打几轮）
        6  require vector<officialRankAward>           rankAwardList; // 排名奖励
        7 require long                                 startTime;     // 开始时间
        8 require long                                 signUpStartTime;   // 报名开始时间
        9 require long                                 signUpEndTime;     // 报名结束时间
        10 require vector<commontars::ItemBriefInfo>   signItemList;  // 报名物品列表
        11 require int                                 period;        // 1：每周
        12 require int                                 signTimes;     // 报名次数
]]
function RSP.readTimingMatch( ret_data )
    local self = _instance
    local sortFun = function ( room1,room2 )
        local room1Item = room1.signItemList[1];
        local room2Item = room2.signItemList[1];
        if room1.startTime < room2.startTime then
            return true;
        end
        if room1.startTime > room2.startTime then
            return false;
        end
        if room1.startTime == room2.startTime then
            if room1Item.itemID == EnumDefine.VirtualItemID.Coin and room2Item.itemID ~= EnumDefine.VirtualItemID.Coin then
                return true;
            else
                return false;
            end
        end 
        return room1.startTime < room2.startTime;
    end
    table.sort(ret_data.data,sortFun);
    self.grandprix_list_data = ret_data.data
    Event.Brocast(NetEvt.readTimingMatch, ret_data.data)
end

function RSP.signTimingMatch( ret_data,req_data )
   local self = _instance
   if ret_data.code == 0 then
        local grindPrix = self:GetGrandPrixDataByOfficialId(req_data.timingID)
        if grindPrix ~= nil then
            grindPrix.signNum = ret_data.data.signCount
            grindPrix.isSign = not req_data.isCancel
            if ret_data.data.signTimes ~= nil then
                grindPrix.signTimes = ret_data.data.signTimes
            end
        end
   end
   Event.Brocast(NetEvt.signTimingMatch, ret_data.data,req_data)
end

function RSP.readyTimingNext( ret_data )
   Event.Brocast(NetEvt.readyTimingNext, ret_data.data)
end

function RSP.timingRank( ret_data )
    local self = _instance
    self.grandPrixRankData = ret_data.data
    Event.Brocast(NetEvt.timingRank, ret_data.data)
end

function RSP.lastTimingRank( ret_data )
    local self = _instance
    self.grandPrixLastRankData = ret_data.data
    Event.Brocast(NetEvt.lastTimingRank, ret_data.data)
end
-----------------------------------------

function RSP.signOfficialMatch(ret_data, req_data)
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    local self = _instance
    Event.Brocast(NetEvt.signOfficialMatch, ret_data.data, req_data)
end

function RSP.readyOfficialNext(ret_data, req_data)
    local self = _instance
    Event.Brocast(NetEvt.readyOfficialNext, ret_data.data, req_data)
end

function RSP.selfIdentityInfo(ret_data, req_data)
    local self = _instance
    if self ~= nil then
        if self.build_user_identity_list == nil then
            self.build_user_identity_list = {}
        end
        self.build_user_identity_list[req_data.matchID] = ret_data.data
    end
    Event.Brocast(NetEvt.selfIdentityInfo, ret_data.data, req_data)
end

function RSP.manageSelfUser(ret_data, req_data)
    local self = _instance
    if GameModules.CheckHttpCode(ret_data, true) then
        CommonHelper.ShowTips(i18NStr.BUILD_EDIT_SUCESS_TIPS)
    end
    Event.Brocast(NetEvt.manageSelfUser, ret_data.data, req_data, ret_data.code)
end

function RSP.allocateSelfUser(ret_data, req_data)
    local self = _instance
    GameModules.CheckHttpCode(ret_data, true)
    Event.Brocast(NetEvt.allocateSelfUser, ret_data.data, req_data, ret_data.code)
end

function RSP.clearSelfPaiPu(ret_data, req_data)
    Event.Brocast(NetEvt.clearSelfPaiPu, ret_data.data, req_data)
end

function RSP.controlSelfRoom(ret_data, req_data)
    Event.Brocast(NetEvt.controlSelfRoom, ret_data.data, req_data)
end

function RSP.setRankType(ret_data, req_data)
    Event.Brocast(NetEvt.setRankType, ret_data.data, req_data)
end

function RSP.exportSelfRank(ret_data,req_data)
    Event.Brocast(NetEvt.exportSelfRank, ret_data.data, req_data)
end

function RSP.addSelfTableConfig(ret_data,req_data)
    Event.Brocast(NetEvt.addSelfTableConfig, ret_data.data, req_data)
end

function RSP.delSelfTableConfig(ret_data,req_data)

    local self = _instance 
    local new_list = {}
    for k,v in pairs(self.table_configs or {}) do
        if v.configID ~= req_data.configID then
            table.insert(new_list,v)
        end
    end
    self.table_configs = new_list
    Event.Brocast(NetEvt.delSelfTableConfig, ret_data, req_data)
end

function RSP.updateSelfTableConfig(ret_data,req_data)
    Event.Brocast(NetEvt.updateSelfTableConfig, ret_data, req_data)
end

function RSP.getSelfTableConfig(ret_data,req_data)
    Event.Brocast(NetEvt.getSelfTableConfig, ret_data.data, req_data)
end

function RSP.selfTableConfigList(ret_data,req_data)
    local self = _instance 
    self.table_configs = ret_data.data
    Event.Brocast(NetEvt.selfTableConfigList, ret_data.data, req_data)
end

function RSP.readSelfTeamConfig(ret_data,req_data)
    Event.Brocast(NetEvt.readSelfTeamConfig, ret_data.data, req_data)
end

function RSP.getSelfMatchRule(ret_data,req_data)
    _instance.catch_rules = {}
    for k,v in pairs(ret_data.data or {}) do
        local key = _instance:GetCacheKey(v.playerCount,v.GameMode)
        _instance.catch_rules[key] = v 
    end
    Event.Brocast(NetEvt.getSelfMatchRule, ret_data.data, req_data)
end


function RSP.addSelfTeamConfig(ret_data,req_data)
    Event.Brocast(NetEvt.addSelfTeamConfig, ret_data.data, req_data)
end

function RSP.startMortalAIGame(ret_data,req_data)
    if GameModules.CheckHttpCode(ret_data,false) then

    end
end

function RSP.selfMatchRuleByID(ret_data,req_data)
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    Event.Brocast(NetEvt.selfMatchRuleByID,ret_data.data,req_data)
end

function RSP.selfRemindPrepare(ret_data,req_data)
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    Event.Brocast(NetEvt.selfRemindPrepare,ret_data.data,req_data)
end

function RSP.delSelfBuild(ret_data,req_data)
    if not GameModules.CheckHttpCode(ret_data, true) then
        return
    end
    CommonHelper.ShowTips(i18NStr.TOURNAMENT_DELETE_SUCCESS)
    Event.Brocast(NetEvt.delSelfBuild,ret_data.data,req_data)
end

function RSP.selfOnlineInfo(ret_data,req_data)
    Event.Brocast(NetEvt.selfOnlineInfo,ret_data.data,req_data)
end


--endregion--------------------------------------RSP----------------------------

return M
