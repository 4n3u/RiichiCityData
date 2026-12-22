--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/11/25
    Comment     : 周报数据管理
]]
---@class ReportWeeklyModel
local M = class()

local RSP = {}
NetEvt.weeklyReport = "weeklyReport"
NetEvt.weeklyReportShare = "weeklyReportShare"

---@class ReportWeeklyInfo
---@field hasReport boolean 是否已生成周报
---@field updating boolean 周报是否正在更新，开放时间由服务端判断
---@field weekStart number 统计周起始日yyyymmdd，由服务端返回
---@field createdAt number 生成时间，Unix秒
---@field noLogin boolean 上周未登录的兜底周报
---@field keyword number 上周关键词编号
---@field activity table 上周活跃
---@field rank table 段位战，modes包含四麻、三麻、16张
---@field casual table 休闲场
---@field academy table 智雀学院
---@field highlight table 上周高光
---@field misfortune table 上周惨案
---@field growth table 雀士成长
---@field friend table 好友高光
---@field serverHighlight table 全服高光
---@field anecdote table 一番趣事
---@field summary table 周报小结
---@field shareAwarded boolean 本周首次分享奖励是否已领取
---@field shareAwards table 首次分享奖励，供气泡展示

--初始化
function M:Init()
    self.weekly_report_data = nil
    self.weekly_report_read_week = nil
    self.weekly_report_request_id = (self.weekly_report_request_id or 0) + 1
    self.match_detail_data = {}
    self.ms_game_data = {}
    self.ms_settlement_handler = nil
    self.ms_lifetime = (self.ms_lifetime or 0) + 1
end

--清理，由ModelManager统一调用，关闭界面时保留缓存。
function M:Release()
    self.weekly_report_data = nil
    self.weekly_report_read_week = nil
    self.weekly_report_request_id = (self.weekly_report_request_id or 0) + 1
    self.match_detail_data = {}
    self.ms_game_data = {}
    self.ms_settlement_handler = nil
    self.ms_lifetime = (self.ms_lifetime or 0) + 1
end

--返回weeklyReportInfo原始结构；nil表示尚未收到成功回包，hasReport=false表示服务端暂无周报。
---@return ReportWeeklyInfo|nil
function M:GetWeeklyReportData()
    return self.weekly_report_data
end

function M:GetUpdatingText()
    --正式多语言Key后补，按用户确认先使用完整中文占位。
    return self.weekly_report_data and self.weekly_report_data.updating and "周报正在更新" or ""
end

function M:GetCasualReportData()
    local data = self.weekly_report_data
    if not data or not data.hasReport or data.noLogin then
        return nil
    end
    return data.casual
end

function M:HasCasualReportData()
    local data = self:GetCasualReportData()
    if not data then
        return false
    end
    local stats = data.stats
    return stats.bleedingRoomCnt + stats.sixteenRoomCnt + stats.oneGameRoomCnt +
        stats.seventeenRoomCnt + stats.matchRoomCnt + stats.flushRoomCnt > 0
end

function M:GetAcademyReportData()
    local data = self.weekly_report_data
    if not data or not data.hasReport or data.noLogin then
        return nil
    end
    return data.academy
end

--服务端已按完成次数及并列优先级选好模式，全部为0时返回0。
function M:GetAcademyMostPlayedMode()
    local data = self:GetAcademyReportData()
    return data and data.stats.topMode or 0
end

function M:GetHighlightReportData()
    local data = self.weekly_report_data
    if not data or not data.hasReport or data.noLogin then
        return nil
    end
    return data.highlight
end

function M:HasHighlightReportData()
    local data = self:GetHighlightReportData()
    return data ~= nil and data.stats.handId ~= ""
end

function M:GetMisfortuneReportData()
    local data = self.weekly_report_data
    if not data or not data.hasReport or data.noLogin then
        return nil
    end
    return data.misfortune
end

function M:GetGrowthReportData()
    local data = self.weekly_report_data
    if not data or not data.hasReport or data.noLogin then
        return nil
    end
    return data.growth
