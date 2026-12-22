-- CH1上

return {
    title = "story_800508_title",
    desc = "story_800508_desc",
    chapter_id = "800508",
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
            role_id = 10029,
            model = 0,
            name = "story_role_name_800507", -- 黑白熊
            sex = 1
        },
        [40203] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40203",
        },
        [40204] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40204",
        },
        [40205] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40205",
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
                    scene = "dr_prologue_bg05",
                    transition = "blur",
                    time = 1.5
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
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
                    bgm = "bgm_rimei",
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
                    role = 40203,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 20006,
            say = "story_800508_001",
            gray = "none",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
            }
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800508_002"
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800508_003"
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800508_004"
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800508_005"
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800508_006"
        },
        {
            role = 10031,
            gray = "none",
            say = "story_800508_007"
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800508_008"
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800508_009"
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800508_010"
        },
        {
            role = 10021,
            gray = "none",
            say = "story_800508_011"
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800508_012",
            commends = {
                {
                    fadeOut = 0,
                    role = 40203,
                },
                {
                    fadeIn = 0,
                    role = 40204,
                    fadePos = "center",
                },
            },
        },
        {
            role = 10021,
            gray = "none",
            say = "story_800508_013",
            commends = {
                {
                    roleVoice = "gantan",
                    role = 10021
                },
            }
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800508_014",
            commends = {
                {
                    fadeOut = 0,
                    role = 40204,
                },
                {
                    fadeIn = 0,
                    role = 40205,
                    fadePos = "center",
                },
            },
        },
        {
            role = 10031,
            gray = "none",
            say = "story_800508_015",
            commends = {
                {
                    roleVoice = "8005",
                    role = 10031
                },
            }
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800508_016"
        },
        {
            role = 10031,
            gray = "none",
            say = "story_800508_017"
        },
        {
            role = 10032,
            gray = "none",
            say = "story_800508_018",
            commends = {
                {
                    roleVoice = "8004",
                    role = 10032
                },
            }
        },
        {
            role = 10031,
            gray = "none",
            say = "story_800508_019"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40205,
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 10031,
                    fadePos = "left_1",
                },
                {
                    fadeIn = 0.5,
                    role = 10032,
                    fadePos = "right_1",
                    state = "however",
                },
                {
                    delay = 0.7
                },
            },
        },
        {
            role = 10032,
            say = "story_800508_020",
            commends = {
                {
                    roleVoice = "8001",
                    role = 10032
                },
            }
        },
        {
            role = 10031,
            state = "smile",
            say = "story_800508_021",
            commends = {
                {
                    roleVoice = "8011",
                    role = 10031
                },
            }
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10031
                },
                {
                    fadeOut = 0.3,
                    role = 10032
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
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
