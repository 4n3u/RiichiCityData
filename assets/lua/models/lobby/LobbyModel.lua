--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/5/17 11:05:54
    Comment: 大厅相关
]]
---@class LobbyModel
local M = class()
local RSP = {}
local TimerTable = require "Common/TimerTable"
--此模块使用到的事件定义
NetEvt.readStageClassifies                      = "readStageClassifies"
NetEvt.startStage                               = "startStage"
NetEvt.cancelStage                              = "cancelStage"
NetEvt.readCommandGame                          = "readCommandGame"
NetEvt.commandGameSign                          = "commandGameSign"
NetEvt.commandGameCancel                        = "commandGameCancel"
NetEvt.commandGameConfig                        = "commandGameConfig"
NetEvt.getRobotMatchRule                        = "getRobotMatchRule"
NetEvt.updateRobotMatchRule                     = "updateRobotMatchRule"
NetEvt.createAndStartRobotMatch                 = "createAndStartRobotMatch"
NetEvt.readTwStageClassifies                    = "readTwStageClassifies"
NetEvt.startTwStage                             = "startTwStage"
NetEvt.cancelTwStage                            = "cancelTwStage"
--隐牌战
NetEvt.hideCardGameConfig   = "hideCardGameConfig"
NetEvt.readHideCardGame     = "readHideCardGame"
NetEvt.hideCardGameSign     = "hideCardGameSign"
NetEvt.hideCardGameCancel   = "hideCardGameCancel"
NetEvt.hideCardGameRank     = "hideCardGameRank"


InternalEvt.receive_normal_reward_list          = "receive_normal_reward_list"
InternalEvt.taiwan_match_game_open_state_change = "taiwan_match_game_open_state_change"

local idx_to_statge_cfg = 
{
    [1] = {stageType = 1, round = 1},
    [2] = {stageType = 1, round = 2},
    [3] = {stageType = 2, round = 1},
    [4] = {stageType = 2, round = 2},
    [5] = {stageType = 3, round = 1},
    [6] = {stageType = 3, round = 2},
    [7] = {stageType = 4, round = 1},
    [8] = {stageType = 4, round = 2},
}

local function GetMatchItemIdx(stageType, round)
    for idx, cfg in ipairs(idx_to_statge_cfg) do
        if cfg.stageType == stageType and cfg.round == round then
            return idx
        end
    end
    logError("GetMatchItemIdx stageType:%s, round:%s", stageType, round)
end

local function GetMatchItemInPage(stageType, round)

    local aim_idx = nil
    for idx, cfg in ipairs(idx_to_statge_cfg) do
        if cfg.stageType == stageType and cfg.round == round then
            aim_idx = idx
            break
        end
    end

    if aim_idx <= 2 then

        return 1,aim_idx
    else
        local root_idx = math.floor(aim_idx / 2) + (aim_idx % 2)
        local child_idx = aim_idx - (root_idx - 1) * 2
        return root_idx,child_idx
    end
end

local function IndexToItem(aim_idx)

    if aim_idx <= 2 then
        return 1,aim_idx
    else
        local root_idx = math.floor(aim_idx / 2) + (aim_idx % 2)
        local child_idx = aim_idx - (root_idx - 1) * 2
        return root_idx,child_idx
    end
end


local _instance
--初始化
function M:Init()
    _instance = self
    self.matching_status = 
    {
        [3] = {},
        [4] = {},
    }
    self.mahjongStudyPkMatchDatas = {}
    self.bleedMahjongMatchStatusData = {}
    self.memoryMahjongMatchStatusData = {}
    self.rewardsReceiveList = {};
    self:ResetMatchingStatus()
    self.timerTable = TimerTable.new()
    self.tw_matching_status = {}
    self.hidden_war_matching_status = {}
    self.cache_match_rank_data = nil
    Event.AddSelfListener(self, InternalEvt.receive_normal_reward_list, self.OnRewardViewClose)
end

--清理
function M:Release()
    if  self.timerTable then
        self.timerTable:Clear();
        self.timerTable = nil;
    end
    Event.RemoveSelfListener(self);
    _instance = nil
end

function M:SetCacheMatchRankData(rank_info_list)

    self.cache_match_rank_data = rank_info_list
end

function M:GetCacheMatchRankData()
    return self.cache_match_rank_data
end

function M:OnRewardViewClose()
    ---@type LobbyModel
    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby);
    local next = lobbyModel:GetNextRewardsList();
    if next then
        self.timerTable:Append(function()
            UIHelper.ShowView(UIViewDef.Reward, next.rewards, next.call_back, next.title_res)
        end,0.1,1)
    end
end

function M:AddRewardsList(rewards,call_back,title_res,isConvertTitle)
    table.insert(self.rewardsReceiveList,{rewards=rewards,call_back=call_back,title_res=title_res,isConvertTitle=isConvertTitle});
end

function M:ConsumeRewardsList()
    if self.rewardsReceiveList and #self.rewardsReceiveList>=1 then
        table.remove(self.rewardsReceiveList,1);
    end
end

function M:GetNextRewardsList()
    if self.rewardsReceiveList and #self.rewardsReceiveList>=1 then
        return self.rewardsReceiveList[1];
    end
    return nil;
end

function M:GetIdxToStageCfg()
    return idx_to_statge_cfg
