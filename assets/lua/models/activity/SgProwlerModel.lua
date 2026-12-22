--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2024/04/23 10:43:08
    Comment:    SG
]]
local json = require "cjson"

---@class SgProwlerModel
local M = class()

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.activity_main_page_info = "activity_main_page_info"
NetEvt.sgTaskProgress          = "sgTaskProgress"
NetEvt.sgReceiveTaskAward      = "sgReceiveTaskAward"
NetEvt.sgStoryList             = "sgStoryList"
NetEvt.sgDoneStory             = "sgDoneStory"
NetEvt.sgMapInfo               = "sgMapInfo"
NetEvt.sgGoGrid                = "sgGoGrid"
NetEvt.sgChangeRole            = "sgChangeRole"
NetEvt.sgGameInfo              = "sgGameInfo"
NetEvt.sgGameRank              = "sgGameRank"
NetEvt.sgGameRankAll           = "sgGameRankAll"
NetEvt.sgGameResult            = "sgGameResult"
NetEvt.sgReceiveGameProgressAward = "sgReceiveGameProgressAward"

InternalEvt.on_sg_grid_select     = "on_sg_grid_select"
InternalEvt.on_sg_grid_trigger    = "on_sg_grid_trigger"
InternalEvt.on_sg_changerole      = "on_sg_changerole"
InternalEvt.on_sg_trigger_display = "on_sg_trigger_display"
InternalEvt.on_sg_switch_map      = "on_sg_switch_map"
InternalEvt.on_sg_player_arrive   = "on_sg_player_arrive"
InternalEvt.on_sg_trigger_events  = "on_sg_trigger_events"
InternalEvt.on_sg_reloadmap       = "on_sg_reloadmap"
InternalEvt.on_sg_page_router     = "on_sg_page_router"
InternalEvt.on_sg_partner_change  = "on_sg_partner_change"

local EventType = {
    FaceEvent     = 1,
    TaskEvent     = 100,
    PartnerEvent  = 200,
    ProgressEvent = 400,
    RewardEvent   = 10000,
    MapEvent      = 50000,
    GridEvent     = 60000,
    StoryEvent    = 70000,
    MsgEvent      = 80000,
}

--各种配置文件
local EventType2ConfigName = {
    [EventType.FaceEvent]     = "sg_face_event_config",
    [EventType.TaskEvent]     = "sg_task_event_config",
    [EventType.PartnerEvent]  = "sg_partner_event_config",
    [EventType.ProgressEvent] = "sg_progress_event_config",
    [EventType.RewardEvent]   = "sg_reward_event_config",
    [EventType.MapEvent]      = "sg_map_event_config",
    [EventType.GridEvent]     = "sg_grid_event_config",
    [EventType.StoryEvent]    = "sg_story_event_config",
    [EventType.MsgEvent]      = "sg_msg_event_config",
}

local BuffRateInfoMap = {
    [EnumDefine.SgGameBuffType.Type100] = 60,
    [EnumDefine.SgGameBuffType.Type101] = 35,
    [EnumDefine.SgGameBuffType.Type102] = 60,
    [EnumDefine.SgGameBuffType.Type103] = 35,
    [EnumDefine.SgGameBuffType.Type104] = 60,
    [EnumDefine.SgGameBuffType.Type200] = 35,
    [EnumDefine.SgGameBuffType.Type201] = 35,
    [EnumDefine.SgGameBuffType.Type202] = 35,
    [EnumDefine.SgGameBuffType.Type203] = 60,
    [EnumDefine.SgGameBuffType.Type300] = 35,
    [EnumDefine.SgGameBuffType.Type301] = 35,
    [EnumDefine.SgGameBuffType.Type302] = 35,
    [EnumDefine.SgGameBuffType.Type900] = 0,
    [EnumDefine.SgGameBuffType.Type901] = 0,
    [EnumDefine.SgGameBuffType.Type902] = 0,
    [EnumDefine.SgGameBuffType.Type903] = 0,
}

