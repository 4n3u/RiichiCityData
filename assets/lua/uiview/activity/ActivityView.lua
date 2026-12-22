--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/1/5 12:13:19
    Comment: 活動主界面
]]
local SimpleListView = require "UIView.Common.SimpleListView"
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)
-- 现在红点是点击一次下次不在显示（重登也不显示）
-- 需要重新显示红点的,需要变更local_val，不然红点刷不出的 exp: local_val = 1 => local_val = 2
local activity_tab_config = {
    [EnumDefine.ActivityType.Sing] = {
        view = UISubViewDef.Sign,
        tab_name = "ACTIVITY_TAB_1",
        local_key = "act_sing_new",
        local_val = 1,
    },
    [EnumDefine.ActivityType.Game] = {
        view = UISubViewDef.ActivityImage,
        tab_name = "ACTIVITY_TAB_3",
        local_key = "act_game_new",
        local_val = 1
    },
    [EnumDefine.ActivityType.Survey] = {
        view = UISubViewDef.ActivitySurvey,
        tab_name = "ACTIVITY_TAB_4",
        red_register_name = RedEnumDefine.RedName.ActivitySurvey,
        activity_id = Configuration.const_config.ActivitySurveyId.int_value, -- 针对一些活动开多次做的兼容 73001
    },
    --[EnumDefine.ActivityType.NewbieSurvey] = {
    --    view = UISubViewDef.ActivityNewbieSurvey,
    --    tab_name = "question_newplayer_tab",
    --    local_key = "act_newbie_survey",
    --    local_val = 2,
    --},
    [EnumDefine.ActivityType.SummerLive] = {
        view = UISubViewDef.ActivityImage,
        tab_name = "ACTIVITY_TAB_6",
        local_key = "act_summerlive_new",
        local_val = 1
    },
    [EnumDefine.ActivityType.ClubGuess] = {
        view = UISubViewDef.ActivityClubGuess,
        tab_name = "ACTIVITY_TAB_7",
        local_key = "act_clubguess_new",
        local_val = 1
    },
    [EnumDefine.ActivityType.ClubGuess_1] = {
        view = UISubViewDef.ActivityClubGuess,
        tab_name = "ACTIVITY_TAB_7_1",
        local_key = "act_clubguess_new_1",
        local_val = 1
    },
    [EnumDefine.ActivityType.ClubGuess_2] = {
        view = UISubViewDef.ActivityClubGuess,
        tab_name = "ACTIVITY_TAB_7_2",
        local_key = "act_clubguess_new_2",
        local_val = 1
    },
    [EnumDefine.ActivityType.Obon] = {
        view = UISubViewDef.ActivityImage,
        tab_name = "ACTIVITY_TAB_8",
        local_key = "act_obon_new",
        local_val = 1
    },
    [EnumDefine.ActivityType.Steam] = {
        view = UISubViewDef.ActivitySteam,
        tab_name = "ACTIVITY_TAB_9",
        local_key = "act_steam_new",
        local_val = 1,
        new_tag = true,
    },
    [EnumDefine.ActivityType.Challenge] = {
        view = UISubViewDef.ActivityImage,
        tab_name = "ACTIVITY_TAB_11",
        local_key = "act_challenge_new",
        local_val = 1,
        new_tag = true,
    },
    [EnumDefine.ActivityType.DrawPool] = {
        view = UISubViewDef.ActivityDraw,
        tab_name = "ACTIVITY_TAB_12",
        local_key = "act_drawpool_new",
        local_val = 1,
        new_tag = true,
    },
    [EnumDefine.ActivityType.JoinCommunity] = {
        view = UISubViewDef.ActivitySocialGroup,
        tab_name = "ACTIVITY_TAB_14",
        local_key = "act_joincommunity_new",
        local_val = 1,
        new_tag = true,
    },
    [EnumDefine.ActivityType.Sale] = {
        view = UISubViewDef.ActivityShop,
        tab_name = "ACTIVITY_TAB_20",
        local_key = "act_sale_new",
        local_val = 1,
        new_tag = true,
    },
    [EnumDefine.ActivityType.Outfit] = {
        view = UISubViewDef.ActivityOutfit,
        tab_name = "ACTIVITY_TAB_17",
        local_key = "act_outfit_new",
        local_val = 1,
        new_tag = true,
    },
    [EnumDefine.ActivityType.Vip] = {
        view = UISubViewDef.ActivityVip,
        tab_name = "ACTIVITY_TAB_18",
        local_key = "act_vip_new",
        local_val = 1,
        new_tag = true,
    },
    [EnumDefine.ActivityType.Xmas] = {
        view = UISubViewDef.ActivityChristmasImg,
        tab_name = "ACTIVITY_TAB_19",
        local_key = "act_xmas_new",
        local_val = 1,
        new_tag = true,
    },
    --[EnumDefine.ActivityType.FirstChargeReset] = {
    --    view = UISubViewDef.ActivityRechargeReSet,
    --    tab_name = "ACTIVITY_TAB_21",
    --    local_key = "act_first_recharge_new",
    --    local_val = 1,
    --    new_tag = true,
    --},
    [EnumDefine.ActivityType.XmasSkin] = {
        view = UISubViewDef.ActivityNewSkin,
        tab_name = "ACTIVITY_TAB_22",
        local_key = "act_xmas_skin_new",
        local_val = 1,
        new_tag = true,
    },
    [EnumDefine.ActivityType.NewYear] = {
        view = UISubViewDef.ActivityNewYearImg,
        tab_name = "ACTIVITY_TAB_24",
        local_key = "act_newyear_new",
        local_val = 1,
        new_tag = true,
        red_register_name = RedEnumDefine.RedName.NewSpringSign,--通用红点系统路径
        redpoint_click_go = true, --点击不触发红点消失
    },
    [EnumDefine.ActivityType.NewYearSkin] = {
        view = UISubViewDef.ActivityNewYearSkin,
        tab_name = "ACTIVITY_TAB_25",
        local_key = "act_newyear_skin_new",
        local_val = 1,
        new_tag = true,
    },
    [EnumDefine.ActivityType.Anniversary] = { --周年庆
        view = UISubViewDef.ActivityAnniversaryPoster,
        tab_name = "ACTIVITY_TAB_26",
        local_key = "act_anniversary_poster",
        local_val = 1,
        new_tag = true,
    },
    [EnumDefine.ActivityType.AnniversarySign] = {
        view = UISubViewDef.ActivityAnniversarySign,
        tab_name = "ACTIVITY_TAB_27",
        local_key = "act_anniversary_sign_new",
        local_val = 1,
        new_tag = true,
    },
    [EnumDefine.ActivityType.AnnualReport] = {
        view = UISubViewDef.ActivityAnnualReportPoster,
        tab_name = "ANNUAL4_ACTIVITY_NAME",
        local_key = "act_annualreport_new",
        local_val = 1,
        new_tag = true,
        redpoint_click_go = false, --红点需要点击海报跳转后才消失
    },
    [EnumDefine.ActivityType.AnniversaryAllRoleSkins] = {
        view = UISubViewDef.ActivityAnniversaryAllRoleSkins,
        tab_name = "ACTIVITY_AnniversaryAllRoleSkins_TAB",
        local_key = "act_anniversary_new_all_skins",
        local_val = 1
    },
    [EnumDefine.ActivityType.AnniversaryNewSkin] = {
        view = UISubViewDef.ActivityAnniversaryNewSkin,
        tab_name = "ACTIVITY_AnniversaryNewSkin_TAB",
        local_key = "act_anniversary_new_skin",
        local_val = 1
    },
    [EnumDefine.ActivityType.FantasyAdv2] = {
        view = UISubViewDef.ActivityWhiteLoverPoster,
        tab_name = "activity_Marionette_title_001",
        local_key = "act_white_lover_new_skin",
        local_val = 1,
    },
    [EnumDefine.ActivityType.StageSurvey] = {
        view = UISubViewDef.ActivityLimitXiaYueSurvey,
        tab_name = "ACT_7TH_FEEDBACK_TAB",
        local_key = "act_xiayue_survey",
        redpoint_click_go = false,
        local_val = 1
    },
    [EnumDefine.ActivityType.BindMail] = {
        view = UISubViewDef.ActivityBindMailPoster,
        tab_name = "ACTIVITY_TAB_28",
        local_key = "act_bind_mail_val",
        local_val = 1
    },
    [EnumDefine.ActivityType.CherryFestival] = {
        view = UISubViewDef.ActivityCherryPoster,
        tab_name = "ACT_SAKURA_TITLE",
        local_key = "act_cherry_festival_val",
        local_val = 1
    },
    [EnumDefine.ActivityType.FuriousSprintReprint] = { --赛车季复刻
        view = UISubViewDef.ActivityFuriousSprintBanner,
        tab_name = "act_speed_title",
        local_key = "act_cherry_furioussprintreprint_val",
        local_val = 1
    },
    [EnumDefine.ActivityType.SummerLive2023] = { --新夏活
        view = UISubViewDef.ActivitySummerLivePoster,
        tab_name = "STAR_ACT_THE_TITLE",
        local_key = "act_summer_live2023_val",
        local_val = 1
    },
    [EnumDefine.ActivityType.StarActivity] = { --风林火山
        view = UISubViewDef.ActivityStarActivityCenter,
        tab_name = "FLKZ_LEVEL_NAME_5",
        local_key = "act_flhsactivity_val",
        local_val = 1,
        is_center_reddot = 1
    },
    [EnumDefine.ActivityType.GrandPrixTournament] = { --大奖赛活动
        view = UISubViewDef.ActivityGrandPrix,
        tab_name = "GRAND_PRIX_TAB_2",
        local_key = "act_grandprix",
        local_val = 1,
        is_center_reddot = 1
    },
    [EnumDefine.ActivityType.CruiseShip] = { --游轮
        view = UISubViewDef.ActivityCruiseShipPoster,
        tab_name = "act_goldship_maintitle",
        local_key = "act_goldship_maintitle_val",
        local_val = 1,
        is_center_reddot = 1
    },
    [EnumDefine.ActivityType.MahjongStrongest] = { --麻雀最强战
        view = UISubViewDef.ActivityMahjongStrongest,
        tab_name = "ACT_SAIKYOUSEN_TABNAME",
        local_key = "act_mahjongstrongest_val",
        local_val = 1,
        is_center_reddot = 1
    },

    [EnumDefine.ActivityType.RainMem] = { --雨声回忆联动
        view = UISubViewDef.ActivityMemoryRain,
        tab_name = "act_mor_title",
        local_key = "act_rainmem_val",
        local_val = 1,
        is_center_reddot = 1
    },

    [EnumDefine.ActivityType.LycoriPreview] = { --联动活动倒计时
        view = UISubViewDef.ActivityLycorisRecoilPreview,
        tab_name = "act_lycoris_maintitle",
        local_key = "act_lycorisRecoil_val2",
        local_val = 1,
        is_center_reddot = 1
    },
    -- [EnumDefine.ActivityType.LycorisRecoil] = { --联动活动
    --     view = UISubViewDef.ActivityLycorisRecoilPoster,
    --     tab_name = "act_lycoris_maintitle",
    --     local_key = "act_lycorisRecoil_val",
    --     local_val = 1,
    --     is_center_reddot = 1
    -- },
    [EnumDefine.ActivityType.NewerChallenge] = {
        view = UISubViewDef.ActivityNewCaptainTask,
        tab_name = "newcomer",
        local_key = "act_newcaptain_new",
        local_val = 1
    },
    [EnumDefine.ActivityType.Halloween2023] = {
        view = UISubViewDef.ActivityHalloweenImg,
        tab_name = "ACT_SWEET_TITLE",
        local_key = "act_halllowwn_2023",
        local_val = 1,
        is_center_reddot = 1
    },
    [EnumDefine.ActivityType.InviteUser] = { --邀请活动
        view = UISubViewDef.ActivityInvite,
        tab_name = "act_refer_title",
        local_key = "act_activityinvite_val",
        local_val = 1,
        is_center_reddot = 1
    },
    [EnumDefine.ActivityType.MagicRealm] = { --2023圣诞节活动
        view = UISubViewDef.ActivityMagicRealmPoster,
        tab_name = "act_xmas2023_maintitle",
        local_key = "act_magicrealm_val",
        local_val = 1,
        is_center_reddot = 1
    },
    [EnumDefine.ActivityType.Anniversary2Melody] = { --二周年-音律华章活动
        view = UISubViewDef.ActivityMelody,
        tab_name = "act_2anniv_title",
        local_key = "act_melody_val",
        local_val = 1,
        is_center_reddot = 1
    },
    [EnumDefine.ActivityType.AfterSchool] = { --放课后活动
        view = UISubViewDef.ActivityAfterSchool,
        tab_name = "activity_afterschool_title_001",
        local_key = "act_afterschool_val",
        local_val = 1,
        is_center_reddot = 1
    },
    [EnumDefine.ActivityType.CampMelee] = { --战队大乱斗
        view = UISubViewDef.ActivityCampMelee,
        tab_name = "ACTIVITY_TAB_29",
        local_key = "act_campmelee_val",
        local_val = 1,
        is_center_reddot = 1,
        children = {
            {
                view = UISubViewDef.ActivityCampMelee,
                name = "ACTIVITY_TAB_29_1",
                tab_type = 1,
                redpoint = false,
                isShow = true,
            },
            {
                view = UISubViewDef.ActivityCampMeleeRank,
                name = "ACTIVITY_TAB_29_2",
                tab_type = 2,
                redpoint = false,
                isShow = true,
            },
            {
                view = UISubViewDef.ActivityCampMeleeQuiz,
                name = "ACTIVITY_TAB_29_3",
                tab_type = 3,
                redpoint = false,
                isShow = true,
            },
        },
    },
    [EnumDefine.ActivityType.PassReward] = { --通行证
        view = UISubViewDef.ActivityPassReward,
        tab_name = "MANUSCRIPT_S6",
        local_key = "act_passreward_s6",
        local_val = 1,
        is_center_reddot = 1
    },
    [EnumDefine.ActivityType.HedgeSecret] = { --秘密
        view = UISubViewDef.ActivityHedgeSecret,
        tab_name = "ACTIVITY_TAB_3",
        local_key = "act_HedgeSecret_val",
        local_val = 1,
        is_center_reddot = 1
    },
    [EnumDefine.ActivityType.DRLinkage] = { --DR联动
        view = UISubViewDef.ActivityDRLinkage,
        tab_name = "DR_ACTIVITY_NAME",
        local_key = "act_drlinkage_val",
        local_val = 1,
        is_center_reddot = 1
    },
    [EnumDefine.ActivityType.AnnualSummer] = { --2.5
        view = UISubViewDef.ActivityAnnualSummer,
        tab_name = "activity_2_5anniv_title_001",
        local_key = "act_annualsummer25_val",
        local_val = 1,
        --is_center_reddot = 1
    },
    [EnumDefine.ActivityType.AILogShare] = {
        view = UISubViewDef.ActivityAILog,
        tab_name = "ai_study_popup_title",
        local_key = "act_ailogshare_val",
        local_val = 1,
        --is_center_reddot = 1
    },
    [EnumDefine.ActivityType.ActSg] = {
        view = UISubViewDef.ActivitySgPoster,
        tab_name = "sg_activity_title_main",
        local_key = "act_sgposter_val",
        local_val = 1,
    },
    [EnumDefine.ActivityType.SGLabMem] = {
        view = UISubViewDef.ActivitySgLabMemPoster,
        tab_name = "sg_activity_h5_title",
        local_key = "act_sglabmen_val",
        local_val = 1,
    },
    [EnumDefine.ActivityType.Cyberpunk] = {
        view = UISubViewDef.ActivityCyberpunkPoster,
        tab_name = "activity_pixel_title_001",
        local_key = "act_cyberpunk_val",
        local_val = 1,
    },
    [EnumDefine.ActivityType.AIChallenge] = {
        view = UISubViewDef.ActivityAIChallengeHall,
        tab_name = "ai_study_challenge",
        local_key = "act_aiChallenge_val",
        local_val = 1,
        is_center_reddot = 1
    },
    [EnumDefine.ActivityType.DreamFox] = {
        view = UISubViewDef.ActivityDreamFox,
        tab_name = "act_3anniv_title",
        local_key = "act_dreamfox_val",
        local_val = 1,
        is_center_reddot = 1
    },
    [EnumDefine.ActivityType.AK] = {
        view = UISubViewDef.ActivityAK2P,
        tab_name = "act_ak_event_title",
        local_key = "act_ak2p_val",
        local_val = 1,
        is_center_reddot = 1
    },
    [EnumDefine.ActivityType.AKBattle] = {
        view = UISubViewDef.ActivityAKBattle,
        tab_name = "ACTIVITY_AK_TAG",
        local_key = "act_akbattle_val",
        local_val = 1,
    },
    [EnumDefine.ActivityType.AK2PGame] = {
        view = UISubViewDef.ActivityAK2PGame,
        tab_name = "act_ak_2p_gamename1",
        local_key = "act_ak2pgame_val",
        local_val = 1,
    },
    [EnumDefine.ActivityType.ActivityLantern] = {
        view = UISubViewDef.ActivityLanternPre,
        tab_name = "LANTERN_FAIR_NAME",
        local_key = "act_lantern_val",
        local_val = 1,
    },
    [EnumDefine.ActivityType.VamAvatar] = {
        view = UISubViewDef.ActivityVamAvatarPoster,
        tab_name = "ACT_BLOODDEVIL_NAME",
        local_key = "act_vam_avatar_val",
        local_val = 1,
    },
    [EnumDefine.ActivityType.SpringSport] = {
        view = UISubViewDef.ActivitySpringSport,
        tab_name = "activity_sports_title_001",
        local_key = "act_springsport_val",
        local_val = 1,
    },
    [EnumDefine.ActivityType.OV] = {
        view = UISubViewDef.ActivityOV,
        tab_name = "act_ov_title",
        local_key = "act_ov_val",
        local_val = 1,
    },
    [EnumDefine.ActivityType.OVH5] = {
        view = UISubViewDef.ActivityOVH5,
        tab_name = "act_ov_h5_title",
        local_key = "act_ovh5_val",
        local_val = 1,
        is_center_reddot = 1
    },
    [EnumDefine.ActivityType.WorkPlace] = {
        view = UISubViewDef.ActivityWorkPlaceCenter,
        tab_name = "activity_ol_title_001",
        local_key = "act_ol_val",
        local_val = 1,
    },
    [EnumDefine.ActivityType.OVLoginAward] = {
        view = UISubViewDef.ActivityOVLoginAward,
        tab_name = "act_ov_log_in_title",
        local_key = "act_ovloginaward_val",
        local_val = 1,
        is_center_reddot = 1
    },
    [EnumDefine.ActivityType.YouYouMahjong] = {
        view = UISubViewDef.ActivityYouYouMahjong,
        tab_name = "CHILL_MAHJONG_EVENT_NAME",
        local_key = "act_youyou_val",
        local_val = 1,
    },
    [EnumDefine.ActivityType.Anniversary35rd] = {
        view = UISubViewDef.Anniversary35rdPoster,
        tab_name = "activity_3_5anniv_title_001",
        local_key = "act_ann35rd_val",
        local_val = 1,
    },
    [EnumDefine.ActivityType.FantasyNight] = {
        view = UISubViewDef.ActivityFantasyNight,
        tab_name = "activity_exotic_title_001",
        local_key = "act_fantasynight_val",
        local_val = 1,
    },
    [EnumDefine.ActivityType.MahjongStudyPK] = {
        view = UISubViewDef.MahjongStudyContestPoster,
        tab_name = "ai_study_academy_pk",
        local_key = "act_mahjongstudypk_val",
        local_val = 1,
    },
    [EnumDefine.ActivityType.GHLycoris] = {
        view = UISubViewDef.GHLycorisActCenter,
        tab_name = "act_gh_title",
        local_key = "act_gh_val",
        local_val = 1,
    },
    [EnumDefine.ActivityType.AIAnalyze] = {
        view = UISubViewDef.ActivityAILog,
        tab_name = "ai_study_popup_title",
        local_key = "act_ailog_val",
        local_val = 1,
    },
    [EnumDefine.ActivityType.Bartending] = {
        view = UISubViewDef.BartendingActCenter,
        tab_name = "activity_bunny_title_001",
        local_key = "act_bunny_val",
        local_val = 1,
    },
    [EnumDefine.ActivityType.BleedMahjong] = {
        view = UISubViewDef.BleedMahjongPoster,
        tab_name = "Fury_Waves_Activity_Title",
        local_key = "actt_bleed_check_val",
        local_val = 1,
    },
    [EnumDefine.ActivityType.GHLycorisH5] = {
        view = UISubViewDef.ActivityCenterGhH5,
        tab_name = "act_gh_h5_title",
        local_key = "act_ghh5_check_val",
        local_val = 1,
        is_center_reddot = 1
    },
    [EnumDefine.ActivityType.RhymesNight] = {
        view = UISubViewDef.ActivityRhymesNight,
        tab_name = "activity_creepy_title_001",
    },
    [EnumDefine.ActivityType.GHSurvey] = {
        view = UISubViewDef.ActivitySurvey,
        tab_name = "ACTIVITY_TAB_4",
        local_key = "act_gh_survey_new",
        local_val = 1,
    },
    [EnumDefine.ActivityType.GHDrawAward] = {
        view = UISubViewDef.GHlotteryActCenter,
        tab_name = "act_gh_draw_tab",
        local_key = "act_ghdraw_reward_check_val",
        local_val = 1,
    },
    [EnumDefine.ActivityType.GHGameMatch] = {
        view = UISubViewDef.GhGameMatchPoster,
        tab_name = "GH_Festival_Activity_Title",
        local_key = "act_gh_match_new",
        local_val = 1,
    },
    [EnumDefine.ActivityType.NewbieAreaActivity] = {
        view = UISubViewDef.ActivityNewbieAreaMajhongStudy,
        tab_name = "activity_decoration",
        local_key = "act_newbie_area",
        local_val = 1,
    },
    [EnumDefine.ActivityType.Anniversary4] = {
        view = UISubViewDef.Anniversary4Center,
        tab_name = "act_4anniv_title",
        local_key = "act_anniversary4_center",
        local_val = 1,
    },
    [EnumDefine.ActivityType.NewbieRoleGiveAway] = {
        view = UISubViewDef.ActivityNewbieRoleGiveAway,
        tab_name = "freechar_title_short",
        local_key = "act_newbie_role_giveaway",
        local_val = 1,
    },
    [EnumDefine.ActivityType.DALLycorisH5] = {
        view = UISubViewDef.DALLinkageH5,
        tab_name = "act_dal_h5_title",
        local_key = "act_dalh5_check_val",
        local_val = 1,
        is_center_reddot = 1
    },
    [EnumDefine.ActivityType.DALLycoris] = {
        view = UISubViewDef.DALLinkageCenter,
        tab_name = "act_dal_event_name",
        local_key = "act_dal_check_val",
        local_val = 1,
        is_center_reddot = 1
    },
    [EnumDefine.ActivityType.Prison] = {
        view = UISubViewDef.ActivityPrisonCenter,
        tab_name = "activity_prison_title_001",
        local_key = "act_prison_val",
        local_val = 1,
    },
    [EnumDefine.ActivityType.DiscordBind] = {
        view = UISubViewDef.ActivityDiscord,
        tab_name = "disord_checkin",
        local_key = "act_disord_checkin_val",
        red_register_name = RedEnumDefine.RedName.ActivityDiscord,--通用红点系统路径
        local_val = 1,
    },
    [EnumDefine.ActivityType.WenDaoAct] = {
        view = UISubViewDef.WendaoActCenter,
        tab_name = "activity_immortal_title_001",
        local_key = "act_wendao_val",
        local_val = 1,
    },
    [EnumDefine.ActivityType.MpWishGift] = {
        view = UISubViewDef.ActCenterMpGuide,
        tab_name = "activity_mp_wish_gift_title",
        local_key = "act_mp_wish_gift_val",
        red_register_name = RedEnumDefine.RedName.ActivityMpGuide,--通用红点系统路径
        local_val = 1,
    },
    [EnumDefine.ActivityType.TwRank] = {
        view = UISubViewDef.TaiWanMatchPoster,
        tab_name = "TAI_MAHJONG_RANK_ACTIVITY_HALL_TAB",
        local_key = "act_twrank_val",
        red_register_name = RedEnumDefine.RedName.ActTwRankCheck,--通用红点系统路径
        local_val = 1,
    },
    [EnumDefine.ActivityType.DRH5Poster] = { --超高中级诊断
        view = UISubViewDef.DRCampusDiagnosisPoster,
        tab_name = "DR_TEST_DESCRIPTION_3",
        local_key = "act_drcampusdiagnosis_val2",
        local_val = 1,
        is_center_reddot = 1
    },
    [EnumDefine.ActivityType.FarewelGarden] = {
        view = UISubViewDef.ActivityFarewelGardenCenter,
        tab_name = "act_4_5anniv_title",
        local_key = "act_farewel_garden_center",
        local_val = 1,
    },
    [EnumDefine.ActivityType.ActXuanXueOrKeXue] = {
        view = UISubViewDef.XuanXueOrKeXuePoster,
        tab_name = "ACTIVITY_OKAROJI_TAG",
        local_key = "act_xuanxue_or_kexue_poster",
        local_val = 1,
    },
    [EnumDefine.ActivityType.LoveCare] = {
        view = UISubViewDef.LoveCareCenter,
        tab_name = "activity_nurse_title_001",
        local_key = "act_loveCare_val",
        local_val = 1,
    },
    [EnumDefine.ActivityType.MemoryMahjong] = {
        view = UISubViewDef.KdActPoster,
        tab_name = "act_kakegurui_event_name",
        local_key = "act_kdact_val2",
        local_val = 1,
    },
    [EnumDefine.ActivityType.KJ] = {
        view = UISubViewDef.KJActCenter,
        tab_name = "act_kj_event_name",
        local_key = "act_kj_val",
        local_val = 1,
    },    [EnumDefine.ActivityType.ClubAct] = {
        view = UISubViewDef.ClubActPoster,
        tab_name = "Club_Activity1_Tab",
        local_key = "act_club_val",
        local_val = 1,
        red_register_name = RedEnumDefine.RedName.ActClubPosterCheck,
        redpoint_click_go = true,
    },
    [EnumDefine.ActivityType.KJLycorisH5] = {
        view = UISubViewDef.ActCenterKJH5,
        tab_name = "act_kj_h5_title",
        local_key = "act_kjh5_tab_val",
        local_val = 1,
        redpoint_click_go = true, --红点需要点击前往挑战/前往揭晓后才消失
    },
}