end

function M:GetMatchItemIdxFun()
    return GetMatchItemIdx
end

function M:GetMatchItemInPageFun()
    return GetMatchItemInPage
end


function M:IndexToItemFun()
    return IndexToItem
end

--公用方法
--%@modle_public_fun

function M:GetLockStatus()
    return self.lock_status 
end

function M:SetLockStatus(status)
    self.lock_status = status
end

function M:ResetMatchingStatus()
    for _ , status in pairs(self.matching_status) do
        for i = 1, 8 do
            status[i] = {is_matching = false, start_time = 0}
        end
    end
    self:ResetYouYouMahjongMatch()
    self:ResetSeventeenMatch()
    self:ResetAK2PMatch()
    self:ResetTaiwanMahjongMatch()
    self:ResetCommandGameMatch()
    self:ResetMemoryMahjongMatch()
    self:ResetPurgatoryMatch()
    self:ResetOneGameMatch()
    self:ResetTwMatch()
    self:ResetHiddenMatch()
end

--添加延时匹配队列
function M:AddDelayQueueStage(classifyID)
    local matchStatus = self:GetSingleMatchingStatusByID(classifyID)
    if matchStatus == nil then

        local classiflesData = self:GetStageTwClassifies()
        if classiflesData == nil then
            return
        end
        local one_data = classiflesData[1]
        if one_data == nil then
            return
        end

        if one_data.id == classifyID then
                
            if self.tw_matching_status[classifyID] == nil then
                self.tw_matching_status[classifyID] = {id = classifyID,is_matching = false,is_tw = true}  
            end
            
            for _ , status_info in pairs(self.tw_matching_status) do
                if status_info.id == classifyID then
                    matchStatus = status_info
                    break
                end
            end

            if matchStatus then
                matchStatus.is_matching = true
                matchStatus.is_delay = true
                matchStatus.id = classifyID
            end
        end
    else
        matchStatus.is_matching = true
        matchStatus.is_delay = true
        matchStatus.classifyID = classifyID
    end
end

function M:StartMarchFromDelayQueue()
    for _ , status_info in pairs(self.matching_status) do
        for i, status in ipairs(status_info) do
            if status.is_matching and status.is_delay then
                status.is_delay = nil
                self:startStage(status.classifyID)
            end
        end
    end

    for _ , status_info in pairs(self.tw_matching_status) do
        if status_info.is_matching and status_info.is_delay then
            status_info.is_delay = nil
            self:startTwStage(status_info.id)
        end
    end
end

function M:GetMatchingStatus()
    return self.matching_status
end

function M:GetSingleMatchingStatusByID(classifyID)
    local stage_info
    for _, info in ipairs(self.stageClassifiles) do
        if info.id == classifyID then
            stage_info = info
            break
        end
    end

    if stage_info ~= nil then
        local idx = GetMatchItemIdx(stage_info.stageType, stage_info.round)
        local status = self.matching_status[stage_info.playerCount][idx]
        return status
    else
        -- logError("can't find stage_info %s", TableUtil.ToString(self.stageClassifiles))
    end
end

function M:IsMatching()
    for _, status in pairs(self.matching_status) do
        for _, info in ipairs(status) do
            if info.is_matching then
                return true
            end
        end
    end
    return false
end

function M:IsMatchingAll()
    local isMatchFlag = false
    for _, status in pairs(self.matching_status) do
        for _, info in ipairs(status) do
            if info.is_matching then
                isMatchFlag = true
                break
            end
        end
    end

    --额外加载智雀学院匹配
    if self:IsMahjongStudyMatch() then
        isMatchFlag = true
    end


    --额外加载血流麻将的匹配
    if self:IsBleedMahjongMatch() then
        isMatchFlag = true
    end

    --额外加载悠悠麻将的匹配
    if self:IsYouYouMahjongMatch() then
        isMatchFlag = true
    end
    --额外加载十七步的匹配
    local seventeenMatchStatusDatas = self:GetSeventeenStatus()
    for _, matching_info in pairs(seventeenMatchStatusDatas or {}) do
        if matching_info.is_matching then
            isMatchFlag = true
            break
        end
    end
    --额外加载AK二麻的匹配
    local ak2PMatchStatusData = self:GetAK2PStatus()
    if ak2PMatchStatusData and ak2PMatchStatusData.is_matching then
        isMatchFlag = true
    end
    --额外加载台麻的匹配
    local taiwanMajongMatchStatusDatas = self:GetTaiwanMahjongStatus()
    for _, matching_info in pairs(taiwanMajongMatchStatusDatas or {}) do
        if matching_info.is_matching then
            isMatchFlag = true
            break
        end
    end
    --额外加载指令战的匹配
    local commandGameStatusData = self:GetCommandGameStatus()
    if commandGameStatusData and commandGameStatusData.is_matching then
        isMatchFlag = true
    end

    local purgatory = self:GetPurgatoryMatchStatus()
    if purgatory and purgatory.is_matching then
        isMatchFlag = true
    end
    return isMatchFlag
end


