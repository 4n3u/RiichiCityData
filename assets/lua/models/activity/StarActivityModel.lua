--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/7/31 11:58:14
    Comment: 
]]
---@class StarActivityModel
local M = class()

--网络消息
local RSP = {}
--此模块使用到的事件定义
NetEvt.eXTeamPage = "eXTeamPage"
NetEvt.eXTeamTask = "eXTeamTask"
NetEvt.eXTeamDailyAward = "eXTeamDailyAward"
NetEvt.eXTeamRankPage = "eXTeamRankPage"
NetEvt.eXTeamRank = "eXTeamRank"
NetEvt.receiveEXTeamTask = "receiveEXTeamTask"
NetEvt.teamMatchPage = "teamMatchPage"
NetEvt.teamMatchRank = "teamMatchRank"
NetEvt.teamMatchRecord = "teamMatchRecord"
NetEvt.startTeamMatch = "startTeamMatch"
NetEvt.cancelTeamMatch = "cancelTeamMatch"
NetEvt.teamMatchCount = "teamMatchCount"
NetEvt.exTeamShop = "exTeamShop"
NetEvt.exTeamGiftDetail = "exTeamGiftDetail"
NetEvt.exTeamGiveGift = "exTeamGiveGift"
NetEvt.exTeamGiftAward = "exTeamGiftAward"
NetEvt.exTeamGiftPage = "exTeamGiftPage"
NetEvt.exTeamGiftRank = "exTeamGiftRank"
NetEvt.buyExTeamProduct = "buyExTeamProduct"
NetEvt.exTeamGuessPage = "exTeamGuessPage"
NetEvt.exTeamGuess = "exTeamGuess"
NetEvt.exTeamUserGuessPage = "exTeamUserGuessPage"

InternalEvt.starActivity = "starActivity"
InternalEvt.starActivityMainPlayAnimator = "starActivityMainPlayAnimator"
InternalEvt.starActivityRankPlayAnimator = "starActivityRankPlayAnimator"
InternalEvt.starActivityMainMeetingPlayAnimator = "starActivityMainMeetingPlayAnimator"

---@class UserRank
---@field id number 用户id
---@field nickname string 昵称
---@field roleId number 角色Id
---@field skinId number 皮肤Id
---@field profileFrameId number 头像框id
---@field rank number 排名
---@field point number 点数
---@field model number 角色形态

---@class EXTeamPageData
---@field user EXTeamUserData 成员信息
---@field taskRed boolean 任务红点
---@field dailyAwardRed boolean 每日奖励红点
---@field matchRed boolean 决胜大会红点

---@class EXTeamUserData
---@field userId number 用户Id
---@field level number 等级
---@field title number 头衔
---@field exp number 当前exp
---@field levelExp number 等级所需exp

---@class EXTeamTaskResultData
---@field week TaskProgressData[]
---@field monthly TaskProgressData[]

---@class TaskProgressData
---@field action number 任务
---@field times number  当前完成次数
---@field awardTimes number 领取奖励所需次数
---@field status number 任务状态
---@field award AwardData[]  任务奖励
---@field id number 任务id

---@class AwardData
---@field category number 物品类别
---@field itemId number  物品id
---@field count number  物品数量

---@class EXTeamRankPageData
---@field items EXTeamRankItemData[]
---@field refreshAt number  刷新时间
---@field settle boolean  是否结算


---@class EXTeamRankItemData
---@field rank number
---@field userID number
---@field nickname boolean
---@field roleID number
---@field skinID number
---@field titleID boolean
---@field profileFrameID number
---@field model number
---@field value boolean  排名数值
---@field kind EXTeamRankKind  排名类型

---@class EXTeamRankResultData
---@field kind EXTeamRankKind 排名类型
---@field items EXTeamRankItemData[]
---@field selfItem EXTeamRankItemData

---@class TeamMatchRecordData
---@field endTime number 结束时间
---@field userID number 玩家ID
---@field nickname number 玩家姓名

---@class TeamMatchRankItemData
---@field rank number 排名名次
---@field userID number 玩家ID
---@field nickname number 玩家姓名
---@field roleID number 角色ID
---@field skinID boolean  皮肤ID
---@field titleID number 称号ID
---@field profileFrameID number 头像框ID
---@field model number 角色形态
---@field value number
---@field absent boolean 是否缺席

---@class TeamMatchPageData
---@field preStartAt number 预赛开始时间
---@field preEndAt number 预赛结束时间
---@field finalStartAt number 决赛开始时间
---@field finalEndAt number 决赛结束时间
---@field month number 月份
---@field matchCount number 匹配人数
---@field canMatch boolean  是否能匹配
---@field rank number 个人排名
---@field value number 个人得分
---@field round number 决赛轮次
---@field nextAt number 下次开始时间
---@field classifyId string 分类id
---@field ranks TeamMatchRankItemData[] 排名
---@field stage number 0预赛 1正赛
---@field isMatching boolean 是否匹配中
---@field maxOpenMonth number 当前进行的最大月份