local FilterActivityType = {}
FilterActivityType.normalActivity = 1
FilterActivityType.limitActivity = 2

local TabTimeColor = {
    Color.New(1, 1, 1, 1),
    Color.New(176 / 255, 195 / 255, 215 / 255, 1),
}

Configuration.activity_tab_config = activity_tab_config

local get_act_config_by_type = function(act_type)
    return activity_tab_config[act_type]
end

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.activity_list_view = SimpleListView.new(uiElemsBinder.actContent, uiElemsBinder.actItem, self.OnInitActItem, self.OnUpdateActItem, self)
    self.select_act_type = EnumDefine.ActivityType.Sing
    self.activity_list_data = nil
    self.select_act_idx = 1  --选中第一级菜单
    self.select_child_idx = 1 --选中第二级菜单

    self.filterTypeBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.limitBtn)

    self.activityRedMap = {}
    self.activityRedMap[FilterActivityType.limitActivity] = {}
    self.activityRedMap[FilterActivityType.normalActivity] = {}

    ---@type RedTreeModel
    self.redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
end

function M:OnShow(select_activity_data,autoOpen)
    if not autoOpen then
        GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskAction.ViewActivity)
    end

    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.activityModel = activityModel
    local act_list = activityModel:GetActivityList() or {}
    self.activity_list_data = self:FilterActByConfig(act_list)
    self:FilterActivityData()
    self.select_act_idx = nil
    if select_activity_data then
        for filterActivityType,activity_list in pairs(self.filterActivityMap) do
            if self.select_act_idx then
                break
            end
            for idx,data in pairs(activity_list or {}) do
                local tab_cfg = get_act_config_by_type(data.activityType)
                if tab_cfg then
                    if select_activity_data and select_activity_data.activityType == data.activityType then
                        self.select_act_idx = idx --选中这个
                        self.curSelectFilterType = filterActivityType
                        break
                    end
                end
            end
        end
    end
    if self.select_act_idx == nil then
        self.select_act_idx = 1
        if #self.filterActivityMap[FilterActivityType.limitActivity] > 0 then
            self.curSelectFilterType = FilterActivityType.limitActivity
        else
            self.curSelectFilterType = FilterActivityType.normalActivity
        end
    end
    self:RefershFilterTab()
    self.activity_list_view:UpdateListData(self.filterActivityMap[self.curSelectFilterType])
    --滚动到这一项，并刷新
    if self.select_act_idx and self.curMemuBinderMap and self.curMemuBinderMap[self.select_act_idx] then
        local select_act_data = self:GetCurSelectActData()
        self.activity_list_view:ScrollTo(self.select_act_idx)
        self:OnClickMenuHeaderItem(nil,{ data_idx = self.select_act_idx, data = select_act_data,elemsBinder = self.curMemuBinderMap[self.select_act_idx]},true)
    end

    --重新请求数据
    activityModel:activityList()
    CommonHelper.GameFlowLog("aciton_event_display")

    --注册页签红点
    self:RegisterRed(RedEnumDefine.RedName.ActivityLimit,self.filterTypeBinder.limitRed)
    self:RegisterRed(RedEnumDefine.RedName.ActivityNormal,self.filterTypeBinder.normalRed)
