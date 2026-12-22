-- CH1上

return {
    title = "story_800513_title",
    desc = "story_800513_desc",
    chapter_id = "800513",
    lan_set = {
        ["en"] = true,
        ["ko"] = true,
    },
    Controller = "DRCtrl",
    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Actors = {
        [10031] = {
            role_id = 10031,
            model = 0,
            name = "story_role_name_800502",
            sex = 1
        },
        [10032] = {
            role_id = 10032,
            model = 0,
            name = "story_role_name_800504",
            sex = 1
        },
        [10033] = {
            role_id = 10033,
            model = 0,
            name = "story_role_name_800503",
            sex = 1
        },
        [20006] = {
            role_id = 20006,
            model = 0,
            name = "story_role_name_800501",
            sex = 2
        },
        [10021] = {
            role_id = 10021,
            model = 0,
            name = "story_role_name_800506",
            sex = 1
        },
        [40100] = {
            model = 0,
            name = "story_role_name_800507", -- 黑白熊
            custom = "npc_40100",
            sex = 2
        },
        [40300] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40300", -- status_01
        },
    },
    -- 角色ID暂用：
    -- 10031：雾切
    -- 10032：瑟蕾丝
    -- 10033：江之岛
    -- 20006：苗木
    -- 10021：小仓奏
    -- 40100：黑白熊
    StoryStart = {
        -- 开场
        {
            commends = {
                {
                    pauseBgm = true
                },
                {
                    scene = "dr_prologue_bg06",
                    transition = "blur",
                    time = 1.5
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    setSayDialog = "DRSayDialog"
                },
                {
                    delay = 0.8
                },
            }
        },
        {
            commends = {
                {
                    bgm = "bgm_nwo",
                    time = 3,
                    auto = true
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 进场结束,对话开始展开
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 20006,
                    state = "angry",
                    fadePos = "left_1",
                },
                {
                    fadeIn = 0.5,
                    role = 10021,
                    fadePos = "right_1",
                    state = "JINGHUANG",
                },
                {
                    delay = 0.7
                }
            },
        },
        {
            role = 20006,
            say = "story_800513_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                }
            }
        },
        {
            role = 20006,
            state = "angry",
            say = "story_800513_002",
            commends = {
                {
                    roleVoice = "8008",
                    role = 20006
                },
            }
        },
        {
            role = 10021,
            say = "story_800513_003",
            commends = {
                {
                    roleVoice = "ei",
                    role = 10021
                },
            }
        },
        {
            role = 10032,
            say = "story_800513_004"
        },
        {
            role = 20006,
            state = "normal",
            say = "story_800513_005"
        },
        {
            role = 20006,
            state = "normal",
            say = "story_800513_006"
        },
        {
            role = 20006,
            state = "angry",
            say = "story_800513_007"
        },
        {
            role = 20006,
            state = "angry",
            say = "story_800513_008"
        },
        {
            role = 20006,
            state = "angry",
            say = "story_800513_009"
        },
        {
            role = 10021,
            state = "angry",
            say = "story_800513_010"
        },
        {
            role = 40100,
            say = "story_800513_011"
        },
        {
            role = 20006,
            state = "angry",
            say = "story_800513_012"
        },
        {
            role = 20006,
            state = "angry",
            say = "story_800513_013"
        },
        {
            role = 10021,
            state = "angry",
            say = "story_800513_014",
            commends = {
                {
                    roleVoice = "kunao",
                    role = 10021
                },
            }
        },
        {
            role = 10021,
            state = "angry",
            say = "story_800513_015"
        },
        {
            role = 10021,
            state = "happy",
            say = "story_800513_016"
        },
        {
            role = 20006,
            state = "normal",
            say = "story_800513_017"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 20006,
                },
                {
                    fadeOut = 0.3,
                    role = 10021,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10031,
                    state = "however",
                    fadePos = "center",
                },
                {
                    delay = 0.5
                }
            },
        },
        {
            role = 20006,
            say = "story_800513_018"
        },
        {
            role = 10031,
            state = "however",
            say = "story_800513_019",
            commends = {
                {
                    roleVoice = "8002",
                    role = 10031
                },
            }
        },
        {
            role = 10031,
            state = "angry",
            say = "story_800513_020",
            commends = {
                {
                    roleVoice = "8011",
                    role = 10031
                },
            }    
        },
        {
            role = 40100,
            say = "story_800513_021"
        },
        {
            role = 40100,
            say = "story_800513_022"
        },
        {
            role = 10031,
            state = "normal",
            say = "story_800513_023"
        },
        {
            role = 10031,
            state = "normal",
            say = "story_800513_024"
        },
        {
            role = 20006,
            say = "story_800513_025"
        },
        {
            role = 10031,
            state = "angry",
            say = "story_800513_026"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10031
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "",
                    transition = "black",
                    time = 1.5
                },
                {
                    delay = 2
                }
            }
        }
    }
}