---@class TeamMatchPlayer
---@field userId number 用户Id
---@field rank number 排名
---@field pass boolean 是否晋级
---@field stage number 阶段 0预赛 1正赛

---@class ExTeamProductData
---@field id number 商品id
---@field product Award 商品内容
---@field payment Award 支付物品
---@field maxNum number 最多兑换次数
---@field exchangeNum number 当前次数
---@field monthRefresh boolean 是否是月刷新

---@class ExTeamGiftDetailData
---@field userTaskList ExTeamGiftTaskData[] 奖励列表
---@field point number 当前点数
---@field cycleBasePoint number 点数基数
---@field cyclePoint number 当前点数
---@field cycleAward Award[] 奖励

---@class ExTeamGiftTaskData
---@field taskId number 任务id
---@field status TaskStatus 任务状态
---@field point number 奖励分数
---@field award Award[] 奖励

---@class ExTeamGiftPageData
---@field user EXTeamUserData 用户信息
---@field point number 应援点数
---@field giftAward boolean 个人奖励红点
---@field ranks UserRank[] 排行
---@field fullTasks FullTaskResultData 全服应援

---@class FullTaskResultData
---@field tasks FullPointTaskData[] 全服任务
---@field maxPoint number 全服最大点数
---@field curPoint number 全服当前点数

---@class FullPointTaskData
---@field status TaskStatus 任务状态
---@field awards Award[] 奖励
---@field point number 奖励点数

---@class ExTeamGiftRankResultData
---@field rankList UserRank[] 排行信息
---@field self UserRank 自己

---@class ExTeamGuessPageData
---@field rank number 排名
---@field point number 分数
---@field topDistance number 距离一位数
---@field gameCount number 对局数
---@field totalGameCount number 总局数
---@field games ExTeamGameData[] 对局信息
---@field month string 时间字符串

---@class ExTeamGameData
---@field id string
---@field startAt number 开始时间
---@field point number 分数
---@field rank number 排名
---@field players number[] 玩家ID
---@field guess boolean 猜测结果
---@field guessRank number 猜测排名
---@field end boolean 是否结束

---@class ExTeamUserGuessPageData
---@field guessCount number
---@field winCount number
---@field winItemCount number
---@field games ExTeamGameData[]

---@type StarActivityModel
local _instance
--初始化
function M:Init()
    _instance = self

    self:InitData()
end

function M:InitData()
    ---@type TeamMatchPageData
    self.curTeamMatchPageData = nil
    ---@type TeamMatchRankItemData
    self.curSelfRankData = nil
    ---@type TeamMatchRankItemData[]
    self.teamMatchRankItemDatas = nil
    ---@type TeamMatchRecordData[]
    self.curTeamMatchRecordData = nil
    ---@type number
    self.matchExpireTime = nil
    ---@type ExTeamProductData[]
    self.exTeamShopData = nil
    ---@type ExTeamGiftDetailData
    self.personalRewardDatas = nil
    ---@type ExTeamGiftPageData
    self.exTeamGiftPageData = nil
    ---@type ExTeamGiftRankResultData
    self.exTeamGiftRankResultData = nil
    ---@type ExTeamGuessPageData
    self.exTeamGuessPageData = nil
    ---@type ExTeamUserGuessPageData
    self.exTeamUserGuessPageData = nil
    ---@type table<number,ExTeamGameData>
    self.curExTeamGameDataMap = {}
    ---@type table<number,ExTeamGameData>
    self.curExUserTeamGameDataMap = {}
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
function M:GetXXX(XX)
    return self.XX[XX]
end

function M:GetClientRankRewardData()
    if self.curRankRewardData then
        return self.curRankRewardData
    end
    self.curRankRewardData = {
        {kind = EnumDefine.EXTeamRankKind.Reward,rank = 1,exp1Value = 100000,exp2Value = 100000},
        {kind = EnumDefine.EXTeamRankKind.Reward,rank = 2,exp1Value = 100000,exp2Value = 100000},
        {kind = EnumDefine.EXTeamRankKind.Reward,rank = 3,exp1Value = 100000,exp2Value = 100000},
        {kind = EnumDefine.EXTeamRankKind.Reward,rank = "4-20",exp1Value = 80000,exp2Value = 80000},
        {kind = EnumDefine.EXTeamRankKind.Reward,rank = "21-50",exp1Value = 50000,exp2Value = 50000},
        {kind = EnumDefine.EXTeamRankKind.Reward,rank = "51-100",exp1Value = 30000,exp2Value = 30000},
        {kind = EnumDefine.EXTeamRankKind.Reward,rank = "101~",exp1Value = 10000,exp2Value = 10000},
    }
    return self.curRankRewardData
end

--检测风林火山活动红点信息
function M:GetStarActivityRedState()
    local data = self:GetEXTeamPageData()
    local isHaveRed = false
    if data and (data.dailyAwardRed or data.taskRed or data.matchRed or data.storeRed or data.giftRed or data.guessRed) then
        isHaveRed = true
    end
    return isHaveRed
end

