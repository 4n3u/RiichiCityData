-- CH1上

return {
    title = "story_800507_title",
    desc = "story_800507_desc",
    chapter_id = "800507",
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
            sex = 1
        },
        -- 以下NPC
        [40202] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40202",
        },
        [40203] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40203",
        },
        [40232] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40232",
        },
        [40228] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40228",
        },
        [40230] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40230",
        },
        [40103] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40103",
        },
        [40104] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40104",
        },
        [40107] = {
            model = 0,
            sex = 1,
            name = "story_role_name_800507",
            custom = "npc_40107",
        },
    },
    -- 角色ID暂用：
    -- 10031：雾切
    -- 10032：瑟蕾丝
    -- 10033：江之岛
    -- 20006：苗木
    -- 10021：小仓奏
    -- 30002：黑白熊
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
                    bgm = "bgm_nwo",
                    time = 3,
                    auto = true
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 进场结束，对话开始展开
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
                    fadePos = "right_1"
                },
                {
                    delay = 0.7
                }
            },
        },
        {
            role = 20006,
            say = "story_800507_001",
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
            role = 10021,
            state = "JINGHUANG",
            say = "story_800507_002"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 20006,
                },
                {
                    fadeOut = 0.3,
                    role = 10021
                },
                {
                    delay = 0.5
                }
            },
        },
        {
            role = 20006,
            say = "story_800507_003",
            commends = {
                {
                    fadeIn = 0.5,
                    role = 40232,
                    fadePos = "center",
                },
            },
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40232,
                },
                {
                    delay = 0.3
                }
            },
        },
        {
            role = 20006,
            say = "story_800507_004",
            commends = {
                {
                    fadeIn = 0.5,
                    role = 40202,
                    fadePos = "center",
                },
                {
                    roleVoice = "8009",
                    role = 20006
                },
            }
        },
        {
            role = 10021,
            say = "story_800507_005"
        },
        {
            role = 10032,
            say = "story_800507_006",
            commends = {
                {
                    roleVoice = "8001",
                    role = 10032
                },
            }
        },
        {
            role = 10031,
            say = "story_800507_007",
            commends = {
                {
                    roleVoice = "8005",
                    role = 10031
                },
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40202,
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
                    fadeIn = 0.5,
                    role = 10032,
                    fadePos = "right_1",
                },
                {
                    delay = 0.7
                }
            },
        },
        {
            role = 20006,
            say = "story_800507_008"
        },
        {
            role = 20006,
            say = "story_800507_009"
        },
        {
            role = 10032,
            say = "story_800507_010",
            commends = {
                {
                    roleVoice = "8010",
                    role = 10032
                },
            }
        },
        {
            role = 10031,
            say = "story_800507_011",
            commends = {
                {
                    roleVoice = "8007",
                    role = 10031
                },
            }
        },
        {
            role = 10031,
            state = "however",
            say = "story_800507_012"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10031,
                },
                {
                    fadeOut = 0.3,
                    role = 10032,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 40228,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            },
        },
        {
            role = 10031,
            state = "however",
            gray = "none",
            say = "story_800507_013",
            commends = {
                {
                    roleVoice = "8008",
                    role = 10031
                },
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40228,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10032,
                    fadePos = "right_1",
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
            role = 10032,
            state = "smile",
            say = "story_800507_014",
            commends = {
                {
                    roleVoice = "8008",
                    role = 10032
                },
            }
        },
        {
            role = 10031,
            state = "normal",
            say = "story_800507_015",
            commends = {
                {
                    roleVoice = "8008",
                    role = 10031
                },
            }
        },
        {
            role = 10031,
            state = "angry",
            say = "story_800507_016",
            commends = {
                {
                    roleVoice = "8011",
                    role = 10031
                },
            }
        },
        -- 切换场景：亮屏
        {
            commends = {
                {
                    scene = "dr_prologue_bg06",
                    transition = "blur",
                    time = 2,
                    roleOut = false
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 20006,
            say = "story_800507_017"
        },
        {
            role = 40100,
            say = "story_800507_018"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10031,
                },
                {
                    fadeOut = 0.3,
                    role = 10032,
                },
                {
                    delay = 0.5
                }
            },
        },
        {
            role = 20006,
            say = "story_800507_019",
            commends = {
                {
                    roleVoice = "8001",
                    role = 20006
                },
            }
        },
        {
            role = 40100,
            say = "story_800507_020"
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10021,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            },
        },
        {
            role = 10021,
            state = "JINGHUANG",
            say = "story_800507_021",
            commends = {
                {
                    roleVoice = "ei",
                    role = 10021
                },
            }
        },
        {
            role = 20006,
            say = "story_800507_022"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10021,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 40230,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            },
        },
        -- ERR
        {
            role = 40104,
            gray = "none",
            say = "story_800507_023"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40230,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 40104,
                    fadePos = "center",
                },
                {
                    delay = 0.5
                }
            },
        },
        {
            role = 40104,
            say = "story_800507_024"
        },
        {
            role = 40104,
            say = "story_800507_025"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40104,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 40203,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            },
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800507_026"
        },
        {
            role = 20006,
            gray = "none",
            say = "story_800507_027"
        },
        -- 切换场景：息屏
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 40203,
                },
                {
                    scene = "dr_prologue_bg05",
                    transition = "blur",
                    time = 2,
                    roleOut = false
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 10032,
                    fadePos = "right_1",
                },
                {
                    fadeIn = 0.5,
                    role = 10031,
                    fadePos = "left_1",
                },
                {
                    delay = 0.7
                }
            },
        },
        {
            role = 10032,
            say = "story_800507_028"
        },
        {
            role = 10031,
            state = "smile",
            say = "story_800507_030",
            commends = {
                {
                    roleVoice = "8007",
                    role = 10031
                },
            }
        },
        {
            role = 10031,
            state = "smile",
            say = "story_800507_031",
            commends = {
                {
                    roleVoice = "8008",
                    role = 10031
                },
            }
        },
        {
            commends = {
                {
                    role = 10032,
                    state = "angry",
                },
                {
                    delay = 0.8
                }
            },
        },
        {
            commends = {
                {
                    role = 10032,
                    state = "smile",
                },
                {
                    delay = 0.5
                }
            },
        },
        {
            role = 20006,
            say = "story_800507_032",
        },
        {
            role = 10032,
            say = "story_800507_033",
            commends = {
                {
                    roleVoice = "8004",
                    role = 10032
                },
            }
        },
        {
            role = 10032,
            say = "story_800507_034",
            commends = {
                {
                    roleVoice = "8005",
                    role = 10032
                },
            }
        },
        {
            role = 10031,
            state = "normal",
            say = "story_800507_035",
        },
        {
            commends = {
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
            say = "story_800507_036"
        },
        {
            role = 20006,
            say = "story_800507_037"
        },
        {
            role = 20006,
            say = "story_800507_038"
        },
        {
            role = 20006,
            say = "story_800507_039"
        },
        {
            role = 20006,
            say = "story_800507_040"
        },
        {
            role = 20006,
            say = "story_800507_041"
        },
        {
            role = 20006,
            say = "story_800507_042"
        },
        {
            role = 20006,
            say = "story_800507_043"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 20006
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