function M:CancleAllStage()
    local matching_status = self:GetMatchingStatus()
    if matching_status ~= nil then
        for player_count, status in pairs(matching_status) do
            for __, matching_info in ipairs(status) do
                if matching_info.is_matching then
                    local stage_data = self:GetStageDataByIdx(__, player_count)
                    self:cancelStage(stage_data.id)
                end
            end
        end
    end
    
    --额外取消智雀学院匹配
    local mahjongStudyMatchStatusData = self:GetMahjongStudyStatus()
    if mahjongStudyMatchStatusData and #mahjongStudyMatchStatusData > 0  then
        local args = {}
        for k,v in pairs(mahjongStudyMatchStatusData or {}) do
            if v.is_matching then
                table.insert(args,v.configID)
            end
        end
        if #args > 0 then
            local mahjongStudyModel = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
            mahjongStudyModel:mjPracticeBattleCancelMatch(args)
        end
    end

    --额外取消一局战玩法的匹配
    local is_onegame_matching,onegame_match_list =  self:IsOneGameMatch()
    if is_onegame_matching then
        ---@type OneRoundFightModel
        local oneRoundFightModel = GameModules.ModelMgr:GetModel(EModelType.OneRoundFightModel)
        for k,v in pairs(onegame_match_list or {}) do
            oneRoundFightModel:oneGameCancel(v.configID)
        end
    end

    --额外取消血流玩法的匹配
   local is_bleed_matching,bleed_match_list = self:IsBleedMahjongMatch()
   if is_bleed_matching then
       local bleedMahjongModel = GameModules.ModelMgr:GetModel(EModelType.BleedMahjongModel)
       for k,v in pairs(bleed_match_list or {}) do
           bleedMahjongModel:bleedingGameCancel(v.matchID,v.configID,v.chang_ci)
       end
   end     
   
    --额外取消悠悠麻将的匹配
    local youYouMahjongMatchStatusData = self:GetYouYouMahjongStatus()
    if youYouMahjongMatchStatusData and youYouMahjongMatchStatusData.is_matching then
        ---@type YouYouMahjongModel
        local youYouMahjongModel = GameModules.ModelMgr:GetModel(EModelType.YouYouMahjongModel)
        youYouMahjongModel:unoGameCancel(youYouMahjongMatchStatusData.matchID, youYouMahjongMatchStatusData.configID)
    end
    --额外取消十七步的匹配
    local seventeenMatchStatusData = self:GetSeventeenStatus()
    for _, matching_info in pairs(seventeenMatchStatusData or {}) do
        if matching_info.is_matching then
            ---@type SeventeenModel
            local seventeenModel = GameModules.ModelMgr:GetModel(EModelType.SeventeenModel)
            seventeenModel:seventeenGameCancel(matching_info.matchID, matching_info.configID)
        end
    end
    --额外取消AK二麻的匹配
    local ak2pMatchStatusData = self:GetAK2PStatus()
    if ak2pMatchStatusData and ak2pMatchStatusData.is_matching then
        ---@type AK2PModel
        local ak2PModel = GameModules.ModelMgr:GetModel(EModelType.AK2PModel)
        ak2PModel:akGameCancel(ak2pMatchStatusData.matchID,ak2pMatchStatusData.configID)
    end
    --额外取消台麻的匹配
    local taiwanMajongMatchStatusDatas = self:GetTaiwanMahjongStatus()
    for _, matching_info in pairs(taiwanMajongMatchStatusDatas or {}) do
        if matching_info.is_matching then
            local taiwanMahjongModel = GameModules.ModelMgr:GetModel(EModelType.TaiwanMahjongModel)
            taiwanMahjongModel:taiwanGameCancel(matching_info.matchID,matching_info.configID)
        end
    end
    --额外取消指令战的匹配
    local commandGameStatusData = self:GetCommandGameStatus()
    if commandGameStatusData and commandGameStatusData.is_matching then
        self:commandGameCancel(commandGameStatusData.matchID,commandGameStatusData.configID)
    end
    --额外取消炼狱逃杀的匹配
    local purgatory = self:GetPurgatoryMatchStatus()
    if purgatory and purgatory.is_matching then
        GameModules.ModelMgr:GetModel(EModelType.KJGameModel):purgatoryGameCancel(purgatory.configID)
    end
end

function M:GetStageClassifies()
    return self.stageClassifiles
end

function M:GetStageUserInfo()
    return self.stage_user_info
end

function M:GetStageTwClassifies()
    return self.stageTwClassifiles
end

function M:GetStageTwUserInfo()
    return self.stage_tw_user_info
end


function M:GetMatchingStatusByIdx(idx, player_count)
    local stage_cfg = idx_to_statge_cfg[idx]
    if stage_cfg == nil then
        logError("GetStageDataByIdx stage_cfg is nil idx :%s", idx)
        return
    end
    for playerCount, info in pairs(self.matching_status) do
        for matching_idx,data in pairs(info) do
            if matching_idx == idx and playerCount == player_count then
                return data
            end
        end
    end
end


function M:GetStageDataByIdx(idx, player_count)
    local stage_cfg = idx_to_statge_cfg[idx]
    if stage_cfg == nil then
        logError("GetStageDataByIdx stage_cfg is nil idx :%s", idx)
        return 
    end
    local stageType = stage_cfg.stageType
    local round = stage_cfg.round
    for _, data in ipairs(self.stageClassifiles) do
        if data.stageType == stageType and data.round == round and data.playerCount == player_count then
            return data
        end
    end