function M:ClickStarActivityRed(state)
    local data = self:GetEXTeamPageData()
    if data then
        if state == 1 then
            data.dailyAwardRed = false
        elseif  state == 1 then
            data.taskRed = false
        elseif  state == 1 then
            data.matchRed = false
        elseif  state == 1 then
            data.storeRed = false
        elseif  state == 1 then
            data.giftRed = false
        elseif  state == 1 then
            data.guessRed = false
        end
    end
end

--eXTeamPageData

--获得任务信息
---@return EXTeamTaskResultData
function M:GetEXTeamTaskResultData()
    return self.eXTeamTaskResultData
end

--获得主界面信息
---@return EXTeamPageData
function M:GetEXTeamPageData()
    return self.eXTeamPageData
end

--获得主排行榜信息
---@return EXTeamRankPageData
function M:GetEXTeamRankPageData()
    return self.eXTeamRankPageData
end

--获得子排行榜信息
---@return EXTeamRankResultData
function M:GetEXTeamRankResultData(kind)
    if nil == self.eXTeamRankResultData then
        self.eXTeamRankResultData = {}
    end
    return self.eXTeamRankResultData[kind]
end

function M:ClearEXTeamRankResultData()
    self.eXTeamRankResultData = {}
end

--获得决胜大会主页信息
---@return TeamMatchPageData
function M:GetTeamMatchPage()
    return self.curTeamMatchPageData
end

--获得排行榜自身信息
---@return TeamMatchRankItemData
function M:GetCurSelfRankData()
    return self.curSelfRankData
end

--获得排行榜自内容
---@return TeamMatchRankItemData
function M:GetTeamMatchRankItemDatas()
    return self.teamMatchRankItemDatas
end

--获得对局记录
function M:GetTeamMatchRecordData()
    return self.curTeamMatchRecordData
end

--获得匹配时间
function M:GetMatchExpireTime()
    return self.matchExpireTime
end

--获得最新商店信息
---@return ExTeamProductData[]
function M:GetTeamMatchShopDatas()
    return self.exTeamShopData
end

--获得最新个人奖励信息
---@return ExTeamGiftDetailData[]
function M:GetExTeamGiftDetailData()
    return self.personalRewardDatas
end

--获得当前应援主界面信息
---@return ExTeamGiftPageData[]
function M:GetExTeamGiftPageData()
    return self.exTeamGiftPageData
end

--获得最新应援排行榜信息
---@return ExTeamGiftRankResultData
function M:GetExTeamGiftRankResultData()
    return self.exTeamGiftRankResultData
end

--获得当前预测信息
---@return ExTeamGuessPageData
function M:GetExTeamGuessPageData()
    return self.exTeamGuessPageData
end

--获得当前自己的预测信息
---@return ExTeamUserGuessPageData
function M:GetExTeamUserGuessPageData()
    return self.exTeamUserGuessPageData
end

--获得当前预测信息MAP
---@return ExTeamGameData
function M:GetCurExTeamGameDataMap(raceId)
    return self.curExTeamGameDataMap[raceId]
end

--获得当前自己的预测信息MAP
---@return ExTeamGameData
function M:GetCurExUserTeamGameDataMap(raceId)
    return self.curExUserTeamGameDataMap[raceId]
end

--清空匹配时间
function M:ClearMatchExpireTime()
    self.matchExpireTime = nil
end

function M:GetBgStrByKind(kind)
    local str = ""
    if kind == EnumDefine.EXTeamRankKind.NewerPlayerPT then
        str = "flhs_phb_feng_bj"
    elseif kind == EnumDefine.EXTeamRankKind.OldPlayerPT then
        str = "flhs_phb_lin_bj"
    elseif kind == EnumDefine.EXTeamRankKind.MaxPoint then
        str = "flhs_phb_huo_bj"
    elseif kind == EnumDefine.EXTeamRankKind.IncrExp or kind == EnumDefine.EXTeamRankKind.MaxExp then
        str = "flhs_phb_shan_bj"
    end
    return str
end

function M:GetRoleImgStrByKind(kind)
    local str = ""
    if kind == EnumDefine.EXTeamRankKind.NewerPlayerPT then
        str = "flhs_juese_1"
    elseif kind == EnumDefine.EXTeamRankKind.OldPlayerPT then
        str = "flhs_juese_2"
    elseif kind == EnumDefine.EXTeamRankKind.MaxPoint then
        str = "flhs_juese_3"
    elseif kind == EnumDefine.EXTeamRankKind.IncrExp or kind == EnumDefine.EXTeamRankKind.MaxExp then
        str = "flhs_juese_4"
    end
    return str
end

function M:GetLevelImgStrByTitle(title)
    return "flhs_icon"..title
end

function M:GetZiImgPath(title)
    local str
    if title == 1 then
        str = "flhs_duanwei_zi_feng"
    elseif title == 2 then
        str = "flhs_duanwei_zi_lin"
    elseif title == 3 then
        str = "flhs_duanwei_zi_huo"
    elseif title == 4 then
        str = "flhs_duanwei_zi_shan"
    elseif title == 5 then
        str = "flhs_duanwei_zi_flhs"
    end
    return str
end