local _instance
--初始化
function M:Init()
    _instance               = self
    self.main_page_data     = nil
    self.story_data         = nil
    self.task_data          = nil
    self.walk_data          = nil
    self.game_data          = nil
    self.game_rank_data     = nil
    self.server_rank_data   = nil
    self.main_page_display  = nil
    self.go_rewards         = nil
    self.task_display_datas = {}
    self.chapter_configs    = {}
    self.buffIds            = {}
    self.activity_id        = 250001
    self.new_map_data       = nil
    self.task_rewards       = {}
    self.get_title_data     = nil
    self.can_move_next      = true
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun

function M:ComeHome()

    local view_list ={
        UIViewDef.ActivitySgMain,
        UIViewDef.ActivitySgTask,
        UIViewDef.ActivitySgWalking,
        UIViewDef.ActivitySgWatch,
        UIViewDef.ActivitySgGameRank,
        UIViewDef.ActivitySgGameEnter,
        UIViewDef.ActivitySgGuide,
        UIViewDef.ActivitySgTip,
        UIViewDef.ActivitySgStart,
        UIViewDef.ActivitySgEnd,
        UIViewDef.ActivitySgGameSkill,
        UIViewDef.ActivitySgGameSkillSimple,
    }
    for _,v in pairs(view_list or {}) do
        if UIHelper.IsViewShow(v) then
            UIHelper.HideView(v)
        end
    end
end


function M:GetMapConfig(mapId)
    local config_name = string.format("sg_map%s_config",mapId)
    local cfg = Configuration[config_name]
    return cfg
end

function M:GetConfigByType(config_type)
    local cfg_name = EventType2ConfigName[config_type]
    if cfg_name then
        return Configuration[cfg_name]
    end
end

function M:GetBuffRateInfoMap()
    return BuffRateInfoMap
end

function M:GetBuffLockState(buffId)
    local gameData = self.game_data
    if buffId == EnumDefine.SgGameBuffType.Type102 then
        local buffUseNum = self:GetBuffUseNum(101)
        if buffUseNum < 1 then
            return true
        end
    elseif buffId == EnumDefine.SgGameBuffType.Type104 then
        local buffUseNum = self:GetBuffUseNum(103)
        if buffUseNum < 1 then
            return true
        end
    elseif buffId == EnumDefine.SgGameBuffType.Type900 then
        if gameData.score < 100000 then
            return true
        end
    elseif buffId == EnumDefine.SgGameBuffType.Type901 then
        if gameData.feverTimes < 4 then
            return true
        end
    elseif buffId == EnumDefine.SgGameBuffType.Type902 then
        if gameData.score < 200000 then
            return true
        end
    elseif buffId == EnumDefine.SgGameBuffType.Type903 then
        if gameData.score < 150000 then
            return true
        end
    end
    return false
end

function M:GetBuffLockI18(buffId)
    local buffLockStr = ""
    if buffId == EnumDefine.SgGameBuffType.Type102 then
        buffLockStr = i18NStr.sg_activity_grab_illustrated_tips_unlock_102
    elseif buffId == EnumDefine.SgGameBuffType.Type104 then
        buffLockStr = i18NStr.sg_activity_grab_illustrated_tips_unlock_104
    elseif buffId == EnumDefine.SgGameBuffType.Type900 then
        buffLockStr = i18NStr.sg_activity_grab_illustrated_tips_unlock_900
    elseif buffId == EnumDefine.SgGameBuffType.Type901 then
        buffLockStr = i18NStr.sg_activity_grab_illustrated_tips_unlock_901
    elseif buffId == EnumDefine.SgGameBuffType.Type902 then
        buffLockStr = i18NStr.sg_activity_grab_illustrated_tips_unlock_902
    elseif buffId == EnumDefine.SgGameBuffType.Type903 then
        buffLockStr = i18NStr.sg_activity_grab_illustrated_tips_unlock_903
    end
    return buffLockStr
end

function M:SetCurRankNum(scoreNum,curGameTime,scoreValue)
    self.scoreNum = scoreNum
    self.scoreValue = scoreValue
    self.curGameTime = curGameTime
end