end

--[[
    Broadcast 服务器主动推送,由于金币不足等原因匹配失败
]]
function M:OnStageCancle(data)
    local statusData = self:GetSingleMatchingStatusByID(data.classifyID)
    if statusData ~= nil then
        statusData.is_matching = false
    end
    Event.Brocast(NetEvt.cancelStage, true, data.classifyID)
end

--[[
    读取段位场房间分类
]]
function M:readStageClassifies(from_match)
    --local readStageClassifies_url = string.format("%s/lobbys/readStageClassifies", AppInfo.GetWebUrl())
    --HttpUtil.PostByDefaultHeader(readStageClassifies_url, nil, RSP.readStageClassifies)
    local data = {from_match = from_match}
    HttpUtil.MjGamePost("lobbys/readStageClassifies", nil, RSP.readStageClassifies, data, true)
end

--[[
    开始段位场匹配
]]
function M:startStage(classifyID)
    --local startStage_url = string.format("%s/lobbys/startStage", AppInfo.GetWebUrl())
    local data = {classifyID = classifyID}
    --HttpUtil.MjGamePost(startStage_url, data, RSP.startStage, data, true, false)
    --HttpUtil.PostByDefaultHeader(startStage_url, {classifyID = classifyID}, RSP.startStage, classifyID)
    HttpUtil.MjGamePost("lobbys/startStage", data, RSP.startStage, classifyID, true)
    CommonHelper.GameLogClickBtn(EnumDefine.LogBtnID.StartRank, classifyID)
end

function M:cancelStage(classifyID)
    local statusData = self:GetSingleMatchingStatusByID(classifyID)
    if statusData and statusData.is_matching and statusData.is_delay then
        --因犯规而排队延时，取消时不需要通知服务端
        statusData.is_delay = nil
        statusData.is_matching = false
        if not self:IsMatching() then
            local creditSystemModel = GameModules.ModelMgr:GetModel(EModelType.CreditSystemModel)
            creditSystemModel:stopViolation()
        end
        Event.Brocast(NetEvt.cancelStage, true, classifyID)
        return
    end
    local stage_info  = GameModules.ModelMgr:GetModel(EModelType.Broadcast):GetStageMatchInfo(classifyID)
    if not stage_info then
        return        
    end
    
    local data = {matchID = stage_info.matchID}
    --local cancelStage_url = string.format("%s/lobbys/cancelStage", AppInfo.GetWebUrl())
   -- HttpUtil.PostByDefaultHeader(cancelStage_url, {matchID = matchID}, RSP.cancelStage, classifyID)
    HttpUtil.MjGamePost("lobbys/cancelStage", data, RSP.cancelStage, classifyID, true)
    CommonHelper.GameLogClickBtn(EnumDefine.LogBtnID.CancleRank, classifyID)
end


function M:readTwStageClassifies(from_match)
    local data = {from_match = from_match}
    HttpUtil.MjGamePost("lobbys/readTwStageClassifies", nil, RSP.readTwStageClassifies, data, true)
end

function M:startTwStage(classifyID)
    local data = {classifyID = classifyID}
    HttpUtil.MjGamePost("lobbys/startTwStage", data, RSP.startTwStage, classifyID, true)
end

function M:cancelTwStage(classifyID)
    local statusData = self.tw_matching_status[classifyID]
    if statusData and statusData.is_matching and statusData.is_delay then
        --因犯规而排队延时，取消时不需要通知服务端
        statusData.is_delay = nil
        statusData.is_matching = false
        if not self:IsMatching() then
            local creditSystemModel = GameModules.ModelMgr:GetModel(EModelType.CreditSystemModel)
            creditSystemModel:stopViolation()
        end
        Event.Brocast(NetEvt.cancelTwStage, true, classifyID,true)
        return
    end

    local stage_info  = GameModules.ModelMgr:GetModel(EModelType.Broadcast):GetStageMatchInfo(classifyID)
    if not stage_info then
        return        
    end
    stage_info.is_matching = false
    stage_info.is_delay = nil
    local data = {matchID = stage_info.matchID}
    HttpUtil.MjGamePost("lobbys/cancelTwStage", data, RSP.cancelTwStage, classifyID, true)
end

function M:OnCancelTwStage(data)
    local statusData = self.tw_matching_status[data.classifyID]
    if statusData ~= nil then
        statusData.is_matching = false
        statusData.is_delay = nil
    end
    Event.Brocast(NetEvt.cancelTwStage, true, data.classifyID)
end


function M:GetTwMatchingStatusById(id)
    local status = self.tw_matching_status[id]
    return status
end

function M:GetTwMatchingStatus()
    return self.tw_matching_status
end


function M:AddCommandGameMatch(matchID,configID)
    local matchID = matchID
    local configID = configID
    local statusData = {}
    statusData.is_matching = true
    statusData.start_time = CommonHelper.GetCurrSrvTime()
    statusData.matchID = matchID
    statusData.configID = configID
    self.commandGameMatchStatusData = statusData
end

function M:ResetCommandGameMatch(data)
    local statusData = {}
    statusData.is_matching = false
    statusData.start_time = 0
    self.commandGameMatchStatusData = statusData
end

function M:GetCommandGameStatus(data)
    return self.commandGameMatchStatusData
