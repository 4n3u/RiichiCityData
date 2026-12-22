--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/6/18 17:19:34
    Comment: 結算支付點棒界面
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0.7,0.7, 0.7)
local aim_times = 0.6
--1->2
local waypoints = 
{
    [1] = 
    {
        [2] = 
        {
            { Vector3.New(0.01414016,-0.1089277,0),Vector3.New(0.3368453,0.06466167,0), Vector3.New(0.7896773,0.2028391,0)},
            { Vector3.New(0.1098888,-0.1116362,0), Vector3.New(0.4264706,0.07082739,0), Vector3.New(0.8440855,0.1656857,0), Vector3.New(1.333732,0.2028391,0)},
            { Vector3.New(0.1496858,-0.2649072,0),Vector3.New(0.5974489,-0.08924292,0),Vector3.New(0.9898173,0.05822578,0), Vector3.New(1.333732,0.2028391,0)},
            { Vector3.New(0.2244891,-0.3701681,0),Vector3.New(0.636108,-0.2506021,0),Vector3.New(1.024179,-0.07156728,0),Vector3.New(1.333732,0.2028391,0)},
            { Vector3.New(0.2825839,-0.3984013,0),Vector3.New(0.6240123,-0.3060044,0),Vector3.New(0.9532763,-0.1295662,0),Vector3.New(1.333732,0.2028391,0)},
        },
        [3] =
        {
            { Vector3.New(-0.4411554,-0.2046407,0), Vector3.New(-0.5364309,0.08176368,0), Vector3.New(-0.4590344,0.4339924,0), Vector3.New(-0.2302783,0.6137096,0)},
            { Vector3.New(-0.3763065,-0.2073005,0), Vector3.New(-0.4097695,0.09054489,0), Vector3.New(-0.3690985,0.3934437,0), Vector3.New(-0.2302783,0.6137096,0)},
            { Vector3.New(-0.2242111,-0.1896367,0), Vector3.New(-0.2330067,0.1168497,0), Vector3.New(-0.2292377,0.3756856,0), Vector3.New(-0.2302783,0.6137096,0)},
            { Vector3.New(-0.02460218,-0.2004904,0), Vector3.New(0.03500281,0.1383381,0), Vector3.New(-0.07344298,0.4655447,0), Vector3.New(-0.2302783,0.6137096,0)},
            { Vector3.New(0.01837521,-0.2069878,0), Vector3.New(0.0898284,0.09047687,0), Vector3.New(0.008306265,0.4087137,0), Vector3.New(-0.2302783,0.6137096,0)}
        },
        [4] = 
        {
            { Vector3.New(-0.8005458,-0.4948092,0), Vector3.New(-1.203311,-0.2677004,0), Vector3.New(-1.359682,0.1357064,0) },
            { Vector3.New(-0.8282993,-0.4183429,0), Vector3.New(-1.195293,-0.1823707,0), Vector3.New(-1.359682,0.1357064,0)},
            { Vector3.New(-0.6572556,-0.2498593,0), Vector3.New(-0.9878758,-0.08977605,0), Vector3.New(-1.359682,0.1357064,0) },
            { Vector3.New(-0.6257269,-0.07287748,0), Vector3.New(-0.9895789,0.10785,0), Vector3.New(-1.359682,0.1357064,0) },
            { Vector3.New(-0.5792378,-0.0181122,0), Vector3.New(-0.9090065,0.1149807,0), Vector3.New(-1.359682,0.1357064,0) },
        }
    },
    [2] =
    {
        [1] = 
        {
            { Vector3.New(0.9724895,0.2460371,0), Vector3.New(0.5087408,0.1472231,0), Vector3.New(0.1464619,-0.03784889,0), Vector3.New(-0.2277496,-0.3976796,0)},
            { Vector3.New(0.9254683,0.2176445,0), Vector3.New(0.5105196,0.109385,0), Vector3.New(0.1228714,-0.09873326,0), Vector3.New(-0.2277496,-0.3976796,0)},
            { Vector3.New(0.9853979,0.08597234,0), Vector3.New(0.5588955,-0.08102809,0), Vector3.New(0.1390637,-0.2523286,0), Vector3.New(-0.2277496,-0.3976796,0)},
            { Vector3.New(1.030031,-0.08876018,0), Vector3.New(0.6110277,-0.2773146,0), Vector3.New(0.1608699,-0.391373,0), Vector3.New(-0.2277496,-0.3976796,0) },
            { Vector3.New(1.10749,-0.138456,0), Vector3.New(0.7964513,-0.3169274,0), Vector3.New(0.3363589,-0.4374624,0), Vector3.New(-0.2277496,-0.3976796,0)},
        },
        [3] = 
        {
            { Vector3.New(0.8485193,0.602088,0), Vector3.New(0.2634921,0.7295452,0), Vector3.New(-0.2234349,0.6453547,0) },
            { Vector3.New(0.8757201,0.5994951,0), Vector3.New(0.3516219,0.6855333,0), Vector3.New(-0.2234349,0.6453547,0) },
            { Vector3.New(0.8297734,0.3574977,0), Vector3.New(0.2559803,0.5116809,0), Vector3.New(-0.2234349,0.6453547,0) },
            { Vector3.New(0.8484091,0.2020404,0), Vector3.New(0.2607397,0.3481067,0), Vector3.New(-0.2234349,0.6453547,0) },
            { Vector3.New(0.8342446,0.1442146,0), Vector3.New(0.2626163,0.2707577,0), Vector3.New(-0.2234349,0.6453547,0) },
        },
        [4] = 
        {
            { Vector3.New(0.7506534,0.3256754,0), Vector3.New(0.3186783,0.3755547,0), Vector3.New(-0.258891,0.370782,0), Vector3.New(-0.8959106,0.2719312,0), Vector3.New(-1.362874,0.1299684,0) },
            { Vector3.New(0.7497484,0.282456,0), Vector3.New(0.2642819,0.3259079,0), Vector3.New(-0.2821385,0.3076142,0), Vector3.New(-0.849387,0.2391326,0), Vector3.New(-1.362874,0.1299684,0) },
            { Vector3.New(0.3753144,0.1502421,0), Vector3.New(-0.5189033,0.1465423,0), Vector3.New(-1.362874,0.1299684,0)},
            { Vector3.New(0.849054,0.05480225,0), Vector3.New(0.2162203,-0.03124002,0), Vector3.New(-0.7957029,0.005403019,0), Vector3.New(-1.362874,0.1299684,0) },
            { Vector3.New(0.7752843,-0.01176411,0), Vector3.New(0.286781,-0.07547657,0), Vector3.New(-0.3405634,-0.08083452,0), Vector3.New(-0.8807657,-0.03113241,0), Vector3.New(-1.362874,0.1299684,0) },
        }
    },
    [3] = 
    {
        [1] = 
        {
            { Vector3.New(0.005194306,0.4874064,0), Vector3.New(0.0857859,0.1285611,0), Vector3.New(0.0004445612,-0.1967039,0), Vector3.New(-0.2247157,-0.4013949,0)},
            { Vector3.New(-0.04251344,0.4195574,0), Vector3.New(0.03287609,0.1085183,0), Vector3.New(-0.0185046,-0.2018317,0), Vector3.New(-0.2247157,-0.4013949,0)},
            { Vector3.New(-0.2332723,0.3666667,0), Vector3.New(-0.2350809,0.09849975,0), Vector3.New(-0.2340108,-0.1715726,0), Vector3.New(-0.2247157,-0.4013949,0)},
            { Vector3.New(-0.3579731,0.4651942,0), Vector3.New(-0.4197578,0.127675,0), Vector3.New(-0.3448145,-0.1853332,0), Vector3.New(-0.2247157,-0.4013949,0) },
            { Vector3.New(-0.4548659,0.4034616,0), Vector3.New(-0.5137277,0.09913661,0), Vector3.New(-0.4139063,-0.1964921,0), Vector3.New(-0.2247157,-0.4013949,0)},
        },
        [2] =
        {
            { Vector3.New(0.2295266,0.6612415,0), Vector3.New(0.7346498,0.5447024,0), Vector3.New(1.345204,0.1980847,0) },
            { Vector3.New(0.2523227,0.6248926,0), Vector3.New(0.7464773,0.5006061,0), Vector3.New(1.345204,0.1980847,0) },
            { Vector3.New(0.2046275,0.5105873,0), Vector3.New(0.6363029,0.3994586,0), Vector3.New(1.345204,0.1980847,0) },
            { Vector3.New(0.09044483,0.3668501,0), Vector3.New(0.5230838,0.2522838,0), Vector3.New(1.345204,0.1980847,0) },
            { Vector3.New(0.06323162,0.3773178,0), Vector3.New(0.41985,0.2501927,0), Vector3.New(1.345204,0.1980847,0) },
        },
        [4] = 
        {
            { Vector3.New(-0.67176,0.5982483,0), Vector3.New(-0.9705497,0.5127559,0), Vector3.New(-1.230798,0.3357517,0), Vector3.New(-1.362406,0.1202396,0)},
            { Vector3.New(-0.6427545,0.5482847,0), Vector3.New(-0.882625,0.4582656,0), Vector3.New(-1.136652,0.3321086,0), Vector3.New(-1.362406,0.1202396,0)},
            { Vector3.New(-0.5631936,0.4698375,0), Vector3.New(-0.8152271,0.3556007,0), Vector3.New(-1.103945,0.2249517,0), Vector3.New(-1.362406,0.1202396,0)},
            { Vector3.New(-0.403967,0.3786796,0), Vector3.New(-0.6229737,0.221166,0), Vector3.New(-0.8939395,0.1312381,0), Vector3.New(-1.362406,0.1202396,0) },
            { Vector3.New(-0.3921753,0.3680841,0), Vector3.New(-0.6674698,0.1802367,0), Vector3.New(-0.9895723,0.1091503,0), Vector3.New(-1.362406,0.1202396,0)},
        }
    },
    [4] =
    {
        [1] =
        {
            { Vector3.New(-1.086554,-0.2182036,0), Vector3.New(-0.7428749,-0.3686722,0), Vector3.New(-0.225339,-0.3890952,0) },
            { Vector3.New(-1.212179,-0.0776201,0), Vector3.New(-1.012149,-0.236846,0), Vector3.New(-0.7418869,-0.3189535,0), Vector3.New(-0.225339,-0.3890952,0) },
            { Vector3.New(-0.99342,-0.06280102,0), Vector3.New(-0.6537488,-0.2102734,0), Vector3.New(-0.225339,-0.3890952,0) },
            { Vector3.New(-0.9215364,0.08291049,0), Vector3.New(-0.5792022,-0.08498682,0), Vector3.New(-0.225339,-0.3890952,0) },
            { Vector3.New(-0.864319,0.1031418,0), Vector3.New(-0.5630518,-0.05263482,0), Vector3.New(-0.225339,-0.3890952,0) },
        },
        [2] = 
        {
            { Vector3.New(-1.346026,0.08489241,0), Vector3.New(-0.724417,-0.05333485,0), Vector3.New(0.04979327,-0.08471879,0), Vector3.New(0.9153098,0.01306961,0), Vector3.New(1.341689,0.199533,0) },
            { Vector3.New(-0.8319407,-0.002676643,0), Vector3.New(-0.1024952,-0.03859715,0), Vector3.New(0.5538651,-0.006340474,0), Vector3.New(0.5538651,-0.006340474,0), Vector3.New(0.9102315,0.0531877,0) },
            { Vector3.New(-0.9999022,0.1283434,0), Vector3.New(-0.5122377,0.1355927,0), Vector3.New(0.1611848,0.1442034,0), Vector3.New(0.73352,0.1652225,0), Vector3.New(1.341689,0.199533,0) },
            { Vector3.New(-0.7684208,0.276146,0), Vector3.New(-0.04901552,0.352577,0), Vector3.New(0.5734106,0.3424466,0), Vector3.New(1.341689,0.199533,0) },
            { Vector3.New(-0.8263354,0.3175545,0), Vector3.New(-0.2737634,0.4015042,0), Vector3.New(0.2839108,0.4150323,0), Vector3.New(0.7944673,0.3323524,0), Vector3.New(1.341689,0.199533,0) },
        },
        [3] =
        {
            { Vector3.New(-1.156404,0.39176,0), Vector3.New(-0.9217837,0.5623068,0), Vector3.New(-0.5632718,0.6436961,0), Vector3.New(-0.2224118,0.6253744,0)},
            { Vector3.New(-1.124599,0.3681078,0), Vector3.New(-0.8785228,0.4981465,0), Vector3.New(-0.56569,0.5660571,0), Vector3.New(-0.2224118,0.6253744,0)},
            { Vector3.New(-1.036935,0.3008733,0), Vector3.New(-0.6525802,0.4447079,0), Vector3.New(-0.2224118,0.6253744,0)},
            { Vector3.New(-0.9480987,0.152636,0), Vector3.New(-0.6663516,0.2301299,0), Vector3.New(-0.3953896,0.3950802,0), Vector3.New(-0.2224118,0.6253744,0) },
            { Vector3.New(-1.047555,0.1100877,0), Vector3.New(-0.700263,0.1814296,0), Vector3.New(-0.4218404,0.3591318,0), Vector3.New(-0.2224118,0.6253744,0)},
        }
    }
}