end

function M:RefershFilterTab()
    local limitData = self.filterActivityMap[FilterActivityType.limitActivity]
    if limitData and #limitData <= 0 then
        self.uiElemsBinder.limitBtn:SetActive(false)
        return
    end
    self.uiElemsBinder.limitBtn:SetActive(true)
    self.filterTypeBinder.limitSelect:SetActive(self.curSelectFilterType == FilterActivityType.limitActivity)
    self.filterTypeBinder.normalSelect:SetActive(self.curSelectFilterType == FilterActivityType.normalActivity)
    --废弃旧红点
    --[[local limitRed,normalRed
    for type,redDatas in pairs(self.activityRedMap or {}) do
        for i,v in pairs(redDatas or {}) do
            if v then
                if type == FilterActivityType.normalActivity then
                    normalRed = true
                    break
                elseif type == FilterActivityType.limitActivity then
                    limitRed = true
                    break
                end
            end
        end
    end
    self.filterTypeBinder.limitRed:SetActive(limitRed)
    self.filterTypeBinder.normalRed:SetActive(normalRed)]]
end

function M:FilterActivityData()
    if self.activity_list_data == nil or #self.activity_list_data < 0 then
        return
    end

    self.activity_list_data = self.activityModel:FilterActivityListForCurrentChannel(self.activity_list_data)
    self.filterActivityMap = {}
    self.filterActivityMap[FilterActivityType.normalActivity] = {}
    self.filterActivityMap[FilterActivityType.limitActivity] = {}
    for i,activity_data in pairs(self.activity_list_data) do
        --self:CheckTabRed(activity_data)
        if activity_data.endTime <= 0 then
            table.insert(self.filterActivityMap[FilterActivityType.normalActivity],activity_data)
        else
            table.insert(self.filterActivityMap[FilterActivityType.limitActivity],activity_data)
        end
    end