end

function M:AddSeventeenMatch(matchID, idx, configID)
    local statusData = {}
    statusData.is_matching = true
    statusData.start_time = CommonHelper.GetCurrSrvTime()
    statusData.matchID = matchID
    statusData.idx = idx
    statusData.configID = configID
    if not self.seventeenMatchStatusData then
        self.seventeenMatchStatusData = {}
    end
    self.seventeenMatchStatusData[idx] = statusData
end

function M:CancelSeventeenMatch(data)
    local matchID = data.matchID
    local removeIdx
    for i,v in pairs(self.seventeenMatchStatusData or {}) do
        if v.matchID == matchID then
            removeIdx = i
            break
        end
    end
    if removeIdx then
        self.seventeenMatchStatusData[removeIdx] = nil
    end
end

function M:ResetSeventeenMatch()
    local statusData = self:GetSeventeenStatus() or {}
    for _ , matching_info in pairs(statusData) do
        matching_info.is_matching = false
        matching_info.start_time = 0
    end
    self.seventeenMatchStatusData = statusData
end

function M:GetSeventeenStatus()
    return self.seventeenMatchStatusData
end

function M:IsSeventeenMatch(index)
    local seventeenMatchStatusDatas = self:GetSeventeenStatus()
    for _, matching_info in pairs(seventeenMatchStatusDatas or {}) do
        if matching_info.is_matching and matching_info.idx == index then
            return true
        end
    end
    return false
end

function M:AddYouYouMahjongMatch(matchID, configID)
    local statusData = {}
    statusData.is_matching = true
    statusData.start_time = CommonHelper.GetCurrSrvTime()
    statusData.matchID = matchID
    statusData.configID = configID
    self.youYouMahjongMatchStatusData = statusData
end

function M:CancelYouYouMahjongMatch(data)
    self.youYouMahjongMatchStatusData = nil
end

function M:ResetYouYouMahjongMatch()
    local statusData = self:GetYouYouMahjongStatus() or {}
    statusData.is_matching = false
    statusData.start_time = 0
    self.youYouMahjongMatchStatusData = statusData
end

function M:ResetTwMatch()
    self.tw_matching_status = {}
end

function M:ResetHiddenMatch()
    self.GameHH = {}
end

function M:ResetOneGameMatch()
    local statusData = self:GetOneGameStatus() or {}
    for _ , matching_info in pairs(statusData) do
        matching_info.is_matching = false
        matching_info.start_time = 0
    end
    self.oneGameMatchStatusData = statusData
end

function M:GetYouYouMahjongStatus()
    return self.youYouMahjongMatchStatusData
end

function M:IsYouYouMahjongMatch()
    local youYouMahjongMatchStatusData = self:GetYouYouMahjongStatus()
    return youYouMahjongMatchStatusData and youYouMahjongMatchStatusData.is_matching
end

function M:AddOneGameMatch(configID,isFanquan)
    self.oneGameMatchStatusData = {}
    local statusData = {}
    statusData.is_matching = true
    statusData.start_time = CommonHelper.GetCurrSrvTime()
    statusData.configID = configID
    statusData.isFanquan = isFanquan
    table.insert(self.oneGameMatchStatusData,statusData)
end

function M:CancelOneGameMatch(data)
    for k,v in ipairs(self.oneGameMatchStatusData or {}) do
        if v.configID == data.configID then
            table.remove(self.oneGameMatchStatusData,k)
            break
        end
    end
end

function M:AddBleedMahjongMatch(matchID,configID,idx,chang_ci)
    if self.bleedMahjongMatchStatusData == nil then
        self.bleedMahjongMatchStatusData = {}
    end
    local can_insert = true
    for k,v in pairs(self.bleedMahjongMatchStatusData or {}) do
        if v.configID == configID then
            can_insert = false
            break
        end
    end
    if not can_insert then
        return
    end
    local statusData = {}
    statusData.is_matching = true
    statusData.start_time = CommonHelper.GetCurrSrvTime()
    statusData.matchID = matchID
    statusData.configID = configID
    statusData.idx = idx
    statusData.chang_ci = chang_ci
    table.insert(self.bleedMahjongMatchStatusData,statusData)
end

function M:CancelBleedMahjongMatch(data)
    for k,v in ipairs(self.bleedMahjongMatchStatusData or {}) do
        if v.configID == data.configID then 
            table.remove(self.bleedMahjongMatchStatusData,k)
            break
        end
    end
end

function M:AddMahjongStudyPkMatch(matchID,configID,moduleId)

    local can_insert = true
    for k,v in pairs(self.mahjongStudyPkMatchDatas or {} ) do
        if v.moduleId == moduleId then
            can_insert = false
            break
        end
    end

    if not can_insert then
        return
    end
    local statusData = {}
    statusData.is_matching = true
    statusData.start_time = CommonHelper.GetCurrSrvTime()
    statusData.matchID = matchID
    statusData.configID = configID
    statusData.moduleId = moduleId
    table.insert(self.mahjongStudyPkMatchDatas,statusData)
end

function M:CancelMahjongStudyMatch(data)
    for idx = #self.mahjongStudyPkMatchDatas,1,-1 do
        local v = self.mahjongStudyPkMatchDatas[idx]
        for _,id in pairs(data.classifyIds or {}) do
            if v.configID == id then
                table.remove(self.mahjongStudyPkMatchDatas,idx)
                break
            end
        end
    end
