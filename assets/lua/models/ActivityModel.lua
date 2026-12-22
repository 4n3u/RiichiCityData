--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/1/5 12:25:49
    Comment: 活動
]]
require "UIView.GiftPack.SpecialPackView"
---@class SpecialBag
---@field itemList ItemBriefInfo[]
---@field state number 1:不可获取 2:可获取 3:已获取
---@field bagType number
---@field expiredAt number
---@field vipBagAward VipBagAward
---@field discountGiftBagInfo SpecialBagDiscountGiftBag[]
---@field priority number
---@field category number
---@field newerPoolGifts NewerPoolGift[]
---@field nestedGifts DiscountGiftBagInfo[]
---@field newerPoolDrawRoleId number
---@field optionalPool OptionalPoolSpecialBagInfo
---@field optionalSkin OptionalSkinSpecialBagInfo

---@class VipBagAward
---@field purchase VipAwardItem
---@field daily VipAwardItem
---@field extraAwards VipAwardItem[]

---@class VipAwardItem
---@field itemID number
---@field category Category
---@field num number
---@field limitDays number

---@class SpecialBagDiscountGiftBag
---@field productID number
---@field currencyID number
---@field fullCurrencyNum number
---@field realCurrencyNum number
---@field hasItemList ItemBriefInfo[]
---@field startTime number
---@field endTime number
---@field productSKU string
---@field itemId number
---@field hasDiscount boolean

---@class NewerPoolGift
---@field itemList ItemBriefInfo[]
---@field discountGiftBagInfo SpecialBagDiscountGiftBag[]
---@field state number 1:不可获取 2:可获取 3:已获取
---@field roleId number
---@field roleExist boolean
---@field productId number

---@class DiscountGiftBagInfo
---@field itemList ItemBriefInfo[]
---@field discountGiftBagInfo SpecialBagDiscountGiftBag[]
---@field state number 1:不可获取 2:可获取 3:已获取
---@field bagType number
---@field expiredAt number

---@class OptionalPoolSpecialBagInfo
---@field pool number
---@field isStart boolean
---@field chooseUpRole number
---@field parentPool number

---@class OptionalSkinSpecialBagInfo
---@field activityId number
---@field isStart boolean
---@field chooseSkin number
---@field compensateAwards Award[]



---@class ActivityModel
local M = class()
local DMM_HIDDEN_ACTIVITY_TYPES = {
    [EnumDefine.ActivityType.BindMail] = true,
    [EnumDefine.ActivityType.Steam] = true,
}

--网络消息
local RSP = {}

--此模块使用到的事件定义
NetEvt.activityList = "activityList"
NetEvt.signIn = "signIn"
NetEvt.updateSignPopup = "updateSignPopup"
NetEvt.receiveSignAward = "receiveSignAward"
NetEvt.userSignProgress = "userSignProgress"
NetEvt.markReadActivity = "markReadActivity"

NetEvt.receiveGameAward = "receiveGameAward"
NetEvt.collectGameAward = "collectGameAward"
NetEvt.exchangeAward = "exchangeAward"
NetEvt.userGameProgress = "userGameProgress"
NetEvt.gameActivityExchangeInfo = "gameActivityExchangeInfo"
NetEvt.gameActivityInfo = "gameActivityInfo"

NetEvt.readFangCups = "readFangCups"
NetEvt.quizFangCup = "quizFangCup"


--秘密活动
NetEvt.userDrawProgress = "userDrawProgress"
NetEvt.refreshDraw = "refreshDraw"
NetEvt.buyDrawItem = "buyDrawItem"

--兌換碼
NetEvt.activateRedeemCode = "activateRedeemCode"

--盂兰盆节活动
NetEvt.userObonProgress = "userObonProgress"
NetEvt.receiveObonAward = "receiveObonAward"
NetEvt.exchangeObonAward = "exchangeObonAward"

--问卷
NetEvt.surveySubmit = "surveySubmit"
--新手常驻问卷
NetEvt.newerSurveySubmit = "newerSurveySubmit"

--礼包
NetEvt.specialBag = "specialBag"
NetEvt.specialCancelRed = "specialCancelRed"
NetEvt.receiveSpecial = "receiveSpecial"

NetEvt.receiveSteamAward = "receiveSteamAward"
NetEvt.userSteamProgress = "userSteamProgress"

NetEvt.joinCommunityTaskProgress = "joinCommunityTaskProgress"
NetEvt.joinCommunityReceiveTaskAward = "joinCommunityReceiveTaskAward"

NetEvt.activityRoleClick = "activityRoleClick"
NetEvt.kjH5Jump = "kjH5Jump"

--秘密活动红点相关
InternalEvt.activity_redpoint = "activity_redpoint"
InternalEvt.activity_refresh_reward = "activity_refresh_reward"

InternalEvt.ON_VIEW_CLOSE_ACTIVITY = "ON_VIEW_CLOSE_ACTIVITY"
InternalEvt.ON_VIEW_CLOSE_VIP = "ON_VIEW_CLOSE_VIP"
InternalEvt.on_activity_tab_change = "on_activity_tab_change"
InternalEvt.specialBagRedpoint = "specialBagRedpoint"
InternalEvt.popup_finish = "popup_finish"

InternalEvt.on_hall_return_pop = "on_hall_return_pop"

InternalEvt.err_code_activity_end = "err_code_activity_end"
InternalEvt.draw_hide_drawbtns = "draw_hide_drawbtns"--隐藏抽卡按钮
InternalEvt.draw_show_drawbtns = "draw_show_drawbtns"--显示抽卡按钮

--新年签到
NetEvt.newYearSign = "newYearSign"
NetEvt.getNewYear = "getNewYear"
NetEvt.receiveNewYearAward = "receiveNewYearAward"

--周年签到
NetEvt.anniversarySign = "anniversarySign"
NetEvt.getAnniversary = "getAnniversary"
NetEvt.receiveAnniversaryAward = "receiveAnniversaryAward"

--年度报告
NetEvt.annualReport = "annualReport"
NetEvt.annualReportReceiveAward = "annualReportReceiveAward"

--tips关闭
NetEvt.onTipsClose = "onTipsClose"

--领取邮件绑定奖励
NetEvt.receiveEmailAward = "receiveEmailAward"
NetEvt.emailAwardProgress = "emailAwardProgress"

--麻雀最强战报名
NetEvt.strongestBtlReg = "strongestBtlReg"

--邀请活动
NetEvt.inviteReceiveAward = "inviteReceiveAward"
NetEvt.inviteSubmit = "inviteSubmit"

--战队大乱斗
NetEvt.teamBattleInfo = "teamBattleInfo"
NetEvt.teamBattleJoin = "teamBattleJoin"
NetEvt.teamBattleTeamRank = "teamBattleTeamRank"
NetEvt.teamBattleUserRank = "teamBattleUserRank"
NetEvt.teamBattleUserQuiz = "teamBattleUserQuiz"
NetEvt.teamBattleQuizInfo = "teamBattleQuizInfo"

--联动签到页面
NetEvt.moSignPage = "moSignPage"
NetEvt.moSignAward = "moSignAward"

--drSignAward
NetEvt.drSignAward = "drSignAward"
NetEvt.drSignPage = "drSignPage"

NetEvt.akSignAward = "akSignAward"
NetEvt.akSignPage = "akSignPage"

NetEvt.ovSignAward = "ovSignAward"
NetEvt.ovSignPage = "ovSignPage"

NetEvt.ghSignAward = "ghSignAward"
NetEvt.ghSignPage = "ghSignPage"

--DAL/联动通用签到（KD联动签到复用）
NetEvt.linkSignAward = "linkSignAward"
NetEvt.linkSignPage = "linkSignPage"


--活动中心 红点刷新
InternalEvt.on_activity_reddot_click_go = "on_activity_reddot_click_go"

InternalEvt.refresh_local_special_redpoint = "refresh_local_special_redpoint"
InternalEvt.refresh_newpoolgift = "refresh_newpoolgift"

InternalEvt.open_activity = "open_activity"

NetEvt.commonInfo = "commonInfo"
NetEvt.commonReceiveAward = "commonReceiveAward"
InternalEvt.story_fire_event = "story_fire_event"

NetEvt.mpGuideInfo = "mpGuideInfo"

InternalEvt.activity_disappear = "activity_disappear"--活动消失

--[[
    多语言需要加上awardTimes的id
]]
local task_action_fill_config = {
    [203]   = true,
    [204]   = true,
    [205]   = true,
    [206]   = true,
    [207]   = true,
    [1000]  = true,
    [10001] = true,
}

local TaskStatus = EnumDefine.TaskStatus
local function ActivitySortTask(task_list_data)
    table.sort(task_list_data,function(a,b)
        local progress_a = a
        local progress_b = b
        if progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Finish then

            if a.action == b.action then
                return a.awardTimes < b.awardTimes
            else
                return a.action < b.action
            end
        elseif progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Todo then
            return true
        elseif progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Received then
            return true
        elseif progress_a.status == TaskStatus.Todo and  progress_b.status == TaskStatus.Finish then
            return false
        elseif progress_a.status ==  TaskStatus.Todo and progress_b.status == TaskStatus.Todo then           
            if a.action == b.action then
                return a.awardTimes < b.awardTimes
            else
                return a.action < b.action
            end
        elseif progress_a.status ==  TaskStatus.Todo and progress_b.status == TaskStatus.Received then
            return true
        elseif progress_a.status ==  TaskStatus.Received and progress_b.status == TaskStatus.Finish then
            return false
        elseif progress_a.status ==  TaskStatus.Received and  progress_b.status == TaskStatus.Todo then
            return false
        elseif progress_a.status ==  TaskStatus.Received and progress_b.status == TaskStatus.Received then
            if a.action == b.action then
                return a.awardTimes < b.awardTimes
            else
                return a.action < b.action
            end
        end
    end)
    return task_list_data