function M:GetRankNameByKind(kind,isMain)
    local str = ""
    if kind == EnumDefine.EXTeamRankKind.NewerPlayerPT then
        str = i18NStr.FLKZ_RANKING_NAME_1
    elseif kind == EnumDefine.EXTeamRankKind.OldPlayerPT then
        str = i18NStr.FLKZ_RANKING_NAME_2
    elseif kind == EnumDefine.EXTeamRankKind.MaxPoint then
        str = i18NStr.FLKZ_RANKING_NAME_3
    elseif kind == EnumDefine.EXTeamRankKind.IncrExp or kind == EnumDefine.EXTeamRankKind.MaxExp then
        if isMain then
            str = i18NStr.FLKZ_RANKING_NAME_5
        else
            str = i18NStr.FLKZ_RANKING_NAME_4
        end
    end
    return str
end

function M:GetMainItemData(kind,mainItemDatas)
    for i,v in pairs(mainItemDatas) do
        if v.kind == kind then
            return v
        end
    end
end

---@param playerDatas TeamMatchPlayer
function M:cmd_team_match_result(playerDatas)
    self.teamMatchPlayerData = playerDatas
    self:CheckMainPopWindow()
end

function M:GetTeamMatchPlayerData()
    return self.teamMatchPlayerData
end

function M:ClearTeamMatchPlayerData()
    self.teamMatchPlayerData = nil
end

--检测是否处于比赛晋级中，关键时刻，需要拦截进入其他游戏
function M:CheckIsRaceMating()

    return false
end

function M:CheckIsActivityEnd(type,isShowTips,isRefesh)
    ---@type ActivityModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activityData =  activityModel:GetActivityData(EnumDefine.ActivityType.StarActivity)
    local endTime
    local serverTime = CommonHelper.GetCurrSrvTime()
    if activityData then
        if type == 1 then
            endTime = activityData.endTime
        elseif type == 2 then
            endTime = activityData.receiveEndTime
        end
        if serverTime > endTime then
            if isShowTips then
                CommonHelper.ShowTips(i18NStr.error_code_702)
            end
            if isRefesh then
                self:CloseAllFLHSPanel()
                local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
                activityModel:activityList()
            end
            return true
        else
            return false
        end
    else
        if isShowTips then
            CommonHelper.ShowTips(i18NStr.error_code_702)
        end
        if isRefesh then
            self:CloseAllFLHSPanel()
            local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
            activityModel:activityList()
        end
        return true
    end
end

--检测风林火山比赛晋级弹窗
function M:CheckMainPopWindow()
    if not UIHelper.IsViewShow(UIViewDef.StarActivityMainMeeting) then
        return
    end
    --检测预赛阶段的恭喜获得资格
    local matchPageData = self:GetTeamMatchPage()
    if matchPageData and matchPageData.stage == 0 and matchPageData.canMatch then
        local isPopHaveEligibility = csharp.CryptoPrefs.GetInt("isPopHaveEligibility"..matchPageData.month, 0)
        local serverTime = CommonHelper.GetCurrSrvTime()
        if serverTime <= matchPageData.preEndAt and isPopHaveEligibility == 0 then
            UIHelper.ShowView(UIViewDef.StarActivityPop,EnumDefine.FLHSPopType.PreRaceGet)
            return
        end
    end
    if not self.teamMatchPlayerData then
        return
    end
    if self.teamMatchPlayerData.stage == 0 then
        if self.teamMatchPlayerData.pass then
            UIHelper.ShowView(UIViewDef.StarActivityPop,EnumDefine.FLHSPopType.MatchGet)
        else
            UIHelper.ShowView(UIViewDef.StarActivityPop,EnumDefine.FLHSPopType.NotMatchGet)
        end
    elseif self.teamMatchPlayerData.stage == 1 then
        if self.teamMatchPlayerData.rank == 1 then
            UIHelper.ShowView(UIViewDef.StarActivityPop,EnumDefine.FLHSPopType.MatchRace1)
        elseif self.teamMatchPlayerData.rank == 2 then
            UIHelper.ShowView(UIViewDef.StarActivityPop,EnumDefine.FLHSPopType.MatchRace2)
        elseif self.teamMatchPlayerData.rank == 3 then
            UIHelper.ShowView(UIViewDef.StarActivityPop,EnumDefine.FLHSPopType.MatchRace3)
        else
            UIHelper.ShowView(UIViewDef.StarActivityPop,EnumDefine.FLHSPopType.MatchRaceXX)
        end
    end
end

--关闭所有风林火山相关界面
function M:CloseAllFLHSPanel()
    UIHelper.HideView(UIViewDef.StarActivity)
    UIHelper.HideView(UIViewDef.StarActivityRankMain)
    UIHelper.HideView(UIViewDef.StarActivityRankDetail)
    UIHelper.HideView(UIViewDef.StarActivityMainDetail)
    UIHelper.HideView(UIViewDef.StarActivityMainMeeting)
    UIHelper.HideView(UIViewDef.StarActivityTeam)
    UIHelper.HideView(UIViewDef.StarActivityShop)
    UIHelper.HideView(UIViewDef.StarActivityPersonalReward)
    UIHelper.HideView(UIViewDef.StarActivityPop)
    UIHelper.HideView(UIViewDef.StarActivityPre)
    UIHelper.HideView(UIViewDef.StarActivityRace)
    UIHelper.HideView(UIViewDef.StarActivityRacePre)
    UIHelper.HideView(UIViewDef.Activity)
