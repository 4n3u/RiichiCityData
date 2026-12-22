--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2023/11/18 10:43:08
    Comment:    模拟经营小游戏（模拟人生+股市大亨）
]]
local M = class()

--各种属性配置
local AttrType = {
    Intelligence = 100, --智力
    Charm        = 101, --魅力
    Strength     = 102, --体力
    Power        = 103, --雀力
    Wealth       = 104, --财富
    Money        = 105, --金钱， 一番券
    Social       = 106, --社交
    Exp          = 107, --社会经验
    ActPower     = 108  --行动力
}

local AttrTypeCfg = {
    [AttrType.Intelligence] = {
        --智力
        node = "intelligence",
        name = "act_xmas2023_game_att_003",
        id   = 100,
        color = "#C97DFF"
    },
    [AttrType.Charm] = {
        --魅力
        node = "charm",
        name = "act_xmas2023_game_att_002",
        id   = 101,
        color = "#50D4FF"
    },
    [AttrType.Strength] = {
        --体力
        node = "strength",
        name = "act_xmas2023_game_att_004",
        id   = 102,
        color = "#65A5FF"
    },
    [AttrType.Power] = {
        --雀力
        node = "power",
        name = "act_xmas2023_game_att_006",
        id   = 103,
        color = "#FFDD71"
    },
    [AttrType.Wealth] = {
        --财富
        node = "wealth",
        name = "act_xmas2023_game_att_005",
        id   = 104,
    },
    [AttrType.Money] = {
        --金钱， 一番券
        node = "money",
        name = "act_xmas2023_game_att_009",
        id   = 105,
        color = "#FF9C44"
    },
    [AttrType.Social] = {
        --社交
        node = "social",
        name = "act_xmas2023_game_att_007",
        id   = 106,
        color = "#B4EA57"
    },
    [AttrType.Exp] = {
        --社会经验
        node = "exp",
        name = "act_xmas2023_game_att_008",
        id   = 107,
        color = "#FF91AD"
    },
    [AttrType.ActPower] = {
        --行动力
        node = "actPower",
        name = "act_xmas2023_game_att_010",
        id   = 108,
    }
}

local EventType = {
    Fixed         = 0,  -- 固定事件
    Select        = 1,  -- 选择事件
    PrepareMatch  = 10, -- 认真备战
    VisitOpponent = 11, -- 前往拜访对手
    WinMatch      = 12, -- 赢得比赛
    LoseMatch     = 13, -- 输掉比赛
}

--游戏阶段
local GameStage = {
    GameStart    = 0,
    DreamStart   = 1,
    TianHeTravel = 2,
    QueShiTravel = 3,
    Settlement   = 4,
}

--网络消息
local RSP = {}

--此模块使用到的事件定义
InternalEvt.simulated_win_close = "simulated_win_close"
InternalEvt.simulated_day_close = "simulated_day_close"
InternalEvt.simulated_settlement_close = "simulated_settlement_close"
InternalEvt.simulated_choose_call = "simulated_choose_call"
InternalEvt.simulated_choose_close = "simulated_choose_close"
InternalEvt.simulated_result_close = "simulated_result_close"
InternalEvt.simulated_game_close = "simulated_game_close"
--NetEvent
InternalEvt.gameSimsInfo = "gameSimsInfo"
InternalEvt.gameSimsRank = "gameSimsRank"
InternalEvt.gameSimsRankAll = "gameSimsRankAll"
InternalEvt.gameSimsReceiveTaskAward = "gameSimsReceiveTaskAward"
InternalEvt.gameSimsUserInfo = "gameSimsUserInfo"
InternalEvt.gameSimsStartCareer = "gameSimsStartCareer"
InternalEvt.gameSimsTeenageInfo = "gameSimsTeenageInfo"
InternalEvt.gameSimsTeenageSelect = "gameSimsTeenageSelect"
InternalEvt.gameSimsAdultInfo = "gameSimsAdultInfo"
InternalEvt.gameSimsApplyJob = "gameSimsApplyJob"
InternalEvt.gameSimsPastimeCost = "gameSimsPastimeCost"
InternalEvt.gameSimsPastimeSelect = "gameSimsPastimeSelect"
InternalEvt.gameSimsInvestCost = "gameSimsInvestCost"
InternalEvt.gameSimsInvestSelect = "gameSimsInvestSelect"
InternalEvt.gameSimsStockOpen = "gameSimsStockOpen"
InternalEvt.gameSimsStockTrade = "gameSimsStockTrade"
InternalEvt.gameSimsLuckBet = "gameSimsLuckBet"
InternalEvt.gameSimsHouseTrade = "gameSimsHouseTrade"
InternalEvt.gameSimsVehicleTrade = "gameSimsVehicleTrade"
InternalEvt.gameSimsVisitRole = "gameSimsVisitRole"
InternalEvt.gameSimsEndToday = "gameSimsEndToday"
InternalEvt.gameSimsLifeInfo = "gameSimsLifeInfo"
InternalEvt.gameSimsMatchInfo = "gameSimsMatchInfo"
InternalEvt.gameSimsMatchSelect = "gameSimsMatchSelect"
InternalEvt.gameSimsEndLife = "gameSimsEndLife"