end

local _instance
--初始化
function M:Init()
    _instance = self
    self.hedge_activity_redpoint = true
    self.red_point_type = 1
    self.is_see = false
    self.clientStartTime = 0;
    self.is_from_login = false;
    self.is_nextday_popup = false
    self.bind_mail_reward_state = nil
    self.newbie_survey_red_point = false
    ---@type SpecialBag[]
    self.special_packs = nil
    self.special_packs_table = nil
    self.pre_special_packs_table = nil;
    ---是否检测活动消失
    self.checkDisappearActivity = nil
end

--清理
function M:Release()
    _instance = nil
    self.checkDisappearActivity = nil
end

function M:SetActivityCheckTag(activity)
    self.checkDisappearActivity = activity;
end

function M:SortTask(list_data)
    return ActivitySortTask(list_data)
end

function M:GetTaskActionFillConfig()
    return task_action_fill_config
end

--公用方法
--%@modle_public_fun
function M:GetActivityData(activityType)
    if self.activity_list_data == nil then
        return
    end
    for _, data in ipairs(self.activity_list_data) do
        if data.activityType == activityType then
            return data
        end
    end
end

function M:GetActivityList()
    return self.activity_list_data
end

function M:GetGameProgressData()
    return self.game_progress_data
end

function M:GetDrawProgressData()
    return self.draw_progress_data
end

function M:GetHedgeActivityRedPoint()

    return self.hedge_activity_redpoint 
end

function M:SetHedgeActivityRedPoint(val,send)

    self.hedge_activity_redpoint = val
    if send then
        Event.Brocast(InternalEvt.activity_redpoint, nil, nil,nil,val)
    end
end

function M:SetRedPointSee(flag)

    self.is_see = flag
end

function M:GetRedPointSee()

    return self.is_see
end

--判断是否有秘密活动
function M:GetHedgeActivity()
    local aimId = 232001;--12003
    local aimActivty = nil
    for k,activity in pairs(self.activity_list_data or {}) do
        if activity and activity.activityId == aimId then
            aimActivty = activity
            break
        end
    end
    return aimActivty
end

--判断是否有目标活动
function M:GetAimActivity(activityId)
    local aimId = activityId
    local aimActivty = nil
    for k,activity in pairs(self.activity_list_data or {}) do
        if activity and activity.activityId == aimId then
            aimActivty = activity
            break
        end
    end
    return aimActivty
end

function M:GetAimActivityByType(activityType)
    for k, activity in pairs(self.activity_list_data or {}) do
        if activity and activity.activityType == activityType then
            return activity
        end
    end
end

function M:RemoveActivity( activityType )
    local index = -1;
    for k, activity in pairs(self.activity_list_data or {}) do
        if activity and activity.activityType == activityType then
            index = k;
            break;
        end
    end
    if index > 0 and self.activity_list_data ~= nil then
        table.remove(self.activity_list_data,index);
    end
end


--[[
    缓存活动数据
    redPoint:是否显示红点
]]
function M:SetProgressData(activityId, data, redPoint)
    local activity_id_2_progress_data = self.activity_id_2_progress_data
    if activity_id_2_progress_data == nil then
        activity_id_2_progress_data = {}
        self.activity_id_2_progress_data = activity_id_2_progress_data
    end
    --更新下活动列表的红点信息
    local activity_list_data = self.activity_list_data
    if activity_list_data ~= nil and redPoint ~= nil then
        for k, v in ipairs(activity_list_data) do
            if v.activityId == activityId then
                v.redPoint = redPoint
                break
            end
        end
    end
    activity_id_2_progress_data[activityId] = data
end

function M:GetProgressData(activityId)
    if self.activity_id_2_progress_data == nil then
        return nil
    end
    return self.activity_id_2_progress_data[activityId]
end

---@return SpecialBag[]
function M:GetSpecialPacks()
    return self.special_packs
end

function M:GetPreSpecialPacks()
    return self.pre_special_packs_table
end

function M:CheckNewAddSpecialPacks()
    local resList = {};
    if self.pre_special_packs_table and self.special_packs then
        for k, v in pairs(self.special_packs) do
            if self.pre_special_packs_table[v.bagType] == nil then
                table.insert(resList,v)
            end
        end
    end
    return resList
end

function M:GetSpecialPacksClient(clientCfgs)
    if clientCfgs == nil then
        return self.special_packs
    end
    local specialPackDatas = {}
    for k,v in pairs(self.special_packs or {}) do
        if (clientCfgs[v.bagType] ~= nil or v.bagType == EnumDefine.SpecialPackType.FirstPay) and (self.pre_special_packs_table == nil or self.pre_special_packs_table[v.bagType] ~= nil) then
            table.insert(specialPackDatas,v)
        end
    end
    return specialPackDatas
end

function M:GetSpecialPacksIsPassed(specialPackType)
    local data = self:GetSpecialPackByType(specialPackType)
    if nil == data then
        return true
    end
    local srvTime = CommonHelper.GetCurrSrvTime()
    if data.expiredAt == 0 or srvTime < data.expiredAt then
        return false
    end
    return true
end

---@return SpecialBag
function M:GetSpecialPackByType( type )
    if self.special_packs ~= nil then
        for k,v in pairs(self.special_packs) do
            if v.bagType == type then
                return v;
            end
        end
    end
    return nil;
end

function M:CheckIsOptionSkin( skinId )
    local data = self:GetSpecialPackByType(EnumDefine.SpecialPackType.OptionalSkin);
    if data ~= nil then
        if data.optionalSkin and data.optionalSkin.isStart and data.optionalSkin.chooseSkin == skinId then
            return true;
        end
    end
    return false;
end

function M:IsVip( ... )
    local data = self:GetSpecialPackByType(EnumDefine.SpecialPackType.VipPay);
    if data ~= nil then
        local svrTime = CommonHelper.GetCurrSrvTime();
        if data.expiredAt > svrTime then
            return true;
        end
    end
    return false;
end

function M:SetPreSpecialPacks(  )
    self.pre_special_packs_table = self.special_packs_table
end

--检测VIP红点状态
function M:CheckVIPRedState( ... )
   -- print("self.is_from_login ",self.is_from_login);
    if self.special_packs ~= nil then
        local vipData = self:GetSpecialPackByType(EnumDefine.SpecialPackType.VipPay);
       -- print("self.is_from_login vipData",vipData,vipData.expiredAt);
        if vipData ~= nil then
            if CommonHelper.GetRemainTime(vipData.expiredAt) > 0 then--是vip
                csharp.CryptoPrefs.SetInt("vip_redpoint", 0);
            else
                local vipExpert = csharp.CryptoPrefs.GetString("vip_expert");
               -- print("vipExpert ",vipExpert,vipData.expiredAt);
                if vipExpert ~= tostring(vipData.expiredAt) then
                    csharp.CryptoPrefs.SetInt("vip_redpoint", 1);
                end
            end
        end
        self.is_from_login = false;
    end
end


--检测VIP续费状态
function M:GetVIPRemainTime( ... )
    if self.special_packs ~= nil then
        local vipData = self:GetSpecialPackByType(EnumDefine.SpecialPackType.VipPay);
        if vipData ~= nil then
            local remainTime = CommonHelper.GetRemainTime(vipData.expiredAt)
            if remainTime > 0 then--是vip
                return remainTime,vipData.expiredAt
            else
                return -1
            end
        end
    end
end

--检测VIP续费弹窗
function M:CheckVIPPayAlert( ... )
    if self.special_packs ~= nil then
        local vipData = self:GetSpecialPackByType(EnumDefine.SpecialPackType.VipPay);
        if vipData ~= nil then
            if CommonHelper.GetRemainTime(vipData.expiredAt) > 0 then--是vip
                local d = DateUtil.TimeToDMS(vipData.expiredAt);
                if d < 3 then
                    local hasShow = csharp.CryptoPrefs.GetInt("vipWarning_redpoint", 0);
                    if hasShow == 0 then
                        csharp.CryptoPrefs.SetInt("vipWarning_redpoint", 1);
                        return 1
                    end
                else
                    csharp.CryptoPrefs.SetInt("vipWarning_redpoint", 0);
                    return 3
                end
            else
                local d = DateUtil.TimeToDMS(vipData.expiredAt,true);
                if d < 3 then
                    local hasShow = csharp.CryptoPrefs.GetInt("vipEnd_redpoint", 0);
                    if hasShow == 0 then
                        csharp.CryptoPrefs.SetInt("vipEnd_redpoint", 1);
                        return 2
                    end
                else
                    csharp.CryptoPrefs.SetInt("vipEnd_redpoint", 0);
                    return 4
                end
            end
        end
    end
end