end

function M:CheckSignReward(select_activity_data)
    --检查是否有签到活动， 如果有并且有未领取的奖励， 自动领取
    if select_activity_data ~= nil then
        for _, data in ipairs(self.activity_list_data) do
            if data.activityType == EnumDefine.ActivityType.Sing then
                local signResult = data.signActivityList[1].signResult
                if signResult ~= nil then
                    local has_reward = false
                    for __, status in ipairs(signResult.signStatusList) do
                        if status ==  EnumDefine.TaskStatus.Finish or status ==  EnumDefine.TaskStatus.Todo then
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
                    if has_reward then
                        self.activityModel:receiveSignAward(data.activityId, nil, EnumDefine.AwardType.All)
                    end
                end
                break
            end
        end
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.filterTypeBinder.limitBtn, self.OnClickLimitBtn)
    UITools.AddSelfClickHandle(self, self.filterTypeBinder.normalBtn, self.OnClickNormalBtn)
    Event.AddSelfListener(self, NetEvt.activityList, self.OnActivityList)
    Event.AddSelfListener(self, NetEvt.receiveSignAward, self.OnReceiveSignAward)
    Event.AddSelfListener(self, InternalEvt.on_activity_reddot_click_go, self.OnActivityReddotClickGo)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    --下一帧在执行，避免出现界面还未关闭的情况
    if self.activityModel ~= nil then
        self.activityModel:activityList()
    end