local _instance
--初始化
function M:Init()
    _instance = self
    self.activity_id = 112001 --这个写死
    self.game_enter_data = nil
    self.friend_rank_data = nil
    self.server_rank_data = nil
    self.game_achievement_data = nil
    self.user_info_data = nil
    self.child_age_data = nil
    self.young_age_data = nil
    self.business_data = nil
    self.pass = false
    self.settlement_data = nil
    self.play_sound_ald = {}
    self.end_day_data = nil
end

--清理
function M:Release()
    _instance = nil
end

function M:GetShowPass()
    return self.pass
end

function M:SetNeedPass(flag)
    self.pass = flag
end

--公用方法
--%@modle_public_fun
function M:GetChooseCfgByEventId(eventId)
    local cfg = Configuration.simulated_config
    if cfg and cfg.Choose then
        return cfg.Choose[eventId]
    end
    return nil
end

function M:GetDisplayByEventId(eventId)
    local cfg = Configuration.simulated_config
    if cfg and cfg.Display then
        return cfg.Display[eventId]
    end
    return nil
end

function M:GetTeamByEventId(eventId)
    local cfg = Configuration.simulated_config
end

function M:GetAttrType()
    return AttrType
end

function M:GetAttrTypeConfig()
    return AttrTypeCfg
end

function M:GetEventType()
    return EventType
end

function M:GetGameStage()
    return GameStage
end

function M:GetGameEnterData()
    return self.game_enter_data
end

function M:GetFriendRankData()
    return self.friend_rank_data
end

function M:GetServerRankData()
    return self.server_rank_data
end

function M:GetGameAchievementData()
    return self.game_achievement_data
end

function M:GetUserInfoDate()
    return self.user_info_data
end

function M:GetChildAgeData()
    return self.child_age_data
end

function M:GetBusinessData()
    return self.business_data
end

function M:GetAttrVal(id)
    if self.user_info_data == nil then
        return 0
    end
    local attrs = self.user_info_data.attrs
    for _,v in pairs(attrs or {}) do
        if v.attrId == id then
            return v.count
        end
    end
    return 0
end

function M:GetSettlementData()
    return self.settlement_data
end

function M:GetYuangAgeData()
    return self.young_age_data
end

function M:GetEndDayData()
    return self.end_day_data
end

function M:CalFontSize(textCmp,content)
    if LocalizationUtil.GetLanguage() == LanguageType.English then
        textCmp.resizeTextForBestFit = false
        textCmp.fontSize = 30
    else
        textCmp.resizeTextForBestFit = false
        local len =  utf8.len(content)
        local font_size = 34
        if len >= 160 then
            font_size = 20
        elseif len >= 120 then
            font_size = 24
        elseif len >= 90 then
            font_size = 28
        elseif len >= 70 then
            font_size = 32
        end
        textCmp.fontSize = font_size
    end
end

function M:GetRoleSoundAldPlay(role_id)
    if role_id == nil then
        return true
    end
    local flag = self.play_sound_ald[role_id]
    if flag then
        return true
    end
    return false
end

