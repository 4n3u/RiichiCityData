--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/5/10 14:24:04
    Comment: 长链接广播消息
]]
---@class BroadCastModel
local M = class()
NetEvt.rsp_get_pai_shan = "rsp_get_pai_shan"
NetEvt.cmd_stagematch_run = "cmd_stagematch_run"
NetEvt.cmd_stagematch_cancel = "cmd_stagematch_cancel"
NetEvt.cmd_official_room_over = "cmd_official_room_over"
NetEvt.cmd_official_stage_left = "cmd_official_stage_left"
NetEvt.cmd_kick_out_self = "cmd_kick_out_self"
NetEvt.cmd_add_skin = "cmd_add_skin"
NetEvt.cmd_add_role = "cmd_add_role"

NetEvt.cmd_user_salvage = "cmd_user_salvage"
NetEvt.cmd_refresh_currency = "cmd_refresh_currency"

NetEvt.cmd_new_message_notice = "cmd_new_message_notice"
NetEvt.cmd_stage_upgrade = "cmd_stage_upgrade"
NetEvt.cmd_stage_end_award = "cmd_stage_end_award"
NetEvt.cmd_pay_success = "cmd_pay_success"
NetEvt.cmd_welfare_rank_up = "cmd_welfare_rank_up"
NetEvt.cmd_stage_activity_award = "cmd_stage_activity_award"
NetEvt.cmd_halloween_activity_award = "cmd_halloween_activity_award"
NetEvt.cmd_user_task_finish = "cmd_user_task_finish"
NetEvt.cmd_leisure_stage_upgrade = "cmd_leisure_stage_upgrade"

NetEvt.cmd_friend_match_action = "cmd_friend_match_action"
--好友邀請
NetEvt.cmd_invite_friend = "cmd_invite_friend"
--新手任务完成
NetEvt.cmd_newer_task_finish = "cmd_newer_task_finish"
NetEvt.cmd_vip_award = "cmd_vip_award"--VIP充值奖励返回
NetEvt.cmd_profile_frame_change = "cmd_profile_frame_change"--头像框状态改变

NetEvt.cmd_newer_challenge_task_finish = "cmd_newer_challenge_task_finish"

NetEvt.cmd_official_matching_change = "cmd_official_matching_change"
NetEvt.cmd_cancel_apply = "cmd_cancel_apply" -- 注销账号申请撤回
NetEvt.cmd_user_account_cancel = "cmd_user_account_cancel"
NetEvt.cmd_feel_value = "cmd_feel_value" --雀感增加
NetEvt.cmd_feel_value_settle = "cmd_feel_value_settle" --新雀感增加
NetEvt.cmd_activity_task_finish = "cmd_activity_task_finish"
NetEvt.cmd_activity_award = "cmd_activity_award"
NetEvt.cmd_role_exp = "cmd_role_exp"
NetEvt.cmd_add_title = "cmd_add_title"

--大奖赛
NetEvt.cmd_timing_room_over = "cmd_timing_room_over"
NetEvt.cmd_timing_user_over = "cmd_timing_user_over"
NetEvt.cmd_timing_match_going_start = "cmd_timing_match_going_start"
NetEvt.cmd_timing_award = "cmd_timing_award"
NetEvt.cmd_user_achieve_change = "cmd_user_achieve_change"

NetEvt.cmd_one_game_matching_change = "cmd_one_game_matching_change";-- 一局战匹配人数变化
NetEvt.cmd_one_game_end_award = "cmd_one_game_end_award"; -- 一局战奖励
NetEvt.cmd_return_task_finish = "cmd_return_task_finish"
NetEvt.cmd_cross_day_auto_login = "cmd_cross_day_auto_login"
NetEvt.cmd_activity_ten_hou_game_rank = "cmd_activity_ten_hou_game_rank"

NetEvt.cmd_sparkle_fans_value_change = "cmd_sparkle_fans_value_change"; -- 闪耀天梯粉丝值更改
NetEvt.cmd_sparkle_shan_yao_value_change = "cmd_sparkle_shan_yao_value_change"; -- 闪耀天梯闪耀值更改
NetEvt.cmd_sparkle_welcome_user = "cmd_sparkle_welcome_user";  --闪耀天梯欢迎玩家进入

NetEvt.cmd_dazzling_fans_value_change = "cmd_dazzling_fans_value_change"; -- 璀璨天梯粉丝值更改
NetEvt.cmd_dazzling_value_change = "cmd_dazzling_value_change"; -- 璀璨天梯璀璨值更改
NetEvt.cmd_dazzling_welcome_user = "cmd_dazzling_welcome_user";  --璀璨天梯欢迎玩家进入
NetEvt.cmd_activity_game_sims_attr_change = "cmd_activity_game_sims_attr_change"
NetEvt.cmd_activity_game_sims_schedule_add = "cmd_activity_game_sims_schedule_add"
NetEvt.cmd_game_abnormal_no_activity_award = "cmd_game_abnormal_no_activity_award"
NetEvt.cmd_add_title_covert_to = "cmd_add_title_covert_to";  --称号转换
NetEvt.cmd_user_change_equip = "cmd_user_change_equip"
NetEvt.cmd_user_honor = "cmd_user_honor" --信誉系统：对局评价和荣誉积分
NetEvt.cmd_user_honor_task = "cmd_user_honor_task" --信誉系统红点
NetEvt.cmd_command_game_matching_change = "cmd_command_game_matching_change"
NetEvt.cmd_command_game_rank_Award = "cmd_command_game_rank_Award"
NetEvt.cmd_user_warning = "cmd_user_warning"

NetEvt.cmd_transformer_init_action = "cmd_transformer_init_action"; -- transformer初始化配牌
NetEvt.cmd_transformer_base_settle = "cmd_transformer_base_settle"; -- transformer基础结算
NetEvt.cmd_transformer_card_settle = "cmd_transformer_card_settle"; -- transformer麻将牌结算
NetEvt.cmd_transformer_lucky_settle = "cmd_transformer_lucky_settle"; -- transformer马牌结算
NetEvt.cmd_transformer_global_settle = "cmd_transformer_global_settle"; -- transformer全局结算
NetEvt.cmd_transformer_update_energy = "cmd_transformer_update_energy"; -- transformer同步率广播


NetEvt.cmd_ai_paipu_analysis_result = "cmd_ai_paipu_analysis_result"
NetEvt.cmd_pop_up_notify = "cmd_pop_up_notify"
NetEvt.cmd_cs_chat_msg  = "cmd_cs_chat_msg"
NetEvt.cmd_taiwan_game_matching_change = "cmd_taiwan_game_matching_change"
NetEvt.cmd_paipu_analysis_result = "cmd_paipu_analysis_result"

-- AK二人麻将
NetEvt.cmd_ak_game_matching_change = "cmd_ak_game_matching_change"
NetEvt.cmd_Ak_friend_room_action = "cmd_Ak_friend_room_action"
NetEvt.cmd_memory_friend_room_action = "cmd_memory_friend_room_action"
--自建賽
NetEvt.cmd_room_end_tips = "cmd_room_end_tips"
NetEvt.cmd_self_remind_prepare = "cmd_self_remind_prepare"
NetEvt.cmd_self_del_inform = "cmd_self_del_inform"

--悠悠麻將
NetEvt.cmd_uno_game_matching_change = "cmd_uno_game_matching_change"