end

--region-----------------------------------------REQ----------------------------

--活动主界面
function M:eXTeamPage()
    local data = {}
    HttpUtil.MjGamePost("activity/eXTeamPage", data, RSP.eXTeamPage, data)
end

--应援任务
function M:eXTeamTask()
    local isActEnd = self:CheckIsActivityEnd(1,true,true)
    if isActEnd then
        return
    end
    local data = {}
    HttpUtil.MjGamePost("activity/eXTeamTask", data, RSP.eXTeamTask, data)
end

--每日奖励
function M:eXTeamDailyAward()
    local data = {}
    HttpUtil.MjGamePost("activity/eXTeamDailyAward", data, RSP.eXTeamDailyAward, data)
end

--排行榜-主界面
function M:eXTeamRankPage()
    local data = {}
    HttpUtil.MjGamePost("activity/eXTeamRankPage", data, RSP.eXTeamRankPage, data)
end

--单个排行榜
function M:eXTeamRank(EXTeamRankKind)
    local data = {kind = EXTeamRankKind}
    HttpUtil.MjGamePost("activity/eXTeamRank", data, RSP.eXTeamRank, data)
end

--领取奖励
---@param taskId number 任务id
---@param type number 任务类型
function M:receiveEXTeamTask(taskId,type,award)
    local data = {taskId = taskId,type = type,all = true}
    HttpUtil.MjGamePost("activity/receiveEXTeamTask", data, RSP.receiveEXTeamTask, award)
end

--决胜大会主页
---@param month number 月份
---@param stage number 阶段: 0.预赛 1.决赛
function M:teamMatchPage(stage,month)
    local isActEnd = self:CheckIsActivityEnd(2,true,true)
    if isActEnd then
        return
    end
    local data = {month = month,stage = stage}
    HttpUtil.MjGamePost("lobbys/teamMatchPage", data, RSP.teamMatchPage, data)
end

--决胜大会排行榜
---@param classifyId string 比赛ID
function M:teamMatchRank(classifyId)
    local isActEnd = self:CheckIsActivityEnd(2,true,true)
    if isActEnd then
        return
    end
    local data = {classifyId = classifyId}
    HttpUtil.MjGamePost("lobbys/teamMatchRank", data, RSP.teamMatchRank, data)
end

--决胜大会对局记录
---@param classifyId string 比赛ID
function M:teamMatchRecord(userId,classifyId)
    local isActEnd = self:CheckIsActivityEnd(2,true,true)
    if isActEnd then
        return
    end
    local data = {userId = userId,classifyId = classifyId}
    HttpUtil.MjGamePost("lobbys/teamMatchRecord", data, RSP.teamMatchRecord, data)
end

--决胜大会-开始匹配
---@param classifyId string 比赛ID
function M:startTeamMatch(classifyId)
    local data = {classifyId = classifyId}
    HttpUtil.MjGamePost("lobbys/startTeamMatch", data, RSP.startTeamMatch, data)
end

--决胜大会-撤销匹配
---@param classifyId string 比赛ID
function M:cancelTeamMatch(classifyId)
    local data = {classifyId = classifyId}
    HttpUtil.MjGamePost("lobbys/cancelTeamMatch", data, RSP.cancelTeamMatch, data)
end

--决胜大会-关闭界面检测是否需要弹出检测弹窗
function M:teamMatchNotify()
    HttpUtil.MjGamePost("lobbys/teamMatchNotify", nil, RSP.teamMatchNotify)
end

--决胜大会-匹配人数定时检测
---@param classifyId string 比赛ID
function M:teamMatchCount(classifyId)
    local data = {classifyId = classifyId}
    HttpUtil.MjGamePost("lobbys/teamMatchCount", data, RSP.teamMatchCount, data)
end

--商品页面
function M:exTeamShop()
    local isActEnd = self:CheckIsActivityEnd(2,true,true)
    if isActEnd then
        return
    end
    HttpUtil.MjGamePost("activity/exTeamShop", nil, RSP.exTeamShop)
end

--购买商品
---@param id number 商品id
---@param num number 商品数量
function M:buyExTeamProduct(id,num,reward)
    local isActEnd = self:CheckIsActivityEnd(2,true,true)
    if isActEnd then
        return
    end
    local data = {id = id,num = num}
    HttpUtil.MjGamePost("activity/buyExTeamProduct", data, RSP.buyExTeamProduct, reward)
end

--个人奖励界面
function M:exTeamGiftDetail()
    local isActEnd = self:CheckIsActivityEnd(2,true,true)
    if isActEnd then
        return
    end
    HttpUtil.MjGamePost("activity/exTeamGiftDetail", nil, RSP.exTeamGiftDetail)
end