end

function M:GetFriendReportData()
    local data = self.weekly_report_data
    if not data or not data.hasReport or data.noLogin then
        return nil
    end
    return data.friend
end

function M:HasFriendReportData()
    local data = self:GetFriendReportData()
    return data ~= nil and #data.items > 0
end

function M:GetServerHighlightData()
    local data = self.weekly_report_data
    --全服高光的展示条件是All，不依赖玩家上周是否登录。
    if not data or not data.hasReport then
        return nil
    end
    return data.serverHighlight
end

function M:GetAnecdoteReportData()
    local data = self.weekly_report_data
    --一番趣事统计全服人数，按All口径展示，不依赖玩家上周是否登录。
    if not data or not data.hasReport then
        return nil
    end
    return data.anecdote
end

function M:GetSummaryReportData()
    local data = self.weekly_report_data
    --兜底周报也有关键词和本周宜忌，小结页不按noLogin隐藏。
    if not data or not data.hasReport then
        return nil
    end
    return data.summary
end

--UTC的15分钟桶按本机时区汇总到十二个时段，首段为23:00～01:00。
function M:GetSummaryTimePeriods()
    local data = self:GetSummaryReportData()
    if not data then
        return nil,nil
    end
    local periods = {}
    for idx = 1,12 do
        periods[idx] = {win = 0,deal = 0}
    end
    local offset = DateUtil.GetLocalTimeZone() / 60
    for _,item in ipairs(data.timeBins) do
        local idx = math.floor(((item.bin * 15 + offset + 60) % 1440) / 120) + 1
        periods[idx].win = periods[idx].win + item.winCnt
        periods[idx].deal = periods[idx].deal + item.dealInCnt
    end
    local good,bad,max_win,max_deal = nil,nil,0,0
    for idx,item in ipairs(periods) do
        if item.win > max_win then
            good,max_win = idx,item.win
        end
    end
    for idx,item in ipairs(periods) do
        if idx ~= good and item.deal > max_deal then
            bad,max_deal = idx,item.deal
        end
    end
    return good,bad
end

function M:HasExploredSummaryFortune()
    local data = self.weekly_report_data
    if not data or not data.hasReport then
        return false
    end
    local user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    return csharp.PlayerPrefs.GetInt("weekly_report_fortune_" .. user_id,0) == data.weekStart
end

function M:ExploreSummaryFortune()
    local data = self.weekly_report_data
    if not data or not data.hasReport then
        return
    end
    --协议只提供已选定的宜忌；本机按账号保存已探索的报告周，不重新抽取结果。
    local user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    csharp.PlayerPrefs.SetInt("weekly_report_fortune_" .. user_id,data.weekStart)
    csharp.PlayerPrefs.Save()
end

--现有小窗播放器使用RankYiManInfo字段名；单独适配，不改周报原始快照。
function M:CreateServerVideoData(data)
    return {id = data.id,userID = data.userId,nickname = data.nickname,roleID = data.roleId,
        skinID = data.skinId,headID = data.headId,model = data.model,userTag = data.userTag,
        profileFrameId = data.profileFrameId,paiPuNotID = data.paiPuNotId,handID = data.handId,
        yiManTimes = data.yiManTimes,fangList = data.fangList,likeInfoList = data.likeInfoList,
        likeCnt = data.likeCnt,playCnt = data.playCnt,gainCoins = data.gainCoins,initWindSite = data.initWindSite,
        likeContentID = 0,sendCoins = 0,isCollect = false,hasPlayed = false,isWeeklyReport = true}
end