-- 十七步
NetEvt.cmd_seventeen_game_matching_change = "cmd_seventeen_game_matching_change"
NetEvt.cmd_mj_practice_unlock = "cmd_mj_practice_unlock"
NetEvt.cmd_seventeen_game_rank_Award = "cmd_seventeen_game_rank_Award"

NetEvt.cmd_mj_practice_battle_sync  = "cmd_mj_practice_battle_sync"
NetEvt.cmd_mj_practice_battle_user_change = "cmd_mj_practice_battle_user_change"
NetEvt.cmd_mj_practice_battle_change = "cmd_mj_practice_battle_change"
NetEvt.cmd_mj_practice_battle_match_ok = "cmd_mj_practice_battle_match_ok"
NetEvt.cmd_bleeding_game_matching_cancel  = "cmd_bleeding_game_matching_cancel"

NetEvt.cmd_chat_room_msg = "cmd_chat_room_msg"
NetEvt.cmd_practice_room_change_skin = "cmd_practice_room_change_skin"

NetEvt.cmd_discord_bind = "cmd_discord_bind"--Discord绑定
NetEvt.cmd_discord_unbind = "cmd_discord_unbind"--解除绑定

--台湾段位战
NetEvt.cmd_tw_stagematch_run = "cmd_tw_stagematch_run"
NetEvt.cmd_tw_stagematch_cancel = "cmd_tw_stagematch_cancel"
NetEvt.cmd_tw_stage_upgrade = "cmd_tw_stage_upgrade"

--隐牌战
NetEvt.cmd_hide_card_game_matching_change = "cmd_hide_card_game_matching_change"
NetEvt.cmd_hide_card_game_rank_Award = "cmd_hide_card_game_rank_Award"
NetEvt.cmd_hide_card_game_matching_cancel = "cmd_hide_card_game_matching_cancel"
--社团聊天消息
NetEvt.cmd_club_chat = "cmd_club_chat"
NetEvt.cmd_club_notify = "cmd_club_notify"

local json = require "cjson"

--网络消息
local S2C = {}

--此模块使用到的事件定义

local _instance
--初始化
function M:Init()
    _instance = self
    --正在进行匹配的信息
    self.match_id_to_stageinfo = {}
end

--清理
function M:Release()
    _instance = nil
end

--公用方法
--%@modle_public_fun
function M:GetStageMatchInfo(classifyID, log_error)
    for _, data in pairs(self.match_id_to_stageinfo) do
        if data.classifyID == classifyID then
            return data
        end
    end
    if log_error then
        logError("GetStageMatchInfo is nil %s,%s", classifyID, TableUtil.ToStr(self.match_id_to_stageinfo))
    end
end

function M:GetOfficeOverData()
    return self.office_room_over_data
end

function M:GetGrandPrixRroomOverData( ... )
    return self.grandprix_room_over_data
end

function M:GetOfficeMatchingChangeData()
    return self.official_matching_change_data
end

function M:ClearOfficeMatchingChangeData()
    self.official_matching_change_data = nil
end

function M:GetOneGameEndAwardData()
    return self.one_game_end_award
end

function M:ClearOneGameEndAwardData()
    self.one_game_end_award = nil
end

--region-----------------------------------------S2C----------------------------
--[[
    有新用户加入匹配或者取消匹配，会广播当前匹配中的用户相关信息
]]
function S2C.cmd_stagematch_run(proto_data)
    local self = _instance
    local data = proto_data.data
    local pre_data = self:GetStageMatchInfo(data.classifyID)
    if pre_data ~= nil then
        --同一场比赛只会存在一场
        self.match_id_to_stageinfo[pre_data.matchID] = nil
    end
    self.match_id_to_stageinfo[data.matchID] = data
    Event.Brocast(NetEvt.cmd_stagematch_run, data)
end

--[[
    当匹配被取消，用户会收到该广播
]]
function S2C.cmd_stagematch_cancel(proto_data)

    local self = _instance
    local data = proto_data.data
    local stage_info = self.match_id_to_stageinfo[data.matchID]
    if stage_info ~= nil then
        data.classifyID = stage_info.classifyID
    end
    GameModules.ModelMgr:GetModel(EModelType.Lobby):OnStageCancle(data)
    Event.Brocast(NetEvt.cmd_stagematch_cancel, data)
end

function S2C.cmd_official_room_over(proto_data)
    local self = _instance
    self.office_room_over_data = proto_data.data
    Event.Brocast(NetEvt.cmd_official_room_over, proto_data.data)
end

function S2C.cmd_timing_room_over( proto_data )
    local self = _instance
    self.grandprix_room_over_data = proto_data.data
    self.grandprix_users = {};
    for k,v in pairs(self.grandprix_room_over_data.allTimingUser) do
        self.grandprix_users[tostring(v.userID)] = v;
    end
    Event.Brocast(NetEvt.cmd_timing_room_over, proto_data.data)
end

function S2C.cmd_timing_user_over( proto_data )
    local self = _instance
    self.grandprix_user_over_data = proto_data.data
    if self.grandprix_users ~= nil then
        for k,v in pairs(self.grandprix_user_over_data.variationUser) do
            local user = self.grandprix_users[tostring(v.userID)];
            if user ~= nil then
                user.status = v.status;
                user.stage = v.stage;
                user.rank = v.rank;
                if user.stage == self.grandprix_room_over_data.stageNum and user.status == EnumDefine.OfficialSign.Eliminated and user.rank == 1 then
                    user.status = EnumDefine.OfficialSign.Win;--最后一轮决赛 冠军特殊处理
                end
                if user.status == EnumDefine.OfficialSign.Eliminated then
                    user.playEffect = true;
                else
                    user.isNew = true;
                end
            end
        end
    end
    Event.Brocast(NetEvt.cmd_timing_user_over, proto_data.data)
end

function S2C.cmd_timing_award( proto_data )
    local self = _instance
    self.grandprix_user_timing_award = proto_data.data
    if self.grandprix_room_over_data ~= nil then
        if self.grandprix_user_timing_award.userAward == json.null then
            self.grandprix_user_timing_award.userAward = {};
        end
        self.grandprix_room_over_data.userAward = self.grandprix_user_timing_award.userAward;
        self.grandprix_room_over_data.qualifyRank = self.grandprix_user_timing_award.rank;
    end
    Event.Brocast(NetEvt.cmd_timing_award, proto_data.data)
end

function S2C.cmd_timing_match_going_start( proto_data )
    local self = _instance
    self.grandprix_match_going_start_data = proto_data.data
    Event.Brocast(NetEvt.cmd_timing_match_going_start, proto_data.data)
end

function S2C.cmd_official_stage_left(proto_data)
    Event.Brocast(NetEvt.cmd_official_stage_left, proto_data.data)
end

function S2C.cmd_kick_out_self(proto_data)
    Event.Brocast(NetEvt.cmd_kick_out_self)
end

function S2C.cmd_missions_runstep(proto_data)

end

function S2C.cmd_user_salvage(proto_data)
    local curProceType = GameModules.ProceMgr:GetCurrProceType()
    --NormalRoom等待结算界面播放完成在播放
    if curProceType ~= EProceStateType.NormalRoom then
        CommonHelper.ShowMessageBoxBtn1(string.format(i18NStr.USER_SALVEGE_TIPS, proto_data.data.salvageMoney))
    end
    
    Event.Brocast(NetEvt.cmd_user_salvage, proto_data.data)