function M:SetRoleSoundAldPlay(role_id)
    if role_id == nil then
        return
    end
    self.play_sound_ald[role_id] = true
end

-- function M:SetStoryDone(stage,eventId)
--     if stage == GameStage.DreamStart then
--         for k,v in pairs(self.child_age_data or {}) do
--             if v.eventInfo and v.eventInfo.eventId == eventId then
--                 v.eventInfo.done = true
--                 break
--             end
--         end
--     elseif stage == GameStage.QueShiTravel then
--         for k,v in pairs(self.young_age_data or {}) do
--             if v.eventInfo and v.eventInfo.eventId == eventId then
--                 v.eventInfo.done = true
--                 break
--             end
--         end
--     end
-- end

--获取属性的描述
function M:GetAttrDescStr(attr_list,flag,class_str)
    local add_str = class_str or ","
    if attr_list == nil  or #attr_list <= 0 then
        return ""
    end
    local des = ""
    for k,v in pairs(attr_list or {}) do
        local attr_cfg = AttrTypeCfg[v.attrId]
        if attr_cfg then
            local name = i18NStr[attr_cfg.name]
            local bef = ""
            local ef = ""
            local show_num = 0
            if v.changeRate and v.changeRate ~= 0 then
                if v.changeRate > 0 then
                    bef = "+"
                end
                ef = "%"
                show_num = v.changeRate
            else
                if v.count > 0 then
                    bef = "+"
                end
                show_num = v.count
            end 
            if des == "" then
                des = des..name.." "..bef..tostring(show_num)..ef
            else
                des = des..add_str..name.." "..bef..tostring(show_num)..ef
            end
          
        end
    end

    if flag then
        return des
    else
        return "("..des..")"
    end
end

function M:GetAttrName(attrId)
    if attrId == nil  then
        return ""
    end
    local attr_cfg = AttrTypeCfg[attrId]
    if attr_cfg then
        local name = i18NStr[attr_cfg.name]
        return name
    end
    return ""
end

function M:UpdateAttrVal(attrs)
    if self.user_info_data == nil then
        return
    end
    
    self.user_info_data.attrs = attrs
end

function M:PushProgrammers(schedules)
    if self.business_data == nil then
        return
    end
    --添加新的日程
    for _,v in pairs(schedules or {}) do
        table.insert(self.business_data.schedules,v)
    end
end

--endregion--------------------------------------REQ---------------------------
function M:gameSimsInfo()
    local data = {activityId = self.activity_id}
    HttpUtil.MjGamePost("activity/gameSimsInfo", data, RSP.gameSimsInfo, data)
end

function M:gameSimsRank()
    local data = {activityId = self.activity_id}
    HttpUtil.MjGamePost("activity/gameSimsRank", data, RSP.gameSimsRank, data)
end

function M:gameSimsRankAll()
    local data = {activityId = self.activity_id}
    HttpUtil.MjGamePost("activity/gameSimsRankAll", data, RSP.gameSimsRankAll, data)
end

function M:gameSimsReceiveTaskAward(id,category)
    local data = {activityId = self.activity_id,id = id,category = category}
    HttpUtil.MjGamePost("activity/gameSimsReceiveTaskAward", data, RSP.gameSimsReceiveTaskAward, data)
end

function M:gameSimsUserInfo(isRefresh)
    local data = {activityId = self.activity_id,isRefresh = isRefresh}
    HttpUtil.MjGamePost("activity/gameSimsUserInfo", data, RSP.gameSimsUserInfo, data)
end

function M:gameSimsStartCareer(stage)
    local data = {activityId = self.activity_id,stage = stage}
    HttpUtil.MjGamePost("activity/gameSimsStartCareer", data, RSP.gameSimsStartCareer, data)
end

function M:gameSimsTeenageInfo()
    local data = {activityId = self.activity_id}
    HttpUtil.MjGamePost("activity/gameSimsTeenageInfo", data, RSP.gameSimsTeenageInfo, data)
end

function M:gameSimsTeenageSelect(age,eventId)
    local data = {activityId = self.activity_id,age = age,eventId = eventId}
    HttpUtil.MjGamePost("activity/gameSimsTeenageSelect", data, RSP.gameSimsTeenageSelect, data)