end

function M:CloseLastPanel()
    --清除上次打开的界面
    if self.select_act_idx then
        local cur_select_act = self.filterActivityMap[self.curSelectFilterType][self.select_act_idx]
        if cur_select_act then
            local cur_cfg = get_act_config_by_type(cur_select_act.activityType)
            if cur_cfg.children then
                for i,children in pairs(cur_cfg.children) do
                    self:CloseChildView(children.view)
                end
            else
                self:CloseChildView(cur_cfg.view)
            end
        end
    end
end

function M:OnClickLimitBtn()
    if self.curSelectFilterType == FilterActivityType.limitActivity then
        return
    end
    self:CloseLastPanel()
    self.select_act_idx = 1
    self.curSelectFilterType = FilterActivityType.limitActivity
    self:RefershFilterTab()
    self.activity_list_view:UpdateListData(self.filterActivityMap[self.curSelectFilterType])
    local select_act_data = self:GetCurSelectActData()
    self.activity_list_view:ScrollTo(self.select_act_idx)
    self:OnClickMenuHeaderItem(nil,{ data_idx = self.select_act_idx, data = select_act_data,elemsBinder = self.curMemuBinderMap[self.select_act_idx]},true)
end

function M:OnClickNormalBtn()
    if self.curSelectFilterType == FilterActivityType.normalActivity then
        return
    end
    self:CloseLastPanel()
    self.select_act_idx = 1
    self.curSelectFilterType = FilterActivityType.normalActivity
    self:RefershFilterTab()
    self.activity_list_view:UpdateListData(self.filterActivityMap[self.curSelectFilterType])
    local select_act_data = self:GetCurSelectActData()
    self.activity_list_view:ScrollTo(self.select_act_idx)
    self:OnClickMenuHeaderItem(nil,{ data_idx = self.select_act_idx, data = select_act_data,elemsBinder = self.curMemuBinderMap[self.select_act_idx]},true)
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    --[[---关闭的时候如果跨天，直接跳转到签到
    if self.activityModel.is_nextday_popup then
        self.select_act_idx = 1
        for idx,data in pairs(self.activity_list_data or {}) do
            local tab_cfg = get_act_config_by_type(data.activityType)
            if tab_cfg then
                if data.activityType == EnumDefine.ActivityType.Sing then
                    self.select_act_idx = idx --选中这个
                end
            end
        end
        local select_act_data = self:GetCurSelectActData()
        self.activity_list_view:ScrollTo(self.select_act_idx)
        self:OnClickMenuHeaderItem(nil,{ data_idx = self.select_act_idx, data = select_act_data,elemsBinder = self.curMemuBinderMap[self.select_act_idx]},true)
        return
    end
]]
    self:Close()
    Timer.New(function()
        Event.Brocast(InternalEvt.ON_VIEW_CLOSE_ACTIVITY)
    end, 0, 1, true):Start()