end

function S2C.cmd_user_game_ban(proto_data)
    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    lobbyModel:CancleAllStage()
    UIHelper.ShowView(UIViewDef.AccountAIban)
end

function S2C.cmd_refresh_currency(proto_data)
    local bagModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    bagModel:UpdateCheckTable(proto_data.data)
    GameModules.ModelMgr:GetModel(EModelType.Bagpack):OnRefreshCurrency(proto_data.data)
    Event.Brocast(NetEvt.cmd_refresh_currency, proto_data.data)
end

--[[
    uid='',
    ids=[]
]]
function S2C.cmd_add_skin(proto_data)
    Event.Brocast(NetEvt.cmd_add_skin, proto_data.data)
    GameModules.ModelMgr:GetModel(EModelType.ReviewGuide):CheckNewSkinGuide(proto_data.data)
end

--[[
    uid='',
    ids=[]
]]
function S2C.cmd_add_role(proto_data)
    Event.Brocast(NetEvt.cmd_add_role, proto_data.data)
end

function S2C.cmd_discord_bind(proto_data)
    ---@type LoginModel
    local loginModel = GameModules.ModelMgr:GetModel(EModelType.Login)
    loginModel:BindDiscordID(proto_data.data.discordId);
    Event.Brocast(NetEvt.bindDiscord, proto_data.data)
    if not FunctionUtil.IsLuaNil(proto_data.data.awards) and #proto_data.data.awards > 0then
        CommonHelper.ShowReward(proto_data.data.awards);
    end
end

function S2C.cmd_discord_unbind(proto_data)
    ---@type LoginModel
    local loginModel = GameModules.ModelMgr:GetModel(EModelType.Login)
    loginModel:UnBindDiscord();
    ---@type DiscordSDKModel
    local discordSDKModel = GameModules.ModelMgr:GetModel(EModelType.DiscordSDKModel)
    discordSDKModel:UnBind();
    Event.Brocast(NetEvt.cmd_discord_unbind, proto_data.data)
end

function S2C.cmd_new_message_notice(proto_data)
    --显示主界面的红点
    Event.Brocast(NetEvt.cmd_new_message_notice)
end

function S2C.cmd_leisure_stage_upgrade(proto_data)
    local curProceType = GameModules.ProceMgr:GetCurrProceType()
    --NormalRoom等待结算界面播放完成在播放
    if curProceType ~= EProceStateType.NormalRoom then
        --显示段位晋级界面
        UIHelper.ShowView(UIViewDef.LeisureStageUpgrade, proto_data.data.CasualLevels)
    end
    Event.Brocast(NetEvt.cmd_leisure_stage_upgrade, proto_data.data.CasualLevels)
end

local rankUpgradeTokens = {
    [2] = EnumDefine.AdjustEventToken.D3_Rank,
    [6] = EnumDefine.AdjustEventToken.C1_Rank,
    [8] = EnumDefine.AdjustEventToken.B1_Rank,
    [10] = EnumDefine.AdjustEventToken.A1_Rank,
    [11] = EnumDefine.AdjustEventToken.Dan_Rank_1st,
    [12] = EnumDefine.AdjustEventToken.Dan_Rank_2nd,
}

function S2C.cmd_stage_upgrade(proto_data)
    local curProceType = GameModules.ProceMgr:GetCurrProceType()
    --NormalRoom等待结算界面播放完成在播放
    if curProceType ~= EProceStateType.NormalRoom then
        --显示段位晋级界面
        UIHelper.ShowView(UIViewDef.StageUpgrade, proto_data.data)
    end
    --如果在麻雀最强战之中升段到初段，那么做记录
    ---@type ActivityModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    if activityModel:GetMahjongStrongestChangciData() then
        if proto_data.data.newLevel > proto_data.data.oldLevel and proto_data.data.newLevel == 11 then
            local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
            local playerId = playerModel:GetUserID()
            csharp.PlayerPrefs.SetInt(PrefsKey.achievelevel_mahjongstrongest_click..playerId,1)
        end
    end
    Event.Brocast(NetEvt.cmd_stage_upgrade, proto_data.data)

    local data = proto_data.data
    local playerCount = tonumber(data.playerCount or 4)
    local oldLevel = tonumber(data.oldLevel)
    local newLevel = tonumber(data.newLevel)
    local token = rankUpgradeTokens[newLevel]
    if token and oldLevel and newLevel > oldLevel and (playerCount == 3 or playerCount == 4) then
        CommonHelper.AdjustTrackEvent(token)
    end
end

function S2C.cmd_stage_end_award(proto_data)
local curProceType = GameModules.ProceMgr:GetCurrProceType()
    --NormalRoom等待结算界面播放完成在播放
    if proto_data.data.itemList ~= nil then
        Configuration.filter_item_list(proto_data.data.itemList)
    end
    if curProceType ~= EProceStateType.NormalRoom then
        UIHelper.ShowView(UIViewDef.StageUpgrade, proto_data.data)
        if proto_data.data.itemList ~= nil and #proto_data.data.itemList > 0 then
            CommonHelper.ShowReward(proto_data.data.itemList)
        end
    end
    Event.Brocast(NetEvt.cmd_stage_end_award, proto_data.data)
end

--活动奖励
function S2C.cmd_stage_activity_award(proto_data)
    local curProceType = GameModules.ProceMgr:GetCurrProceType()
    if proto_data.data.itemList ~= nil then
        Configuration.filter_item_list(proto_data.data.itemList)
    end
    --NormalRoom等待结算界面播放完成在播放
    if curProceType ~= EProceStateType.NormalRoom then
        if proto_data.data.itemList ~= nil and #proto_data.data.itemList > 0 then
            CommonHelper.ShowReward(proto_data.data.itemList)
        end
    end
    Event.Brocast(NetEvt.cmd_stage_activity_award, proto_data.data)
end

--万圣节奖励
function S2C.cmd_halloween_activity_award(proto_data)
    local curProceType = GameModules.ProceMgr:GetCurrProceType()
    if proto_data.data.itemList ~= nil then
        Configuration.filter_item_list(proto_data.data.itemList)
    end
    --NormalRoom等待结算界面播放完成在播放
    if curProceType ~= EProceStateType.NormalRoom then
        if proto_data.data.itemList ~= nil and #proto_data.data.itemList > 0 then
            CommonHelper.ShowReward(proto_data.data.itemList)
        end
    end
    Event.Brocast(NetEvt.cmd_halloween_activity_award, proto_data.data)
end