--领取个人奖励
function M:exTeamGiftAward()
    local isActEnd = self:CheckIsActivityEnd(2,true,true)
    if isActEnd then
        return
    end
    HttpUtil.MjGamePost("activity/exTeamGiftAward", nil, RSP.exTeamGiftAward)
end

--具体打赏
---@param giftId number 礼物Id
---@param num number 礼物数量
function M:exTeamGiveGift(giftId,num)
    local isActEnd = self:CheckIsActivityEnd(2,true,true)
    if isActEnd then
        return
    end
    local data = {giftId = giftId,num = num}
    HttpUtil.MjGamePost("activity/exTeamGiveGift", data, RSP.exTeamGiveGift, data)
end

--领取全服奖励
---@param index number 全服奖励index
function M:exTeamFullGiftAward(index,awards)
    local isActEnd = self:CheckIsActivityEnd(2,true,true)
    if isActEnd then
        return
    end
    local data = {index = index-1}
    local req_data = {index = index,awards = awards}
    HttpUtil.MjGamePost("activity/exTeamFullGiftAward", data, RSP.exTeamFullGiftAward,req_data)
end

--应援主界面
function M:exTeamGiftPage()
    local isActEnd = self:CheckIsActivityEnd(2,true,true)
    if isActEnd then
        return
    end
    HttpUtil.MjGamePost("activity/exTeamGiftPage", nil, RSP.exTeamGiftPage)
end

--应援主界面排行榜
function M:exTeamGiftRank()
    local isActEnd = self:CheckIsActivityEnd(2,true,true)
    if isActEnd then
        return
    end
    HttpUtil.MjGamePost("activity/exTeamGiftRank", nil, RSP.exTeamGiftRank)
end

--队伍赛程
---@param formatMonth string 时间字符串 202311
function M:exTeamGuessPage(formatMonth,version)
    version = version or 1
    local data = {formatMonth = formatMonth,version = version}
    HttpUtil.MjGamePost("activity/exTeamGuessPage", data, RSP.exTeamGuessPage,data)
end

--赛事预测
---@param rank number 排名
---@param gameId string 赛事id
function M:exTeamGuess(gameId,rank)
    local isActEnd = self:CheckIsActivityEnd(1,true,true)
    if isActEnd then
        return
    end
    local data = {gameId = gameId,rank = rank}
    HttpUtil.MjGamePost("activity/exTeamGuess", data, RSP.exTeamGuess,data)
end

--我的预测
function M:exTeamUserGuessPage()
    local isActEnd = self:CheckIsActivityEnd(1,true,true)
    if isActEnd then
        return
    end
    HttpUtil.MjGamePost("activity/exTeamUserGuessPage", nil, RSP.exTeamUserGuessPage)
end


--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------
function RSP.exTeamGuessPage(data,req_data)
    local self = _instance
    ---@type ExTeamGuessPageData
    self.exTeamGuessPageData = data.data
    for i,v in pairs(self.exTeamGuessPageData.games) do
        self.curExTeamGameDataMap[v.id] = v
    end
    Event.Brocast(NetEvt.exTeamGuessPage, req_data)
end

function RSP.exTeamGuess(data,req_data)
    local self = _instance
    if self.exTeamGuessPageData then
        for i,v in pairs(self.exTeamGuessPageData.games) do
            if v.id == req_data.gameId then
                v.guess = true
                v.guessRank = req_data.rank
                break
            end
        end
    end
    if self.exTeamUserGuessPageData then
        for i,v in pairs(self.exTeamUserGuessPageData.games) do
            if v.id == req_data.gameId then
                v.guess = true
                v.guessRank = req_data.rank
                break
            end
        end
    end
    for i,v in pairs(self.curExTeamGameDataMap or {}) do
        if v.id == req_data.gameId then
            v.guess = true
            v.guessRank = req_data.rank
            break
        end
    end
    for i,v in pairs(self.curExUserTeamGameDataMap or {}) do
        if v.id == req_data.gameId then
            v.guess = true
            v.guessRank = req_data.rank
            break
        end
    end
    Event.Brocast(NetEvt.exTeamGuess, req_data)
end

function RSP.exTeamUserGuessPage(data,req_data)
    local self = _instance
    ---@type ExTeamUserGuessPageData
    self.exTeamUserGuessPageData = data.data
    for i,v in pairs(self.exTeamUserGuessPageData.games) do
        self.curExUserTeamGameDataMap[v.id] = v
    end
    Event.Brocast(NetEvt.exTeamUserGuessPage, req_data)
end


function RSP.exTeamGiftRank(data,req_data)
    local self = _instance
    self.exTeamGiftRankResultData = data.data
    Event.Brocast(NetEvt.exTeamGiftRank, req_data)
end

function RSP.exTeamGiftPage(data,req_data)
    local self = _instance
    self.exTeamGiftPageData = data.data
    Event.Brocast(NetEvt.exTeamGiftPage, req_data)
end