local idx_to_role_pos = {
    [1] = EnumDefine.ShowRolePanel.ResultScoreBottom,
    [2] = EnumDefine.ShowRolePanel.ResultScoreRight,
    [3] = EnumDefine.ShowRolePanel.ResultScoreTop,
    [4] = EnumDefine.ShowRolePanel.ResultScoreLeft,
}
local seat_to_waypoints = {}
function M:GetSeatWaypoints(src_seat, dst_seat)
    if src_seat == dst_seat then
        logError("src_seat:%s, dst_seat:%s", src_seat, dst_seat)
        return
    end
    local src_waypoints = seat_to_waypoints[src_seat]
    if src_waypoints == nil then
        src_waypoints = {}
        seat_to_waypoints[src_seat] = src_waypoints
    end
    local dst_waypoints = src_waypoints[dst_seat]
    if dst_waypoints ~= nil then
        return dst_waypoints
    end

    local src_binder = self.seat_to_binders[src_seat]
    local dst_binder = self.seat_to_binders[dst_seat]

    local src_trans = src_binder.headGo.transform
    local dst_trans = dst_binder.headGo.transform

    local points = waypoints[src_seat][dst_seat]
    if points == nil then
        logError("points is nil, src_seat:%s,dst_seat:%s", src_seat, dst_seat)
    end
    for k, v in ipairs(points) do
        local first_point = v[1]
        first_point.x = src_trans.position.x
        first_point.y = src_trans.position.y

        local lst_point = v[#v]
        lst_point.x = dst_trans.position.x 
        lst_point.y = dst_trans.position.y
    end
    src_waypoints[dst_seat] = points
    return points
end

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.replayModel          = GameModules.ModelMgr:GetModel(EModelType.Replay)
    ---@type UIPlayEffectComponent
    self.uiPlayEffectCmpt = self:GetComponent(EUIComponentType.PlayEffect)
    self.game_end_data = nil
    self.room_data = nil
    self.timerTable = TimerTable.new()
    self.rank_list = {}
    self.run_cors = {}
    self.run_list = {};
    self.rankSoundPlay = false
    self.isPlayingRank = false
    self.table_set_list = {} 
    self.auto_close_event = true
    self.count_down_timer = nil
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    --Ai牌谱分析
    self.ai_replay_check = false
    if self.replayModel:GetAnalyzeUserId() ~= nil then
        uiElemsBinder.uIGaussianBlurLayer:SetActive(false)
    end
end

function M:NeedDisableAnim()
    if self.is_replay and not self.is_watching and not self.is_guide then
        local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
        local replaySet = replayModel:GetCurSetting()
        local is_show_anim = replaySet[EMjSettingType.ShowAnim]
        return not is_show_anim;
    end
    return false
end

function M:OnShow(game_end_data, room_data)
    SoundManager.Play("game_result_score_ui", SoundType.UI)
    UpdateBeat:Add(self.OnUpdate, self)
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local gameTable = game:GetGameTable()
    self.game_end_data = game_end_data
    self.is_replay = game.game_type == EGameType.Replay
    self.is_guide = game.game_type == EGameType.PlayGuide
    self.is_watching = GameModules.ModelMgr:GetModel(EModelType.Replay):GetIsWatching()
    local uiElemsBinder = self.uiElemsBinder
    self.room_data = room_data
    --牌谱优化，牌谱模式下不进行倒计时操作
    if (self.is_replay and not self.is_watching ) or self.is_guide then
        uiElemsBinder.okBtn.gameObject:SetActive(true)
        uiElemsBinder.photoBtn:SetActive(true)
        uiElemsBinder.countDownTxt.text = string.format("<color=#184061>%s</color>", i18NStr.COMMON_NAME_OK)
    else           
        uiElemsBinder.okBtn.gameObject:SetActive(false)
        uiElemsBinder.photoBtn:SetActive(false)
        self.timerTable:Append(function()
            uiElemsBinder.okBtn.gameObject:SetActive(true)
            uiElemsBinder.photoBtn:SetActive(true)
            self.count_down = 4 -- 6 (玩牌优化6s->3s)
            self.count_down_timer = self.timerTable:Append(self.OnCountDownTimer, 1, self.count_down, self)
            self:OnCountDownTimer() 
        end,3.3,1)
    end
    
    self.game_mode = room_data.options.game_mode
    self.game_play = room_data.options.game_play

    self.seat_to_binders = {}
    local win_seats = {}
    local lose_seats = {}
    for _, playerGo in ipairs(uiElemsBinder.players) do
        playerGo:SetActive(false)
    end
    
    local gameCmp = GameModules.ProceMgr:GetCurrProce():GetGame()
    local game_start_data = gameCmp:GetGameStartData()
    self.game_start_data = game_start_data

    --计算排名只区分背景
    self.rank_list = {}
    local temp_list = {}
  
    for _, profit_info in ipairs(game_end_data.user_profit) do
        local player = GameHelper.GetPlayerData(room_data.players, profit_info.user_id)
        local handScore = self:GetHandPoint(profit_info.user_id)
        local is_lizhi = self:GetIsLiZhi(player.position_at)
        local last_score = 0
        if self.game_play == EnumDefine.GamePlayType.LeisureTaiWan then
            last_score = handScore + profit_info.point_profit
        else
            if is_lizhi and self.is_replay  then
                handScore  = handScore -  GameParam.LiZhiScore
            end
            
            last_score = handScore + profit_info.point_profit
            if not self.is_replay and profit_info.user_point ~= nil then--非牌谱
                last_score = profit_info.user_point
                self.timerTable:Append(function()
                    gameTable:UpdateScore(player.position_at + 1, last_score)
                end,0.1,1);
            end
        end
        
        local item = { user_id = profit_info.user_id,score = last_score, pos = player.position_at}
        table.insert(self.rank_list,item)
        table.insert(temp_list,{user_id = profit_info.user_id,pos = player.position_at})
    end

    local dealer_pos =  GameParam.FirstBanker 

    table.sort(temp_list,function(a,b)
        return a.pos < b.pos
    end)

    --编号
    self.table_set_list = {}
    for i = dealer_pos,#temp_list do
        local item = temp_list[i]
        table.insert(self.table_set_list,item)
    end
    
    for i = 1,dealer_pos - 1,1 do
        local item = temp_list[i]
        table.insert(self.table_set_list,item)
    end
    --排序
    table.sort(self.rank_list,function(a,b)
        if a.score > b.score then
            return true
        elseif a.score < b.score then
            return false
        else
            if a.pos + 1 ==  GameParam.FirstBanker and  b.pos + 1 ~= GameParam.FirstBanker then
                return true
            end

            if b.pos + 1 == GameParam.FirstBanker and a.pos + 1 ~=  GameParam.FirstBanker then
                return false
            end

            local near_a = self:GetNearPos(a.user_id)
            local near_b = self:GetNearPos(b.user_id)

            return near_a < near_b
        end
    end)
    local normalGameModel=GameModules.ModelMgr:GetModel(EModelType.NormalGame)
    if normalGameModel and not self.is_replay and not self.is_guide and not self.is_watching then
        normalGameModel:SetMyRankInRound(self.rank_list);
    end
    for _, profit_info in ipairs(game_end_data.user_profit) do
        local player = GameHelper.GetPlayerData(room_data.players, profit_info.user_id)
        local seat = GameHelper.ChairIDToPosIdx(game_end_data.look_chair_id, player.position_at + 1, room_data.options.player_count)
        local playerGo = uiElemsBinder.players[seat]
        playerGo:SetActive(true)

        local elemsBinder = self:InitPlayer(playerGo, profit_info, seat, player)
        self.seat_to_binders[seat] = elemsBinder
        if profit_info.point_profit > 0 then
            table.insert(win_seats, seat)
        elseif profit_info.point_profit < 0 then
            table.insert(lose_seats, seat)
        end
    end
    local win_count = #win_seats
    if win_count > 0 then
        if win_count == 1 then
            local win_seat = win_seats[1]
            for _, lose_seat in ipairs(lose_seats) do
                log("%s->%s", lose_seat, win_seat)
               self:PlayScoreEffect(lose_seat, win_seat)
            end
            self:RollNumbers()
        else
            table.sort(win_seats)
            table.sort(lose_seats)
            local lose_idx = 1
            for _, win_seat in ipairs(win_seats) do
                local lose_seat = lose_seats[lose_idx]
                log("%s->%s", lose_seat, win_seat)
                self:PlayScoreEffect(lose_seat, win_seat)
                lose_idx = lose_idx + 1
                if lose_idx > #lose_seats then
                    lose_idx = 1
                end
            end
            self:RollNumbers()
        end
    end
    --截图按钮
    if not DeviceManager.IsSupperSavePhone() then
        uiElemsBinder.photoBtn:SetActive(false)
    end

    local options = room_data.options
    local stageName
    if options.stage_type == 0 then
        stageName = ""
    else
        stageName = i18NStr["MATCHING_VIEW_STATE_TYPE_" .. options.stage_type]
    end
    

    local roundName = i18NStr["MATCHING_VIEW_ROUND_" .. options.round]
    local roundIdx = GameHelper.GetRoundIdx(game_start_data.quan_feng, game_start_data.chang_ci)
    local benChangNum = game_start_data.ben_chang_num
    local game_name = string.format("%s%s", stageName, roundName)
    uiElemsBinder.gameName.text  = ""--game_name

    --台湾麻将
    if self.game_mode == EnumDefine.GameModeType.TaiWan then
        local feng_name = i18NStr["TAI_MAHJONG_GAME_START_"..game_start_data.chang_ci]
        local zhuang_name =  string.format(i18NStr.TAI_MAHJONG_GAME_DEALER,game_start_data.ben_chang_num)
        uiElemsBinder.roundName.text = feng_name
        uiElemsBinder.changeName.text = zhuang_name
  
    else
        if options.player_count == 2 then
            uiElemsBinder.roundName.text = ""
            uiElemsBinder.changeName.text = ""
        else
            uiElemsBinder.roundName.text = i18NStr["REPLAY_VIEW_GAME_IDX_"..roundIdx]
            local isEnglish = LocalizationUtil.GetLanguage() == LanguageType.English
            uiElemsBinder.changeName.text = benChangNum .. (isEnglish and " " or "") .. i18NStr.GAME_COMMON_BENCHANG
        end
    end

    Event.Brocast(InternalEvt.on_guide_notice_event,EnumDefine.NoticeGuideEvent.ScoreOpen)
end


function M:GetNearPos(user_id)

    for k,v in pairs(self.table_set_list or {}) do
        if v.user_id == user_id then
            return k
        end
    end
    return  0
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.okBtn, self.OnClickOkBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.photoBtn, self.OnClickPhoto)
    Event.AddSelfListener(self, InternalEvt.show_room_end, self.OnShowRoomEnd)
    Event.AddSelfListener(self, NetEvt.s2c_cmd_game_start, self.OnCMDGameStart)
    Event.AddSelfListener(self, InternalEvt.on_enter_room, self.OnEnterRoom)

    Event.AddSelfListener(self,InternalEvt.on_guide_click_event,self.OnGuideClickEvent)
    Event.AddSelfListener(self,InternalEvt.replay_change_round_idx,self.OnReplayChangeRoundIdx)
    Event.AddSelfListener(self, InternalEvt.replay_analyze_overwrite, self.OnReplayAnalyzeOverWrite)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.rankSoundPlay = false
    self.isPlayingRank = false
    self:StopCountDownTimer()
    self.run_cors = nil
    if self.auto_close_event then
        Event.Brocast(InternalEvt.on_game_result_score_close)
    end
    UpdateBeat:Remove(self.OnUpdate, self)