--
function S2C.cmd_activity_award(proto_data)

    -----推送数据------------------------
    local curProceType = GameModules.ProceMgr:GetCurrProceType()
    local is_has_act = false
    local reward_pop = true
    if proto_data.data ~= nil then
        if CommonHelper.CheckHasActTypeConfig(proto_data.data.activityType) then
            Configuration.filter_item_list(proto_data.data.itemList)
            is_has_act = true
        end
        if is_has_act and proto_data.data.activityType == EnumDefine.ActivityType.KJ then
            local kjGameModel = GameModules.ModelMgr:GetModel(EModelType.KJGameModel)
            if kjGameModel:ShouldCacheActivityReward(curProceType) then
                kjGameModel:CacheActivityReward(proto_data.data.itemList)
                return
            end
        end
        --特殊活动(单独处理)
        if proto_data.data.activityType == EnumDefine.ActivityType.ActAwStamp and curProceType ~= EProceStateType.NormalRoom then
            local awModel = GameModules.ModelMgr:GetModel(EModelType.AnotherWorldStampModel)
           awModel:SetSignInDisplayData(proto_data.data.itemList)
           reward_pop = false
        end

         --特殊活动(单独处理)
        if proto_data.data.activityType == EnumDefine.ActivityType.MahjongStudy and curProceType ~= EProceStateType.NormalRoom then
            local mjModel = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
            mjModel:SetReward(proto_data.data.itemList)
            reward_pop = false
        end

        if proto_data.data.activityType == EnumDefine.ActivityType.NewbieRoleGiveAway and curProceType ~= EProceStateType.NormalRoom then
            ---@type NewbieRoleGiveAwayModel
            local mjModel = GameModules.ModelMgr:GetModel(EModelType.NewbieRoleGiveAwayModel)
            if mjModel:CheckBlockReward() then
                mjModel:SetWaitingRewards(proto_data.data.itemList)
                reward_pop = false
                mjModel:SetBlockRewardState(false)
            end
        end

    end

    --NormalRoom等待结算界面播放完成在播放
    if curProceType ~= EProceStateType.NormalRoom then
        if proto_data.data.itemList ~= nil and #proto_data.data.itemList > 0 and is_has_act and reward_pop then
            CommonHelper.ShowReward(proto_data.data.itemList)
        end
    end
    if is_has_act and reward_pop then
        Event.Brocast(NetEvt.cmd_activity_award, proto_data.data)
    end
end

function S2C.cmd_command_game_rank_Award(proto_data)
    Event.Brocast(NetEvt.cmd_command_game_rank_Award, proto_data.data)
end

--好感度 变化
function S2C.cmd_feel_value(proto_data)

    --[[if proto_data.data then
        GameModules.ModelMgr:GetModel(EModelType.Player):SetFeelValueData(proto_data.data)
    end
    Event.Brocast(NetEvt.cmd_feel_value, proto_data.data)]]
end

--好感度 变化最新
function S2C.cmd_feel_value_settle(proto_data)
    if proto_data.data then
        ---@type FavorabilitySettlementModel
        local FavorabilitySettlementModel = GameModules.ModelMgr:GetModel(EModelType.FavorabilitySettlement)
        FavorabilitySettlementModel:SetFeelValueData(proto_data.data)
        FavorabilitySettlementModel:SetIsNeedPop(true)
    end
    Event.Brocast(NetEvt.cmd_feel_value_settle, proto_data.data)
end

function S2C.cmd_role_exp(proto_data)

    if proto_data.data then
        GameModules.ModelMgr:GetModel(EModelType.Player):SetBloodSuckerData(proto_data.data) 
    end
    Event.Brocast(NetEvt.cmd_role_exp, proto_data.data)
end


local cashPurchaseTokens = {
    ["com.riichicity.happywoods_31021"] = EnumDefine.AdjustEventToken.Starter_Pack,
    ["com.riichicity.happywoods_3300101"] = EnumDefine.AdjustEventToken.MonthlyPass,
    ["com.riichicity.happywoods_3300102"] = EnumDefine.AdjustEventToken.MonthlyPass,
    ["com.riichicity.happywoods_3300103"] = EnumDefine.AdjustEventToken.MonthlyPass,
}

--支付成功
function S2C.cmd_pay_success(proto_data)

    Event.Brocast(NetEvt.cmd_pay_success, proto_data.data)
    local payModel = GameModules.ModelMgr:GetModel(EModelType.Pay);
    local sku = payModel:GetPayingSku();
    if sku ~= nil then
        local data = CommonHelper.GetProductPriceInfo(sku);
        if data.amount ~= nil then
            CommonHelper.AdjustTrackEventAddRevenue("8yzers",data.amount,data.currency);
            payModel:SetPayingSku(nil);
        end
    end

    --显示奖励
    if proto_data.data.isShowItem then
        if proto_data.data.itemList ~= nil and #proto_data.data.itemList > 0 then
            CommonHelper.ShowReward(proto_data.data.itemList) 
        end
    end
    --充值有可能提升装饰品方案最大数量上限
    ---@type HallDiyDesignModel
    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    hallDiyDesignModel:userHomePage()

    if AppInfo.Channel == ChannelName.qooapp or AppInfo.Channel == ChannelName.stove or AppInfo.Channel == ChannelName.epic or AppInfo.Channel == ChannelName.onestore then
        Event.Brocast(NetEvt.payCallback);
    end
       --是否展示奖励
    if proto_data and proto_data.data then
        local product_id = proto_data.data.productId
        CommonHelper.GameLogEvent(EnumDefine.LogEventID.ChargeSuccess, {product_id = product_id})
        local token = cashPurchaseTokens[product_id]
        if token then
            CommonHelper.AdjustTrackEvent(token)
        elseif payModel:GetItemIdBySku(product_id) == EnumDefine.VirtualItemID.OutfitTokens then
            CommonHelper.AdjustTrackEvent(EnumDefine.AdjustEventToken.buy_OutfitTokens)
        end
    end
end

--用户福利等级提升
function S2C.cmd_welfare_rank_up(proto_data)
    local redData = {}
    ---@type ShopModel
    local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    shopModel:SetIsWelfareRed(true)
    redData.isDailyNot = shopModel:GetIsDailyNot()
    redData.welfareRed = true
    Event.Brocast(NetEvt.cmd_welfare_rank_up, redData)
end

--友人房相关
function S2C.cmd_friend_match_action(proto_data)

    --结算返回之前被踢处理
    if proto_data.data and proto_data.data.action == EnumDefine.FriendMatchPlayerAction.Kick then
        GameModules.ModelMgr:GetModel(EModelType.FriendRoom):remarkKickInfo(proto_data.data)
    end

    --超时未开始被踢
    if proto_data.data and proto_data.data.action == EnumDefine.FriendMatchPlayerAction.StartOverTime then
        GameModules.ModelMgr:GetModel(EModelType.FriendRoom):remarkTimeOutKick(proto_data.data)
    end

    --离开标记
    if proto_data.data and proto_data.data.action == EnumDefine.FriendMatchPlayerAction.Leave then
        GameModules.ModelMgr:GetModel(EModelType.FriendRoom):remarkLeaveInfo(proto_data.data)
    end

    --fix version
    if proto_data.data and (proto_data.data.action == EnumDefine.FriendMatchPlayerAction.Enter  or proto_data.data.action == EnumDefine.FriendMatchPlayerAction.ChangeRoleSkin)  then
        Configuration.fix_version_role_and_skin(proto_data.data.player, "roleId", "skinId")
    end  
    Event.Brocast(NetEvt.cmd_friend_match_action, proto_data.data)
end

---好友相关
---友人房邀請
function S2C.cmd_invite_friend(proto_data)
    if proto_data.data then
        local curProceType = GameModules.ProceMgr:GetCurrProceType()
        if curProceType ~= EProceStateType.NormalRoom then
            local isShow = UIHelper.IsViewShow(UIViewDef.RogueLikeGameMain)
            local isShow2 = UIHelper.IsViewShow(UIViewDef.MahjongStudyQA)
            if (not isShow) and (not isShow2) then
                GameModules.ModelMgr:GetModel(EModelType.Friend):SomeOneInviteNotice(proto_data.data)
                Event.Brocast(NetEvt.cmd_invite_friend, proto_data.data)
            end
        end
    end