function RSP.exTeamFullGiftAward(data,req_data)
    if not GameModules.CheckHttpCode(data, true) then
        return
    end
    local self = _instance
    local rewards = req_data.awards
    CommonHelper.ShowReward(rewards)
    if self.exTeamGiftPageData then
        self.exTeamGiftPageData.fullTasks.tasks[req_data.index].status = EnumDefine.TaskStatus.Received
        Event.Brocast(NetEvt.exTeamGiftPage)
    end
    --Event.Brocast(NetEvt.exTeamFullGiftAward)
end

function RSP.exTeamGiftAward(data,req_data)
    if not GameModules.CheckHttpCode(data, true) then
        return
    end
    local self = _instance
    local rewards = data.data.awards
    CommonHelper.ShowReward(rewards)
    self.personalRewardDatas = data.data.detail
    if self.exTeamGiftPageData then
        self.exTeamGiftPageData.giftAward = false
        Event.Brocast(NetEvt.exTeamGiftPage)
    end
    Event.Brocast(NetEvt.exTeamGiftAward, req_data)
end

function RSP.exTeamGiveGift(data,req_data)
    if not GameModules.CheckHttpCode(data, true) then
        return
    end
    local self = _instance
    self.exTeamGiftPageData = data.data.page
    if data.data.page and data.data.page.user then
        self.eXTeamPageData.user = data.data.page.user
        Event.Brocast(NetEvt.eXTeamPage)
    end
    Event.Brocast(NetEvt.exTeamGiftPage)
    Event.Brocast(NetEvt.exTeamGiveGift,data.data.addExp,data.data.addPoint)
end

function RSP.exTeamGiftDetail(data,req_data)
    local self = _instance
    ---@type ExTeamGiftDetailData
    self.personalRewardDatas = data.data
    Event.Brocast(NetEvt.exTeamGiftDetail, req_data)
end

function RSP.exTeamShop(data,req_data)
    local self = _instance
    ---@type ExTeamProductData[]
    self.exTeamShopData = data.data.products
    Event.Brocast(NetEvt.exTeamShop, req_data)
end

function RSP.buyExTeamProduct(data,reward)
    if not GameModules.CheckHttpCode(data, true) then
        return
    end
    CommonHelper.ShowReward(reward)
    Event.Brocast(NetEvt.buyExTeamProduct)
end

--决胜大会-匹配人数定时检测
function RSP.teamMatchCount(data)
    local count = data.count or 0
    Event.Brocast(NetEvt.teamMatchCount, count)
end

--决胜大会-关闭界面检测是否需要弹出检测弹窗
function RSP.teamMatchNotify(data, req_data)
    if data.data.pop then
        UIHelper.ShowView(UIViewDef.CommonPopupConfirm,i18NStr.PROMPT_TITLE,i18NStr.FLKZ_DUEL_MATCH_LIMIT_1, i18NStr.COMMON_NAME_OK)
    end
end

--决胜大会主页
function RSP.teamMatchPage(data, req_data)
    local self = _instance
    local isMatching = self.curTeamMatchPageData and self.curTeamMatchPageData.isMatching
    csharp.CryptoPrefs.SetInt("newTeamMatchStage", data.data.stage)
    ---@type TeamMatchPageData
    self.curTeamMatchPageData = data.data
    self.curTeamMatchPageData.isMatching = isMatching
    Event.Brocast(NetEvt.teamMatchPage, data.data, req_data)
end

--决胜大会排行榜
function RSP.teamMatchRank(data, req_data)
    local self = _instance
    ---@type TeamMatchRankItemData
    self.curSelfRankData = data.data.selfItem
    ---@type TeamMatchRankItemData[]
    self.teamMatchRankItemDatas = data.data.ranks
    Event.Brocast(NetEvt.teamMatchRank, data.data, req_data)
end


--决胜大会对局记录
function RSP.teamMatchRecord(data, req_data)
    local self = _instance
    ---@type TeamMatchRecordData[]
    self.curTeamMatchRecordData = data.list
    Event.Brocast(NetEvt.teamMatchRecord, data.list, req_data)
end

--决胜大会-开始匹配
function RSP.startTeamMatch(data, req_data)
    local self = _instance
    --匹配成功
    self.curTeamMatchPageData.isMatching = true
    local serverTime = CommonHelper.GetCurrSrvTime()
    self.matchExpireTime = serverTime
    Event.Brocast(NetEvt.startTeamMatch, data.data, req_data)
end

--决胜大会-撤销匹配
function RSP.cancelTeamMatch(data, req_data)
    local self = _instance
    --撤销匹配成功
    self.curTeamMatchPageData.isMatching = false
    self.matchExpireTime = nil
    Event.Brocast(NetEvt.cancelTeamMatch, data.data, req_data)
end

function RSP.receiveEXTeamTask(data, award)
    if not GameModules.CheckHttpCode(data, true) then
        return
    end
    local self = _instance
    --[[if award and #award > 0 then
        CommonHelper.ShowReward(award)
    end]]
    if data.awards and #data.awards > 0 then
        CommonHelper.ShowReward(data.awards)
    end
    if data.data then
        self.eXTeamPageData.user = data.data.user
        self.eXTeamPageData.dailyAwardRed = data.data.dailyAwardRed
        self.eXTeamPageData.taskRed = data.data.taskRed
        Event.Brocast(NetEvt.eXTeamPage)
    end
    Event.Brocast(NetEvt.receiveEXTeamTask, data.data, award)