end

function M:ResetBleedMahjongMatch()

    for k,v in pairs(self.bleedMahjongMatchStatusData or {}) do
        v.is_matching = false
        v.start_time = 0
    end
end

function M:GetBleedMahjongStatus()
    return self.bleedMahjongMatchStatusData
end

function M:GetMahjongStudyStatus()
    return self.mahjongStudyPkMatchDatas
end

function M:GetOneGameStatus()
    return self.oneGameMatchStatusData
end

function M:IsOneGameMatch()
    local oneGameMatchStatusData = self:GetOneGameStatus()
    local is_matching = false
    local list = {}
    for k,v in pairs(oneGameMatchStatusData or {}) do
        if v.is_matching then
            is_matching = true
            table.insert(list,v)
        end
    end
    return is_matching,list
end

function M:IsBleedMahjongMatch()
    local bleedMahjongMatchStatusData = self:GetBleedMahjongStatus()
    local is_matching = false
    local list = {}
    for k,v in pairs(bleedMahjongMatchStatusData or {}) do
        if v.is_matching then
            is_matching = true
            table.insert(list,v)
        end
    end
    return is_matching,list
end

function M:IsMahjongStudyMatch()
    local matching_list = {}
    local mahjongStudyMatchStatusData = self:GetMahjongStudyStatus()
    local is_matching = false
    for k,v in pairs(mahjongStudyMatchStatusData or {}) do
        if v.is_matching then
            is_matching = true
            table.insert(matching_list,v)
        end
    end
    return is_matching,matching_list
end


function M:AddAK2PMatch(data, configID)
    local statusData = {}
    statusData.is_matching = true
    statusData.start_time = CommonHelper.GetCurrSrvTime()
    statusData.matchID = data.matchID
    statusData.configID = configID
    self.ak2pMatchStatusData = statusData
end

function M:CancelAK2PMatch(data)
    self.ak2pMatchStatusData = nil
end

function M:ResetAK2PMatch()
    local statusData = self:GetAK2PStatus() or {}
    statusData.is_matching = false
    statusData.start_time = 0
    self.ak2pMatchStatusData = statusData
end

function M:GetAK2PStatus()
    return self.ak2pMatchStatusData
end

-- 记忆麻将挂起匹配状态：只用于 MatchingStatusView 展示，实际报名状态仍由 MemoryMahjongModel 管理。
---@class KJPurgatoryMatchingStatus
---@field is_matching boolean
---@field start_time number
---@field matchID string
---@field configID string

-- 逃杀挂起匹配单独保存，不能写入段位或记忆麻将的状态。
---@param matchID string
---@param configID string
function M:AddPurgatoryMatch(matchID, configID)
    ---@type KJPurgatoryMatchingStatus
    self.purgatoryMatchingStatus = {
        is_matching = true,
        start_time = CommonHelper.GetCurrSrvTime(),
        matchID = matchID,
        configID = configID,
    }
end

-- 取消、匹配成功和断线时清理专属挂起项。
function M:CancelPurgatoryMatch()
    self.purgatoryMatchingStatus = nil
end

-- 统一重置大厅匹配状态时也清理逃杀展示数据。
function M:ResetPurgatoryMatch()
    ---@type KJPurgatoryMatchingStatus|nil
    self.purgatoryMatchingStatus = nil
    ---@type KJGameModel
    local kjGameModel = GameModules.ModelMgr:GetModel(EModelType.KJGameModel)
    kjGameModel.matchID = nil
end

-- 公共匹配面板只读取专属状态，不承担报名数据的权威维护。
---@return KJPurgatoryMatchingStatus|nil
function M:GetPurgatoryMatchStatus()
    return self.purgatoryMatchingStatus
end

function M:AddMemoryMahjongMatch(matchID)
    self.memoryMahjongMatchStatusData = {
        is_matching = true,
        start_time = CommonHelper.GetCurrSrvTime(),
        matchID = matchID,
    }
end

function M:CancelMemoryMahjongMatch()
    self.memoryMahjongMatchStatusData = nil
end

function M:ResetMemoryMahjongMatch()
    self.memoryMahjongMatchStatusData = { is_matching = false, start_time = 0 }
end

function M:GetMemoryMahjongMatchStatus()
    return self.memoryMahjongMatchStatusData
end

function M:AddTaiwanMahjongMatch(data,idx,configID)
    local matchID = data.matchID
    local configID = configID
    local statusData = {}
    statusData.is_matching = true
    statusData.start_time = CommonHelper.GetCurrSrvTime()
    statusData.taimaIdx = idx
    statusData.matchID = matchID
    statusData.configID = configID
    if not self.taiwanMajongMatchStatusDatas then
        self.taiwanMajongMatchStatusDatas = {}
    end
    self.taiwanMajongMatchStatusDatas[idx] = statusData
end

function M:CancleTaiwanMahjongMatch(data)
    local matchID = data.matchID
    local removeIdx
    for i,v in pairs(self.taiwanMajongMatchStatusDatas or {}) do
        if v.matchID == matchID then
            removeIdx = i
            break
        end
    end
    if removeIdx then
        self.taiwanMajongMatchStatusDatas[removeIdx] = nil
    end