end

function S2C.cmd_user_red_dot(proto_data)
    log("-------------------xxxx---proto_data")
    if proto_data.data then
        local popModel = GameModules.ModelMgr:GetModel(EModelType.HallPopModel)
        local redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
       
        local is_pop = false
        if proto_data.data and proto_data.data.redsType then
            is_pop = proto_data.data.redsType[tostring(EnumDefine.RedPointEnum.SeniorAssistant)]
        end
        local has_insert = popModel:GetPopService()
        --刷新
        if is_pop and (not has_insert) then
            local curProceType = GameModules.ProceMgr:GetCurrProceType()
            if curProceType == EProceStateType.Hall then
                --毫无意义的处理！！
                local show_any = {
                    UIViewDef.MatchingResult,
                    UIViewDef.MatchingResult3P,
                    UIViewDef.OfficeMatching,
                    UIViewDef.OfficeMatching3P,
                    UIViewDef.OneRoundFightMatch3P,
                }
                local pop = true
                for k,v in pairs(show_any) do
                    if UIHelper.IsViewShow(v) then
                        pop = false
                        break
                    end
                end
                if pop then
                    UIHelper.ShowView(UIViewDef.CustomerService)
                    popModel:SetPopService(true)
                else
                    popModel:SetPopCustomWinShow(true)
                end
            else
              local item = {}
              item.action = function()
                  UIHelper.ShowView(UIViewDef.CustomerService)
              end
              item.info = {}
              popModel:PushPopAction(item)
              popModel:SetPopService(true)
            end
        end
        redDotModel:InitRedDots(proto_data.data)
    end
end

function S2C.cmd_new_red_dot(red_data)
    if red_data.data then
        GameModules.ModelMgr:GetModel(EModelType.Player):RefershRedInfo(red_data.data)
    end
end

function S2C.cmd_user_task_finish(proto_data)
    Event.Brocast(NetEvt.cmd_user_task_finish,proto_data.data)
end

function S2C.cmd_newer_task_finish(proto_data)
    Event.Brocast(NetEvt.cmd_newer_task_finish,proto_data.data);
end

function S2C.cmd_newer_challenge_task_finish(proto_data)
    Event.Brocast(NetEvt.cmd_newer_challenge_task_finish,proto_data.data);
end

function S2C.cmd_vip_award(proto_data)
    Event.Brocast(NetEvt.cmd_vip_award,proto_data.data)
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    playerModel:homeUserData()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:specialBag()
    if proto_data.data ~= nil and #proto_data.data.itemList > 0 then
        CommonHelper.ShowReward(proto_data.data.itemList)
    end
end

function S2C.cmd_profile_frame_change(proto_data )
    if proto_data.data ~= nil and proto_data.data.profileFrameId ~= nil then
        GameModules.ModelMgr:GetModel(EModelType.Player):UpdateUserFrame(proto_data.data.profileFrameId)
        Event.Brocast(NetEvt.cmd_profile_frame_change,proto_data.data);
    end
end

--[[
    GM指令返回
]]
function S2C.rsp_get_pai_shan(data)
    Event.Brocast(NetEvt.rsp_get_pai_shan, data.data)
end

function S2C.cmd_official_matching_change(data)
    if _instance ~= nil then

        _instance.official_matching_change_data = data.data
    end
    Event.Brocast(NetEvt.cmd_official_matching_change, data.data)
end

function S2C.cmd_one_game_matching_change(data)
    --[[if _instance ~= nil then
        _instance.official_matching_change_data = data.data
    end
    Event.Brocast(NetEvt.cmd_one_game_matching_change, data.data)]]
end

function S2C.cmd_command_game_matching_change(data)
    if _instance ~= nil then
        _instance.official_matching_change_data = data.data
    end
    Event.Brocast(NetEvt.cmd_command_game_matching_change,data.data)
end

function S2C.cmd_seventeen_game_matching_change(proto_data)
    if _instance ~= nil then
        _instance.official_matching_change_data = proto_data.data
    end
    Event.Brocast(NetEvt.cmd_seventeen_game_matching_change, proto_data.data)
end

--重复重复。。。。。
function S2C.cmd_uno_game_matching_change(proto_data)
    if _instance ~= nil then
        _instance.official_matching_change_data = proto_data.data
    end
    Event.Brocast(NetEvt.cmd_uno_game_matching_change, proto_data.data)
end

function S2C.cmd_taiwan_game_matching_change(proto_data)
    if _instance ~= nil then
        _instance.official_matching_change_data = proto_data.data
    end
    Event.Brocast(NetEvt.cmd_taiwan_game_matching_change, proto_data.data)
end

function S2C.cmd_ak_game_matching_change(proto_data)
    if _instance ~= nil then
        _instance.official_matching_change_data = proto_data.data
    end
    Event.Brocast(NetEvt.cmd_ak_game_matching_change, proto_data.data)
end



function S2C.cmd_Ak_friend_room_action(proto_data)
    local data = proto_data.data
    if data then
        ---@type AK2PModel
        local ak2PModel = GameModules.ModelMgr:GetModel(EModelType.AK2PModel)

        if data.action == EnumDefine.FriendMatchPlayerAction.Kick then
            ak2PModel:SetKickUser(data.userID)
        elseif data.action == EnumDefine.FriendMatchPlayerAction.StartOverTime then
            ak2PModel:SetTimeOutKickUser(data.userID)
        elseif data.action == EnumDefine.FriendMatchPlayerAction.Leave then
            ak2PModel:SetLeaveUser(data.userID)
        end
    end
    Event.Brocast(NetEvt.cmd_Ak_friend_room_action, data)
end

function S2C.cmd_memory_friend_room_action(proto_data)
    local data = proto_data.data
    if data then
        ---@type MemoryMahjongModel
        local memoryModel = GameModules.ModelMgr:GetModel(EModelType.MemoryMahjongModel)

        if data.action == EnumDefine.FriendMatchPlayerAction.Kick then
            memoryModel:SetKickUser(data.userID)
        elseif data.action == EnumDefine.FriendMatchPlayerAction.StartOverTime then
            memoryModel:SetTimeOutKickUser(data.userID)
        elseif data.action == EnumDefine.FriendMatchPlayerAction.Leave then
            memoryModel:SetLeaveUser(data.userID)
        end
    end
    Event.Brocast(NetEvt.cmd_memory_friend_room_action, data)
end

function S2C.cmd_one_game_end_award( data )
    if _instance ~= nil then
        _instance.one_game_end_award= data.data
    end
    Event.Brocast(NetEvt.cmd_one_game_end_award, data.data)
end

function S2C.cmd_cancel_apply(data)
    GameModules.ModelMgr:GetModel(EModelType.SDK):OnCmdCancelApply()
    Event.Brocast(NetEvt.cmd_cancel_apply, data.data)
end

function S2C.cmd_user_account_cancel(data)
    if _instance ~= nil then
        local loginModel = GameModules.ModelMgr:GetModel(EModelType.Login)
        if loginModel:IsLogin() then
            loginModel:LogoutGame()
        end
    end
    Event.Brocast(NetEvt.cmd_user_account_cancel, data.data)