end

--界面销毁
function M:OnDestroy()

    for k,v in pairs(self.run_cors or {}) do
        if v then
            coroutine.stop(v)
        end
    end

    self.run_cors = nil
end


function M:GetPlayerRank(user_id)
    for k,v in pairs(self.rank_list or {}) do
        if v.user_id == user_id then
            return k
        end
    end
    return 4
end

function M:GetIsLiZhi(position_at)
    local cur_chair_id = position_at + 1
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    local gameTable = game:GetGameTable()
    if gameTable then
        local player = gameTable:GetPlayer(cur_chair_id)
        if player then
            return player:GetIsRealLiZhi() 
        end
    end
    return false
end

function M:InitPlayer(playerGo, profit_info, seat, player_data)

    local elemsBinder = CommonHelper.GetUIElemBinder(playerGo)
    elemsBinder.baoImg:SetActive(profit_info.is_bao_pai)
    elemsBinder.bg.gameObject:SetActive(true)
    elemsBinder.display_anim:SetActive(true)
    elemsBinder.rank1ST_Node:SetActive(false)
    elemsBinder.specialBg_Node:SetActive(false)
    elemsBinder.rank.gameObject:SetActive(false)
    if profit_info.is_bao_pai then
        self.timerTable:Append(function()
            SoundManager.Play(EnumDefine.SoundName.GameResultScoreBao, SoundType.UI)
        end, 0.5, 1)
    end

    local robot_level = player_data.robot_level

    if profit_info.point_profit >= 0 then

        if  profit_info.point_profit == 0 then
            elemsBinder.scoreWinTxt.text = "<color=#a6c7de>--</color>"
        else
            elemsBinder.scoreWinTxt.text = string.format("<color=#ffe92e>+ %s</color>",profit_info.point_profit)
        end
        local playerName
        local mortal_module=nil
        if player_data.mortal_module ~= nil then
            mortal_module=player_data.mortal_module
        else
            mortal_module=player_data.mortalModule
        end

        if self.is_replay and not self.is_watching then
            local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
            if replayModel:IsHideName() or not replayModel:GetCurRoomData().isWithUser then
                if self.my_user_id == player_data.user.user_id then
                    playerName = i18NStr.GUIDE_STYLE_TITLE_2
                else
                    playerName = string.format("%s%s", i18NStr.REPLAY_VIEW_HIDE_NAME, player_data.position_at + 1)
                end
            else
                playerName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Game,player_data.user,player_data.identity,mortal_module,robot_level)
            end
        else
            playerName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Game,player_data.user,player_data.identity,mortal_module,robot_level)
        end
        elemsBinder.nameTxt.text = playerName
        local userTag = UIHelper.GetSpecialUserTag(player_data.user.user_id,player_data.user.user_tag,self.is_replay,self.is_watching,self.my_user_id)
        UIHelper.SetCommNameTagShow(elemsBinder.commNameShow,self.uiResLoaderCmptCache,playerName,userTag)
        --头像框
        if elemsBinder.frame ~= nil then
           
            local frame_id = player_data.user.profile_frame_id 
            CommonHelper.SetAvatarFrame(frame_id,elemsBinder.frame.transform,nil,cache_vec3)
        end

        if elemsBinder.geMu ~= nil then
            local options = self.room_data.options
            if options and options.is_ge_mu then
                local dealer_pos = self.game_start_data.dealer_pos
                local start_index = CommonHelper.GetOpenMount(self.game_start_data.dices[1],self.game_start_data.dices[2],options.player_count)
                local start_chair_id = dealer_pos + start_index
                if start_chair_id > options.player_count then
                    start_chair_id =  start_chair_id - options.player_count
                end
                if start_chair_id == player_data.position_at + 1 then
                    elemsBinder.geMu:SetActive(true)
                else
                    elemsBinder.geMu:SetActive(false)
                end
            else
                elemsBinder.geMu:SetActive(false)
            end           
        end

    else

        local pointAbs = math.abs(profit_info.point_profit)
        elemsBinder.scoreWinTxt.text = string.format("<color=#f27393>- %s</color>",pointAbs)

        local playerName
        local mortal_module=nil
        if player_data.mortal_module ~= nil then
            mortal_module=player_data.mortal_module
        else
            mortal_module=player_data.mortalModule
        end
        if self.is_replay and not self.is_watching then
            local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
            if replayModel:IsHideName() or not replayModel:GetCurRoomData().isWithUser then
                if self.my_user_id == player_data.user.user_id then
                    playerName = i18NStr.GUIDE_STYLE_TITLE_2
                else
                    playerName = string.format("%s%s", i18NStr.REPLAY_VIEW_HIDE_NAME, player_data.position_at + 1)
                end
            else
                playerName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Game,player_data.user,player_data.identity,mortal_module,robot_level)
            end
        else
            playerName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Game,player_data.user,player_data.identity,mortal_module,robot_level)
        end
        elemsBinder.nameTxt.text = playerName
        local userTag = UIHelper.GetSpecialUserTag(player_data.user.user_id,player_data.user.user_tag,self.is_replay,self.is_watching,self.my_user_id)
        UIHelper.SetCommNameTagShow(elemsBinder.commNameShow,self.uiResLoaderCmptCache,playerName,userTag)
         --头像框
        if elemsBinder.frame ~= nil then
            local frame_id = player_data.user.profile_frame_id 
            CommonHelper.SetAvatarFrame(frame_id,elemsBinder.frame.transform,nil,cache_vec3)
        end

        if elemsBinder.geMu ~= nil then
            local options = self.room_data.options
            if options and options.is_ge_mu then
                local dealer_pos = self.game_start_data.dealer_pos  
                local start_index = CommonHelper.GetOpenMount(self.game_start_data.dices[1],self.game_start_data.dices[2],options.player_count)
                local start_chair_id = dealer_pos + start_index
                if start_chair_id > options.player_count then
                    start_chair_id =  start_chair_id - options.player_count
                end
                if start_chair_id == player_data.position_at + 1 then
                    elemsBinder.geMu:SetActive(true)
                else
                    elemsBinder.geMu:SetActive(false)
                end
            else
                elemsBinder.geMu:SetActive(false)
            end    
        end
    end
    local rank = self:GetPlayerRank(player_data.user.user_id)
    elemsBinder.rank.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("RoomResultScoreNew", "pay_icon_"..rank)
    local sprite_name = profit_info.point_profit > 0 and "pay_frame_win" or "pay_frame_lose"
    local is_lizhi = self:GetIsLiZhi(player_data.position_at)
    local endScore = self:GetHandPoint(player_data.user.user_id)
    if is_lizhi and self.is_replay then
        endScore = endScore - GameParam.LiZhiScore
    end
    if not self.is_replay and profit_info.user_point ~= nil then
        endScore = profit_info.user_point - profit_info.point_profit
    end


    --友人房玩法，没有破产
    if self.game_play == EnumDefine.GamePlayType.LeisureTaiWan then
        local cur_hand_point = self:GetHandPoint(player_data.user.user_id)
        elemsBinder.totalScore.text = cur_hand_point
        --小局破产
        if profit_info.user_point then
            if profit_info.user_point <= 0 then
                elemsBinder.poChan.gameObject:SetActive(true)
                elemsBinder.poChan.sprite = LocalizationUtil.GetLanSprite("pochan","RoomResultFinalNew",self.uiResLoaderCmptCache)
            else
                elemsBinder.poChan.gameObject:SetActive(false)
            end
        end
    else
        elemsBinder.totalScore.text = endScore
    end

    if math.abs(endScore) >= 100000 then
        elemsBinder.totalScore.transform.localScale = Vector3(0.43,0.43,0.43)
    else
        elemsBinder.totalScore.transform.localScale = Vector3(0.5,0.5,0.5)
    end
    UIHelper.LoadRoleImg(player_data.user.role_id, player_data.user.skin_id,player_data.user.model, self.uiResLoaderCmptCache, elemsBinder.roleImg, idx_to_role_pos[seat])
    CommonHelper.LoadTitle(elemsBinder.titleImg, player_data.user.title_id, self.uiResLoaderCmptCache)
    return elemsBinder