end

--获取小游戏信息
function M:gameSimsAdultInfo()
    local data = {activityId = self.activity_id}
    HttpUtil.MjGamePost("activity/gameSimsAdultInfo", data, RSP.gameSimsAdultInfo, data)
end

--应聘工作
function M:gameSimsApplyJob(jobId)
    local data = {activityId = self.activity_id,jobId = jobId}
    HttpUtil.MjGamePost("activity/gameSimsApplyJob", data, RSP.gameSimsApplyJob, data,true)
end

--选择娱乐
function M:gameSimsPastimeCost(pastimeId)
    local data = {activityId = self.activity_id,pastimeId = pastimeId}
    HttpUtil.MjGamePost("activity/gameSimsPastimeCost", data, RSP.gameSimsPastimeCost, data)
end

--娱乐事件选择
function M:gameSimsPastimeSelect(pastimeId,eventId)
    local data = {activityId = self.activity_id,pastimeId = pastimeId,eventId = eventId}
    HttpUtil.MjGamePost("activity/gameSimsPastimeSelect", data, RSP.gameSimsPastimeSelect, data) 
end

--投资选择
function M:gameSimsInvestCost(investId,actId)
    local data = {activityId = self.activity_id,investId = investId,actId = actId}
    HttpUtil.MjGamePost("activity/gameSimsInvestCost", data, RSP.gameSimsInvestCost, data) 
end

--投资事件选择
function M:gameSimsInvestSelect(investId,actId,eventId)
    local data = {activityId = self.activity_id,investId = investId,actId = actId,eventId = eventId}
    HttpUtil.MjGamePost("activity/gameSimsInvestSelect", data, RSP.gameSimsInvestSelect, data) 
end

--开市
function M:gameSimsStockOpen()
    local data = {activityId = self.activity_id}
    HttpUtil.MjGamePost("activity/gameSimsStockOpen", data, RSP.gameSimsStockOpen, data) 
end

--股票买卖
function M:gameSimsStockTrade(stockId,amount,isSell)
    local data = {activityId = self.activity_id,stockId = stockId,amount = amount,isSell = isSell}
    HttpUtil.MjGamePost("activity/gameSimsStockTrade", data, RSP.gameSimsStockTrade, data) 
end

--运势交易
function M:gameSimsLuckBet(luckId)
    local data = {activityId = self.activity_id,luckId = luckId}
    HttpUtil.MjGamePost("activity/gameSimsLuckBet", data, RSP.gameSimsLuckBet, data) 
end

--房产交易
function M:gameSimsHouseTrade(houseId,isSell)
    local data = {activityId = self.activity_id,houseId = houseId,isSell = isSell}
    HttpUtil.MjGamePost("activity/gameSimsHouseTrade", data, RSP.gameSimsHouseTrade, data) 
end

--出行交易
function M:gameSimsVehicleTrade(vehicleId,isSell)
    local data = {activityId = self.activity_id,vehicleId = vehicleId,isSell = isSell}
    HttpUtil.MjGamePost("activity/gameSimsVehicleTrade", data, RSP.gameSimsVehicleTrade, data) 
end

--活动交易
function M:gameSimsVisitRole(placeId,roleId)
    local data = {activityId = self.activity_id,roleId = roleId,placeId = placeId}
    HttpUtil.MjGamePost("activity/gameSimsVisitRole", data, RSP.gameSimsVisitRole, data) 
end

--结束一天
function M:gameSimsEndToday()
    local data = {activityId = self.activity_id}
    HttpUtil.MjGamePost("activity/gameSimsEndToday", data, RSP.gameSimsEndToday, data) 
end

--游戏总结
function M:gameSimsLifeInfo()
    local data = {activityId = self.activity_id}
    HttpUtil.MjGamePost("activity/gameSimsLifeInfo", data, RSP.gameSimsLifeInfo, data) 
end

--雀士之路故事
function M:gameSimsMatchInfo()
    local data = {activityId = self.activity_id}
    HttpUtil.MjGamePost("activity/gameSimsMatchInfo", data, RSP.gameSimsMatchInfo, data) 