function M:GetSpecialPackInfo()
    if self.special_packs == nil then
        return
    end

    if Configuration.special_pack_config == nil then
        require "UIView.GiftPack.SpecialPackView"
    end

    local pack_config = Configuration.special_pack_config
    --红点信息
    local has_reddot = false
    for k, v in ipairs(self.special_packs) do
        if v.bagType == EnumDefine.SpecialPackType.VipPay then
            local red = csharp.CryptoPrefs.GetInt("vip_redpoint", 0);
            if red == 1 and self:IsVip() == false then
                has_reddot = true
                break
            end
        elseif v.bagType == EnumDefine.SpecialPackType.FirstPay then
            if v.state == 2 then
                has_reddot = true
                break
            end
        elseif v.bagType == EnumDefine.SpecialPackType.OptionalRole then
            local aim_cfg = pack_config[v.bagType]
            local red = 1
            if aim_cfg and aim_cfg.local_red then
                red = csharp.CryptoPrefs.GetInt(aim_cfg.local_red, 0)
            end
            if v.optionalPool.isStart == false and red == 0 then
                has_reddot = true
                break
            end
        elseif v.bagType == EnumDefine.SpecialPackType.OptionalSkin then
            local aim_cfg = pack_config[v.bagType]
            local red = 1
            if aim_cfg and aim_cfg.local_red then
                red = csharp.CryptoPrefs.GetInt(aim_cfg.local_red, 0)
            end
            if v.optionalSkin.isStart == false and red == 0 then
                has_reddot = true
                break
            end
        else
            local aim_cfg = pack_config[v.bagType]
            if aim_cfg then
                if aim_cfg.local_red then
                    local red = csharp.CryptoPrefs.GetInt(aim_cfg.local_red, 0)
                    if red == 0 then
                       has_reddot = true
                       break
                    end
                end
            end
        end
    end
    --特殊礼包入口，首次需要显示红点
    if csharp.PlayerPrefs.GetInt(PrefsKey.special_pack_reddot, 0) == 0 then
        has_reddot = true
    end
    local playerModel=GameModules.ModelMgr:GetModel(EModelType.Player);
    --十连券礼包，如果第抽卡，并且未打开界面，要显示红点
    local result = csharp.PlayerPrefs.GetInt(tostring(playerModel:GetUserID()).."_"..PrefsKey.special_newPoolGift_first_show_red_point, 0)
    --logError("result:"..tostring(result))
    if  result ==1then
        has_reddot =true
    end

    return #self.special_packs > 0, has_reddot
end

function M:SetClickSpecialPack()
    csharp.PlayerPrefs.SetInt(PrefsKey.special_pack_reddot, 1) 
end

function M:GetNewYearData()
    return self.new_year_data
end

function M:GetAnniversaryData()
    return self.anniversary_data
end

--取得联动签到数据
function M:GetAKSignData()
    local moSignData = self:GetActivityData(EnumDefine.ActivityType.AKSign)
    if moSignData == nil or not moSignData.pop then
        return false
    end
    --[[local d,h,m = DateUtil.TimeToDMS(moSignData.endTime)
    local linkageKeyValue = csharp.CryptoPrefs.GetInt("liandongqiandao_"..GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID() or 0 .. d,0)
]]  return moSignData.pop
end

--[[
    0 :未激活
    1：已激活
    2：可签到
]]
function M:GetAnniversarySignDaysState( day )
    if self.anniversary_data ~= nil then
        local endDay = -1;
        for k,v in pairs(self.anniversary_data.awards) do
            if v.status == 1 or v.status == 2 then--已签到
            else--未签到
                endDay = k;
                break;
            end
        end
        if endDay ~= -1 then
            if day < endDay then
                return 1;
            elseif day == endDay then
                if self.anniversary_data.isCanSign == true then
                    return 2;
                else
                    return 0;
                end
            else
                return 0;
            end
        else
            return 1;
        end
    end
    return 0;
end

--检测周签到红点
function M:CheckAnniversarySignRedPoint( ... )
    if self.anniversary_data ~= nil then
        local endDay = -1;
        for k,v in pairs(self.anniversary_data.awards) do
            if v.status == 1 then--可领取
                return true;
            end
        end
        return self.anniversary_data.isCanSign;--可签到
    end
    return false;
end

function M:GetAnnualReportData()
    return self.annual_report_data
end

function M:UpdateActivityTabRedPoint(activity_type)
    if Configuration.activity_tab_config == nil then
        require "UIView.Activity.ActivityView"
    end
    local cfg = Configuration.activity_tab_config[activity_type]
    if cfg == nil then
        return false
    end
    CommonHelper.SetLocalNewTagState(cfg.local_key, cfg.local_val)
    Event.Brocast(InternalEvt.on_activity_reddot_click_go, activity_type)
end

function M:GetActivityTabRedPoint(activity_type)
    if Configuration.activity_tab_config == nil then
        require "UIView.Activity.ActivityView"
    end
    local cfg = Configuration.activity_tab_config[activity_type]
    if cfg == nil  then
        return false
    end
    return CommonHelper.GetLocalNewTagShow(cfg.local_key, cfg.local_val)
end

function M:GetActivityTabConfig(activity_type)
    if Configuration.activity_tab_config == nil then
        require "UIView.Activity.ActivityView"
    end
    return Configuration.activity_tab_config[activity_type]
end

function M:GetBindMailRewardState()

    return self.bind_mail_reward_state
end

function M:GetInvitedActivityData()
    local activityData = self:GetActivityData(EnumDefine.ActivityType.InviteUser)
    local invitedActivityData
    if activityData then
        invitedActivityData = activityData.inviteActivity[1]
    end
    return invitedActivityData
end

function M:SetInvitedActivityData(newData)
    if self.activity_list_data == nil then
        return
    end
    for _, data in ipairs(self.activity_list_data) do
        if data.activityType == EnumDefine.ActivityType.InviteUser then
            local activityData = data
            if activityData and activityData.inviteActivity and activityData.inviteActivity[1] then
                activityData.inviteActivity[1] = newData
            end
            break
        end
    end
end

function M:GetMahjongStrongestChangciData()
    local activityData = self:GetActivityData(EnumDefine.ActivityType.MahjongStrongest)
    local curChangciData
    if activityData then
        local curTime = activityData.currentTime
        for i,listData in pairs(activityData.sBtlActivity[1].matchList) do
            if curTime < listData.endAt then
                --找到目前的场次
                curChangciData = listData
                break
            end
        end
    end
    return curChangciData
end

function M:GetMahjongStrongestTime()
    local activityData = self:GetActivityData(EnumDefine.ActivityType.MahjongStrongest)
    local curChangciData = self:GetMahjongStrongestChangciData()
    local remainTime
    if curChangciData then
        if activityData.currentTime < curChangciData.startAt then
            remainTime = curChangciData.startAt - activityData.currentTime
            return remainTime
        else
            return -1 --正在进行
        end
    else
        return
    end
end

function M:GetTeamBattleInfoData()
    return self.teamBattleInfoData
end

---队伍排行榜
function M:GetTeamBattleTeamRankInfoData()
    return self.teamBattleTeamRankInfo
end

---个人排行榜
function M:GetTeamBattleUserRankInfoData()
    return self.teamBattleUserRankInfo
end


--刷新麻雀最强战状态 state:1 不显示 2 显示倒计时 3 显示正在进行
function M:RefershMahjongStrongestState(isOnlyRefershState)
    if LocalizationUtil.GetLanguage() == LanguageType.Japanese then
        local activityData = self:GetActivityData(EnumDefine.ActivityType.MahjongStrongest)
        if nil == activityData then
            self.mahjongStrongestState = 1
            return
        end
        local curChangciData = self:GetMahjongStrongestChangciData()
        if nil == curChangciData then
            self.mahjongStrongestState = 1
            return
        end
        if activityData.currentTime < curChangciData.startAt then
            self.mahjongStrongestState = 2
            local serverTime = CommonHelper.GetCurrSrvTime()
            self.remanTime = curChangciData.startAt - serverTime
            --[[if nil == self.remanTime or self.remanTime < 0 then
                self.remanTime = curChangciData.startAt - activityData.currentTime
            end
            if not isOnlyRefershState then
                self.remanTime = self.remanTime - 1
            end]]
            if self.remanTime == 0 then
                self.remanTime = -1
                self.mahjongStrongestState = 2
                self:activityList()
                return
            end
        else
            self.mahjongStrongestState = 3
            if nil == self.racingRemanTime then
                self.racingRemanTime = curChangciData.endAt - activityData.currentTime
            end
            if not isOnlyRefershState then
                self.racingRemanTime = self.racingRemanTime - 1
            end
            if self.racingRemanTime == 0 then
                self.racingRemanTime = -1
                self.mahjongStrongestState = 3
                self:activityList()
                return
            end
        end
    else
        self.mahjongStrongestState = 1
    end
end

function M:GetMahjongStrongestState()
    return self.mahjongStrongestState,self.remanTime
end

function M:CheckMahjongStrongestUpPop()
    if LocalizationUtil.GetLanguage() == LanguageType.Japanese then
        local activityData = self:GetActivityData(EnumDefine.ActivityType.MahjongStrongest)
        if nil == activityData then
            return
        end
        local curChangciData = self:GetMahjongStrongestChangciData()
        if nil == curChangciData then
            return
        end
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local playerId = playerModel:GetUserID()
        --先判断是否需要弹出活动总弹窗：
        --已完成对应预选赛报名的用户，且在开赛期间未点过【进入比赛】
        --在对应每场预选赛开赛时（18:00 - 24:00）， 玩家首次上线/首次回到主界面强弹一次报名页。
        local popmainview = csharp.PlayerPrefs.GetInt(PrefsKey.popmainview_mahjongstrongest..curChangciData.num..playerId,0)  --要是这一场比赛弹过了，那就不用再判断了
        if popmainview == 0 then
            local enterState = csharp.PlayerPrefs.GetInt(PrefsKey.enter_mahjongstrongest_click..curChangciData.num..playerId,0)
            if enterState == 0 and curChangciData.hasReg and (activityData.currentTime >= curChangciData.startAt and activityData.currentTime <= curChangciData.endAt) then
                csharp.PlayerPrefs.SetInt(PrefsKey.popmainview_mahjongstrongest..curChangciData.num..playerId,1)
                UIHelper.ShowView(UIViewDef.MahjongStrongest,activityData)
                return
            end
        end

        local popwindowState = csharp.PlayerPrefs.GetInt(PrefsKey.popwindow_mahjongstrongest..playerId,0) --要是弹过了，那理论上就再也不用判断了
        if popwindowState == 1 then
            return
        end
        local clickjoinState = csharp.PlayerPrefs.GetInt(PrefsKey.clickjoin_mahjongstrongest_click..playerId,0)
        local achievelevelState = csharp.PlayerPrefs.GetInt(PrefsKey.achievelevel_mahjongstrongest_click..playerId,0)
        if clickjoinState == 1 and achievelevelState == 1 then
            --[[local str = debug.traceback("凶手在这里！！", 2)
            print(str)]]
            csharp.PlayerPrefs.SetInt(PrefsKey.popwindow_mahjongstrongest..playerId,1)
            UIHelper.ShowView(UIViewDef.CommonConfirm, i18NStr.ACT_SAIKYOUSEN_TIPS_RANK, function()
                UIHelper.ShowView(UIViewDef.MahjongStrongest,activityData)
            end, nil, nil, i18NStr.ACT_SAIKYOUSEN_TIPS_RANK_BTN,nil,nil,true)
        end
    end