end

function M:OnInitActItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.RemoveSelfClickHandle(self, elemsBinder.header)
    UITools.AddSelfClickHandle(self, elemsBinder.header, self.OnClickMenuHeaderItem, item_info)
    for k,go in pairs(elemsBinder.body_list or {}) do
        UITools.RemoveSelfClickHandle(self, go)
        UITools.AddSelfClickHandle(self, go, self.OnClickMenuBodyItem, item_info,k)
    end
end

function M:OnUpdateActItem(item_info, data)
    self.curMemuBinderMap = self.curMemuBinderMap or {}
    self.curMemuBinderMap[item_info.data_idx] = item_info.elemsBinder
    local act_cfg = get_act_config_by_type(data.activityType)
    local is_select = self.select_act_idx  == item_info.data_idx

    local elemsBinder = item_info.elemsBinder
    if data.endTime > 0 then
        elemsBinder.timeLayout:SetActive(true)
        elemsBinder.timeTxt.text = string.format("%s-%s",DateUtil.FormatServerTime9(data.startTime),DateUtil.FormatServerTime9(data.endTime))
        elemsBinder.timeLayoutImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CommonWidget2",is_select and "activity_tab_filtter_2" or "activity_tab_filtter_3")
        elemsBinder.timeTxt.color = is_select and TabTimeColor[1] or TabTimeColor[2]
    else
        elemsBinder.timeLayout:SetActive(false)
    end
    local color_format = is_select and  "<color=#2a4d71>%s</color>" or "<color=#ffffff>%s</color>"
    --是否进行了偏移
    if self.is_cut_out then
        elemsBinder.select_img.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CommonWidget2", "general_btn_tab_1")
    else
        elemsBinder.select_img.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("CommonWidget2", "general_btn_tab_0")
    end
    elemsBinder.name_txt.text =  string.format(color_format,i18NStr[act_cfg.tab_name])

    self:CheckTabRed(data.activityType,elemsBinder.redPoint)
    --elemsBinder.redPoint:SetActive(redShow)
    --elemsBinder.newTag:SetActive(newTagShow)

    elemsBinder.select_img:SetNativeSize()
    elemsBinder.select_img.gameObject:SetActive(is_select)

    local isHaveBody = act_cfg.children ~= nil
    elemsBinder.arrow.gameObject:SetActive(isHaveBody)
    if not isHaveBody or not is_select then
        elemsBinder.body:SetActive(false)
    end
    local body_open = elemsBinder.body.activeSelf
    if body_open then
        elemsBinder.arrow.transform.localEulerAngles = cache_vec3:Set(0,0,0)
        elemsBinder.arrow.color = Color.New(14/255,84/255,134/255,1)
    else
        elemsBinder.arrow.transform.localEulerAngles = cache_vec3:Set(0,0,-90)
        elemsBinder.arrow.color = Color.New(1,1,1,1)
    end
    for k,child_data in pairs( act_cfg.children or {}) do
        local item = elemsBinder.body_list[k]
        item:SetActive(true)
        local ele = CommonHelper.GetUIElemBinder(item)
        --TODO 活动子页签红点
        ele.newTag:SetActive(false)
        ele.redPoint:SetActive(false)
        color_format = "<color=#eaf8fd>%s</color>"
        if self.select_child_idx == k then
            ele.select:SetActive(true)
        else
            ele.nameAin.enabled = false
            ele.select:SetActive(false)
        end
        ele.name_txt.text = string.format(color_format,i18NStr[child_data.name])
    end
end