end

--雀士之路选择
function M:gameSimsMatchSelect(eventId)
    local data = {activityId = self.activity_id,eventId = eventId}
    HttpUtil.MjGamePost("activity/gameSimsMatchSelect", data, RSP.gameSimsMatchSelect, data) 
end

function M:gameSimsEndLife()
    local data = {activityId = self.activity_id}
    HttpUtil.MjGamePost("activity/gameSimsEndLife", data, RSP.gameSimsEndLife, data) 
end

--region-----------------------------------------RSP----------------------------

function RSP.gameSimsInfo(ret_data,req_data)
    _instance.game_enter_data = ret_data.data
    Event.Brocast(InternalEvt.gameSimsInfo,ret_data,req_data)
end

function RSP.gameSimsRank(ret_data,req_data)
    _instance.friend_rank_data = ret_data.data
    Event.Brocast(InternalEvt.gameSimsRank,ret_data.data,req_data)
end

function RSP.gameSimsRankAll(ret_data,req_data)
    _instance.server_rank_data = ret_data.data
    Event.Brocast(InternalEvt.gameSimsRankAll,ret_data.data,req_data)
end

function RSP.gameSimsReceiveTaskAward(ret_data,req_data)
    local show_rewards = nil
    if _instance.game_enter_data then
        local aim_award = nil
        local award_list  = _instance.game_enter_data.progressList
        for k,v in pairs(award_list or {}) do
            if v.id == req_data.id then
                v.status = EnumDefine.TaskStatus.Received
                aim_award = v
                break
            end
        end
        if aim_award then
            show_rewards = {}
            for k,v in pairs(aim_award.award or {}) do
                local item = {itemID = v.itemId, num = v.count, category = v.category}
                table.insert(show_rewards,item)
            end
        end
    end
    Event.Brocast(InternalEvt.gameSimsReceiveTaskAward,ret_data.data,req_data,show_rewards)
end

function RSP.gameSimsUserInfo(ret_data,req_data)
    -- 0  require  int                        maxScore;     // 最高得分
    -- 1  require  int                        refreshLimit; // 刷新次数限制, -1不限制
    -- 2  require  int                        times;        // 通关次数
    -- 3  require  int                        stage;        // 阶段 0-4，0.开局 1.梦境的开始 2.天和之旅 3.雀士之路 4.总结
    -- 4  require  int                        intelligence; // 智力
    -- 5  require  int                        charm;        // 魅力
    -- 6  require  int                        strength;     // 体力
    -- 7  require  int                        power;        // 雀力
    -- 8  require  int                        wealth;       // 财富
    -- 9  require  int                        money;        // 金钱，一番券
    -- 10 require  int                        social;       // 社交
    -- 11 require  int                        exp;          // 社会经验
    -- 12 require  int                        actPower;     // 行动力
    -- 13 optional vector<gameSimsTalentInfo> talentList;   // 天赋列表
    _instance.user_info_data = ret_data.data
    Event.Brocast(InternalEvt.gameSimsUserInfo,ret_data.data,req_data)
end

function RSP.gameSimsStartCareer(ret_data,req_data)
    Event.Brocast(InternalEvt.gameSimsStartCareer,ret_data,req_data)
end

function RSP.gameSimsTeenageInfo(ret_data,req_data)
    local new_list = {}
    for _,v in pairs(ret_data.data or {}) do
        v.print_done = true
        local bef_data = ret_data.data[_ - 1]
        if bef_data then
            if bef_data.age == v.age then
                v.showtag = false
            else
                v.showtag = true
            end
        else
            v.showtag = true
        end
        table.insert(new_list,v)
    end
    _instance.child_age_data = new_list
    Event.Brocast(InternalEvt.gameSimsTeenageInfo,ret_data,req_data)
end