end

function M:GetHandPoint(user_id)

    for k,v in pairs(self.game_start_data.user_info_list or {}) do
        if user_id == v.user_id then
            if self.game_play == EnumDefine.GamePlayType.LeisureTaiWan then
               local init_point = self:GetInitPoint(user_id)
               return v.hand_points - init_point
            else
                return v.hand_points
            end
        end
    end
    return 0
end


function M:GetInitPoint(user_id)
    for k,v in pairs(self.room_data.players or{}) do
        if v.user.user_id == user_id then
            return v.init_points 
        end
    end
    return 0 
end

function M:OnCountDownTimer()
    self.count_down = self.count_down - 1
    if self.count_down <= 0 then
        if not (self.is_replay and not self.is_watching) then
            self:OnClickOkBtn()
        end
    else
        self.uiElemsBinder.countDownTxt.text = string.format("<color=#184061>%s</color> (%ss)", i18NStr.COMMON_NAME_OK, self.count_down)
    end
end

function M:StopCountDownTimer()

    if self.count_down_timer then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end
end

function M:OnClickOkBtn()
    local game = GameModules.ProceMgr:GetCurrProce():GetGame()
    if game ~= nil and game:GetRoomEndData() == nil and not self.is_replay and not game:IsCMDGameStart() and not self.is_guide then
        self.uiElemsBinder.tipsText.gameObject:SetActive(true)
        self.uiElemsBinder.okBtn:SetActive(false)
        self.uiElemsBinder.photoBtn:SetActive(false)
        GameModules.ModelMgr:GetModel(EModelType.NormalGame):ReqUserPrepare()
    else
        --观战中
        if self.is_watching then
            local is_real_time = game.is_real_time
            if is_real_time then
                 self:StopCountDownTimer()
                --实时播放，需要显示等待玩家确认...
                self.uiElemsBinder.tipsText.gameObject:SetActive(true)
                self.uiElemsBinder.okBtn:SetActive(false)
                self.uiElemsBinder.photoBtn:SetActive(false)
                self.auto_close_event = false
                Event.Brocast(InternalEvt.on_game_result_score_close)
            else
                self:Close()
            end
        else
            --这里不能关掉这个panel,不然会空桌再change scene
            if self.is_guide then
                local guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
                local is_review_guide,is_continuous_review = guideModel:GetIsReview()
                local root_select = guideModel:GetGuideSelect()
                local sub_select = guideModel:GetGuideSubSelect()
                local stage = guideModel:GetGuideStage()
                if is_review_guide then
                    if not is_continuous_review then
                        if stage == 11 or stage == 12 or stage == 13 then
                            --提前关闭
                            Event.Brocast(InternalEvt.on_game_final_click_exit, nil)
                            return
                        end
                    else
                        if stage == 13 then
                            Event.Brocast(InternalEvt.on_game_final_click_exit, nil)
                            return
                        end
                    end
                else
                    if root_select == 2 and sub_select == 2 then
                        --do something...
                    else
                        if stage == 12 then
                            Event.Brocast(InternalEvt.on_game_final_click_exit, nil)
                            return
                        end
                    end
                end
                self:Close()
            else
                self:Close()
            end
            self:Close()
        end
    end