end

function S2C.cmd_activity_task_finish(data)
    local activityId = data.data.activityId
    if 110001 == activityId or activityId == 283001 then
        ---@type ActivityModel
        local ActivityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
        ActivityModel:activityList()
    end
    Event.Brocast(NetEvt.cmd_activity_task_finish, data.data)
end

function S2C.cmd_add_title(data)
    local self = _instance
    if CommonHelper.IsInGameScene() then
        self.cmdAddTitleData = data.data
    else
        --是否包含了sg的称号(XXXX)
        local pause_pop = false
        local ActivityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
        local act_sg = ActivityModel:GetAimActivityByType(EnumDefine.ActivityType.ActSg)
        if act_sg and data.data then
            for k,titleId in pairs(data.data.titles or {} ) do
                if titleId == 10908 then
                    pause_pop = true
                    break
                end
            end

            if pause_pop then
                --- cache_title data
                local sgProwlerModel = GameModules.ModelMgr:GetModel(EModelType.SgProwlerModel)
                sgProwlerModel:SetTitleData(data.data)
            end
        end
        if not pause_pop then
            CommonHelper.PopTitleNewGet(data.data.titles)
        end
    end
    csharp.CryptoPrefs.SetInt(InternalEvt.titleGetRed, 1)
    Event.Brocast(NetEvt.cmd_add_title)
    Event.Brocast(InternalEvt.titleRedUpdate)
    GameModules.ModelMgr:GetModel(EModelType.Player):getTitleList()
end

function S2C.cmd_clear_red_dot(data)
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    playerModel.redDotMap = playerModel.redDotMap or {}
    local redDatas = data.data.redDots
    for i,redData in pairs(redDatas) do
        local redType = redData.model
        local paramId = redData.id
        if playerModel.redDotMap[redType] == nil then
            playerModel.redDotMap[redType] = {}
        end
        playerModel.redDotMap[redType][paramId] = false
    end
    Event.Brocast(InternalEvt.clearNurturanceRedUpdate)
    Event.Brocast(InternalEvt.nurturanceRedUpdate)
end

function S2C.cmd_user_achieve_change(proto_data)  
    if proto_data.data then
        local achModel = GameModules.ModelMgr:GetModel(EModelType.AchievementModel)
        local pop = achModel:SetNoticeAchData(proto_data.data)
        local curProceType = GameModules.ProceMgr:GetCurrProceType()
        if not CommonHelper.IsInGameScene() and pop and curProceType ~= EProceStateType.Login then
            if not UIHelper.IsViewShow(UIViewDef.TitlePopup) then
                --这里，如果当前的是抽卡，需要播放完抽卡才弹出,这设计就很怪
                local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
                local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
                if not UIHelper.IsViewShow(UIViewDef.AchievementNotice) and shopModel:GetIsAchCanPop() and playerModel:GetIsAchCanPop() then
                    UIHelper.ShowView(UIViewDef.AchievementNotice)
                end
            end
        end
        --更新数据
        achModel:UpdateAchievementData(proto_data.data)
        Event.Brocast(NetEvt.cmd_user_achieve_change)
    end
end

function S2C.cmd_cross_day_auto_login(data)
    ---@type ActivityModel

    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    playerModel:getRoleVoices()

    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local isOpen = UIHelper.IsViewShow(UIViewDef.Activity)
    activityModel.nextday_sign_activityId = data.data.signActivityId
    if isOpen then
        local activityView = UIHelper.FindView(UIViewDef.Activity)
        --如果在签到界面，直接领奖
        if activityView.select_act_type == EnumDefine.ActivityType.Sing then
            activityModel:receiveSignAward(data.data.signActivityId, nil, EnumDefine.AwardType.All)
            return
        end
    end
    --ret_data.createAt
    activityModel.is_nextday_popup = true
    Event.Brocast(NetEvt.updateSignPopup)
    activityModel:activityList()
    activityModel:UpdateActivityTabRedPoint(EnumDefine.ActivityType.Sing)
    Event.Brocast(NetEvt.cmd_cross_day_auto_login)
end

function S2C.cmd_return_task_finish(proto_data)
    local comeBackModel = GameModules.ModelMgr:GetModel(EModelType.ComeBackModel)
    if proto_data and proto_data.data then
        comeBackModel:UpdateTaskData(proto_data.data.tasks)
    end
    Event.Brocast(NetEvt.cmd_return_task_finish,proto_data.data)
end

function S2C.cmd_activity_ten_hou_game_rank(proto_data)
    local lycorisRecoilModel = GameModules.ModelMgr:GetModel(EModelType.LycorisRecoilModel)
    if proto_data and proto_data.data and proto_data.data.info then
        lycorisRecoilModel:SetServerRankData(proto_data.data.info)
    end
    Event.Brocast(NetEvt.cmd_activity_ten_hou_game_rank,proto_data.data.info)
end

function S2C.cmd_team_match_result(data)
    local starActivityModel = GameModules.ModelMgr:GetModel(EModelType.StarActivityModel)
    starActivityModel:cmd_team_match_result(data.data.player)
    --Event.Brocast(NetEvt.cmd_team_match_result,data.player)
end

function S2C.cmd_sparkle_fans_value_change_3(proto_data)
    Event.Brocast(NetEvt.cmd_sparkle_fans_value_change,proto_data.data)
end

function S2C.cmd_sparkle_shan_yao_value_change_3(proto_data)
    Event.Brocast(NetEvt.cmd_sparkle_shan_yao_value_change,proto_data.data)
end

function S2C.cmd_sparkle_welcome_user_3(proto_data)
    Event.Brocast(NetEvt.cmd_sparkle_welcome_user,proto_data.data)
end

function S2C.cmd_dazzling_fans_value_change(proto_data)
    Event.Brocast(NetEvt.cmd_dazzling_fans_value_change,proto_data.data)
end

function S2C.cmd_dazzling_value_change(proto_data)
    Event.Brocast(NetEvt.cmd_dazzling_value_change,proto_data.data)
end

function S2C.cmd_dazzling_welcome_user(proto_data)
    Event.Brocast(NetEvt.cmd_dazzling_welcome_user,proto_data.data)
end

function S2C.cmd_update_info_activity()
    ---@type ActivityLanternModel
    local ActivityLanternModel = GameModules.ModelMgr:GetModel(EModelType.ActivityLanternModel)
    ActivityLanternModel:lanternGroupInfo()
end

function S2C.cmd_activity_game_sims_attr_change(proto_data)
    if proto_data and proto_data.data then
        local simulatedModel = GameModules.ModelMgr:GetModel(EModelType.SimulatedModel)
        simulatedModel:UpdateAttrVal(proto_data.data.attrs)
        Event.Brocast(NetEvt.cmd_activity_game_sims_attr_change,proto_data.attrs)
    end
end

function S2C.cmd_activity_game_sims_schedule_add(proto_data)
    if proto_data and proto_data.data.schedules then
        local simulatedModel = GameModules.ModelMgr:GetModel(EModelType.SimulatedModel)
        simulatedModel:PushProgrammers(proto_data.data.schedules)
        Event.Brocast(NetEvt.cmd_activity_game_sims_schedule_add,proto_data.data.schedules)
    end
end