end


--检测麻雀最强战弹窗
function M:CheckMahjongStrongestPop()
    if LocalizationUtil.GetLanguage() == LanguageType.Japanese then
        local activityData = self:GetActivityData(EnumDefine.ActivityType.MahjongStrongest)
        if nil == activityData then
            return
        end
        local curChangciData = self:GetMahjongStrongestChangciData()
        if nil == curChangciData then
            return
        end
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local playerId = playerModel:GetUserID()
        --先判断是否需要弹出活动总弹窗：
        --已完成对应预选赛报名的用户，且在开赛期间未点过【进入比赛】
        --在对应每场预选赛开赛时（18:00 - 24:00）， 玩家首次上线/首次回到主界面强弹一次报名页。
        local popmainview = csharp.PlayerPrefs.GetInt(PrefsKey.popmainview_mahjongstrongest..curChangciData.num..playerId,0)  --要是这一场比赛弹过了，那就不用再判断了
        if popmainview == 0 then
            local enterState = csharp.PlayerPrefs.GetInt(PrefsKey.enter_mahjongstrongest_click..curChangciData.num..playerId,0)
            if enterState == 0 and curChangciData.hasReg and (activityData.currentTime >= curChangciData.startAt and activityData.currentTime <= curChangciData.endAt) then
                local item = {}
                item.action = function()
                    csharp.PlayerPrefs.SetInt(PrefsKey.popmainview_mahjongstrongest..curChangciData.num..playerId,1)
                    UIHelper.ShowView(UIViewDef.MahjongStrongest,activityData)
                end
                item.info = {pop_type = UIViewDef.MahjongStrongest.viewName, activity_data = activityData}
                return item
            end
        end

        --点击过报名但未达到初段条件的玩家。（希望不区分场次，例：点过1场，2场没点过，也能触发提示去报名2场）
        --在活动完整周期内，任意三麻/四麻达到初段后，首次打开主界面时弹出
        --popwindow_mahjongstrongest
        local popwindowState = csharp.PlayerPrefs.GetInt(PrefsKey.popwindow_mahjongstrongest..playerId,0) --要是弹过了，那理论上就再也不用判断了
        if popwindowState == 1 then
            return
        end
        local clickjoinState = csharp.PlayerPrefs.GetInt(PrefsKey.clickjoin_mahjongstrongest_click..playerId,0)
        local achievelevelState = csharp.PlayerPrefs.GetInt(PrefsKey.achievelevel_mahjongstrongest_click..playerId,0)
        if clickjoinState == 1 and achievelevelState == 1 then
            --[[local str = debug.traceback("凶手在这里！！位置2", 2)
            print(str)]]
            local item = {}
            item.action = function()
                --[[local str = debug.traceback("凶手在这里！！", 2)
                print(str)]]
                csharp.PlayerPrefs.SetInt(PrefsKey.popwindow_mahjongstrongest..playerId,1)
                UIHelper.ShowView(UIViewDef.CommonConfirm, i18NStr.ACT_SAIKYOUSEN_TIPS_RANK, function()
                    UIHelper.ShowView(UIViewDef.MahjongStrongest,activityData)
                end, nil, nil, i18NStr.ACT_SAIKYOUSEN_TIPS_RANK_BTN,nil,nil,true)
            end
            item.info = {pop_type = UIViewDef.MahjongStrongest.viewName, activity_data = activityData}
            return item
        end
    end
    return
end

--检测新手礼包活动强弹信息
function M:CheckNewGiftPop()
    if self.newGiftPopWindow then
        local item = {}
        item.action = function()
            UIHelper.ShowView(UIViewDef.SpecialPackNewGiftPop)
        end
        item.info = {pop_type = UIViewDef.SpecialPackNewGiftPop.viewName}
        self.newGiftPopWindow = false
        return item
    end
end

function M:CheckSpUpgradeGiftPop()
    if self.spUpgradeGiftPopWindow then
        local popPanel
        if self.spUpgradeGiftPopWindow == 1002102 then
            popPanel = UIViewDef.SpUpgradeGiftPop
        else
            return
        end
        local item = {}
        item.action = function()
            UIHelper.ShowView(popPanel)
        end
        item.info = {pop_type = popPanel.viewName}
        self.spUpgradeGiftPopWindow = false
        return item
    end
end

function M:GetPopNewUserGift()
    return self.popNewUserGift
end

function M:SetPopNewUserGift(value)
    self.popNewUserGift = value
end

--24小时内注册的新用户，弹出专项引荐礼包
function M:CheckNewUserPopGift()
    --self.popNewUserGift = true

    local isNewUser = CommonHelper.CheckNewUser24()
    if not isNewUser then
        return
    end
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local playerId = playerModel:GetUserID()
    local newUserPopGift = csharp.CryptoPrefs.GetInt("newUserPop_gift"..playerId,0)
    if newUserPopGift == 0 then
        if CommonHelper.IsSpecialPackOpen() and CommonHelper.IsSpecialPackBuy() then
            self.popNewUserGift = true
        end
    end
end

--活动是否真正开启？（curTime >= startTime）
function M:CheckActIsStart(activity_data)
    if activity_data == nil then
        return false
    end
    local pass_time = Time.realtimeSinceStartup - (activity_data.recv_time  or Time.realtimeSinceStartup)
    local cur_time = pass_time + activity_data.currentTime 
    if cur_time >= activity_data.startTime then
        return true
    end
    return false
end

--联动活动是否真正开启？（curTime >= startTime）
function M:CheckRainMemActIsStart(activity_data)
    if activity_data == nil then
        return false
    end
    local pass_time = Time.realtimeSinceStartup - (activity_data.recv_time  or Time.realtimeSinceStartup)
    local cur_time = pass_time + activity_data.currentTime
    if cur_time >= activity_data.startTime and cur_time <= activity_data.receiveEndTime then
        return true
    end
    CommonHelper.ShowTips(i18NStr.error_code_702)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    return false
end


function M:CheckSignHasReward()
    local activity_data = self:GetActivityData(EnumDefine.ActivityType.Sing)
    if activity_data then
        local signResult = activity_data.signActivityList[1].signResult
        if signResult ~= nil then
            local has_reward = false
            for __, status in ipairs(signResult.signStatusList) do
                if status == EnumDefine.TaskStatus.Finish or status ==  EnumDefine.TaskStatus.Todo then
                    has_reward = true
                    break
                end
            end
            if not has_reward then
                for __, status in ipairs(signResult.persistentStatusList) do
                    if status ==  EnumDefine.TaskStatus.Finish then
                        has_reward = true
                        break
                    end
                end
            end
            if has_reward and not self.is_nextday_popup then
                return true,activity_data
            end
        end
    end
end

function M:GetMoSignPageData()
    return self.moSignAwardData
end

function M:GetDRSignPageData()
    return self.drSignAwardData
end

function M:GetAKSignPageData()
    return self.akSignAwardData
end

function M:GetOVSignPageData()
    return self.ovSignAwardData
end

function M:GetGHSignPageData()
    return self.ghSignAwardData
end

function M:GetLinkSignData()
    return self.linkSignData
end

function M:GetMpGuideInfoData()
    return self.mpGuideInfoData
end

function M:CheckMoSignIsActivityEnd(type,isShowTips,isRefesh)
    ---@type ActivityModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activityData =  activityModel:GetActivityData(EnumDefine.ActivityType.DrSign)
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
                --self:CloseAllFLHSPanel()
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
            --self:CloseAllFLHSPanel()
            local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
            activityModel:activityList()
        end
        return true
    end
end

function M:CheckCurSignIsActivityEnd(type,isShowTips,isRefesh,activityType)
    ---@type ActivityModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local endTime
    local activityData =  activityModel:GetActivityData(activityType)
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
                --self:CloseAllFLHSPanel()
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
            --self:CloseAllFLHSPanel()
            local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
            activityModel:activityList()
        end
        return true
    end
end

function M:CheckIsActivityEnd(activityType,type,isShowTips,isRefesh)
    local activityData =  self:GetActivityData(activityType)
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
                self:activityList()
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
            self:activityList()
        end
        return true
    end
end

function M:CheckBigGiftActivityOpen(activityType)
    if activityType == 148 and AppInfo.Channel == ChannelName.epic and AppInfo.Channel == ChannelName.qooapp then
        return true
    else
        return false
    end
end