function M:GetCurRankNum()
    return self.scoreNum,self.curGameTime,self.scoreValue
end

function M:SetBuffIds(buffIds)
    self.buffIds = buffIds
end

function M:GetBuffIds()
    return self.buffIds
end

function M:GetGameTimeCount(remainTime,isGame)
    local gameTimeCount = ""
    local fuhao = isGame and ";" or ":"
    local d,h,m,s = DateUtil.TimeTransToDate(remainTime)
    if s and s <= 9 then
        s = "0"..s
    end
    if m and m <= 9 then
        m = "0"..m
    end
    if h and h > 0 and h <= 9 then
        h = "0"..h
        gameTimeCount = h .. fuhao .. m .. fuhao .. s
    else
        gameTimeCount = m .. fuhao .. s
    end
    return gameTimeCount
end

function M:GetBuffUseNum(aimBuffId)
    local gameData = self.game_data
    for buffId,num in pairs(gameData.usedSkillTimes) do
        if aimBuffId == tonumber(buffId) then
            return num
        end
    end
    return 0
end

function M:RefreshMapData(cfg)
    local has_unlock_grid = false
    local map_data = self:GetMapDataByIdx(cfg.mapID)
    if map_data == nil then
        return false,nil
    end
    local focus_idx = nil
    for k,id in pairs(cfg.gridID or {}) do
        local grid_data = map_data.grids[id]
        if grid_data then
            local new_unlock = cfg.isUnlock == 1
            if grid_data.isUnlock ~= new_unlock then
                if new_unlock then
                    has_unlock_grid = true
                end
            end
            grid_data.isDisplay = cfg.isDisplay == 1
            grid_data.isUnlock = new_unlock
            focus_idx = id
        end
    end
    if cfg.focus ~= 1 then
        focus_idx = nil
    end
    return true,map_data,focus_idx,has_unlock_grid
end

function M:RefreshGirdData(mapId,cfg)
    local has_unlock_grid = false
    local map_data = self:GetMapDataByIdx(cfg.mapID)
    if map_data == nil then
        return false,nil
    end
    local grid_data = map_data.grids[cfg.gridID]
    if grid_data == nil then
        return
    end


    local new_unlock = cfg.isUnlock == 1
    if grid_data.isUnlock ~= new_unlock then
        if new_unlock then
            has_unlock_grid = true
        end
    end
    --更新格子数据
    grid_data.isDisplay   = cfg.isDisplay == 1
    grid_data.isUnlock    = new_unlock
    grid_data.order       = cfg.order
    grid_data.isCash      = cfg.isCash == 1
    grid_data.isEcho      = cfg.isEcho == 1
    grid_data.focus       = cfg.focus == 1
    grid_data.l1          = cfg.L1
    grid_data.l2          = cfg.L2
    grid_data.l3          = cfg.L3
    grid_data.r1          = cfg.R1
    grid_data.r2          = cfg.R2
    grid_data.r3          = cfg.R3
    grid_data.icon        = cfg.icon
    grid_data.events      = cfg.event
    grid_data.isTrigger   = cfg.isTrigger == 1
    grid_data.isTriggered = cfg.isTriggered
    return true,grid_data,has_unlock_grid
end

function M:GetMapGrid(mapId,gridID)
    local map_data = self:GetMapDataByIdx(mapId)
    if map_data == nil then
        return 
    end
    return map_data.grids[gridID]
end

function M:GetEventTypeByEventID(eventID)
    --根据eventId返回事件类型
    if eventID < 100 then
        return EventType.FaceEvent
    end
    if eventID < 200 then
        return EventType.TaskEvent
    end
    if eventID < 300 then
        return EventType.PartnerEvent
    end
    if eventID < 500 then
        return EventType.ProgressEvent
    end
    if eventID < 20000 then
        return EventType.RewardEvent
    end
    if eventID < 60000 then
        return EventType.MapEvent
    end
    if eventID < 70000 then
        return EventType.GridEvent
    end
    if eventID < 80000 then
        return EventType.StoryEvent
    end
    if eventID < 90000 then
        return EventType.MsgEvent
    end
