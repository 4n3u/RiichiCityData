-- CH1上

return {
    title = "story_800505_title",
    desc = "story_800505_desc",
    chapter_id = "800505",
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
        -- 以下NPC
        [40202] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40202",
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
        -- 角色入场：苗木、瑟蕾丝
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
                    role = 10032,
                    fadePos = "right_1",
                },
                {
                    delay = 0.7
                }
            },
        },
        -- 进场结束,对话开始展开
        {
            role = 20006,
            say = "story_800505_001",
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
            state = "normal",
            say = "story_800505_002"
        },
        {
            role = 20006,
            state = "normal",
            say = "story_800505_003"
        },
        {
            role = 20006,
            state = "angry",
            say = "story_800505_004",
            commends = {
                {
                    roleVoice = "8009",
                    role = 20006
                },
            }
        },
        {
            role = 10032,
            state = "however",
            say = "story_800505_005",
            commends = {
                {
                    roleVoice = "8004",
                    role = 10032
                },
            }
        },
        -- 苗木切换成雾切
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 20006,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10031,
                    fadePos = "left_1",
                },
                {
                    delay = 0.5
                }
            },
        },
        {
            role = 10031,
            say = "story_800505_006",
            commends = {
                {
                    roleVoice = "8005",
                    role = 10031
                },
            }
        },
        {
            role = 20006,
            say = "story_800505_007"
        },
        {
            role = 10031,
            say = "story_800505_008"
        },
        {
            role = 10032,
            say = "story_800505_009"
        },
        {
            role = 10031,
            say = "story_800505_010",
            commends = {
                {
                    roleVoice = "8008",
                    role = 10031
                },
            }
        },
        {
            role = 10032,
            state = "smile",
            say = "story_800505_011",
            commends = {
                {
                    roleVoice = "8008",
                    role = 10032
                },
            }
        },
        {
            role = 10032,
            state = "smile",
            say = "story_800505_012",
            commends = {
                {
                    roleVoice = "8011",
                    role = 10032
                },
            }    
        },
        -- 角色切换，苗木一人
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10032,
                },
                {
                    fadeOut = 0.3,
                    role = 10031,
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 20006,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 20006,
            say = "story_800505_013"
        },
        {
            role = 20006,
            say = "story_800505_014"
        },
        -- 角色都不出场，切换成插图
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 20006
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 40202,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            },
        },
        {
            role = 20006,
            say = "story_800505_015",
            gray = "none"
        },
        {
            role = 20006,
            say = "story_800505_016",
            gray = "none"
        },
        {
            role = 20006,
            say = "story_800505_017",
            gray = "none"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 1.5,
                    role = 40202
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