function RSP.gameSimsTeenageSelect(ret_data,req_data)
    local new_event_data = nil
    if ret_data.data and _instance.child_age_data then
        --插入一个接下来的事件
        new_event_data = {}
        if ret_data.data and #ret_data.data > 0 then
            for _,v in pairs(ret_data.data or {}) do
                v.print_done = false
                table.insert(new_event_data,v)
                table.insert(_instance.child_age_data,v)
                local len = #_instance.child_age_data
                local bef_data = _instance.child_age_data[len - 1]
                if bef_data then
                    if bef_data.age == v.age then
                        v.showtag = false
                    else
                        v.showtag = true
                    end
                else
                    v.showtag = true
                end
            end
        end
    end
    Event.Brocast(InternalEvt.gameSimsTeenageSelect,ret_data.data,req_data,new_event_data)
end

function RSP.gameSimsAdultInfo(ret_data,req_data)
    _instance.business_data = ret_data.data
    Event.Brocast(InternalEvt.gameSimsAdultInfo,ret_data.data,req_data)
end

function RSP.gameSimsApplyJob(ret_data,req_data)

    if ret_data.code == 756 then
        local origin = _instance.business_data.leftApplyTimes 
        _instance.business_data.leftApplyTimes = origin - 1
        CommonHelper.ShowTips(i18NStr.error_code_756)
    elseif GameModules.CheckHttpCode(ret_data,true) then
        if _instance.business_data then
            _instance.business_data.jobId = req_data.jobId
        end
        local origin = _instance.business_data.leftApplyTimes 
        _instance.business_data.leftApplyTimes = origin - 1
    end
    Event.Brocast(InternalEvt.gameSimsApplyJob,ret_data,req_data)    
end

function RSP.gameSimsPastimeCost(ret_data,req_data)
    --娱乐消费(data：返回事件)
    Event.Brocast(InternalEvt.gameSimsPastimeCost,ret_data.data,req_data)    
end

function RSP.gameSimsPastimeSelect(ret_data,req_data)
    --投资事件选择
    Event.Brocast(InternalEvt.gameSimsPastimeSelect,ret_data.data,req_data)  
end

function RSP.gameSimsInvestCost(ret_data,req_data)
    --投资事件
    Event.Brocast(InternalEvt.gameSimsInvestCost,ret_data.data,req_data)  
end

function RSP.gameSimsInvestSelect(ret_data,req_data)

    Event.Brocast(InternalEvt.gameSimsInvestSelect,ret_data.data,req_data)  
end

function RSP.gameSimsStockOpen(ret_data,req_data)
    if _instance.business_data and ret_data.data then
        _instance.business_data.stocks = ret_data.data
        _instance.business_data.stockOpenAt = os.time()
    end
    Event.Brocast(InternalEvt.gameSimsStockOpen,ret_data.data,req_data)  
end

function RSP.gameSimsStockTrade(ret_data,req_data)
    --股票交易
    if _instance.business_data and ret_data.data and ret_data.data[1] then
        local aim_idx = nil
        for idx,stock in pairs(_instance.business_data.stocks or {}) do
            if stock.stockId == req_data.stockId then
                aim_idx = idx
                break
            end
        end
        if aim_idx then
            --新的股票数据
            _instance.business_data.stocks[aim_idx] = ret_data.data[1]
        end
        local origin = _instance.business_data.leftStockTradeTimes  
        _instance.business_data.leftStockTradeTimes = origin - 1
    end
    Event.Brocast(InternalEvt.gameSimsStockTrade,ret_data.data[1],req_data)  
end

function RSP.gameSimsLuckBet(ret_data,req_data)
    --运势交易
    local get_data = nil
    local is_win = ret_data.data
    if is_win then
        if _instance.business_data then
            for _,luck in pairs(_instance.business_data.luck or {}) do
                if luck.luckId == req_data.luckId then
                      get_data = luck.gain
                   break
                end
            end
        end
    else
        CommonHelper.ShowTips(i18NStr.act_xmas2023_game_luck_tips_003)
    end

    if _instance.business_data then
        local origin = _instance.business_data.leftBetTimes
        _instance.business_data.leftBetTimes = origin - 1
    end

    Event.Brocast(InternalEvt.gameSimsLuckBet,ret_data.data,req_data,get_data)  
end