end

function RSP.eXTeamPage(data, req_data )
    local self = _instance
    ---@type EXTeamPageData
    self.eXTeamPageData = data.data
    Event.Brocast(NetEvt.eXTeamPage, data.data, req_data)
end

function RSP.eXTeamTask(data, req_data )
    local self = _instance
    ---@type EXTeamTaskResultData
    self.eXTeamTaskResultData = data.data
    Event.Brocast(NetEvt.eXTeamTask, data.data, req_data)
end

function RSP.eXTeamDailyAward(data, req_data )
    if not GameModules.CheckHttpCode(data, true) then
        return
    end
    local self = _instance
    if data.data.page then
        self.eXTeamPageData.user = data.data.page.user
        self.eXTeamPageData.dailyAwardRed = data.data.page.dailyAwardRed
        self.eXTeamPageData.taskRed = data.data.page.taskRed
        Event.Brocast(NetEvt.eXTeamPage)
    end
    if data.data.awards and #data.data.awards > 0 then
        CommonHelper.ShowReward(data.data.awards)
    end
    Event.Brocast(NetEvt.eXTeamDailyAward, data.data.awards, req_data)
end

function RSP.eXTeamRankPage(data, req_data )
    local self = _instance
    ---@type EXTeamRankPageData
    local pageData = data.data
    local finalItemData = {}
    for i=1,4 do
        local data = self:GetMainItemData(i,pageData.items)
        if data == nil then
            data = {}
            data.kind = i
        end
        table.insert(finalItemData,data)
    end
    for i,v in pairs(finalItemData) do
        if v.kind == EnumDefine.EXTeamRankKind.NewerPlayerPT or v.kind == EnumDefine.EXTeamRankKind.OldPlayerPT then
            if v.value then
                v.value = v.value / 10
            end
        end
    end
    pageData.items = finalItemData
    self.eXTeamRankPageData = pageData
    Event.Brocast(NetEvt.eXTeamRankPage, data.data, req_data)
end

function RSP.eXTeamRank(data, req_data )
    local self = _instance
    ---@type EXTeamRankResultData
    local eXTeamRankResultData = data.data
    if nil == self.eXTeamRankResultData then
        self.eXTeamRankResultData = {}
    end
    if eXTeamRankResultData.kind == EnumDefine.EXTeamRankKind.NewerPlayerPT or eXTeamRankResultData.kind == EnumDefine.EXTeamRankKind.OldPlayerPT then
        for i,v in pairs(eXTeamRankResultData.items) do
            if v.value then
                v.value = v.value / 10
            end
        end
        eXTeamRankResultData.selfItem.value = eXTeamRankResultData.selfItem.value / 10
    end
    self.eXTeamRankResultData[eXTeamRankResultData.kind] = eXTeamRankResultData
    Event.Brocast(NetEvt.eXTeamRank, eXTeamRankResultData, req_data)
end

--endregion--------------------------------------RSP----------------------------
--测试用
--[[function M:Update()
    if csharp.Input.GetKey(csharp.KeyCode.Q) then
        local data = {}
        data.rank = 4
        data.pass = true
        data.stage = 1
        self.teamMatchPlayerData = data
        self:CheckMainPopWindow()
    end
    if csharp.Input.GetKey(csharp.KeyCode.W) then
        local data = {}
        data.rank = 3
        data.pass = false
        data.stage = 1
        self.teamMatchPlayerData = data
        self:CheckMainPopWindow()
    end
    if csharp.Input.GetKey(csharp.KeyCode.E) then
        local data = {}
        data.rank = 10
        data.pass = true
        data.stage = 1
        self.teamMatchPlayerData = data
        self:CheckMainPopWindow()
    end
end]]

local stageProgressMap = {
    [0]=0,
    [1]=0.163,
    [2]=0.42,
    [3]=0.69,
    [4]=1
}

local stageProgressPointMap = {
    [1]=3000000,
    [2]=5000000,
    [3]=10000000,
    [4]=20000000
}

function M:GetCurSliderValue(curPoint)
    local preValue = 0
    local preStageValue = 0
    local curStageMaxValue = 0
    local curStagePrc = 0
    for i=1,#stageProgressPointMap do
        if curPoint >= stageProgressPointMap[i] then
            preValue = stageProgressMap[i]
        else
            curStageMaxValue = stageProgressPointMap[i]
            preStageValue = stageProgressPointMap[i-1] and stageProgressPointMap[i-1] or 0
            curStagePrc = stageProgressMap[i] - stageProgressMap[i-1]
            break
        end
    end
    if preValue >= 1 then
        print("最终值为："..1)
        return 1
    end
    local stageMax = curStageMaxValue - preStageValue
    local stageValue = curPoint - preStageValue
    preValue = preValue + (stageValue / stageMax) * curStagePrc
    print("最终值为："..preValue)
    return preValue
end

return M