end

function M:InitTaskInfo()

    self.task_info = {
        [7000] = {
            title = "act_sg_task_title_r1_1",
            desc = "act_sg_task_desc_r1_1",
            time = "act_sg_task_time_r1_1",
            open = "act_sg_task_open_r1_1",
        },
        [7001] = {
            title = "act_sg_task_title_r2_1",
            desc = "act_sg_task_desc_r2_1",
            time = "act_sg_task_time_r2_1",
            open = "act_sg_task_open_r2_1",
        },
        [7002] = {
            title = "act_sg_task_title_r3_1",
            desc = "act_sg_task_desc_r3_1",
            time = "act_sg_task_time_r3_1",
            open = "act_sg_task_open_r3_1",
        },
        [7003] = {
            title = "act_sg_task_title_r4_1",
            desc = "act_sg_task_desc_r4_1",
            time = "act_sg_task_time_r4_1",
            open = "act_sg_task_open_r4_1",
        },
        [7004] = {
            title = "act_sg_task_title_r5_1",
            desc = "act_sg_task_desc_r5_1",
            time = "act_sg_task_time_r5_1",
            open = "act_sg_task_open_r5_1",
        },
        [7005] = {
            title = "act_sg_task_title_r6_1",
            desc = "act_sg_task_desc_r6_1",
            time = "act_sg_task_time_r6_1",
            open = "act_sg_task_open_r6_1",
        },
        [7006] = {
            title = "act_sg_task_title_r7_1",
            desc = "act_sg_task_desc_r7_1",
            time = "act_sg_task_time_r7_1",
            open = "act_sg_task_open_r7_1",
        },
        [7007] = {
            title = "act_sg_task_title_r8_1",
            desc = "act_sg_task_desc_r8_1",
            time = "act_sg_task_time_r8_1",
            open = "act_sg_task_open_r8_1",
        },
        [7008] = {
            title = "act_sg_task_title_r9_1",
            desc = "act_sg_task_desc_r9_1",
            time = "act_sg_task_time_r9_1",
            open = "act_sg_task_open_r9_1",
        }
    }
end

function M:RefreshTaskInfo(cfg)
    local Name2Action = {
        ["R1"] = 7000,
        ["R2"] = 7001,
        ["R3"] = 7002,
        ["R4"] = 7003,
        ["R5"] = 7004,
        ["R6"] = 7005,
        ["R7"] = 7006,
        ["R8"] = 7007,
        ["R9"] = 7008,
    }
    local action_id = Name2Action[cfg.taskID]
    local action_info = self.task_info[action_id]
    if action_info then
        action_info.title = cfg.taskTitle
        action_info.desc = cfg.taskDesc
    end
end

function M:GetTaskInfoByActionId(action_id)
    local info = self.task_info[action_id]
    return info
end

function M:SetIsExTime(flag)
    self.is_ex_time = flag
end

function M:GetIsExTime()
    return self.is_ex_time
end

function M:GetMainPageData()
    return self.main_page_data
end

function M:GetTaskData()
    return self.task_data
end

function M:GetStoryData()
    return self.story_data
end

function M:GetWalkData()
    return self.walk_data
end

function M:GetGoRewards()
    return self.go_rewards
end

function M:CleanGoRewards()
    self.go_rewards = nil
end

function M:GetMapDataByIdx(idx)
    if self.walk_data == nil then
        return
    end
    return self.walk_data.maps[idx]
end

function M:CleanReadyTriggerFlag(idx)
    local map_data = self:GetMapDataByIdx(idx)
    if map_data then
        for k,v in pairs(map_data.grids or {}) do
            v.ready_trigger = nil
        end
    end
end

function M:GetGameData()
    return self.game_data
end

function M:GetGameRankData()
   return self.game_rank_data
end

function M:GetServerRankData()
    return self.server_rank_data
end

function M:GetTaskDisplayData(action_id)
    local back_data = self.task_display_datas[action_id]
    return back_data
end

function M:SetTaskDisplayData(action_id,new_name_key,new_des_key)
    local data = self.task_display_datas[action_id]
    data.name = new_name_key
    data.desc = new_des_key
