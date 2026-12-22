return {
    -- 第二章

    -- 角色列表：
    -- 0:旁白
    -- 10001:清美:role_name_10001
    -- 20004:一气:role_name_20004
    -- 10003:东方凪:role_name_10003
    -- 199991:狼:ACT_WV_MONSTER_001 (未出现，仅备忘)
    -- 199992:???(阴影状态下的东方):ACT_WV_MONSTER_006

    -- 各角色的表情如下:
    -- 清美的表情(state):
    -- 01:正常——normal
    -- 02:高兴——happy
    -- 03:惊讶——amazed
    -- 04:认真——conscientious
    -- 05:生气——angry

    -- 不二一气的表情(state):
    -- 01:正常——normal
    -- 02:惊讶——amazed
    -- 03:流汗——sweat
    -- 04:高兴——happy
    -- 05:疑惑——uncertain

    -- 东方的表情(state):
    -- 01:正常——normal
    -- 02:惊讶——amazed
    -- 03:冷漠——cold
    -- 04:生气——angry
    -- 05:高兴——happy


    -- 标题:愤怒的魔法师
    title = "ACT_WV_PLOT2_TITLE",
    -- 描述:魔法师 - 东方凪拦住了队伍？她的目的是？是一色清美？！
    desc = "ACT_WV_PLOT2_DESC",
    -- 封面背景:森林
    coverBG = 1,
    -- 封面角色:东方
    coverRole = {10003},

    chapter_id = "800002",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Controller = "WhiteLoverCtrl",

    Actors = {
        [10001] = {
            role_id = 10001,
            name = "role_name_10001",
            sex = 1,
            scale = {x = 1,y = 1},
            custom = "npc_50011",
            offset = {x = -80, y = 100}
        },
        [10003] = {
            role_id = 10003,
            name = "role_name_10003",
            sex = 1,
            scale = {x = 1,y = 1},
            custom = "npc_50012",
            offset = {x = -80, y = 100}
        },
        [1000301] = {
            role_id = 10003,
            name = "role_name_10003",
            sex = 1,
            scale = {x = 1,y = 1},
            custom = "npc_50012",
            offset = {x = -230, y = 100}
        },
        [20004] = {
            role_id = 20004,
            name = "role_name_20004",
            sex = 2,
            scale = {x = 1,y = 1},
            custom = "npc_50017",
            offset = {x = -80, y = 100}
        },
        [2000401] = {
            role_id = 20004,
            name = "role_name_20004",
            sex = 2,
            scale = {x = 1,y = 1},
            custom = "npc_50017",
            offset = {x = -230, y = 100}
        },
        [199991] = {
            role_id = 199991,
            name = "ACT_WV_MONSTER_001",
            sex = 1,
            scale = {x = 0.8,y = 0.8},
            custom = "npc_50020_1",
            offset = {x = -80, y = 150}
        }
    },

    StoryStart = {
        -- 无角色,
        {
            commends = {
                {
                    pauseBgm = true
                },
                {
                    scene = "bg_8000_1",
                    transition = "blur",
                    time = 3
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    setSayDialog = "WhiteLoverSayDialog",
                },
                {
                    setOptionsDialog = "WhiteLoverOptionsDialog",
                },
                {
                    delay = 3
                },
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT2_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    bgm = "bgm_fantasy",
                    time = 1.5
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT2_002"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT2_003"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT2_004"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT2_005A"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT2_005B"
        },
        -- 清美和不二一气
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "left_1",
                    state = "conscientious",
                },
                {
                    fadeIn = 0.5,
                    role = 2000401,
                    fadePos = "right_1",
                    flipX = -1,
                    state = "normal",
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT2_006",
            state = "conscientious",
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT2_007",
            state = "happy",
        },
        {
            role = 2000401,
            say = "ACT_WV_PLOT2_008",
            state = "happy",
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT2_009",
            state = "happy",
        },
        {
            role = 2000401,
            say = "ACT_WV_PLOT2_010",
            state = "normal",
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT2_011",
            state = "happy",
        },
        {
            role = 2000401,
            say = "ACT_WV_PLOT2_012",
            state = "amazed",
        },
        {
            role = 2000401,
            say = "ACT_WV_PLOT2_013A",
            state = "amazed",
        },
        {
            role = 2000401,
            say = "ACT_WV_PLOT2_013B",
            state = "amazed",
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT2_014A",
            state = "amazed",
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT2_014B",
            state = "amazed",
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT2_015",
            sayRoleName = "story_role_name_0",
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT2_016",
            state = "amazed",
        },
        -- 阴影东方居中
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001,
                },
                {
                    fadeOut = 0.3,
                    role = 2000401,
                },
                {
                    delay = 0.3,
                },
                {
                    fadeIn = 0.3,
                    role = 1000301,
                    fadePos = "center",
                    state = "angry",
                    flipX = -1
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT2_017",
            sayRoleName = "role_name_10003"
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT2_018",
            fontSize = 48,
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
            }
        },
        -- 清美和东方
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10001,
                    fadePos = "left_4"
                },
                {
                    fadeIn = 0,
                    role = 20004,
                    fadePos = "left_4",
                    state = "amazed"
                },
                {
                    move = "left_2",
                    role = 20004,
                    time = 0.5
                },
                {
                    move = "left_1",
                    role = 10001,
                    time = 0.5
                },
                {
                    move = "right_1",
                    role = 1000301,
                    time = 0.5
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT2_019",
            fontSize = 48,
            state = "angry",
        },
        {
            role = 0,
            say = "ACT_WV_PLOT2_020",
            fontSize = 36
        },
        {
            role = 0,
            say = "ACT_WV_PLOT2_021",
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    filter = "white",
                    color = {255,255,255,1},
                    layer = "forward",
                    time = 0.3
                },
                {
                    delay = 0.3
                },
                {
                    filter = "",
                    time = 0.3
                },
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT2_022",
            state = "angry",
        },
        {
            menu = {
                {
                    text = "ACT_WV_PLOT2_023",
                    jump = "Story_Ep1_Option_A"
                },
            }
        },
    },
    -------------- 故事1的选项A --------------
    Story_Ep1_Option_A = {
        {
            role = 10001,
            say = "ACT_WV_PLOT2_024",
            state = "amazed"
        },
        {
            jump = "StoryEnd"
        }
    },
    -------------- 故事2 --------------
    StoryEnd = {
        -- 一色清美与东方
        {
            role = 10001,
            say = "ACT_WV_PLOT2_025",
            state = "angry"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT2_026",
            state = "conscientious"
        },
        -- 不二一气与东方
        {
            role = 20004,
            say = "ACT_WV_PLOT2_027",
            state = "amazed",
        },
        -- 一色清美与东方
        {
            role = 1000301,
            say = "ACT_WV_PLOT2_028",
            state = "cold",
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT2_029",
            state = "cold"
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT2_030",
            state = "cold"
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT2_031",
            state = "cold"
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT2_032",
            state = "cold"
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT2_033",
            state = "angry"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT2_034",
            state = "amazed"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT2_035",
            state = "amazed"
        },
        -- 不二一气与东方
        {
            role = 20004,
            say = "ACT_WV_PLOT2_036",
            state = "normal",
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT2_037",
            state = "happy"
        },
        -- 一色清美与东方
        {
            role = 10001,
            say = "ACT_WV_PLOT2_038",
            state = "conscientious",
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT2_039",
            state = "conscientious"
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT2_040",
            state = "cold"
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT2_041",
            state = "cold"
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT2_042",
            state = "cold"
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT2_043",
            state = "cold"
        },
        -- 不二一气与东方
        {
            role = 20004,
            say = "ACT_WV_PLOT2_044A",
            state = "normal",
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT2_044B",
            state = "normal"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT2_045",
            state = "happy"
        },
        -- 一色清美与东方
        {
            role = 10001,
            say = "ACT_WV_PLOT2_046A",
            state = "conscientious",
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT2_046B",
            state = "conscientious"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT2_047A",
            state = "conscientious"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT2_047B",
            state = "conscientious"
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT2_048",
            state = "angry"
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT2_049",
            state = "angry"
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT2_050",
            state = "angry"
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT2_051",
            state = "angry"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT2_052",
            state = "conscientious"
        },
        -- 不二一气与东方
        {
            role = 20004,
            say = "ACT_WV_PLOT2_053A",
            state = "normal",
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT2_053B",
            state = "normal"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT2_054",
            state = "happy"
        },
        -- 一色清美与东方
        {
            role = 10001,
            say = "ACT_WV_PLOT2_055",
            state = "angry",
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT2_056",
            state = "cold",
            commends = {
                {
                    pauseBgm = true,
                    time = 0
                }
            }
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT2_057A",
            state = "cold",
            commends = {
                {
                    bgm = "bgm_battle",
                    time = 2
                }
            }
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT2_057B",
            state = "cold"
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT2_058A",
            state = "cold"
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT2_058B",
            state = "cold"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT2_059",
            state = "conscientious"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT2_060",
            state = "conscientious"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT2_061",
            state = "conscientious"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT2_062",
            state = "conscientious"
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT2_063",
            state = "cold"
        },
        -- 不二一气与东方
        {
            role = 20004,
            say = "ACT_WV_PLOT2_064",
            state = "normal",
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT2_065",
            state = "cold"
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT2_066",
            state = "angry",
            commends = {
                {
                    action = "shake",
                    role = 1000301,
                    time = 0.3,
                    count = 10
                }
            }
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001
                },
                {
                    fadeOut = 0.3,
                    role = 20004
                },
                {
                    fadeOut = 0.3,
                    role = 1000301
                },
                {
                    pauseBgm = true,
                    time = 1.5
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
    },
}