end

function M:ResetTaiwanMahjongMatch(data)
    local taiwanMajongMatchStatusDatas = self:GetTaiwanMahjongStatus() or {}
    for _ , matching_info in pairs(taiwanMajongMatchStatusDatas) do
        matching_info.is_matching = false
        matching_info.start_time = 0
    end
    self.taiwanMajongMatchStatusDatas = taiwanMajongMatchStatusDatas
end

function M:GetTaiwanMahjongStatus(data)
    return self.taiwanMajongMatchStatusDatas
end

function M:GetAllHiddenWarStatus()
    return self.hidden_war_matching_status
end

function M:GetHiddenWarStatusById(id)
    return self.hidden_war_matching_status[id]
end

--指令
function M:readCommandGame()
    local data = nil
    HttpUtil.MjGamePost("lobbys/readCommandGame", data, RSP.readCommandGame,data, true)
end

--指令战报名
function M:commandGameSign(id)
    local data = {id = id}
    HttpUtil.MjGamePost("lobbys/commandGameSign", data, RSP.commandGameSign,data, true)
end

function M:commandGameCancel(matchID,configID)
    local data = {matchID = matchID,configID = configID}
    HttpUtil.MjGamePost("lobbys/commandGameCancel", data, RSP.commandGameCancel,data, true)
end

function M:commandGameConfig()
    local data = nil
    HttpUtil.MjGamePost("lobbys/commandGameConfig", data, RSP.commandGameConfig, data)
end

function M:getRobotMatchRule(gameMode, playerCount)
    local data = {gameMode = gameMode, playerCount = playerCount}
    HttpUtil.MjGamePost("lobbys/getRobotMatchRule", data, RSP.getRobotMatchRule, data)
end

function M:updateRobotMatchRule(gameMode, rule)
    local data = {gameMode = gameMode, rule = rule}
    HttpUtil.MjGamePost("lobbys/updateRobotMatchRule", data, RSP.updateRobotMatchRule, data)
end

function M:createAndStartRobotMatch(gameMode, rule)
    local data = {gameMode = gameMode, rule = rule}
    HttpUtil.MjGamePost("lobbys/createAndStartRobotMatch", data, RSP.createAndStartRobotMatch, data)
end

function M:hideCardGameConfig()
    local data = nil
    HttpUtil.MjGamePost("lobbys/hideCardGameConfig", data, RSP.hideCardGameConfig, data)
end

function M:readHideCardGame()
    local data = nil
    HttpUtil.MjGamePost("lobbys/readHideCardGame", data, RSP.readHideCardGame, data)
end

function M:hideCardGameSign(id)
    local data = {id = id}
    HttpUtil.MjGamePost("lobbys/hideCardGameSign", data, RSP.hideCardGameSign, data)
end

function M:hideCardGameCancel(matchID,configID)
    local data = {matchID = matchID,configID = configID}
    HttpUtil.MjGamePost("lobbys/hideCardGameCancel", data, RSP.hideCardGameCancel, data) 
end

function M:hideCardGameRank(rankType) -- 1:一番劵排名 2：猫头鹰排名
    local data = {rankType = rankType}
    HttpUtil.MjGamePost("lobbys/hideCardGameRank", data, RSP.hideCardGameRank, data) 
end


--region--------------------------RSP----------------------
function RSP.readCommandGame(ret_data,req_data)
    Event.Brocast(NetEvt.readCommandGame,ret_data.data,req_data)
end

function RSP.commandGameSign(ret_data,req_data)
    ---@type LobbyModel
    local self = _instance
    self:AddCommandGameMatch(ret_data.data.matchID,req_data.id)
    if not UIHelper.IsViewShow(UIViewDef.MatchingStatus) then
        UIHelper.ShowView(UIViewDef.MatchingStatus,true)
    end
    Event.Brocast(NetEvt.commandGameSign,ret_data,req_data)
end

function RSP.commandGameCancel(ret_data,req_data)
    ---@type LobbyModel
    local self = _instance
    self:ResetCommandGameMatch(ret_data.data)
    Event.Brocast(NetEvt.commandGameCancel,ret_data,req_data)
end

function RSP.commandGameConfig(ret_data,req_data)
    Event.Brocast(NetEvt.commandGameConfig,ret_data.data,req_data)
end

function RSP.getRobotMatchRule(ret_data,req_data)
    Event.Brocast(NetEvt.getRobotMatchRule,ret_data.data,req_data)
end

function RSP.updateRobotMatchRule(ret_data,req_data)
    Event.Brocast(NetEvt.updateRobotMatchRule,ret_data,req_data)
end

function RSP.createAndStartRobotMatch(ret_data,req_data)
    Event.Brocast(NetEvt.createAndStartRobotMatch,ret_data,req_data)
end

function RSP.readStageClassifies(ret_data, req_data)
    if GameModules.CheckHttpCode(ret_data, true) then
        _instance.stageClassifiles = ret_data.data
        _instance.stage_user_info = ret_data.userInfo
        Event.Brocast(NetEvt.readStageClassifies, ret_data,req_data)
    end
end