end

function M:GetMainDisplay()
    return self.main_page_display
end

function M:SetMainDisplay(new_display)

    self.main_page_display = new_display
end

function M:GetMaxLevel()
    local maps = self.walk_data.maps
    return #maps
end

function M:GetMapIsOpen(idx)
    local map_data = self:GetMapDataByIdx(idx)
    if map_data then
        if not map_data.isUnlock then
            return false
        end
        --时候到了？
        local cur_time = CommonHelper.GetCurrSrvTime()
        if map_data.openAt > cur_time then
            return false
        end
        return true
    end
    return false
end

function M:TriggeredStartGrid(mapId,grid_id)
    local grid_data = self:GetMapGrid(mapId,grid_id)
    if grid_data then
        if grid_data.icon == "icon_start" then
            --刷新起点显示
            grid_data.triggered = true --标记触发
            return grid_data
        end
    end
    return nil
end

function M:OnActivityEnd()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    self:CloseAllPanel()
end

function M:CloseAllPanel()
    UIHelper.HideView(UIViewDef.SgGameMain)
    UIHelper.HideView(UIViewDef.SgGamePause)
    UIHelper.HideView(UIViewDef.ActivitySgGameRank)
    UIHelper.HideView(UIViewDef.ActivitySgGameSkillSimple)
    UIHelper.HideView(UIViewDef.ActivitySgGameSkill)
    UIHelper.HideView(UIViewDef.ActivitySgEnd)
    UIHelper.HideView(UIViewDef.ActivitySgGameEnter)
    UIHelper.HideView(UIViewDef.ActivitySgGuide)
    UIHelper.HideView(UIViewDef.ActivitySgMain)
    UIHelper.HideView(UIViewDef.ActivitySgStart)
    UIHelper.HideView(UIViewDef.ActivitySgTask)
    UIHelper.HideView(UIViewDef.ActivitySgTip)
    UIHelper.HideView(UIViewDef.ActivitySgWalking)
    UIHelper.HideView(UIViewDef.ActivitySgWatch)
end

function M:TryReloadMaps()

    if self.new_map_data then
        local new_map_data = TableUtil.CloneTable(self.new_map_data)
        local old_map_data = self:GetMapDataByIdx(new_map_data.mapID)
        old_map_data.openAt = new_map_data.openAt 
        old_map_data.grids = new_map_data.grids
        old_map_data.triggeredGrids = new_map_data.triggeredGrids
        old_map_data.isUnlock = new_map_data.isUnlock
        old_map_data.gridID = new_map_data.gridID
        Event.Brocast(InternalEvt.on_sg_reloadmap,new_map_data.mapID,{})
        self.new_map_data = nil
    end
end

function M:GetTaskReward()

    return self.task_rewards
end

function M:CleanTaskReward()
    self.task_rewards = {}
end

function M:SetTitleData(title_data)
    self.get_title_data = title_data
end

function M:TryPopTitle()
    if self.get_title_data then
        CommonHelper.PopTitleNewGet(self.get_title_data.titles)
        Event.Brocast(InternalEvt.titleRedUpdate)
        self.get_title_data = nil
    end
end

function M:TryUnLockMap(map_id)
    local map_data = self:GetMapDataByIdx(map_id)
    if map_data then
        if map_data.gridID == 0 then
            --放到起始格子
            map_data.gridID = 1
        end
    end
end

function M:GetCanMoveNext()
    return self.can_move_next
end

--endregion--------------------------------------REQ---------------------------

function M:sgInfo(activityId,from_main)
    local data = {activityId = activityId,from_main = from_main}
    HttpUtil.MjGamePost("activity/sgInfo", data, RSP.sgInfo, data)
end

function M:sgTaskProgress(activityId,category)
    local data = {activityId = activityId,category = category}
    HttpUtil.MjGamePost("activity/sgTaskProgress", data, RSP.sgTaskProgress, data)
end