function S2C.cmd_game_abnormal_no_activity_award(proto_data)
    if proto_data and proto_data.data then
        Event.Brocast(NetEvt.cmd_game_abnormal_no_activity_award, proto_data.data)
    end
end

function S2C.cmd_add_title_covert_to(proto_data)
    local items = {};
    for i, v in ipairs(proto_data.data.list) do
        local count = 1;
        if v.covertTo and #v.covertTo >= 1 then
            count = v.covertTo[1].num;
        end
        table.insert(items, {itemId=v.titleID,category=EnumDefine.Category.Title,count=count,isTrans = true});
    end
    CommonHelper.ShowReward(items,nil,nil,true)
    Event.Brocast(NetEvt.cmd_add_title_covert_to,proto_data.data.list)
end

function S2C.cmd_user_honor(proto_data)
    if proto_data and proto_data.data then
        ---@type CreditSystemModel
        local creditSystemModel = GameModules.ModelMgr:GetModel(EModelType.CreditSystemModel)
        creditSystemModel:SetUserHonorData(proto_data.data)
        Event.Brocast(NetEvt.cmd_user_honor,proto_data.data)
    end
end

function S2C.cmd_user_warning(proto_data)
    if proto_data and proto_data.data then
        ---@type CreditSystemModel
        local creditSystemModel = GameModules.ModelMgr:GetModel(EModelType.CreditSystemModel)
        creditSystemModel:SetUserHonorWarningData(proto_data.data.type,true)
        Event.Brocast(NetEvt.cmd_user_warning,proto_data.data)
    end
end

function S2C.cmd_user_honor_task(proto_data)
    local creditSystemModel = GameModules.ModelMgr:GetModel(EModelType.CreditSystemModel)
    creditSystemModel:SetRedDot(true)
    Event.Brocast(NetEvt.cmd_user_red_dot)
end

function M:CheckIsYiman(testOpen)
    if testOpen then
        self.yiManTimes = 2
    end
    if not self.yiManTimes then
        return false
    end
    local yimanTimesMap = {}
    yimanTimesMap[2] = 1109
    yimanTimesMap[3] = 1110
    yimanTimesMap[4] = 1111
    yimanTimesMap[5] = 1112
    yimanTimesMap[6] = 1113
    local conentStr = string.format(i18NStr.RNAK_YAKUMAN_SKIP,i18NStr["sound_name_"..yimanTimesMap[self.yiManTimes]])
    self.yiManTimes = nil
    UIHelper.ShowView(UIViewDef.CommonConfirm, conentStr, function()
        UIHelper.HideView(UIViewDef.Matching)
        UIHelper.HideView(UIViewDef.ActivityOneRoundFight)
        UIHelper.HideView(UIViewDef.TournamentOffice)
        UIHelper.HideView(UIViewDef.TournamentGrandPrixDetail)
        UIHelper.HideView(UIViewDef.RoleFriendShipUp)
        UIHelper.HideView(UIViewDef.Friend)
        UIHelper.ShowView(UIViewDef.LeaderBoard, EnumDefine.LeaderBoardMainType.YiManWeek)
    end, nil, nil, i18NStr.COMMON_NAME_YES, i18NStr.COMMON_NAME_NO)--,nil,nil,i18NStr.act_refer_confirm)
    return true
end

function S2C.cmd_make_rank_yi_man(data)
    ---@type BroadCastModel
    local self = _instance
    self.yiManTimes = data.data.yiManTimes
end

function S2C.cmd_user_change_equip(proto_data)
    local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    if proto_data.data then
        for k,v in pairs(proto_data.data.list or {}) do
            bagpackModel:UpdateEquipItem({itemID = v.itemID})
            Event.Brocast(NetEvt.equipItem, v, {itemID = v.itemID})
        end
    end
end

function S2C.cmd_update_activityinfo()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
end

function S2C.cmd_transformer_init_action(proto_data)
    ---@type TransformerCardModel
    local transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)
    transformerCardModel:SetInitActionData(proto_data.data)
end

function S2C.cmd_transformer_base_settle(proto_data)
    ---@type TransformerCardModel
    local transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)
    transformerCardModel:SetBaseSettleData(proto_data.data)
end

function S2C.cmd_transformer_card_settle(proto_data)
    ---@type TransformerCardModel
    local transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)
    transformerCardModel:SetCardSettleData(proto_data.data)
    Event.Brocast(NetEvt.cmd_transformer_card_settle,proto_data.data)
end

function S2C.cmd_transformer_lucky_settle(proto_data)
    ---@type TransformerCardModel
    local transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)
    transformerCardModel:SetLuckySettleData(proto_data.data)
    Event.Brocast(NetEvt.cmd_transformer_lucky_settle,proto_data.data)
end

function S2C.cmd_transformer_global_settle(proto_data)
    ---@type TransformerCardModel
    local transformerCardModel = GameModules.ModelMgr:GetModel(EModelType.TransformerCardModel)
    transformerCardModel:SetGlobalSettleData(proto_data.data)
end

function S2C.cmd_transformer_update_energy(proto_data)
    Event.Brocast(NetEvt.cmd_transformer_update_energy,proto_data.data)
end

--牌谱分析结果出来了
function S2C.cmd_ai_paipu_analysis_result(proto_data,data)
    local ReplayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    ReplayModel:ChangeAILogFlag(proto_data.data)
    Event.Brocast(NetEvt.cmd_ai_paipu_analysis_result,proto_data.data)
end

function S2C.cmd_paipu_analysis_result(proto_data,data)
    
    local aiModel = GameModules.ModelMgr:GetModel(EModelType.AILogModel)
    Event.Brocast(NetEvt.cmd_paipu_analysis_result,proto_data.data)
end

function S2C.cmd_pop_up_notify(proto_data)
    local popUpNotifyType = proto_data.data.type
    if popUpNotifyType == EnumDefine.PopUpNotifyType.StudyHeartBuyRec then
        --求学之心充值两次后提示玩家买月卡更划算
        UIHelper.ShowView(UIViewDef.CommonPopupSmall, i18NStr.PROMPT_TITLE, i18NStr.ai_study_crystal_popup_text1, i18NStr.COMMON_NAME_QUXIAO, nil, i18NStr.COMMON_NAME_QUEREN, nil, nil, function()
            UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.VipPay)
        end)
    end
end

function S2C.cmd_cs_chat_msg(proto_data)
    if proto_data.data then
        local customerSystemModel  = GameModules.ModelMgr:GetModel(EModelType.CustomerSystemModel)    
        customerSystemModel:PushNewMsg(proto_data.data)
        Event.Brocast(NetEvt.cmd_cs_chat_msg,proto_data.data)
    end
end


--[[
    十六章当匹配被取消，用户会收到该广播
]]
function S2C.cmd_taiwan_game_matching_cancel(proto_data)
    local data = proto_data.data
    ---@type LobbyModel
    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    lobbyModel:CancleTaiwanMahjongMatch(data)
    Event.Brocast(NetEvt.taiwanGameCancel)
end

--[[
    指令战当匹配被取消，用户会收到该广播
]]
function S2C.cmd_command_game_matching_cancel()
    ---@type LobbyModel
    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    lobbyModel:ResetCommandGameMatch()
    Event.Brocast(NetEvt.commandGameCancel)
end

