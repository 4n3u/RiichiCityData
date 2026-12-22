return {
    -- 第三章

    -- 角色列表：
    -- 0:旁白
    -- 10001:清美:role_name_10001
    -- 20004:一气:role_name_20004
    -- 10003:东方凪:role_name_10003
    -- 199991:狼:ACT_WV_MONSTER_001 (未出现，仅备忘)
    -- 199992:???(阴影状态下的东方):ACT_WV_MONSTER_006 (未出现，仅备忘)
    -- 199993 :???(阴影状态下的湖中仙女):ACT_WV_MONSTER_006 (与199994共享表情)
    -- 199994:湖中仙女:ACT_WV_MONSTER_005 (实际上就是白羽飞鸟)
    -- 199995:飞龙:ACT_WV_MONSTER_002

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

    -- 湖中仙女的表情(state):
    -- 01:正常——normal
    -- 02:认真——conscientious
    -- 03:屑笑——happy

    title = "ACT_WV_PLOT3_TITLE",
    desc = "ACT_WV_PLOT3_DESC",
    coverBG = 1,
    coverRole = {10003},

    chapter_id = "800003",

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
        [1000302] = {
            role_id = 10003,
            name = "role_name_10003",
            sex = 1,
            scale = {x = 1,y = 1},
            custom = "npc_50012_X",
            offset = {x = -80, y = 100}
        },
        [1000303] = {
            role_id = 10003,
            name = "role_name_10003",
            sex = 1,
            scale = {x = 1,y = 1},
            custom = "npc_50012_X",
            offset = {x = -230, y = 100}
        },
        [10013] = {
            role_id = 10013,
            name = "ACT_WV_MONSTER_005",
            sex = 1,
            scale = {x = 1,y = 1},
            custom = "npc_50016",
            offset = {x = -80, y = 100}
        },
        [1001301] = {
            role_id = 10013,
            name = "ACT_WV_MONSTER_005",
            sex = 1,
            scale = {x = 1,y = 1},
            custom = "npc_50016",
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
        },
        [199995] = {
            role_id = 199995,
            name = "ACT_WV_MONSTER_002",
            sex = 2,
            scale = {x = 1, y = 1},
            custom = "npc_50021_1",
            offset = {x = -80,y = 150}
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
            say = "ACT_WV_PLOT3_001",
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
            say = "ACT_WV_PLOT3_002"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT3_003"
        },
        -- 一色清美与东方
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "left_1",
                    state = "happy"
                },
                {
                    fadeIn = 0.5,
                    fadePos = "right_1",
                    role = 1000301,
                    flipX = -1,
                    state = "angry"
                },
                {
                    fadeIn = 0.5,
                    role = 20004,
                    fadePos = "left_2",
                    state = "normal"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT3_004",
            state = "angry",
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT3_005",
            state = "angry"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT3_006A",
            state = "happy"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT3_006B",
            state = "happy"
        },
        -- 不二一气与东方
        {
            role = 20004,
            say = "ACT_WV_PLOT3_007",
            state = "normal",
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT3_008",
            state = "normal"
        },
        -- 一色清美与东方
        {
            role = 1000301,
            say = "ACT_WV_PLOT3_009",
            state = "cold",
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT3_010A",
            state = "cold"
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT3_010B",
            state = "cold"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT3_011",
            state = "conscientious"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT3_012"
        },
        -- 服装摩擦音效mark
        {
            commends = {
                {
                    soundEffect = "se_swish"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT3_013",
            state = "cold"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT3_014",
            state = "conscientious"
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT3_015",
            state = "angry"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT3_016",
            state = "amazed"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT3_017",
            state = "normal"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT3_018",
            state = "normal"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT3_019",
            state = "normal"
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT3_020",
            state = "cold"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT3_021",
            state = "amazed"
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT3_022",
            state = "cold"
        },
        -- 猫头鹰抢走法杖，摄像机抖动
        {
            role = 0,
            say = "ACT_WV_PLOT3_023",
            commends = {
                {
                    cameraShake = true,
                    count = 10,
                    time = 0.3
                },
                {
                    fadeOut = 0,
                    role = 1000301
                },
                {
                    fadeIn = 0,
                    role = 1000303,
                    fadePos = "right_1",
                    state = "amazed",
                    flipX = -1
                },
            }
        },
        -- 此处东方的立绘是没有法杖的
        {
            role = 1000303,
            say = "ACT_WV_PLOT3_024",
            state = "amazed"
        },
        -- 此处东方的立绘是没有法杖的
        {
            role = 1000303,
            say = "ACT_WV_PLOT3_025",
            state = "amazed"
        },
        -- 不二一气与东方
        {
            role = 20004,
            say = "ACT_WV_PLOT3_026",
            state = "amazed",
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT3_027",
            state = "amazed"
        },
        -- 一色清美与东方
        {
            role = 10001,
            say = "ACT_WV_PLOT3_028",
            state = "angry",
        },
        -- 此处东方的立绘是没有法杖的
        {
            role = 1000303,
            say = "ACT_WV_PLOT3_029",
            state = "amazed"
        },
        {
            menu = {
                {
                    text = "ACT_WV_PLOT3_030",
                    jump = "Story_Ep2"
                }
            }
        }
    },
    Story_Ep2 = {
        -- 此处东方的立绘是没有法杖的
        {
            role = 1000303,
            say = "ACT_WV_PLOT3_031",
            state = "amazed"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT3_032",
            state = "amazed"
        },
        -- 不二一气与东方
        {
            role = 20004,
            say = "ACT_WV_PLOT3_033A",
            state = "happy",
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT3_033B",
            state = "happy"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT3_034A",
        },
        {
            role = 0,
            say = "ACT_WV_PLOT3_034B",
        },
        -- 此处东方的立绘是没有法杖的
        {
            role = 1000303,
            say = "ACT_WV_PLOT3_035",
            state = "cold"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT3_036A",
            state = "sweat"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT3_036B",
            state = "sweat"
        },
        {
            role = 1000303,
            say = "ACT_WV_PLOT3_037",
            state = "cold"
        },
        -- 一色清美与东方
        {
            role = 10001,
            say = "ACT_WV_PLOT3_038",
            state = "conscientious",
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT3_039",
            state = "happy"
        },
        {
            role = 1000303,
            say = "ACT_WV_PLOT3_040A",
            state = "normal"
        },
        {
            role = 1000303,
            say = "ACT_WV_PLOT3_040B",
            state = "normal"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT3_041",
            state = "happy"
        },
        -- 不二一气与东方
        {
            role = 20004,
            say = "ACT_WV_PLOT3_042",
            state = "sweat",
        },
        {
            role = 0,
            say = "ACT_WV_PLOT3_043",
        },
        -- 阴影状态下的湖中仙女 居中
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 20004
                },
                {
                    fadeOut = 0.3,
                    role = 10001,
                },
                {
                    fadeOut = 0.3,
                    role = 1000303
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 1001301,
                    flipX = -1,
                    fadePos = "center",
                    state = "normal"
                }
            }
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT3_044",
            sayRoleName = "ACT_WV_MONSTER_006"
        },
        {
            menu = {
                {
                    text = "ACT_WV_PLOT3_045",
                    jump = "Story_Ep2_Option_A"
                },
                {
                    text = "ACT_WV_PLOT3_047",
                    jump = "Story_Ep2_Option_B"
                }
            }
        }
    },
    Story_Ep2_Option_A = {
        {
            role = 1001301,
            say = "ACT_WV_PLOT3_046",
            state = "normal"
        },
        {
            jump = "StoryEnd"
        }
    },
    Story_Ep2_Option_B = {
        {
            role = 1001301,
            say = "ACT_WV_PLOT3_048",
            state = "normal"
        },
        {
            jump = "StoryEnd"
        }
    },
    StoryEnd = {
        {
            role = 0,
            say = "ACT_WV_PLOT3_049"
        },
        -- 不二一气与湖中仙女
        {
            role = 1001301,
            say = "ACT_WV_PLOT3_050",
            sayRoleName = "ACT_WV_MONSTER_005",
            state = "normal",
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT3_051",
            state = "sweat"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT3_052",
            state = "happy",
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT3_053",
            state = "amazed",
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT3_054",
            state = "normal",
        },
        {
            role = 0,
            say = "ACT_WV_PLOT3_055A",
        },
        {
            role = 0,
            say = "ACT_WV_PLOT3_055B",
        },
        {
            role = 0,
            say = "ACT_WV_PLOT3_056",
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT3_057",
            state = "normal"
        },
        -- 东方居中
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1001301
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 1000302,
                    fadePos = "center",
                    state = "cold",
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 1000302,
            say = "ACT_WV_PLOT3_058",
            state = "cold",
        },
        -- 不二一气居中
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1000302
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 20004,
                    fadePos = "center",
                    state = "happy",
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT3_059",
            state = "happy",
        },
        {
            role = 1000302,
            say = "ACT_WV_PLOT3_060",
            state = "amazed",
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT3_061",
            state = "amazed",
        },
        -- 东方居中
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 20004
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 1001301,
                    fadePos = "center",
                    state = "normal",
                },
                {
                    delay = 0.3
                }
            }
        },
        -- 湖中仙女居中
        {
            role = 1001301,
            say = "ACT_WV_PLOT3_062",
            state = "normal",
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT3_063",
            state = "normal"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT3_064",
            state = "happy"
        },
        {
            role = 1000302,
            say = "ACT_WV_PLOT3_065",
            state = "amazed",
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT3_066",
            state = "happy"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT3_067",
            state = "happy"
        },
        -- 飞龙居中
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1001301
                },
                {
                    delay = 0.3,
                },
                {
                    fadeIn = 0.3,
                    role = 199995,
                    fadePos = "center"
                },
                {
                    pauseBgm = true,
                    time = 0
                },
                {
                    delay = 0.3
                },
            }
        },
        {
            role = 199995,
            say = "ACT_WV_PLOT3_068",
            fontSize = 48,
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    bgm = "bgm_battle",
                    time = 1
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 199995,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10001,
                    fadePos = "right_1",
                    state = "angry"
                },
                {
                    fadeIn = 0.3,
                    role = 20004,
                    fadePos = "center",
                    state = "amazed"
                },
                {
                    fadeIn = 0.3,
                    role = 1000302,
                    fadePos = "left_1",
                    state = "amazed",
                    time = 0.3
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 一色清美
        {
            role = 10001,
            say = "ACT_WV_PLOT3_069",
            state = "angry",
            fontSize = 36
        },
        -- 东方
        {
            role = 1000302,
            say = "ACT_WV_PLOT3_070",
            state = "amazed",
        },
        -- 不二一气
        {
            role = 20004,
            say = "ACT_WV_PLOT3_071",
            state = "sweat",
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT3_072A",
            state = "happy"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT3_072B",
            state = "happy"
        },
        -- 一色清美
        {
            role = 10001,
            say = "ACT_WV_PLOT3_073",
            state = "conscientious",
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT3_074",
            state = "conscientious"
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
                    role = 1000302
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