end

function M:OnClickPhoto()
    --截图
    CommonHelper.CaptureScreenshot()
end

function M:OnGuideClickEvent(event_type)
    if event_type == EnumDefine.GuideEvent.CloseScore then
        self:OnClickOkBtn()
    end
end

function M:PlayScoreEffect(src_seat, dst_seat)
    local src_binder = self.seat_to_binders[src_seat]
    local dst_binder = self.seat_to_binders[dst_seat]
    local src_go = self.uiElemsBinder.players[src_seat]
    local dst_go = self.uiElemsBinder.players[dst_seat]
    local diff = 0;
    if self:NeedDisableAnim() then
        diff = 999;
    end
    if self:NeedDisableAnim() ~= true then
        self.timerTable:Append(function()
            SoundManager.StopAudioByName("game_result_score");
            SoundManager.Play("game_result_score", SoundType.GameAct)
            self.uiPlayEffectCmpt:PlayEffectWithParent(EResType.Effect, "e2d_result_score_start", src_binder.headGo.transform, 2)
            local waypoints = self:GetSeatWaypoints(src_seat, dst_seat)
            for _, points in ipairs(waypoints) do
                local fly_effect_id = self.uiPlayEffectCmpt:PlayEffectWithParent(EResType.Effect, "e2d_result_score_fly", self.ViewGo.transform, 2)
                local fly_effect_trans = self.uiPlayEffectCmpt:GetEffectTrans(fly_effect_id)
                fly_effect_trans.position = points[1]
                fly_effect_trans.gameObject:SetActive(false)
                self.timerTable:Append(function()
                    fly_effect_trans.gameObject:SetActive(true)
                end,0.01,1);
                fly_effect_trans:DOPath(points, 1, csharp.PathType.CatmullRom)
            end
        end,0.9,1)

    end
    self.timerTable:Append(function()
        self.uiPlayEffectCmpt:PlayEffectWithParent(EResType.Effect, "e2d_result_score_end", dst_binder.headGo.transform, 1)
        dst_binder.head_animator:Play("Hit")
        dst_binder.Win_VFX:SetActive(true)
    end, 1.8-diff, 1)
    src_binder.head_animator:Play("Go")