--获取ai突围活动目前是第几周，没开启则是-1
function M:GetAIChallengeWeek()
    local aiChallengeData = self:GetActivityData(EnumDefine.ActivityType.AIChallenge)
    if aiChallengeData == nil then
        return -1
    end

    local aiChallengeModel=GameModules.ModelMgr:GetModel(EModelType.AIChallengeModel)
    if aiChallengeModel ==nil then
        return -1
    end

    if aiChallengeData.showType==0 and aiChallengeData.isShowSpecial then
        --受邀用户 不用判断等级
    else
        local playerModel=GameModules.ModelMgr:GetModel(EModelType.Player)
        --判断段位是否满足
        local stageLevel= playerModel:GetHomeUserBaseData(4).stageLevel
        local threeStageL=playerModel:GetHomeUserBaseData(3).stageLevel
        if  threeStageL >stageLevel then
            stageLevel=threeStageL
        end

        --logError("stageLevel:"..tostring(stageLevel))
         --logError("stageLevelLimit:"..tostring(aiChallengeModel.ActivityData.stageLevelLimit))
        local stageLv=14
        if aiChallengeModel.ActivityData ~= nil then
            stageLv=aiChallengeModel.ActivityData.stageLevelLimit
        end
        if stageLevel< stageLv then
            return -1
        end
    end


    --判断是否开启了活动
    local serverTime = CommonHelper.GetCurrSrvTime()
    local isStart=serverTime>=aiChallengeData.startTime and serverTime < aiChallengeData.endTime
    --local isReceive=serverTime<=aiChallengeData.receiveEndTime
    if isStart then
        --活动期间内，获取当前是第几周

        local startTimestamp = aiChallengeData.startTime
        local endTimestamp = aiChallengeData.receiveEndTime
        local targetTimestamp = serverTime
        local resultWeek=self:getWeekInPeriod(startTimestamp,endTimestamp,targetTimestamp)
        return resultWeek,aiChallengeData.startTime
    end
    return -1

end

function M:getWeekInPeriod(startTimestamp, endTimestamp, currentTimestamp)
    -- 将开始时间戳转换为日期表
    local startDate = os.date("*t", startTimestamp)
    local currentDate = os.date("*t", currentTimestamp)

    -- 计算开始日期的年份和周数
    local startYear = startDate.year
    local startWeek = os.date("%U", startTimestamp) -- 获取开始时间戳的周数

    -- 计算当前日期的年份和周数
    local currentYear = currentDate.year
    local currentWeek = os.date("%U", currentTimestamp) -- 获取当前时间戳的周数

    -- 如果当前时间戳在结束时间戳之后，返回 nil
    if currentTimestamp > endTimestamp then
        return nil
    end

    -- 处理跨年情况
    local weekDifference
    if currentYear == startYear then
        -- 如果在同一年
        weekDifference = currentWeek - startWeek
    else
        -- 如果跨年，计算从开始年份到当前年份的周数
        -- 计算当前年份的周数
        local weeksInCurrentYear = 52 -- 默认每年52周
        if os.date("%U", os.time({year = currentYear, month = 12, day = 31})) == "00" then
            weeksInCurrentYear = 53 -- 如果当前年份有53周
        end

        -- 计算跨年的周数
        weekDifference = (weeksInCurrentYear - startWeek) + currentWeek
    end

    -- 返回当前时间戳在这个周期内的第几周
    return weekDifference + 1
end

--region-----------------------------------------REQ----------------------------
function M:activityList()
    local data = {lang = LocalizationUtil.GetLanguageCode(), reqVersion = "v1"}
    HttpUtil.MjGamePost("activity/activityList", data, RSP.activityList, data)
end

--KJH5跳转，参数同webShareMarkJump
function M:kjH5Jump(activityID,lang)
    local data = {activityID = activityID,lang = lang}
    HttpUtil.MjGamePost("activity/kjH5Jump", data, RSP.kjH5Jump, data)
end

function M:readFangCups(id)
    local data = {activityIDs={id}};
    HttpUtil.MjGamePost("activity/readFangCups", data, RSP.readFangCups, data)
end

function M:quizFangCup(activityID,userID)
    local data = {activityID=activityID,userID=userID};
    HttpUtil.MjGamePost("activity/quizFangCup", data, RSP.quizFangCup, data)
end

function M:signIn(activityId, idx,isRepair)
    local data = {activityId = activityId, idx = idx,isRepair = isRepair}
    HttpUtil.MjGamePost("activity/signIn", data, RSP.signIn, data)
end

function M:receiveSignAward(activityId, stage, awardType)
    --[[local curTime = CommonHelper.GetCurrSrvTime()
    if self.lastReceiveTime then
        if curTime - self.lastReceiveTime < 10 then
            return
        end
    else
        self.lastReceiveTime = curTime
    end]]
    log("receiveSignAward ",stage);
    local data = {activityId = activityId, stage = stage, awardType = awardType}
    HttpUtil.MjGamePost("activity/receiveSignAward", data, RSP.receiveSignAward, data)
end