--拿到这个活动页签上注册的红点信息
function M:GetActTabRed(activityType,isChek)
    --复合红点信息需要额外处理
    if activityType == EnumDefine.ActivityType.InviteUser and not isChek then
        return RedEnumDefine.RedName.CaptainInvite
    end
    local actCfg = activity_tab_config[activityType]
    if actCfg.red_register_name then
        return actCfg.red_register_name
    end
    --其他的红点信息均为点击查看消失类型，今后控制活动中心以此类红点为主
    local registRedStr,registRedCfg
    local cline_cache_activity_red_map = self.redTreeModel:GetActivityTabCheckRedMap() or {}
    if cline_cache_activity_red_map[activityType] then
        registRedStr = cline_cache_activity_red_map[activityType].nodeName
        registRedCfg = cline_cache_activity_red_map[activityType]
    end
    return registRedStr,registRedCfg
end

function M:CheckTabRed(activityType,redPoontGo)
    local registRedStr = self:GetActTabRed(activityType)
    if registRedStr then
        redPoontGo:SetActive(true)
        self:RegisterRed(registRedStr,redPoontGo)
    else
        redPoontGo:SetActive(false)
    end
    --[[local act_cfg = get_act_config_by_type(data.activityType)
    local show = CommonHelper.GetLocalNewTagShow(act_cfg.local_key,act_cfg.local_val)
    local show_new_tag = data.isNew and show 
    -- 有独立入口的，这里就不显示红点了
    local hall_act_cfg = Configuration.hall_activity_config
    local has_ins_enter = false
    if hall_act_cfg then
        local cfg = hall_act_cfg[data.activityType]
        if cfg then
            if not cfg.is_center_reddot and cfg.btnName then
                has_ins_enter = true
            end
        end
    end
    local redShow = false
    local newTagShow = false
    if has_ins_enter then
        redShow = false
        newTagShow = false
    else
        if data.activityType == EnumDefine.ActivityType.Survey then
            if data.redPoint then
                redShow = self.activityModel.survey_red_point and (not show_new_tag)
            else
                redShow = data.redPoint and (not show_new_tag)
            end
        elseif data.activityType == EnumDefine.ActivityType.NewbieSurvey then
            if data.redPoint then
                redShow = self.activityModel.newbie_survey_red_point and (not show_new_tag)
            else
                redShow = data.redPoint and (not show_new_tag)
            end
        elseif data.activityType == EnumDefine.ActivityType.LycoriPreview or data.activityType == EnumDefine.ActivityType.AILogShare then
            redShow = false
        elseif data.activityType == EnumDefine.ActivityType.StageSurvey or data.activityType == EnumDefine.ActivityType.GrandPrixTournament then
            redShow = show
            if data.activityType == EnumDefine.ActivityType.GrandPrixTournament then
                show_new_tag = false
            end
        elseif data.activityType == EnumDefine.ActivityType.AK2PGame then
            redShow = false
        elseif data.activityType == EnumDefine.ActivityType.OVH5 then
            redShow = false
        elseif data.activityType == EnumDefine.ActivityType.MahjongStudyPK then
            redShow = false
        elseif data.activityType == EnumDefine.ActivityType.AIAnalyze then
            redShow = false
        else
            redShow = data.redPoint and (not show_new_tag)
        end
        newTagShow = show_new_tag
    end
    if data.activityType == EnumDefine.ActivityType.MahjongStrongest
            or data.activityType == EnumDefine.ActivityType.FuriousSprintReprint
            or data.activityType == EnumDefine.ActivityType.AnnualSummer
            or data.activityType == EnumDefine.ActivityType.Cyberpunk
            or data.activityType == EnumDefine.ActivityType.SpringSport
            or data.activityType == EnumDefine.ActivityType.WorkPlace
            or data.activityType == EnumDefine.ActivityType.AIChallenge
            or data.activityType == EnumDefine.ActivityType.YouYouMahjong
            or data.activityType == EnumDefine.ActivityType.Anniversary35rd
            or data.activityType == EnumDefine.ActivityType.MahjongStudyPK
            or data.activityType == EnumDefine.ActivityType.AIAnalyze
    then
        newTagShow = show_new_tag
    end
    local redFlag = newTagShow or redShow
    if data.endTime <= 0 then
        self.activityRedMap[FilterActivityType.normalActivity][data.activityType] = redFlag
    else
        self.activityRedMap[FilterActivityType.limitActivity][data.activityType] = redFlag
    end
    return redShow,newTagShow]]
end

--点击了活动页签，尝试清理红点
function M:OnClickTab(act_cfg,activityType)
    if not act_cfg.redpoint_click_go then --Tips:redpoint_click_go特殊字段原逻辑限制，姑且保留
        CommonHelper.SetLocalNewTagState(act_cfg.local_key,act_cfg.local_val)
        local registRedStr,registRedCfg = self:GetActTabRed(activityType,true)
        --最新红点系统相关的才刷新
        if registRedStr then
            local redNode = self.redTreeModel:FindNodeByName(registRedStr)
            if redNode and redNode.leafNodeData and redNode.leafNodeData.clientKey then
                local keyValue = redNode.leafNodeData.clientKey
                local cancleValue = registRedCfg and registRedCfg.notActiveValue or 1
                if keyValue and cancleValue then
                    CommonHelper.SetLocalNewTagState(keyValue,cancleValue)
                end
            end
            self.redTreeModel:TryClearRedByName(registRedStr)
        end
    end
end

function M:OnClickMenuHeaderItem(go, item_info, is_coercion)
    if self.select_act_idx == item_info.data_idx and is_coercion ~= true then
        local cfgData = get_act_config_by_type(item_info.data.activityType)
        if cfgData.children ~= nil then
            local uiElemsBinder = item_info.elemsBinder
            if not uiElemsBinder.body.activeSelf then
                --展开
                uiElemsBinder.body:SetActive(true)
                uiElemsBinder.arrow.transform.localEulerAngles = cache_vec3:Set(0,0,0)
                uiElemsBinder.arrow.color = Color.New(14/255,84/255,134/255,1)
            else
                --收起
                uiElemsBinder.body:SetActive(false)
                uiElemsBinder.arrow.transform.localEulerAngles = cache_vec3:Set(0,0,-90)
                uiElemsBinder.arrow.color = Color.New(14/255,84/255,134/255,1)
            end
        end
        return
    end
    --之前打开的
    self:CloseLastPanel()

    --新打开的
    self.select_act_idx = item_info.data_idx
    self.select_act_type = item_info.data and item_info.data.activityType
    local data = item_info.data
    if data then
        local act_cfg = get_act_config_by_type(data.activityType)
        if act_cfg.view then
            self:ShowChildView(self.uiElemsBinder.childTrans, act_cfg.view, data)
        end
        self:OnClickTab(act_cfg,self.select_act_type)
        Event.Brocast(InternalEvt.on_activity_tab_change, data)
        --问卷调查
        if data.activityType == EnumDefine.ActivityType.NewbieSurvey then
            self.activityModel.newbie_survey_red_point = false
        end
    end
    local idx = item_info.data_idx
    local cfgData = get_act_config_by_type(item_info.data.activityType)
    if cfgData.children ~= nil then
        local uiElemsBinder = item_info.elemsBinder
        self.select_root_idx = idx
        uiElemsBinder.nameAin.enabled = true
        uiElemsBinder.name_txt.gameObject:SetActive(false)
        uiElemsBinder.name_txt.gameObject:SetActive(true)
        if not uiElemsBinder.body.activeSelf then
            --展开
            self.select_child_idx = 1
            uiElemsBinder.body:SetActive(true)
            local child_type = cfgData.children[self.select_child_idx].tab_type
            self:SelectMenu(item_info.data.activityType,child_type,item_info.data)
            --[[self.delayTable:Append(function()
                --self.uiElemsBinder.menuList.verticalNormalizedPosition = 0
            end,0.1,1)]]
        else
            --收起
            uiElemsBinder.body:SetActive(false)
            self.uiElemsBinder.menuList.verticalNormalizedPosition = 1
        end
    end
    self.activity_list_view:ReloadDatas()
    self:RefershFilterTab()
