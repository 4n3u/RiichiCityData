-- CH1上

return {
    title = "story_800509_title",
    desc = "story_800509_desc",
    chapter_id = "800509",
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
        [40206] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40206",
        },
        [40207] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40207",
        },
        [40208] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40208",
        },
        [40209] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40209",
        },
        [40210] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40210",
        },
        [40229] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40229",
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
                    delay = 0.7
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
                    role = 40206,
                    fadePos = "center",
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 20006,
            say = "story_800509_001",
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
            gray = "none",
            say = "story_800509_002",
            commends = {
                {
                    roleVoice = "8009",
                    role = 20006
                },
            }
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800509_003"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40206,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10031,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            },
        },
        {
            role = 10031,
            say = "story_800509_004",
            commends = {
                {
                    roleVoice = "8010",
                    role = 10031
                },
            }
        },
        {
            role = 20006,
            say = "story_800509_005"
        },
        {
            role = 10031,
            say = "story_800509_006",
            commends = {
                {
                    roleVoice = "8008",
                    role = 10031
                },
            }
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
                    role = 40207,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            },
        },
        {
            role = 10032,
            gray = "none",
            say = "story_800509_007",
            commends = {
                {
                    roleVoice = "8008",
                    role = 10032
                },
            }
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800509_008"
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800509_009"
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800509_010"
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800509_011"
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800509_012"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40207,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10031,
                    fadePos = "center",
                },
                {
                    delay = 0.5
                }
            },
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800509_013"
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800509_014"
        },
        {
            role = 10031,
            state = "smile",
            say = "story_800509_015"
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
                    role = 40208,
                    fadePos = "center",
                },
                {
                    delay = 0.5
                },
            },
        },
        {
            role = 10031,
            gray = "none",
            say = "story_800509_016"
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800509_017"
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800509_018"
        },
        {
            role = 10021,
            gray = "none",
            say = "story_800509_019",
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
            say = "story_800509_020"
        },
        {
            role = 10032,
            gray = "none",
            say = "story_800509_021",
            commends = {
                {
                    roleVoice = "8010",
                    role = 10032
                },
            }
        },
        {
            role = 10032,
            gray = "none",
            say = "story_800509_022"
        },
        {
            role = 10032,
            gray = "none",
            say = "story_800509_023"
        },
        {
            role = 10032,
            gray = "none",
            say = "story_800509_024"
        },
        {
            role = 10031,
            gray = "none",
            say = "story_800509_025",
            commends = {
                {
                    roleVoice = "8004",
                    role = 10031
                },
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40208,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10031,
                    fadePos = "center",
                },
                {
                    delay = 0.5
                }
            },
        },
        {
            role = 10031,
            say = "story_800509_026"
        },
        {
            role = 10031,
            state = "normal",
            say = "story_800509_027"
        },
        {
            role = 10031,
            say = "story_800509_028"
        },
        {
            role = 10031,
            say = "story_800509_029"
        },
        {
            role = 20006,
            say = "story_800509_030"
        },
        {
            role = 20006,
            say = "story_800509_031",
            commends = {
                {
                    roleVoice = "8006",
                    role = 20006
                },
            }
        },
        {
            role = 20006,
            say = "story_800509_032"
        },
        {
            role = 10032,
            say = "story_800509_033"
        },
        {
            role = 10021,
            say = "story_800509_034",
            commends = {
                {
                    roleVoice = "nandaoshuo",
                    role = 10021
                },
            }
        },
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
                    role = 10031,
                    fadePos = "center",
                },
                {
                    delay = 0.5
                }
            },
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800509_035"
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800509_036"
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
                    role = 40209,
                    fadePos = "center",
                },
                {
                    delay = 0.5
                },
            },
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800509_037"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40209,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10031,
                    fadePos = "left_2",
                },
                {
                    fadeIn = 0.5,
                    role = 10021,
                    fadePos = "right_2",
                    state = "JINGHUANG",
                },
                {
                    fadeIn = 0.5,
                    role = 10032,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.7
                },
            },
        },
        {
            role = 10021,
            say = "story_800509_038"
        },
        {
            role = 10031,
            say = "story_800509_039"
        },
        {
            role = 10021,
            say = "story_800509_040",
            commends = {
                {
                    roleVoice = "kending",
                    role = 10021
                },
            }
        },
        {
            role = 10032,
            say = "story_800509_041"
        },
        {
            role = 10031,
            say = "story_800509_042"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10021
                },
                {
                    fadeOut = 0.3,
                    role = 10032
                },
                {
                    fadeOut = 0.3,
                    role = 10031
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 20006,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 20006,
            say = "story_800509_043"
        },
        {
            role = 20006,
            say = "story_800509_044"
        },
        {
            role = 20006,
            say = "story_800509_045"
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