function M:userSignProgress(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/userSignProgress", data, RSP.userSignProgress, data)
end

function M:markReadActivity(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/markReadActivity", data, RSP.markReadActivity, data)
end

--玩牌活动
function M:receiveGameAward(activityId, stage, awardType)
    local data = {activityId = activityId, stage = stage, awardType = awardType}
    HttpUtil.MjGamePost("activity/receiveGameAward", data, RSP.receiveGameAward, data)
end
function M:collectGameAward(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/collectGameAward", data, RSP.collectGameAward, data)
end
function M:exchangeAward(activityId, exchangeItem, count)
    local data = {activityId = activityId, exchangeItem = exchangeItem, count = count}
    HttpUtil.MjGamePost("activity/exchangeAward", data, RSP.exchangeAward, data)
end
function M:userGameProgress(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/userGameProgress", data, RSP.userGameProgress, data)
end

function M:gameActivityExchangeInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/gameActivityExchangeInfo", data, RSP.gameActivityExchangeInfo, data)
end

function M:gameActivityInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/gameActivityInfo", data, RSP.gameActivityInfo, data)
end

--秘密活动
function M:refreshDraw(activityId)

    local data = {activityId = activityId}
     HttpUtil.MjGamePost("activity/refreshDraw", data, RSP.refreshDraw, data)
end

function M:userDrawProgress(activityId)

    local data = {activityId = activityId}
     HttpUtil.MjGamePost("activity/userDrawProgress", data, RSP.userDrawProgress, data)
end

function M:buyDrawItem(activityId,drawItemId,count)

    local data = {activityId = activityId,drawItemId = drawItemId, count = count}
    HttpUtil.MjGamePost("activity/buyDrawItem", data, RSP.buyDrawItem, data)
end

--兌換碼
function M:activateRedeemCode(code)
    local data = {code = code}
    HttpUtil.MjGamePost("activity/activateRedeemCode", data, RSP.activateRedeemCode, data, true)
end

--盂兰盆节活动
function M:userObonProgress(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/userObonProgress", data, RSP.userObonProgress, data)
end

function M:receiveObonAward(activityId, id, awardType)
    local data = {activityId = activityId, id = id, awardType = awardType}
    HttpUtil.MjGamePost("activity/receiveObonAward", data, RSP.receiveObonAward, data)
end

function M:exchangeObonAward(activityId, id)
    local data = {activityId = activityId, id = id}
    HttpUtil.MjGamePost("activity/exchangeObonAward", data, RSP.exchangeObonAward, data)
end

--问卷
function M:surveySubmit(activityId, answers)
    local data = {activityId = activityId, answers = answers}
    HttpUtil.MjGamePost("activity/surveySubmit", data, RSP.surveySubmit, data)
end

--新手常驻问卷
function M:newerSurveySubmit(activityId, answers)
    local data = {activityId = activityId, answers = answers}
    HttpUtil.MjGamePost("activity/newerSurveySubmit", data, RSP.newerSurveySubmit, data)
end

--礼包
function M:specialBag(is_from_login)
    if is_from_login then
        self.is_from_login = is_from_login;
    end
    HttpUtil.MjGamePost("activity/specialBag", nil, RSP.specialBag, nil)
end

function M:specialCancelRed(bagType)
    local data = {bagType = bagType}
    HttpUtil.MjGamePost("activity/specialCancelRed", data, RSP.specialCancelRed, data)
end

function M:receiveSpecial(bagType)
    local data = {bagType = bagType}
    HttpUtil.MjGamePost("activity/receiveSpecial", data, RSP.receiveSpecial, data)
end

--steam
function M:receiveSteamAward(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/receiveSteamAward", data, RSP.receiveSteamAward, data)
end

function M:userSteamProgress(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/userSteamProgress", data, RSP.userSteamProgress, data)
end

--社群邀请活动
function M:joinCommunityTaskProgress(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/joinCommunityTaskProgress", data, RSP.joinCommunityTaskProgress, data)
end

function M:joinCommunityReceiveTaskAward(activityId, id)
    local data = {activityId = activityId, id = id}
    HttpUtil.MjGamePost("activity/joinCommunityReceiveTaskAward", data, RSP.joinCommunityReceiveTaskAward, data)
end

function M:activityRoleClick(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/activityRoleClick", data, RSP.activityRoleClick, data)
end

function M:newYearSign(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/newYearSign", data, RSP.newYearSign, data)
end

function M:getNewYear(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/getNewYear", data, RSP.getNewYear, data)
end

function M:receiveNewYearAward(activityId, awardIDs)
    local data = {activityId = activityId, awardIDs = awardIDs}
    HttpUtil.MjGamePost("activity/receiveNewYearAward", data, RSP.receiveNewYearAward, data)
end

function M:anniversarySign(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/anniversarySign", data, RSP.anniversarySign, data)
end

function M:getAnniversary(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/getAnniversary", data, RSP.getAnniversary, data)
end

function M:receiveAnniversaryAward(activityId, awardIDs)
    local data = {activityId = activityId, awardIDs = awardIDs}
    HttpUtil.MjGamePost("activity/receiveAnniversaryAward", data, RSP.receiveAnniversaryAward, data)
end

--年度报告
function M:annualReport(activityId, timezoneOffset)
    local data = {activityId = activityId, timezoneOffset = timezoneOffset}
    HttpUtil.MjGamePost("activity/annualReport", data, RSP.annualReport, data, true)
end

function M:annualReportReceiveAward(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/annualReportReceiveAward", data, RSP.annualReportReceiveAward, data)

end

function M:annualReportMarkRead(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/annualReportMarkRead", data, RSP.annualReportMarkRead, data)
end

function M:receiveEmailAward(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/receiveEmailAward", data, RSP.receiveEmailAward, data)
end

function M:emailAwardProgress(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/emailAwardProgress", data, RSP.emailAwardProgress, data)
end

function M:strongestBtlReg(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/strongestBtlReg", data, RSP.strongestBtlReg, data)
end

function M:popWindows()
    HttpUtil.MjGamePost("activity/popWindows", nil, RSP.popWindows)
end

function M:clickPopWindows(id,isCancel)
    local data = {id = id,isCancel = isCancel}
    HttpUtil.MjGamePost("activity/clickPopWindows", data, RSP.clickPopWindows, data)
end

--邀请活动-领取任务奖励
function M:inviteReceiveAward(taskId)
    local data = {activityId = 110001,id = taskId}
    HttpUtil.MjGamePost("activity/inviteReceiveAward", data, RSP.inviteReceiveAward, data)
end

--邀请活动-提交邀请人邀请码
function M:inviteSubmit(inviteCode,justCheck)
    local data = {activityId = 110001,inviteCode = inviteCode,justCheck = justCheck}
    HttpUtil.MjGamePost("activity/inviteSubmit", data, RSP.inviteSubmit, data)
end

--活动主要信息
function M:teamBattleInfo()
    local data = {}
    HttpUtil.MjGamePost("activity/teamBattleInfo", data, RSP.teamBattleInfo, data)
end

--加入队伍
function M:teamBattleJoin(teamId,activityId)
    activityId = 211002
    local data = {activityId = activityId,teamId = teamId}
    HttpUtil.MjGamePost("activity/teamBattleJoin", data, RSP.teamBattleJoin, data)
end

--队伍排行
function M:teamBattleTeamRank(activityId)
    activityId = 211002
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/teamBattleTeamRank", data, RSP.teamBattleTeamRank, data)
end

--个人排行
function M:teamBattleUserRank(teamId,activityId)
    activityId = 211002
    local data = {activityId = activityId,teamId = teamId}
    HttpUtil.MjGamePost("activity/teamBattleUserRank", data, RSP.teamBattleUserRank, data)
end

--个人竞猜
function M:teamBattleUserQuiz(quizId,teamId)
    local activityId = 211002
    local data = {activityId = activityId,teamId = teamId,quizId=quizId}
    HttpUtil.MjGamePost("activity/teamBattleUserQuiz", data, RSP.teamBattleUserQuiz, data)
end

--个人竞猜
function M:teamBattleQuizInfo()
    local activityId = 211002
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/teamBattleQuizInfo", data, RSP.teamBattleQuizInfo, data)
end

---@class MoSignPageData
---@field startTime number
---@field endTime number
---@field signCount number
---@field awards MoSignAwardData[]


---@class MoSignAwardData
---@field itemID number
---@field itemNum number
---@field id number
---@field status AwardStatus 0:不可领取 1:可以领取 2:已经领取
function M:moSignPage()
    HttpUtil.MjGamePost("activity/moSignPage", nil, RSP.moSignPage)
end

function M:moSignAward(id,itemID,itemNum)
    local data = {id = id}
    local req_data = {itemID = itemID,itemNum = itemNum}
    HttpUtil.MjGamePost("activity/moSignAward", data, RSP.moSignAward,req_data)
end


--
---@class DrsignAwardData
---@field itemID number
---@field itemNum number
---@field id number
---@field status AwardStatus 0:不可领取 1:可以领取 2:已经领取
function M:drSignPage(activityId)
    activityId = 242001
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/drSignPage", data, RSP.drSignPage)
end

function M:drSignAward(id,itemID,itemNum)
    local activityId = 242001
    local data = {id = id,activityId = activityId}
    local req_data = {itemID = itemID,itemNum = itemNum}
    HttpUtil.MjGamePost("activity/drSignAward", data, RSP.drSignAward,req_data)
end

function M:akSignPage(activityId)
    activityId = 285001
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/akSignPage", data, RSP.akSignPage)
end

function M:akSignAward(rewards,category)
    local reqData = {}
    reqData.rewards = rewards
    local data = { activityId = 285001 ,category = category}
    HttpUtil.MjGamePost("activity/akSignAward", data, RSP.akSignAward, reqData)
end

function M:ovSignPage(activityId)
    activityId = 327001
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/ovSignPage", data, RSP.ovSignPage)
end

function M:ovSignAward(rewards,category)
    local reqData = {}
    reqData.rewards = rewards
    local data = { activityId = 327001 ,category = category}
    HttpUtil.MjGamePost("activity/ovSignAward", data, RSP.ovSignAward, reqData)
end

function M:ghSignPage()
    local data = {activityId = 362001}
    HttpUtil.MjGamePost("activity/ghSignPage", data, RSP.ghSignPage)
end

function M:ghSignAward(rewards,category)
    local reqData = {}
    reqData.rewards = rewards
    local data = { activityId = 362001 ,category = category}
    HttpUtil.MjGamePost("activity/ghSignAward", data, RSP.ghSignAward, reqData)
end

--DAL/联动通用签到，KD联动签到复用这套通用协议
function M:linkSignPage(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/linkSignPage", data, RSP.linkSignPage, data)
end

function M:linkSignAward(activityId,id,category,rewards)
    local data = {activityId = activityId,id = id,category = category}
    local data2 = {activityId = activityId,id = id,category = category,rewards = rewards}
    HttpUtil.MjGamePost("activity/linkSignAward", data, RSP.linkSignAward, data2)
end

--通用分享活动  AI牌谱分享活动
function M:commonInfo(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/commonInfo", data, RSP.commonInfo,data)
end

--commonReceiveAward
--通用分享活动领奖 AI牌谱分享活动
function M:commonReceiveAward(activityId)
    local data = {activityId = activityId}
    HttpUtil.MjGamePost("activity/commonReceiveAward", data, RSP.commonReceiveAward,data)
end

function M:mpGuideInfo(activityId,lang)
    local data = {activityId = activityId,lang = lang}
    HttpUtil.MjGamePost("activity/mpGuideInfo", data, RSP.mpGuideInfo, data)
end

--endregion--------------------------------------REQ----------------------------

--region-----------------------------------------RSP----------------------------
function RSP.commonInfo(data, req_data)
    local returnData = data.data
    local taskState = returnData.status  --2 是可领奖
    local data = {}
    data.activityId = req_data.activityId
    data.taskState = taskState
    Event.Brocast(NetEvt.commonInfo,data)
end

function RSP.commonReceiveAward(data, req_data)
    local rewards = data.data
    Event.Brocast(NetEvt.commonReceiveAward,rewards)
end

function RSP.mpGuideInfo(data, req_data)
    ---@type ActivityModel
    local self = _instance
    self.mpGuideInfoData = data.data
    Event.Brocast(NetEvt.mpGuideInfo,self.mpGuideInfoData)
end

function RSP.drSignPage(data, req_data)
    ---@type ActivityModel
    local self = _instance
    ---@type DrsignAwardData
    self.drSignAwardData = data.data
    Event.Brocast(NetEvt.drSignPage)
end

function RSP.drSignAward(data, req_data)
    ---@type ActivityModel
    local self = _instance
    CommonHelper.ShowReward({[1] = {itemID = req_data.itemID, num = req_data.itemNum}})
    Event.Brocast(NetEvt.drSignAward,req_data)
    self:activityList()
end


function RSP.akSignPage(data, req_data)
    ---@type ActivityModel
    local self = _instance
    ---@type DrsignAwardData
    self.akSignAwardData = data.data
    Event.Brocast(NetEvt.akSignPage)
end

function RSP.akSignAward(data, req_data)
    ---@type ActivityModel
    local self = _instance
    local rewards = req_data.rewards or {}
    if #rewards > 0 then
        CommonHelper.ShowReward(rewards)
    end
    Event.Brocast(NetEvt.akSignAward, data.data)
    self:activityList()
end


function RSP.ovSignPage(data, req_data)
    ---@type ActivityModel
    local self = _instance
    ---@type DrsignAwardData
    self.ovSignAwardData = data.data
    Event.Brocast(NetEvt.ovSignPage)
end

function RSP.ovSignAward(data, req_data)
    ---@type ActivityModel
    local self = _instance
    local rewards = req_data.rewards or {}
    if #rewards > 0 then
        CommonHelper.ShowReward(rewards)
    end
    Event.Brocast(NetEvt.ovSignAward, data.data)
    self:activityList()
end

function RSP.ghSignPage(data, req_data)
    ---@type ActivityModel
    local self = _instance
    ---@type DrsignAwardData
    self.ghSignAwardData = data.data
    Event.Brocast(NetEvt.ghSignPage)
end

function RSP.ghSignAward(data, req_data)
    ---@type ActivityModel
    local self = _instance
    local rewards = req_data.rewards or {}
    if #rewards > 0 then
        CommonHelper.ShowReward(rewards)
    end
    Event.Brocast(NetEvt.ghSignAward, data.data)
    self:activityList()
end

function RSP.linkSignPage(data, req_data)
    ---@type ActivityModel
    local self = _instance
    self.linkSignData = data.data
    Event.Brocast(NetEvt.linkSignPage, data.data, req_data)
end

function RSP.linkSignAward(data, req_data)
    ---@type ActivityModel
    local self = _instance
    local rewards = req_data.rewards or {}
    if #rewards > 0 then
        CommonHelper.ShowReward(rewards)
    end
    Event.Brocast(NetEvt.linkSignAward, data.data, req_data, req_data.rewards)
    self:activityList()
end


function RSP.moSignPage(data, req_data)
    ---@type ActivityModel
    local self = _instance
    ---@type MoSignAwardData
    self.moSignAwardData = data.data
    Event.Brocast(NetEvt.moSignPage)
end

function RSP.moSignAward(data, req_data)
    ---@type ActivityModel
    local self = _instance
    CommonHelper.ShowReward({[1] = {itemID = req_data.itemID, num = req_data.itemNum}})
    Event.Brocast(NetEvt.moSignAward,req_data)
    self:activityList()
end

function RSP.teamBattleInfo(data, req_data)
    ---@type ActivityModel
    local self = _instance
    ---@type TeamBattleInfo
    self.teamBattleInfoData = data.data
    Event.Brocast(NetEvt.teamBattleInfo)
end

function RSP.teamBattleJoin(data, req_data)
    ---@type ActivityModel
    local self = _instance
    ---@type TeamBattleAward
    local teamBattleAward = data.data
    CommonHelper.ShowReward({[1] = {itemID = teamBattleAward.itemId, num = teamBattleAward.itemNum}})
    Event.Brocast(NetEvt.teamBattleJoin)
end

function RSP.teamBattleTeamRank(data, req_data)
    ---@type ActivityModel
    local self = _instance
    ---@type TeamBattleTeamRankInfo
    self.teamBattleTeamRankInfo = data.data
    Event.Brocast(NetEvt.teamBattleTeamRank)
end

function RSP.teamBattleUserRank(data, req_data)
    ---@type ActivityModel
    local self = _instance
    ---@type TeamBattleUserRankInfo
    self.teamBattleUserRankInfo = data.data
    Event.Brocast(NetEvt.teamBattleUserRank)
end

function RSP.teamBattleUserQuiz(data, req_data)
    ---@type ActivityModel
    local self = _instance
    Event.Brocast(NetEvt.teamBattleUserQuiz,data.data)
end

function RSP.teamBattleQuizInfo(data, req_data)
    Event.Brocast(NetEvt.teamBattleQuizInfo,data.data)
end

function RSP.inviteReceiveAward(data, req_data)
    ---@type ActivityModel
    local self = _instance
    ---@type InviteActivityData
    local inviteActivityData = self:GetInvitedActivityData()
    local rewards = {}
    for i,v in pairs(inviteActivityData.taskProgress) do
        if v.id == req_data.id then
            v.status = EnumDefine.TaskStatus.Received
            rewards = v.award
            break
        end
    end
    self:SetInvitedActivityData(inviteActivityData)
    if #rewards > 0 then
        CommonHelper.ShowReward(rewards)
    end
    --self:UpdateActivityTabRedPoint(EnumDefine.ActivityType.InviteUser)
    --重新请求数据
    self:activityList()
    Event.Brocast(NetEvt.inviteReceiveAward)
end

function RSP.inviteSubmit(data, req_data)
    ---@type ActivityModel
    local self = _instance
    if not GameModules.CheckHttpCode(data, true) then
        CommonHelper.GameFlowLog("activity_invite_exchange_click_error")
        return
    end
    if req_data.justCheck then
        local inviterNickname = data.data[1].inviterNickname
        --弹出提示框 ： 是否接受玩家XX的邀请
        local conentStr = string.format(i18NStr.act_refer_tips_accept, inviterNickname)
        UIHelper.ShowView(UIViewDef.CommonConfirm, conentStr, function()
            CommonHelper.GameFlowLog("activity_invite_exchange_confirm")
            self:inviteSubmit(req_data.inviteCode)
        end, nil, nil, i18NStr.COMMON_NAME_YES, i18NStr.COMMON_NAME_NO,nil,nil,i18NStr.act_refer_confirm)
    else
        local rewards = data.data[1].award or {}
        if #rewards > 0 then
            CommonHelper.ShowReward(rewards)
        end
        ---@type InviteActivityData
        local inviteActivityData = self:GetInvitedActivityData()
        inviteActivityData.inviterUserId = req_data.inviteCode
        self:SetInvitedActivityData(inviteActivityData)
        --self:UpdateActivityTabRedPoint(EnumDefine.ActivityType.InviteUser)
        Event.Brocast(NetEvt.inviteSubmit)
        CommonHelper.GameFlowLog("activity_invite_exchange_click_true")
    end
end

function RSP.popWindows(data, req_data)
    --返回
    local req = data.list
    --_instance.newGiftPopWindow = true
    if req and #req > 0 then
        for i,v in pairs(req) do
            if v.id == 1 then
                _instance.newGiftPopWindow = true
                --Event.Brocast(NetEvt.popWindowsReq, req, req_data)
            elseif v.id == 1002102 then
                _instance.spUpgradeGiftPopWindow = v.id
            end
        end
    end
end

function RSP.clickPopWindows(data, req_data)
    --返回

    Event.Brocast(NetEvt.clickPopWindows)
end

function RSP.kjH5Jump(data, req_data)
    Event.Brocast(NetEvt.kjH5Jump, data.token, req_data)
end

function RSP.activityList(data, req_data)
    local activityDic = {};
    local cleanId
    ---@type ActivityModel
    local self = _instance
    for k,v in pairs(data.data.list) do
        if self:CheckBigGiftActivityOpen(v.activityType) then
            cleanId = k
        else
            if activityDic[v.activityType] == nil then
                activityDic[v.activityType] = {}
            end
            v.recv_time = Time.realtimeSinceStartup
            table.insert(activityDic[v.activityType],v)
            if #activityDic[v.activityType] > 1 then
                local clientType = v.activityType*1000 + #activityDic[v.activityType] - 1
                v.activityType = clientType;
            end
        end
    end
    if cleanId then
        table.remove(data.data.list,cleanId)
    end
    if self.checkDisappearActivity and activityDic[self.checkDisappearActivity] == nil then--检测活动消失
        Event.Brocast(InternalEvt.activity_disappear,self.checkDisappearActivity)
        self:SetActivityCheckTag(nil);
    else
        self:SetActivityCheckTag(nil);
    end

    local cur_lan = LocalizationUtil.GetLanguage() 
    --16张台麻活动，繁中才显示
    for k,v in ipairs(data.data.list or {}) do
        if v.activityType == EnumDefine.ActivityType.TwRank then
            if cur_lan ~= LanguageType.ChineseTraditional then
                table.remove(data.data.list,k)
            end
            break
        end
    end

    _instance.activity_list_data = data.data.list
    _instance.clientStartTime = os.time();
    Event.Brocast(NetEvt.activityList, data.data, req_data)
    Event.Brocast(InternalEvt.nurturanceRedUpdate)

    ---@type RedTreeModel
    local redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
    redTreeModel:RegisterClientRedNode()
end

function RSP.readFangCups( data, req_data )
   Event.Brocast(NetEvt.readFangCups, data.data, req_data)
end

function RSP.quizFangCup(  data, req_data  )
    Event.Brocast(NetEvt.quizFangCup, data.data, req_data)
end

function RSP.signIn(data, req_data)
    Event.Brocast(NetEvt.signIn, data.data, req_data)
end

function RSP.receiveSignAward(data, req_data)
    Event.Brocast(NetEvt.receiveSignAward, data.awards, req_data)
end

function RSP.userSignProgress(data, req_data)
    Event.Brocast(NetEvt.userSignProgress, data.data, req_data)
end

function RSP.markReadActivity(data, req_data)
    Event.Brocast(NetEvt.markReadActivity, data.data, req_data)
end

function RSP.receiveGameAward(data, req_data)
    Event.Brocast(NetEvt.receiveGameAward, data.data, req_data)
end

function RSP.collectGameAward(data, req_data)
    Event.Brocast(NetEvt.collectGameAward, data.data, req_data)
end

function RSP.exchangeAward(data, req_data)
    Event.Brocast(NetEvt.exchangeAward, data.data, req_data)
end

function RSP.userGameProgress(data, req_data)
    _instance.game_progress_data = data.data
    Event.Brocast(NetEvt.userGameProgress, data.data, req_data)
end

function RSP.gameActivityExchangeInfo(data,req_data)
    Event.Brocast(NetEvt.gameActivityExchangeInfo, data.data, req_data)
end

function RSP.gameActivityInfo(data,req_data)
    Event.Brocast(NetEvt.gameActivityInfo,data.data,req_data)
end

function RSP.refreshDraw(data,req_data)
    
    _instance.draw_progress_data = data.data
    Event.Brocast(NetEvt.refreshDraw, data.data, req_data)
end


function RSP.userDrawProgress(data,req_data)
     
   _instance.draw_progress_data = data.data
   Event.Brocast(NetEvt.userDrawProgress, data.data, req_data)
end

function RSP.buyDrawItem(data,req_data)

    Event.Brocast(NetEvt.buyDrawItem, data.data, req_data)
end


function RSP.activateRedeemCode(ret_data, req_data)
    Event.Brocast(NetEvt.activateRedeemCode, ret_data, req_data)
end

local task_status_sort_num =
{
    [EnumDefine.TaskStatus.Finish] = 1,
    [EnumDefine.TaskStatus.Doing] = 2,
    [EnumDefine.TaskStatus.Todo] = 3,
    [EnumDefine.TaskStatus.Lock] = 4,
    [EnumDefine.TaskStatus.Received] = 5,
}
local function task_sort_fun(a, b)
    if a.status ~= b.status then
        return task_status_sort_num[a.status] < task_status_sort_num[b.status]
    else
       return a.id < b.id
    end
end

function RSP.userObonProgress(ret_data, req_data)
    local self = _instance
    if self ~= nil then
        local redPoint = false
        local dailyProgress = ret_data.data.dailyProgress
        if dailyProgress ~= nil then
            table.sort(dailyProgress, task_sort_fun)
            for k, v in ipairs(dailyProgress) do
                if v.status == EnumDefine.TaskStatus.Finish then
                    redPoint = true
                    break
                end
            end
        end
        local cumulativeProgress = ret_data.data.cumulativeProgress
        if cumulativeProgress ~= nil then
            table.sort(cumulativeProgress, task_sort_fun)
            for k, v in ipairs(cumulativeProgress) do
                if v.status == EnumDefine.TaskStatus.Finish then
                    redPoint = true
                    break
                end
            end
        end

        local exchangeProgress = ret_data.data.exchangeProgress
        if exchangeProgress ~= nil then
            for k, v in ipairs(exchangeProgress) do
                if v.status == EnumDefine.TaskStatus.Finish then
                    redPoint = true
                    break
                end
            end
        end
        
        self:SetProgressData(req_data.activityId, ret_data.data, redPoint)
    end
    Event.Brocast(NetEvt.userObonProgress, ret_data.data, req_data)
end

function RSP.receiveObonAward(ret_data, req_data)
    Event.Brocast(NetEvt.receiveObonAward, ret_data.data, req_data)
end

function RSP.exchangeObonAward(ret_data, req_data)
    Event.Brocast(NetEvt.exchangeObonAward, ret_data.data, req_data)
end

function RSP.surveySubmit(ret_data, req_data)
    Event.Brocast(NetEvt.surveySubmit, ret_data.data, req_data)
    --重新刷新活动列表
    if _instance ~= nil then
        local activity_data2 = _instance:GetActivityData(EnumDefine.ActivityType.GHSurvey)
        if activity_data2 ~= nil then
            activity_data2.is_finish = true
        end
        local activity_data = _instance:GetActivityData(EnumDefine.ActivityType.Survey)
        if activity_data ~= nil then
            activity_data.is_finish = true
        end
        --_instance:activityList()
    end
end

function RSP.newerSurveySubmit(ret_data, req_data)
    Event.Brocast(NetEvt.newerSurveySubmit, ret_data.data, req_data)
    --重新刷新活动列表
    if _instance ~= nil then
        local activity_data = _instance:GetActivityData(EnumDefine.ActivityType.NewbieSurvey)
        if activity_data ~= nil then
            activity_data.is_finish = true
        end
        --_instance:activityList()
    end
end

--特殊礼包
function RSP.specialBag(ret_data, req_data)
    local self = _instance
    if self ~= nil then
        --兼容
        local filter_list = {}
        local filter_table = {}
        local defines =  EnumDefine.SpecialPackType
        local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
        for _,v in pairs(ret_data.data or {}) do
            -- if v.bagType ~= EnumDefine.SpecialPackType.MoPackBaiHe and v.bagType ~= EnumDefine.SpecialPackType.MoPackKeLuoAi and
            -- v.bagType ~= EnumDefine.SpecialPackType.MoPackLinQi and v.bagType ~= EnumDefine.SpecialPackType.MoPackNuoAiEr then

            log("the v.bagType is %s",v.bagType)
            for _,def in pairs(defines) do
                if v and v.bagType == def then
                    ---新手池礼包可能随时消失
                    if v.bagType == EnumDefine.SpecialPackType.NewPoolGift and not self.is_from_login then
                        if shopModel:IsNewPoolCanOpen() then
                            table.insert(filter_list,v)
                            filter_table[v.bagType] = v;
                            break
                        end
                        --设置专项引荐抽卡结果页面跳转信息
                        local newerPoolDrawRoleId=v.newerPoolDrawRoleId
                        --newerPoolDrawRoleId=1006
                        --logError("newerPoolDrawRoleId:"..tostring(newerPoolDrawRoleId))
                        if newerPoolDrawRoleId and newerPoolDrawRoleId>0 then

                            local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
                            shopModel.newerPoolDrawRoleId=newerPoolDrawRoleId
                            local playerModel=GameModules.ModelMgr:GetModel(EModelType.Player);

                            local state = csharp.PlayerPrefs.GetInt(tostring(playerModel:GetUserID()).."_"..PrefsKey.special_newPoolGift_first_show_panel,0)
                            if state ==0 then
                                --没有打开过界面 就要设置红点
                                csharp.PlayerPrefs.SetInt(tostring(playerModel:GetUserID()).."_"..PrefsKey.special_newPoolGift_first_show_red_point, 1)
                            end
                        end
                    else
                        table.insert(filter_list,v)
                        filter_table[v.bagType] = v;
                        break
                    end
                end
            end
            --[[if v.bagType ~= EnumDefine.SpecialPackType.HeartHot
                    --and v.bagType ~= EnumDefine.SpecialPackType.HeartJump
                    and v.bagType ~= EnumDefine.SpecialPackType.SprintFlowers then

            end]]
            -- end
        end
        if self.pre_special_packs_table == nil then
            self.pre_special_packs_table = self.special_packs_table
        end
        self.special_packs = filter_list
        self.special_packs_table = filter_table
        self:CheckVIPRedState();
    end
    Event.Brocast(NetEvt.specialBag, ret_data.data, req_data)
end

function RSP.specialCancelRed(ret_data, req_data)
    Event.Brocast(NetEvt.specialCancelRed, ret_data.data, req_data)
end

function RSP.receiveSpecial(ret_data, req_data)
    Event.Brocast(NetEvt.receiveSpecial, ret_data.data, req_data)
end

function RSP.receiveSteamAward(ret_data, req_data)
    Event.Brocast(NetEvt.receiveSteamAward, ret_data.data, req_data)
end

function RSP.userSteamProgress(ret_data, req_data)
    Event.Brocast(NetEvt.userSteamProgress, ret_data.detail, req_data)
end

function RSP.joinCommunityTaskProgress(ret_data, req_data)
    if _instance ~= nil then
        _instance:SetProgressData(req_data.activityId, ret_data.data)
    end
    Event.Brocast(NetEvt.joinCommunityTaskProgress, ret_data.data, req_data)
end

function RSP.joinCommunityReceiveTaskAward(ret_data, req_data)
    Event.Brocast(NetEvt.joinCommunityReceiveTaskAward, ret_data.data, req_data)
end

function RSP.activityRoleClick(ret_data, req_data)
    Event.Brocast(NetEvt.activityRoleClick, ret_data.data, req_data)
end

function RSP.newYearSign(ret_data, req_data)
    Event.Brocast(NetEvt.newYearSign, ret_data.data, req_data)
end

function RSP.anniversarySign(ret_data, req_data)
    Event.Brocast(NetEvt.anniversarySign, ret_data.data, req_data)
end

function RSP.getNewYear(ret_data, req_data)
    if _instance ~= nil then
        _instance.new_year_data = ret_data.data
    end
    Event.Brocast(NetEvt.getNewYear, ret_data.data, req_data)
end

function RSP.getAnniversary(ret_data, req_data)
    if _instance ~= nil then
        _instance.anniversary_data = ret_data.data
    end
    Event.Brocast(NetEvt.getAnniversary, ret_data.data, req_data)
end

function RSP.receiveNewYearAward(ret_data, req_data)
    Event.Brocast(NetEvt.receiveNewYearAward, ret_data.data, req_data)
end

function RSP.receiveAnniversaryAward(ret_data, req_data)
    Event.Brocast(NetEvt.receiveAnniversaryAward, ret_data.data, req_data)
end

function RSP.annualReport(ret_data, req_data)
    if GameModules.CheckHttpCode(ret_data, true) then
        if _instance ~= nil then
            _instance.annual_report_data = ret_data.data
        end
        Event.Brocast(NetEvt.annualReport, ret_data.data, req_data)
    else
        UIHelper.HideView(UIViewDef.AnnualReport)
    end
end

function RSP.annualReportReceiveAward(ret_data, req_data)
    Event.Brocast(NetEvt.annualReportReceiveAward, ret_data.data, req_data)
end

function RSP.annualReportMarkRead(ret_data, req_data)
    ---@type ActivityModel
    local self = _instance
    self:activityList()
end

function RSP.receiveEmailAward(ret_data,req_data)
    
    Event.Brocast(NetEvt.receiveEmailAward, ret_data.data, req_data)
end

function RSP.emailAwardProgress(ret_data,req_data)
    local self = _instance
    self.bind_mail_reward_state = ret_data.status
    Event.Brocast(NetEvt.emailAwardProgress, ret_data, req_data)
end

function RSP.strongestBtlReg(ret_data,req_data)
    local self = _instance
    Event.Brocast(NetEvt.strongestBtlReg, ret_data, req_data)
end
--endregion--------------------------------------RSP----------------------------

function M:IsDMMChannel()
    return AppInfo.Channel == ChannelName.dmm
end

function M:IsHiddenForCurrentChannel(activityType)
    if not activityType then
        return false
    end

    if self:IsDMMChannel() and DMM_HIDDEN_ACTIVITY_TYPES[activityType] then
        return true
    end

    return false
end

function M:FilterActivityListForCurrentChannel(activityList)
    if not activityList or not self:IsDMMChannel() then
        return activityList
    end

    local filteredList = {}
    for _, activityData in ipairs(activityList) do
        if not self:IsHiddenForCurrentChannel(activityData.activityType) then
            table.insert(filteredList, activityData)
        end
    end
    return filteredList
end
return M