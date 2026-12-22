-- CH1上

return {
    title = "story_800510_title",
    desc = "story_800510_desc",
    chapter_id = "800510",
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
        },
        [40211] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40211", -- status_01
        },
        [40212] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40212", -- status_01
        },
        [40213] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40213", -- status_01
        },
        [40214] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40214", -- status_01
        },
        [40215] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40215", -- status_01
        },
        [40216] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40216", -- status_01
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
                    role = 10031,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10031,
            say = "story_800510_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
            },
        },
        {
            role = 20006,
            say = "story_800510_002"
        },
        -- mark
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10031,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 40211,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                },
            },
        },
        {
            role = 20006,
            say = "story_800510_003",
            gray = "none"
        },
        {
            role = 20006,
            say = "story_800510_004",
            gray = "none"
        },
        {
            role = 20006,
            say = "story_800510_005",
            gray = "none"
        },
        -- mark
        {
            role = 20006,
            say = "story_800510_006",
            gray = "none",
            commends = {
                {
                    fadeOut = 0,
                    role = 40211,
                },
                {
                    fadeIn = 0,
                    role = 40212,
                    fadePos = "center",
                },
            },
        },
        -- mark
        {
            role = 10021,
            say = "story_800510_007",
            commends = {
                {
                    fadeOut = 0,
                    role = 40212,
                },
                {
                    fadeIn = 0,
                    role = 40213,
                    fadePos = "center",
                },
                {
                    roleVoice = "kunao",
                    role = 10021
                },
            },
        },
        {
            role = 20006,
            say = "story_800510_008"
        },
        {
            role = 20006,
            say = "story_800510_009"
        },
        {
            role = 10032,
            say = "story_800510_010",
            commends = {
                {
                    roleVoice = "8004",
                    role = 10032
                },
            }
        },
        {
            role = 10031,
            say = "story_800510_011"
        },
        {
            role = 10031,
            say = "story_800510_012"
        },
        {
            role = 10031,
            say = "story_800510_013"
        },
        -- mark
        {
            role = 10021,
            say = "story_800510_014",
            commends = {
                {
                    fadeOut = 0,
                    role = 40213,
                },
                {
                    fadeIn = 0,
                    role = 40214,
                    fadePos = "center",
                },
                {
                    roleVoice = "e",
                    role = 10021
                },
            },
        },
        -- mark
        {
            commends = {
                {
                    fadeOut = 0,
                    role = 40214,
                },
                {
                    fadeIn = 0,
                    role = 40215,
                    fadePos = "center",
                },
            },
        },
        -- mark
        {
            role = 20006,
            say = "story_800510_015",
            commends = {
                {
                    fadeOut = 0,
                    role = 40215,
                },
                {
                    fadeIn = 0,
                    role = 40216,
                    fadePos = "center",
                },
            },
        },
        {
            role = 10032,
            say = "story_800510_016",
            commends = {
                {
                    roleVoice = "8005",
                    role = 10032
                },
            }
        },
        {
            role = 20006,
            say = "story_800510_017",
            commends = {
                {
                    roleVoice = "8002",
                    role = 20006
                },
            }
        },
        {
            role = 10032,
            say = "story_800510_018",
            commends = {
                {
                    roleVoice = "8002",
                    role = 10032
                },
            }
        },
        {
            role = 10032,
            say = "story_800510_019"
        },
        {
            role = 20006,
            say = "story_800510_020"
        },
        -- mark
        {
            role = 20006,
            say = "story_800510_021",
            commends = {
                {
                    fadeOut = 0,
                    role = 40216,
                },
            },
        },
        {
            role = 20006,
            say = "story_800510_022"
        },
        -- 切换场景：息屏
        {
            commends = {
                {
                    scene = "bg_black",
                    transition = "black",
                    time = 1,
                    roleOut = false
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 20006,
            say = "story_800510_023",
        },
        {
            role = 20006,
            say = "story_800510_024"
        },
        {
            role = 20006,
            say = "story_800510_025"
        },
        {
            role = 20006,
            say = "story_800510_026"
        },
        {
            commends = {
                {
                    scene = "dr_prologue_bg05",
                    transition = "black",
                    time = 1,
                    roleOut = false
                },
                {
                    delay = 1
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10031,
                    fadePos = "center",
                },
                {
                    delay = 0.7,
                }
            },
        },
        {
            role = 10031,
            say = "story_800510_027"
        },
        {
            role = 10031,
            say = "story_800510_028"
        },
        {
            role = 10031,
            say = "story_800510_029"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10031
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