end

function M:RollNumbers()
    local LoopTime = 1.7;
    local gapTime = 0.2
    if self:NeedDisableAnim() then
        LoopTime = 0
        gapTime = 0
    end
      --播放分数滚动动画
    self.timerTable:Append(function()

        self.timerTable:Append(function()

            for _, profit_info in ipairs(self.game_end_data.user_profit) do
                local player = GameHelper.GetPlayerData(self.room_data.players, profit_info.user_id)
                local seat = GameHelper.ChairIDToPosIdx(self.game_end_data.look_chair_id, player.position_at + 1, self.room_data.options.player_count)
                local ele = self.seat_to_binders[seat]
                if ele then
                     local cur_hand_point = self:GetHandPoint(player.user.user_id)
                     local rank = self:GetPlayerRank(profit_info.user_id)
                     local is_lizhi = self:GetIsLiZhi(player.position_at)
                     if is_lizhi and self.is_replay  then
                        cur_hand_point  = cur_hand_point -  GameParam.LiZhiScore
                     end
                    if self.is_replay or profit_info.user_point == nil then
                        self:StartRunNumAim(ele,cur_hand_point,cur_hand_point + profit_info.point_profit ,rank)
                    elseif self.game_mode == EnumDefine.GameModeType.TaiWan then

                        self:StartRunNumAim(ele,cur_hand_point,cur_hand_point + profit_info.point_profit ,rank)
                    else
                        self:StartRunNumAim(ele,profit_info.user_point-profit_info.point_profit,profit_info.user_point ,rank)
                    end
                     if profit_info.point_profit ~= 0 then
                     end
                end
            end 
            SoundManager.Play(EnumDefine.SoundName.NumRoll, SoundType.UI)
        end,gapTime,1)
   end,LoopTime,1)