function RSP.startStage(ret_data, classifyID)
    if ret_data.code == ErrorCode.ErrSpriteOnHook then
        --恶意挂机提示
        local msg = i18NStr["error_code_" .. ret_data.code]
        CommonHelper.ShowMessageBoxBtn1(msg)
        return
    end

    if ret_data.code == 1313 then
        UIHelper.ShowView(UIViewDef.MahjongStudyVerify,function ()
            UIHelper.ShowView(UIViewDef.MahjongStudyVerify,function ()
                _instance:startStage(classifyID)
            end)
        end,3)
        return
    end

    if ret_data.code == ErrorCode.AIBanTips then
        --AI作弊封禁提示
        UIHelper.ShowView(UIViewDef.AccountAIban)
        return
    end
    if GameModules.CheckHttpCode(ret_data, true) then
        --_instance.startStage = ret_data.data
        local statusData = _instance:GetSingleMatchingStatusByID(classifyID)
        if statusData ~= nil then
            statusData.is_matching = true
            statusData.start_time = CommonHelper.GetCurrSrvTime()
        end
        Event.Brocast(NetEvt.startStage, true, classifyID)
        return
    end
    if not UIHelper.IsViewShow(UIViewDef.MatchingStatus) then
        UIHelper.ShowView(UIViewDef.MatchingStatus,true)
    end
    Event.Brocast(NetEvt.startStage, false)
end

function RSP.cancelStage(ret_data, classifyID)
    log("cancelStage ret = %s", TableUtil.ToString(ret_data))
    if GameModules.CheckHttpCode(ret_data, true) then
        --_instance.startStage = ret_data.data
        if _instance ~= nil then
            local statusData = _instance:GetSingleMatchingStatusByID(classifyID)
            if statusData ~= nil then
                statusData.is_matching = false
            end
            Event.Brocast(NetEvt.cancelStage, true, classifyID, ret_data.data)
        end
    end
end

function RSP.readTwStageClassifies(ret_data,req_data)
    if GameModules.CheckHttpCode(ret_data, true) then
        _instance.stageTwClassifiles = ret_data.data
        _instance.stage_tw_user_info = ret_data.userInfo
        Event.Brocast(NetEvt.readTwStageClassifies, ret_data,req_data)
    end
end

function RSP.startTwStage(ret_data,classifyID)
    if ret_data.code == ErrorCode.ErrSpriteOnHook then
        --恶意挂机提示
        local msg = i18NStr["error_code_" .. ret_data.code]
        CommonHelper.ShowMessageBoxBtn1(msg)
        return
    end

    if ret_data.code == 1313 then
        UIHelper.ShowView(UIViewDef.MahjongStudyVerify,function ()
            UIHelper.ShowView(UIViewDef.MahjongStudyVerify,function ()
                _instance:startTwStage(classifyID)
            end)
        end,3)
        return
    end

    if ret_data.code == ErrorCode.AIBanTips then
        --AI作弊封禁提示
        UIHelper.ShowView(UIViewDef.AccountAIban)
        return
    end
    if GameModules.CheckHttpCode(ret_data, true) then

        local statusData = _instance.tw_matching_status[classifyID]
        if statusData ~= nil then
            statusData.is_matching = true
            statusData.start_time = CommonHelper.GetCurrSrvTime() 
        else
            _instance.tw_matching_status[classifyID] = {id = classifyID,is_matching = true,start_time = CommonHelper.GetCurrSrvTime(),is_tw = true} 
        end
        Event.Brocast(NetEvt.startTwStage, true, classifyID)
        return
    end
    if not UIHelper.IsViewShow(UIViewDef.MatchingStatus) then
        UIHelper.ShowView(UIViewDef.MatchingStatus,true)
    end
    Event.Brocast(NetEvt.startTwStage, false)
end

function RSP.cancelTwStage(ret_data,classifyID)
    if GameModules.CheckHttpCode(ret_data, true) then
        if _instance ~= nil then
            local statusData = _instance.tw_matching_status[classifyID]
            if statusData ~= nil then
                statusData.is_matching = false
            end
            Event.Brocast(NetEvt.cancelTwStage, true, classifyID, ret_data.data)
        end
    end   
end

function RSP.hideCardGameConfig(ret_data,req_data)
    Event.Brocast(NetEvt.hideCardGameConfig,ret_data.data,req_data)
end

function RSP.readHideCardGame(ret_data,req_data)
    Event.Brocast(NetEvt.readHideCardGame,ret_data.data,req_data)
end

function RSP.hideCardGameSign(ret_data,req_data)
    _instance.hidden_war_matching_status[req_data.id] = {
        id = req_data.id,
        configID = req_data.id,
        is_matching = true,
        matchID = ret_data.data.matchID
    }
    if not UIHelper.IsViewShow(UIViewDef.MatchingStatus) then
        UIHelper.ShowView(UIViewDef.MatchingStatus,true)
    end
    Event.Brocast(NetEvt.hideCardGameSign,ret_data.data,req_data) 
end

function RSP.hideCardGameCancel(ret_data,req_data)
    local item = _instance.hidden_war_matching_status[req_data.configID]
    item.is_matching = false
    Event.Brocast(NetEvt.hideCardGameCancel,ret_data.data,req_data)
end

function RSP.hideCardGameRank(ret_data,req_data)
    Event.Brocast(NetEvt.hideCardGameRank,ret_data.data,req_data)
end

return M