function M:sgReceiveTaskAward(activityId,id,category)
    local data = {activityId = activityId,id = id,category = category}
    HttpUtil.MjGamePost("activity/sgReceiveTaskAward", data, RSP.sgReceiveTaskAward, data)
end

function M:sgStoryList(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/sgStoryList", data, RSP.sgStoryList, data)
end

function M:sgDoneStory(activityId,story)
    local data = {activityId = activityId,story = story}
    HttpUtil.MjGamePost("activity/sgDoneStory", data, RSP.sgDoneStory, data)
end

function M:sgMapInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/sgMapInfo", data, RSP.sgMapInfo, data)
end

function M:sgGoGrid(activityId,mapID,gridID)
    self.can_move_next = false
    local data = {activityId = activityId,mapID = mapID,gridID = gridID}
    HttpUtil.MjGamePost("activity/sgGoGrid", data, RSP.sgGoGrid, data,true)
end

function M:sgChangeRole(activityId,mapID,roleNum,roleId)
    local data = {activityId = activityId,mapID = mapID,roleNum = roleNum,roleId = roleId}
    HttpUtil.MjGamePost("activity/sgChangeRole", data, RSP.sgChangeRole, data)
end

function M:sgGameInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/sgGameInfo", data, RSP.sgGameInfo, data)
end

function M:sgGameRank(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/sgGameRank", data, RSP.sgGameRank, data)
end

function M:sgGameRankAll(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/sgGameRankAll", data, RSP.sgGameRankAll, data)    
end

function M:sgGameResult(activityId,score,verify,feverTimes,usedSkills,costTime)
    if #usedSkills <= 0 then
        usedSkills = json.EMPTY_ARRAY
    end
    local data = {activityId = activityId,score = score,verify = verify,feverTimes = feverTimes,usedSkills = usedSkills,costTime = costTime}
    HttpUtil.MjGamePost("activity/sgGameResult", data, RSP.sgGameResult, data)    
end

function M:sgReceiveGameProgressAward(activityId,id,category)
    local data = {activityId = activityId,id = id,category = category}
    HttpUtil.MjGamePost("activity/sgReceiveGameProgressAward", data, RSP.sgReceiveGameProgressAward, data)
end

--region-----------------------------------------RSP----------------------------

function RSP.sgInfo(data,req_data)
    _instance.main_page_data = data.data
    Event.Brocast(NetEvt.activity_main_page_info, data.data, req_data)
end

function RSP.sgTaskProgress(data,req_data)
    _instance.task_data = data.data
    Event.Brocast(NetEvt.sgTaskProgress,data.data,req_data)
end

function RSP.sgReceiveTaskAward(ret_data,req_data)

    local data = ret_data.data
    local rewards = nil
    local task_id = req_data.id
    local aim_task = nil

    if req_data.category == 0 then
        --每日任务
        for _,v in pairs(_instance.task_data or {}) do
            if v and v.progress.id == task_id then
                aim_task = v
                v.progress.status = EnumDefine.TaskStatus.Received
                break
            end
        end
    end

    local awards = {}
    for _, award_data in ipairs(data.awards) do
        awards[_] = {itemID = award_data.itemId, num = award_data.count, category = award_data.category}
    end
    rewards = awards

    --解锁任务
    local unlock_id = data.unLockTaskID
    for _,v in pairs(_instance.task_data or {}) do
        if v and v.progress.id == unlock_id then
            v.progress.status = EnumDefine.TaskStatus.Todo
            break
        end
    end

    --解锁地图
    local unlock_mapid = data.unlockMapID
    local map_data = _instance:GetMapDataByIdx(unlock_mapid)
    if map_data then
        map_data.isUnlock = true
    end

    --切换地图(数据层面)
    local to_mapid = data.mapID
    local to_grid = data.gridID
    local walk_data = _instance:GetWalkData()
    if walk_data then
        walk_data.mapID = to_mapid
        walk_data.gridID = to_grid
    end
    local to_map_data = _instance:GetMapDataByIdx(to_mapid)
    if to_map_data then
        to_map_data.gridID = to_grid
    end

    if aim_task then
        --执行这个任务的所有事件
        if aim_task.events and #aim_task.events > 0  then
            --先缓存奖励
            _instance.task_rewards = rewards
            rewards = nil
            Event.Brocast(InternalEvt.on_sg_trigger_events,aim_task.events)
        end
    end
    Event.Brocast(NetEvt.sgReceiveTaskAward,data,req_data,rewards)
end

function RSP.sgReceiveGameProgressAward(ret_data,req_data)

    local game_data = _instance:GetGameData()
    local data = ret_data.data
    local awards = nil
    local task_id = req_data.id
    local progressList = game_data.progressList
    for k,v in pairs(progressList or {}) do
        if v.id == task_id then
            v.status = EnumDefine.TaskStatus.Received
            awards = {}
            for _, award_data in ipairs(v.awardList) do
                awards[_] = {itemID = award_data.itemId, num = award_data.count, category = award_data.category}
            end
            break
        end
    end

    Event.Brocast(NetEvt.sgReceiveGameProgressAward,data.data,req_data,awards) 
end

function RSP.sgStoryList(data,req_data)
    _instance.story_data = data.data
    Event.Brocast(NetEvt.sgStoryList,data.data,req_data) 
end

function RSP.sgDoneStory(data,req_data)
    Event.Brocast(NetEvt.sgDoneStory,data.data,req_data) 
end

function RSP.sgMapInfo(data,req_data)
    _instance.walk_data = data.data
    --这里要处理map数据
    local maps = data.data.maps
    for k,map in pairs(maps or {}) do
        local id_grids = {}
        for k,v in pairs(map.grids or {}) do
            local id = v.gridID
            id_grids[id] = v
        end
        map.grids = id_grids 
    end
    
    Event.Brocast(NetEvt.sgMapInfo,data.data,req_data)
end

function RSP.sgGoGrid(ret_data,req_data)
    --处理错误码
    _instance.can_move_next = true
    if not GameModules.CheckHttpCode(ret_data,false) then
        if ret_data.code == 600 then
            CommonHelper.ShowTips(i18NStr.sg_activity_tips_item)
        else
            GameModules.CheckHttpCode(ret_data,true) 
        end
        return
    end
    --保存当前的最后的格子信息
    local data = ret_data.data
    local map_id = data.mapID
    local grid_id = data.gridID
    local map_data = _instance:GetMapDataByIdx(map_id)
    if map_data then
        map_data.gridID = grid_id
    end
    --沿途的所有格子都变更触发状态
    for k, grid_idx in pairs(data.pathGrids or {}) do
        local grid_data = map_data.grids[grid_idx]
        if grid_data and grid_data.isUnlock and grid_data.triggered == false then
            grid_data.triggered = true
            grid_data.ready_trigger = true
        end
    end
    --新地图
    if data.newMap and #data.newMap > 0 then
        local new_map_data = data.newMap[1]
        _instance.new_map_data = new_map_data
    end
    --更新免费次数
    _instance.main_page_data.freeCostTimes = data.freeCostTimes
    _instance.go_rewards = data.awards
    Event.Brocast(NetEvt.sgGoGrid,data,req_data)
end

function RSP.sgChangeRole(data,req_data)
    --当前的RoleID
    Event.Brocast(NetEvt.sgChangeRole,data.data,req_data)
end

function RSP.sgGameInfo(data,req_data)
    _instance.game_data = data.data
    Event.Brocast(NetEvt.sgGameInfo,data.data,req_data)
end

function RSP.sgGameRank(data,req_data)
    _instance.game_rank_data = data.data
    Event.Brocast(NetEvt.sgGameRank,data.data,req_data)
end

function RSP.sgGameRankAll(data,req_data)
    _instance.server_rank_data = data.data
    Event.Brocast(NetEvt.sgGameRankAll,data.data,req_data)
end

function RSP.sgGameResult(data,req_data)
    Event.Brocast(NetEvt.sgGameResult,data.data,req_data)
    local self = _instance
    self:sgGameInfo(self.activity_id)
end

--endregion--------------------------------------RSP----------------------------
return M


