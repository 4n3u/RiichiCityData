-- CH1上

return {
    title = "story_800511_title",
    desc = "story_800511_desc",
    chapter_id = "800511",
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
        [40104] = {
            model = 0,
            name = "story_role_name_800507", -- 黑白熊
            custom = "npc_40104",
        },
        [40216] = {
            model = 0,
            name = "story_role_name_800507", -- 黑白熊
            custom = "npc_40216",
        },
        [40217] = {
            model = 0,
            name = "story_role_name_800507", -- 黑白熊
            custom = "npc_40217",
        },
        [40218] = {
            model = 0,
            name = "story_role_name_800507", -- 黑白熊
            custom = "npc_40218",
        },
        [40219] = {
            model = 0,
            name = "story_role_name_800507", -- 黑白熊
            custom = "npc_40219",
        },
        [40220] = {
            model = 0,
            name = "story_role_name_800507", -- 黑白熊
            custom = "npc_40220",
        },
        [40221] = {
            model = 0,
            name = "story_role_name_800507", -- 黑白熊
            custom = "npc_40221",
        },
        [40222] = {
            model = 0,
            name = "story_role_name_800507", -- 黑白熊
            custom = "npc_40222",
        },
        [40223] = {
            model = 0,
            name = "story_role_name_800507", -- 黑白熊
            custom = "npc_40223",
        },
        [40224] = {
            model = 0,
            name = "story_role_name_800507", -- 黑白熊
            custom = "npc_40224",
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
        -- 进场结束,对话开始展开
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 40216,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 20006,
            say = "story_800511_001",
            gray = "none",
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
            say = "story_800511_002",
            gray = "none",
        },
        {
            role = 20006,
            say = "story_800511_003",
            gray = "none",
        },
        {
            role = 20006,
            say = "story_800511_004",
            gray = "none",
            commends = {
                {
                    roleVoice = "8009",
                    role = 20006
                },
                {
                    fadeOut = 0,
                    role = 40216,
                },
                {
                    fadeIn = 0,
                    role = 40217,
                    fadePos = "center",
                },
            },
        },
        {
            role = 20006,
            say = "story_800511_005",
            gray = "none",
        },
        {
            role = 20006,
            say = "story_800511_006",
            gray = "none",
        },
        {
            role = 20006,
            say = "story_800511_007",
            gray = "none",
            commends = {
                {
                    roleVoice = "8006",
                    role = 20006
                },
            }
        },
        {
            role = 20006,
            say = "story_800511_008",
            gray = "none",
        },
        {
            role = 20006,
            say = "story_800511_009",
            gray = "none",
        },
        -- mark
        {
            role = 20006,
            say = "story_800511_010",
            commends = {
                {
                    fadeOut = 0,
                    role = 40217,
                },
                {
                    fadeIn = 0,
                    role = 40218,
                    fadePos = "center",
                },
            },
        },
        -- mark
        {
            role = 20006,
            say = "story_800511_011",
            commends = {
                {
                    fadeOut = 0,
                    role = 40218,
                },
                {
                    fadeIn = 0,
                    role = 40219,
                    fadePos = "center",
                },
            },
        },
        -- mark
        {
            role = 20006,
            say = "story_800511_012",
            commends = {
                {
                    fadeOut = 0,
                    role = 40219,
                },
                {
                    fadeIn = 0,
                    role = 40221,
                    fadePos = "center",
                },
            },
        },
        {
            role = 20006,
            say = "story_800511_013",
            commends = {
                {
                    fadeOut = 0,
                    role = 40221,
                },
                {
                    fadeIn = 0,
                    role = 40223,
                    fadePos = "center",
                },
            },
        },
        {
            role = 20006,
            say = "story_800511_014",
            commends = {
                {
                    fadeOut = 0,
                    role = 40223,
                },
                {
                    fadeIn = 0,
                    role = 40224,
                    fadePos = "center",
                },
                {
                    roleVoice = "8011",
                    role = 20006
                },
            },
        },
        {
            role = 10031,
            say = "story_800511_015"
        },
        {
            role = 10032,
            say = "story_800511_016",
            commends = {
                {
                    roleVoice = "8004",
                    role = 10032
                },
            }
        },
        {
            role = 20006,
            say = "story_800511_017",
            commends = {
                {
                    roleVoice = "8011",
                    role = 20006
                },
            }
        },
        {
            role = 20006,
            say = "story_800511_018"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40224,
                },
                {
                    scene = "dr_prologue_bg06",
                    transition = "blur",
                    time = 1,
                    roleOut = false
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 20006,
            say = "story_800511_019"
        },
        {
            role = 40104,
            say = "story_800511_020"
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 20006,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 20006,
            say = "story_800511_021"
        },
        {
            role = 20006,
            say = "story_800511_022"
        },
        {
            role = 20006,
            say = "story_800511_023"
        },
        {
            role = 20006,
            say = "story_800511_024"
        },
        {
            role = 20006,
            say = "story_800511_025"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 20006,
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 10021,
                    state = "angry",
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 20006,
            say = "story_800511_026",
            gray = "none"
        },
        {
            role = 20006,
            say = "story_800511_027",
            gray = "none"
        },
        {
            role = 20006,
            say = "story_800511_028",
            gray = "none"
        },
        {
            role = 20006,
            say = "story_800511_029",
            gray = "none"
        },
        {
            role = 20006,
            say = "story_800511_030",
            gray = "none"
        },
        {
            role = 20006,
            say = "story_800511_031",
            gray = "none"
        },
        -- 做一个黑屏的退场
        {
            commends = {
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