function RSP.gameSimsHouseTrade(ret_data,req_data)
    --房屋交易
    if _instance.business_data then
        local new_state = not req_data.isSell
        for k, house in pairs(_instance.business_data.houses or {}) do
            if house.houseId == req_data.houseId then
                house.isOwn = new_state
                break
            end
        end
        local origin_count = _instance.business_data.leftHouseTradeTimes
        _instance.business_data.leftHouseTradeTimes = origin_count - 1
    end
    Event.Brocast(InternalEvt.gameSimsHouseTrade,ret_data.data,req_data)  
end

function RSP.gameSimsVehicleTrade(ret_data,req_data)
    --出行交易
    local get_data = nil
    if _instance.business_data then
        local new_state = not req_data.isSell
        for k, vehicle in pairs(_instance.business_data.vehicles or {}) do
            if vehicle.vehicleId == req_data.vehicleId then
                vehicle.isOwn = new_state
                get_data = vehicle.gain
                break
            end
        end
        local origin = _instance.business_data.leftVehicleTradeTimes
        _instance.business_data.leftVehicleTradeTimes = origin - 1
    end
    Event.Brocast(InternalEvt.gameSimsVehicleTrade,ret_data.data,req_data,get_data)  
end

function RSP.gameSimsVisitRole(ret_data,req_data)
    --拜访好友
    if _instance.business_data then
        local is_find = false
        for k,visit in pairs(_instance.business_data.visitActivity or {}) do
            if visit.placeId == req_data.placeId then
                for _,data in pairs(visit.roleList or {}) do
                    if data.roleId == req_data.roleId then
                        data.level = data.level + 1
                        data.level = math.min(data.level,3)
                        is_find = true
                        break
                    end
                end
            end

            if is_find then
                break
            end
        end
        local origin =  _instance.business_data.leftVisitTimes
        _instance.business_data.leftVisitTimes = origin - 1
    end
    Event.Brocast(InternalEvt.gameSimsVisitRole,ret_data.data,req_data)  
end

function RSP.gameSimsEndToday(ret_data,req_data)
    --一天结束了
    _instance.play_sound_ald = {}
    _instance.end_day_data = ret_data.data
    Event.Brocast(InternalEvt.gameSimsEndToday,ret_data.data,req_data)
end

function RSP.gameSimsLifeInfo(ret_data,req_data)
    --总结
    _instance.settlement_data = ret_data.data
    Event.Brocast(InternalEvt.gameSimsLifeInfo,ret_data.data,req_data)  
end

function RSP.gameSimsMatchInfo(ret_data,req_data)
    local new_list_data = {}
    local aim_list = {}
    for k,v in pairs(ret_data.data or {}) do
        local event_data = v
        local event_info = event_data.eventInfo
        table.insert(aim_list,v)
    end

    for _,v in pairs(aim_list or {}) do
        v.print_done = true
        local bef_data = ret_data.data[_ - 1]
        if bef_data then
            if bef_data.year == v.year then
                v.showtag = false
            else
                v.showtag = true
            end
        else
            v.showtag = true
        end
        table.insert(new_list_data,v)
    end
    _instance.young_age_data = new_list_data
    Event.Brocast(InternalEvt.gameSimsMatchInfo,ret_data.data,req_data)  
end

function RSP.gameSimsMatchSelect(ret_data,req_data)
    local new_event_data = {}
    local data = ret_data.data
    if data and _instance.young_age_data then
        --插入一个选择事件
        if ret_data.data and #ret_data.data > 0 then
            for _,v in pairs(ret_data.data or {}) do
                v.print_done = false
                table.insert(new_event_data,v)
                table.insert(_instance.young_age_data,v)
                local len = #_instance.young_age_data
                local bef_data = _instance.young_age_data[len - 1]
                if bef_data then
                    if bef_data.year == v.year then
                        v.showtag = false
                    else
                        v.showtag = true
                    end
                else
                    v.showtag = true
                end
            end
        end
    end
    Event.Brocast(InternalEvt.gameSimsMatchSelect,ret_data.data,req_data,new_event_data)  
end

function RSP.gameSimsEndLife(ret_data,req_data)
    Event.Brocast(InternalEvt.gameSimsEndLife,ret_data.data,req_data)  
end

--endregion--------------------------------------RSP----------------------------
return M