--界面和图表直接接收起止日期文本；日期仅由报告周生成，不取客户端当前周。
function M:GetWeekDateRange(date_format,include_empty)
    local data = self.weekly_report_data
    if not data or (not data.hasReport and not include_empty) or (data.weekStart or 0) <= 0 then
        return "",""
    end
    local year = math.floor(data.weekStart / 10000)
    local month = math.floor(data.weekStart / 100) % 100
    local day = data.weekStart % 100
    local start_time = DateUtil.Time({year = year,month = month,day = day,hour = 12,min = 0,sec = 0})
    local end_time = DateUtil.Time({year = year,month = month,day = day + 6,hour = 12,min = 0,sec = 0})
    date_format = date_format or "%m.%d"
    return DateUtil.Date(date_format,start_time),DateUtil.Date(date_format,end_time)
end

--按模式编号取数据，不依赖服务端数组顺序。
function M:GetRankModeData(mode)
    local data = self.weekly_report_data
    if not data or not data.hasReport or data.noLogin then
        return nil
    end
    for _,item in ipairs(data.rank.modes) do
        if item.mode == mode then
            return item
        end
    end
end

function M:GetDefaultRankMode()
    for _,mode in ipairs({4,3,16}) do
        local data = self:GetRankModeData(mode)
        if data and data.panel.roomCnt > 0 then
            return mode
        end
    end
    return 4
end

function M:HasRankReportData()
    for _,mode in ipairs({4,3,16}) do
        local data = self:GetRankModeData(mode)
        if data and data.panel.roomCnt > 0 then
            return true
        end
    end
    return false
end

--按段位模式独立缓存，对应weeklyReportInfo.rank.modes中的detail。
function M:SetMatchDetailData(player_count,data)
    if player_count ~= 3 and player_count ~= 4 and player_count ~= 16 then
        return false
    end
    self.match_detail_data[player_count] = data
    return true
end

function M:GetMatchDetailData(player_count)
    if player_count ~= 3 and player_count ~= 4 and player_count ~= 16 then
        return nil
    end
    return self.match_detail_data[player_count]
end

--结算缓存；每周首次和奖励以weeklyReportKnock回包为准，不由客户端推算。
function M:SetMsGameData(data)
    if not data then
        return false
    end
    self.ms_game_data = {weekId = data.weekId,rewardClaimed = data.rewardClaimed,totalTimes = data.totalTimes}
    return true
end

--handler(request,done)，done返回已确认的rewards、firstReward、totalTimes、rewardClaimed。
function M:SetMsGameSettlementHandler(handler)
    if handler ~= nil and type(handler) ~= "function" then
        return false
    end
    self.ms_settlement_handler = handler
    return true
end