end

function M:OnClickMenuBodyItem(go,item_info,idx)
    if idx ~= self.select_child_idx  then
        self.select_root_idx = item_info.data_idx
        self.select_child_idx = idx
        local elemsBinder = item_info.elemsBinder
        local ele = CommonHelper.GetUIElemBinder(elemsBinder.body_list[idx])
        ele.nameAin.enabled = true
        ele.name_txt.gameObject:SetActive(false)
        ele.name_txt.gameObject:SetActive(true)
        self.activity_list_view:ReloadDatas()
        local data = item_info.data
        local act_cfg = get_act_config_by_type(data.activityType)
        local child_type = act_cfg.children[idx].tab_type
        self:SelectMenu(data.activityType,child_type)
    end
end

function M:SelectMenu(mainType, subType,activityData)
    --调用此接口时之前打开的确认已经关闭了，这里只负责管理子页签开关
    local showChildCfg
    local cur_cfg = get_act_config_by_type(mainType)
    for i,children in pairs(cur_cfg.children or {}) do
        self:CloseChildView(children.view)
        if children.tab_type == subType then
            showChildCfg = children
        end
    end
    self:ShowChildView(self.uiElemsBinder.childTrans, showChildCfg.view, activityData)
    self.select_root_idx = mainType
    self.select_child_idx = subType
end

function M:GetCurSelectActData()
    if self.select_act_idx ~= nil and self.activity_list_data ~= nil and self.filterActivityMap ~= nil then
        return self.filterActivityMap[self.curSelectFilterType][self.select_act_idx]
    end
    return nil
end

function M:OnActivityList(data, req_data)

    local new_act_list = self.activityModel:GetActivityList() or {}
    local cur_select_act = self:GetCurSelectActData()
    if cur_select_act then
        local uiElemsBinder = self.uiElemsBinder
       local activity_data = self.activityModel:GetActivityData(cur_select_act.activityType)
       if activity_data then
         local act_cfg = get_act_config_by_type(activity_data.activityType)
          self:ShowChildView(uiElemsBinder.childTrans, act_cfg.view, activity_data)
       end
    end
    self.activity_list_data = self:FilterActByConfig(new_act_list)
    self:FilterActivityData()
    self:RefershFilterTab()
    local showListData = self.filterActivityMap[self.curSelectFilterType]
    if showListData and #showListData <= 0 then

        return
    end
    self.activity_list_view:UpdateListData(showListData)
end

function M:FilterActByConfig(new_act_list)

    local show_act_list = {}
    for k,data in pairs(new_act_list or {}) do
        local cfg = get_act_config_by_type(data.activityType)
        if cfg  then
            if cfg.activity_id then
                --兼容判断
                if data.activityId == cfg.activity_id  then
                   table.insert(show_act_list,data)
                end
            else
                if data.activityType == EnumDefine.ActivityType.GHDrawAward then
                    self:RefreshShowJapanese()
                    if self.isShowJapanese then
                        table.insert(show_act_list,data)
                    end
                else
                    table.insert(show_act_list,data)
                end
            end
        end
    end
    return show_act_list
end

function M:RefreshShowJapanese(btnName)
    --麻雀最强战 时间显示
    if LocalizationUtil.GetLanguage() == LanguageType.Japanese then
        self.isShowJapanese = true
    else
        self.isShowJapanese = false
    end
end

function M:OnReceiveSignAward(awards, req_data)
    if req_data.awardType == EnumDefine.AwardType.All then
        if awards ~= nil then
            local vipReward = {}
            local normalReward = {}
            for i,v in pairs(awards) do
                if v.isVip then
                    table.insert(vipReward,v)
                else
                    table.insert(normalReward,v)
                end
            end
            if #vipReward > 0 then
                CommonHelper.ShowReward(normalReward, function()
                    local timerTable = TimerTable.new()
                    timerTable:Append(function()
                        UIHelper.ShowView(UIViewDef.VIPRewardAnimator,vipReward)
                    end,0.1,1)
                end, "7day_title_get")
            else
                CommonHelper.ShowReward(normalReward, nil, "7day_title_get")
            end
        else
            --兼容服务器未更新的
            local activity_data = self.activityModel:GetActivityData(EnumDefine.ActivityType.Sing)
            if activity_data ~= nil then
                local sign_activity_data = activity_data.signActivityList[1]
                local signResult = sign_activity_data.signResult
                local awards = {}

                for stage, status in ipairs(signResult.signStatusList) do
                    if status ==  EnumDefine.TaskStatus.Finish or status ==  EnumDefine.TaskStatus.Todo  then
                        local award = sign_activity_data.signAwardList[stage]
                        ItemHelper.MergeAward(awards, award, false)
                        break
                    end
                end

                for stage, status in ipairs(signResult.persistentStatusList) do
                    if status ==  EnumDefine.TaskStatus.Finish then
                        local award = sign_activity_data.persistentAwardList[stage].awardList[1]
                        ItemHelper.MergeAward(awards, award, false)
                        break
                    end
                end
                CommonHelper.ShowReward(awards, nil, "7day_title_get")
            end
        end
    end
end

function M:OnActivityReddotClickGo(activity_type)
    local activity_list_data = self.activityModel:GetActivityList()
    for idx, activity_data in ipairs(activity_list_data) do
        local tab_cfg_item =  get_act_config_by_type(activity_data.activityType)
        if tab_cfg_item ~= nil and activity_data.activityType == activity_type then
            self.activity_list_view:ReloadDatas()
            break
        end
    end
    self:RefershFilterTab()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.ACT_ENTER_HALL
end

return M