end

function M:NumberRollFinish( ... )
    if self.isPlayingRank ~= true then
        self.isPlayingRank = true
        for _, profit_info in ipairs(self.game_end_data.user_profit) do
            local player = GameHelper.GetPlayerData(self.room_data.players, profit_info.user_id)
            local seat = GameHelper.ChairIDToPosIdx(self.game_end_data.look_chair_id, player.position_at + 1, self.room_data.options.player_count)
            local ele = self.seat_to_binders[seat]
            if ele then
                local rank = self:GetPlayerRank(profit_info.user_id)
                 local time = 0.15
                self.timerTable:Append(function ( ... )
                    if rank == 1 then
                        SoundManager.Play("game_result_score_1st", SoundType.UI)
                    else
                        --SoundManager.Play("game_result_score_1st", SoundType.UI)
                    end
                end,time+0.1,1)
                self.timerTable:Append(function ( ... )
                    if rank == 1 then
                        ele.rank1ST_Node:SetActive(true)
                        ele.specialBg_Node:SetActive(true)
                    else
                        ele.rank.gameObject:SetActive(true)
                    end
                end,time,1)
            end
        end
    end
end

function M:StartRunNumAim(ele,from,to,rank)
    --执行数值滚动动画
    if self.run_cors == nil then
        self.run_cors = {};
    end
   local data = {ele=ele,from=from,to=to,rank=rank,time=0}
    if self:NeedDisableAnim() then
        data.time = aim_times;
    end
   table.insert(self.run_cors,data)