function M:SettleMsGame(role_idx,hit_count,callback)
    if role_idx ~= 1 and role_idx ~= 2 and role_idx ~= 3 then
        return false
    end
    local state,lifetime = self.ms_game_data,self.ms_lifetime
    local completed = false
    local function done(response)
        if completed or self.ms_lifetime ~= lifetime then
            return
        end
        completed = true
        local result = {rewards = {},firstReward = false,totalTimes = state.totalTimes,rewardPending = true}
        if response then
            result.rewardPending = false
            for _,item in ipairs(response.rewards or {}) do
                local num = item.num or item.count
                if num and num > 0 and item.itemID then
                    local copy = {}
                    for key,value in pairs(item) do
                        copy[key] = value
                    end
                    result.rewards[#result.rewards + 1] = copy
                end
            end
            result.firstReward = response.firstReward or false
            result.totalTimes = response.totalTimes or result.totalTimes
            --旧周的迟到回包不能覆盖后来同步的新周状态。
            if self.ms_game_data == state then
                if response.rewardClaimed ~= nil then
                    state.rewardClaimed = response.rewardClaimed
                elseif result.firstReward then
                    state.rewardClaimed = true
                end
                state.totalTimes = result.totalTimes
            end
        end
        if callback then
            callback(result)
        end
    end
    if self.ms_settlement_handler then
        self.ms_settlement_handler({roleIdx = role_idx,hitCnt = hit_count,weekId = state.weekId,rewardClaimed = state.rewardClaimed},done)
    else
        self:weeklyReportKnock(role_idx,hit_count,function(info)
            if not info then
                done(nil);
                return
            end
            local rewards = {}
            for idx,item in ipairs(info.awards) do
                rewards[idx] = {category = item.category,itemID = item.itemId,num = item.count}
            end
            done({rewards = rewards,firstReward = info.first,totalTimes = info.knockCnt})
        end)
    end
    return true
end

--保存本地或点击社交渠道后的分享结算；奖励和首次状态以服务端为准。
function M:ShareReport(callback)
    self:weeklyReportShare(function(info)
        if not info then
            return
        end
        local report = self.weekly_report_data
        if report then
            report.shareAwarded = true
        end
        local rewards = {}
        for idx,item in ipairs(info.awards) do
            rewards[idx] = {category = item.category,itemID = item.itemId,num = item.count}
        end
        Event.Brocast(NetEvt.weeklyReportShare,info)
        if callback then
            callback(rewards)
        end
    end)
end

--region-----------------------------------------REQ----------------------------

--只负责敲打协议请求，callback接收原始weeklyReportKnockInfo；失败返回nil。
function M:weeklyReportKnock(developer,hit_count,callback)
    local data = {developer = developer,hitCnt = hit_count}
    local params = {callback = callback}
    params.errorBackFun = function()
        RSP.weeklyReportKnock(self,nil,params,true)
    end
    HttpUtil.MjGamePost("activity/weeklyReportKnock",data,function(ret_data,req_data,net_error)
        RSP.weeklyReportKnock(self,ret_data,params,net_error)
    end,params,nil,nil,true)
end

--只负责分享协议请求，callback接收原始weeklyReportShareInfo；失败返回nil。
function M:weeklyReportShare(callback)
    local data = {}
    local params = {callback = callback}
    params.errorBackFun = function()
        RSP.weeklyReportShare(self,nil,params,true)
    end
    HttpUtil.MjGamePost("activity/weeklyReportShare",data,function(ret_data,req_data,net_error)
        RSP.weeklyReportShare(self,ret_data,params,net_error)
    end,params,nil,nil,true)
end

--本人周报页签展示完成后上报；同一报告周只发一次，失败后允许下次刷新重试。
function M:weeklyReportMarkRead()
    local report = self.weekly_report_data
    if not report or not report.hasReport or report.updating or self.weekly_report_read_week == report.weekStart then
        return
    end
    self.weekly_report_read_week = report.weekStart
    --由服务端确定当前可见的周报，请求不再传weekStart。
    local data = {}
    local params = {errorBackFun = function()
        self.weekly_report_read_week = nil
    end}
    HttpUtil.MjGamePost("activity/weeklyReportMarkRead",data,function(ret_data,req_data,net_error)
        if net_error then
            params.errorBackFun();
            return
        end
        --红点状态由服务端推送更新。
    end,params,nil,nil,true)
end

--接口只返回最近一周，不传本地日期或模式参数。
function M:weeklyReport()
    local data = {}
    self.weekly_report_request_id = self.weekly_report_request_id + 1
    local request_id = self.weekly_report_request_id
    HttpUtil.MjGamePost("activity/weeklyReport",data,function(ret_data,req_data)
        if self.weekly_report_request_id ~= request_id then
            return
        end
        RSP.weeklyReport(self,ret_data,req_data)
    end,data)
end

--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------

function RSP.weeklyReportKnock(self,ret_data,req_data,net_error)
    if req_data.callback then
        req_data.callback(not net_error and ret_data.data or nil)
    end
end

function RSP.weeklyReportShare(self,ret_data,req_data,net_error)
    if req_data.callback then
        req_data.callback(not net_error and ret_data.data or nil)
    end
end

function RSP.weeklyReport(self,ret_data,req_data)
    local data = ret_data.data
    self.weekly_report_data = data
    self.match_detail_data = {}
    if data.hasReport then
        for _,mode in ipairs(data.rank.modes) do
            self:SetMatchDetailData(mode.mode,mode.detail)
        end
    end
    Event.Brocast(NetEvt.weeklyReport,data,req_data)
end

--endregion--------------------------------------RSP----------------------------

return M