function S2C.cmd_room_end_tips(data)
    local normalGameModel = GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    normalGameModel:SetRoomEndTips(data.data.types[1])
    Event.Brocast(NetEvt.cmd_room_end_tips, data.data)
end

function S2C.cmd_self_remind_prepare(proto_data)
    local data = proto_data.data
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    matchModel:PopMatchStartNotice(data)
end

function S2C.cmd_self_del_inform(proto_data)
    local data = proto_data.data
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    matchModel:SetCacheMatchBeDel(data)
    Event.Brocast(NetEvt.cmd_self_del_inform,data)
end


function S2C.cmd_mj_practice_unlock(proto_data)
    local data = proto_data.data
    if data then
        local studyModel = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
        studyModel:PopUnLocked(data.moduleIDs)
        Event.Brocast(NetEvt.cmd_mj_practice_unlock,data)
    end
end

function S2C.cmd_seventeen_game_rank_Award(proto_data)
    Event.Brocast(NetEvt.cmd_seventeen_game_rank_Award, proto_data.data)
end

function S2C.cmd_user_badge_change(proto_data)
    ---@type RedTreeModel
    local redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
    redTreeModel:RefershNodeDatas(proto_data.data.data)
end

function S2C.cmd_mj_practice_battle_match_ok(proto_data)
    local studyModel = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    UIHelper.HideView(UIViewDef.TableEquipPreview)
    studyModel:MatchingSuccess(proto_data.data)
    Event.Brocast(NetEvt.cmd_mj_practice_battle_match_ok, proto_data.data)
end

function S2C.cmd_mj_practice_battle_change(proto_data)
    local studyModel = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    studyModel:PkStateChange(proto_data.data)
     Event.Brocast(NetEvt.cmd_mj_practice_battle_change, proto_data.data)
end

function S2C.cmd_mj_practice_battle_user_change(proto_data)
    local studyModel = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    studyModel:PkUserInfoChange(proto_data.data)
    Event.Brocast(NetEvt.cmd_mj_practice_battle_user_change, proto_data.data)
end

function S2C.cmd_mj_practice_battle_sync(proto_data)

    local studyModel = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    studyModel:PkDataSync(proto_data.data)
    Event.Brocast(NetEvt.cmd_mj_practice_battle_sync, proto_data.data)
end

function S2C.cmd_bleeding_game_matching_cancel(proto_data)
    
    Event.Brocast(NetEvt.cmd_bleeding_game_matching_cancel, proto_data.data)
end

function S2C.cmd_draw_get_first_up(proto_data)
    local ShopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    ShopModel:DrawGetFirstUp(proto_data.data)
end

function S2C.cmd_chat_room_msg(proto_data)
    local data = proto_data.data
    local starChatModel = GameModules.ModelMgr:GetModel(EModelType.StarChatModel)
    starChatModel:Notice(data)
end

function S2C.cmd_practice_room_change_skin(proto_data)

    Event.Brocast(NetEvt.cmd_practice_room_change_skin, proto_data.data)
end

function S2C.cmd_vip_sub_day( proto_data )
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    playerModel:homeUserData()
end

function S2C.cmd_skin_upgrade( proto_data )
    ---@type HallDiyDesignModel
    local hallDiyDesignModel = GameModules.ModelMgr:GetModel(EModelType.HallDiyDesignModel)
    hallDiyDesignModel:userHomePage(nil,nil,true)
end


function S2C.cmd_tw_stagematch_run(proto_data)
    local self = _instance
    local data = proto_data.data
    local pre_data = self:GetStageMatchInfo(data.classifyID)
    if pre_data ~= nil then
        --同一场比赛只会存在一场
        self.match_id_to_stageinfo[pre_data.matchID] = nil
    end
    self.match_id_to_stageinfo[data.matchID] = data
    Event.Brocast(NetEvt.cmd_stagematch_run, data,true)
end

function S2C.cmd_tw_stagematch_cancel(proto_data)

    local self = _instance
    local data = proto_data.data
    local stage_info = self.match_id_to_stageinfo[data.matchID]
    if stage_info ~= nil then
        data.classifyID = stage_info.classifyID
    end
    GameModules.ModelMgr:GetModel(EModelType.Lobby):OnCancelTwStage(data)
    Event.Brocast(NetEvt.cmd_stagematch_cancel, data,true)
end

function S2C.cmd_tw_stage_upgrade(proto_data)
    local curProceType = GameModules.ProceMgr:GetCurrProceType()
    --NormalRoom等待结算界面播放完成在播放
    proto_data.data.is_tw = true
    GameModules.ModelMgr:GetModel(EModelType.ReviewGuide):CheckTaiWanStageGuide(proto_data.data)
    if curProceType ~= EProceStateType.NormalRoom then
        --显示段位晋级界面
        UIHelper.ShowView(UIViewDef.StageUpgrade, proto_data.data)
    end
    --如果在麻雀最强战之中升段到初段，那么做记录
    ---@type ActivityModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    if activityModel:GetMahjongStrongestChangciData() then
        if proto_data.data.newLevel > proto_data.data.oldLevel and proto_data.data.newLevel == 11 then
            local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
            local playerId = playerModel:GetUserID()
            csharp.PlayerPrefs.SetInt(PrefsKey.achievelevel_mahjongstrongest_click..playerId,1)
        end
    end
    Event.Brocast(NetEvt.cmd_stage_upgrade, proto_data.data)
end

function S2C.cmd_hide_card_game_matching_change(proto_data)
    
    Event.Brocast(NetEvt.cmd_hide_card_game_matching_change, proto_data.data)
end

function S2C.cmd_hide_card_game_rank_Award(proto_data)
    
    Event.Brocast(NetEvt.cmd_hide_card_game_rank_Award, proto_data.data)    
end

function S2C.cmd_hide_card_game_matching_cancel(proto_data)

    Event.Brocast(NetEvt.cmd_hide_card_game_matching_cancel, proto_data.data)   
end

function S2C.cmd_dual_skin_end(proto_data)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:specialBag()
    UIHelper.HideView(UIViewDef.SpecialPack)
    UIHelper.ShowView(UIViewDef.Prompt, i18NStr.activity_45rd_selfpick_outfit_pop_get_all_outfit, nil, function()
    end, nil, nil, true, nil)
end

function S2C.cmd_dual_role_draw_end(proto_data)
    local ShopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    ShopModel:SetDualUpPoolResult(true)
end

function S2C.cmd_club_chat(proto_data)
    
    if proto_data.data then
        local clubModel = GameModules.ModelMgr:GetModel(EModelType.ClubModel)    
        clubModel:PushNewMsg(proto_data.data)
        Event.Brocast(NetEvt.cmd_club_chat,proto_data.data)
    end
end

function S2C.cmd_club_notify(proto_data)
    if proto_data.data then
        local clubModel = GameModules.ModelMgr:GetModel(EModelType.ClubModel)    
        if proto_data.data and (not UIHelper.IsViewShow(UIViewDef.ClubMain)) then
            clubModel:clubEntryInfo()
        end
        if proto_data.data.type == 4 then
            clubModel:CacheLevelUpInfo(proto_data.data)
        end
        Event.Brocast(NetEvt.cmd_club_notify,proto_data.data)
    end
end

--endregion--------------------------------------S2C----------------------------
MessageManager.RegistCMDBroadcast(S2C)
return M