end

function M:StartRunScoreAddAim( ele,from,to )
    local run_cor =  coroutine.start(self.PrintScoreAddAim,self,ele,from,to)
    table.insert(self.run_cors,run_cor)
end

--数值滚动动画
function M:PrintScoreAddAim(ele,from,to)
    if ele == nil then
        return 
    end
    local isAdd = false
    if from > 0 then
        isAdd = true
    end
    local step = (to - from) / aim_times
    local cur_val = from
    for i = 1,aim_times do
        if i == aim_times then
            ele.scoreWinTxt.text = "<color=#ffffff>"..to.."</color>"
            coroutine.wait(0.3)
            self:NumberRollFinish()
        else
            cur_val = cur_val + step
            local _val = math.floor(cur_val)
            if _val < 0 then
                _val = "- "..math.abs(_val)
            else
                _val = "+ ".._val
            end
            if isAdd == true then
                ele.scoreWinTxt.text = "<color=#ffe92e>".._val.."</color>"
            else
                ele.scoreWinTxt.text = "<color=#f27393>".._val.."</color>"
            end
        end
        coroutine.wait(0.01)
    end
end


function M:OnUpdate()
    if self.run_cors ~= nil and #self.run_cors > 0 then
        local isOver = false;
        for i, v in pairs(self.run_cors) do
            local time = Time.deltaTime + v.time;
            local score = Mathf.Lerp(v.from, v.to, time/aim_times);
            if math.abs(score) >= 100000 then
                v.ele.totalScore.transform.localScale = Vector3(0.43,0.43,0.43)
            else
                v.ele.totalScore.transform.localScale = Vector3(0.5,0.5,0.5)
            end
            if time/aim_times >= 1 then
                v.ele.totalScore.text = v.to;
                isOver = true;
            else
                v.ele.totalScore.text = math.floor(score);
            end
            v.time = time;
        end
        if isOver == true then
            self.run_cors = nil;
            self:NumberRollFinish()
        end
    end
end

function M:GetTweenPath()

end

function M:OnShowRoomEnd()
    self.uiElemsBinder.tipsText.gameObject:SetActive(false)
    self.uiElemsBinder.okBtn:SetActive(true)
end

function M:OnReplayChangeRoundIdx()
    self:Close()
end

function M:OnReplayAnalyzeOverWrite()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.uIGaussianBlurLayer:SetActive(false)
end

function M:OnCMDGameStart()
    self:Close()
end

function M:OnEnterRoom()
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.tipsText.text = i18NStr.GAME_RESULT_SCORE_TIPS
end

return M
