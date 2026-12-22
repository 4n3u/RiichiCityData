return {
    -- 第六章
    -- 角色列表：
    -- 0:旁白
    -- 10001:清美:role_name_10001
    -- 20004:一气:role_name_20004
    -- 10003:东方凪:role_name_10003
    -- 10010:深濑爱丽丝:role_name_10010
    -- 10011:梅妮亚:role_name_10011

    -- 199998:阴影状态下的魔王:ACT_WV_MONSTER_006
    -- 199999:魔王:ACT_WV_MONSTER_005   --199999
    -- 199981:东方兔(实际上就是东方) :role_name_10003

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

    -- 梅妮亚的表情(state):
    -- 01:正常——normal
    -- 02:惊讶——amazed
    -- 03:失落——sad

    -- 爱丽丝的表情(state):
    -- 01:正常——normal
    -- 02:惊讶——amazed
    -- 03:高兴——happy

    -- 魔王的表情(state):
    -- 01:正常——normal
    -- 02:严肃/认真——conscientious
    -- 03:受伤——injured
    


    title = "ACT_WV_PLOT6_TITLE",
    desc = "ACT_WV_PLOT6_DESC",
    -- 封面背景是魔王城
    coverBG = 2,
    coverRole = {10010,199999},

    chapter_id = "800006",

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
        [10010] = {
            role_id = 10010,
            name = "role_name_10010",
            sex = 1,
            scale = {x = 1,y = 1},
            custom = "npc_50013",
            offset = {x = -80, y = 100}
        },
        [1001001] = {
            role_id = 10010,
            name = "role_name_10010",
            sex = 1,
            scale = {x = 1,y = 1},
            custom = "npc_50013",
            offset = {x = -230, y = 100}
        },
        [10011] = {
            role_id = 10011,
            name = "role_name_10011",
            sex = 1,
            scale = {x = 1,y = 1},
            custom = "npc_50014",
            offset = {x = -50, y = 100}
        },
        [1001101] = {
            role_id = 10011,
            name = "role_name_10011",
            sex = 1,
            scale = {x = 1,y = 1},
            custom = "npc_50014",
            offset = {x = -260, y = 100}
        },
        [10012] = {
            role_id = 10012,
            name = "ACT_WV_MONSTER_004",
            sex = 1,
            scale = {x = 1,y = 1},
            custom = "npc_50015",
            offset = {x = -80, y = 100}
        },
        [1001201] = {
            role_id = 10013,
            name = "ACT_WV_MONSTER_004",
            sex = 1,
            scale = {x = 1,y = 1},
            custom = "npc_50015",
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
            offset = {x = -80,y = 200}
        },
        [19999601] = {
            role_id = 199996,
            name = "ACT_WV_MONSTER_003",
            sex = 2,
            scale = {x = 1, y = 1},
            custom = "npc_50022_1",
            offset = {x = -230,y = 200}
        },
        [199981] = {
            role_id = 199981,
            name = "role_name_10003",
            sex = 1,
            scale = {x = 1, y = 1},
            custom = "npc_50018",
            offset = {x = -40,y = 120}
        }
    },


    StoryStart = {
        {
            commends = {
                {
                    pauseBgm = true
                },
                {
                    scene = "bg_8000_2",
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
                    bgm = "bgm_battle",
                    time = 1
                },
                {
                    delay = 3
                },
            }
        },
        -- 无角色
        {
            role = 0,
            say = "ACT_WV_PLOT6_001",
            commends = {
                {
                    uiDisplay = true
                },
                {
                    sayDisplay = true
                },
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT6_002"
        },
        -- 不二一气居中
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 20004,
                    fadePos = "center",
                    state = "sweat"
                },
                {
                    fadeIn = 0.3,
                    role = 10001,
                    fadePos = "right_1",
                    state = "normal"
                },
                {
                    fadeIn = 0.3,
                    role = 199981,
                    fadePos = "left_1",
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT6_003",
            state = "sweat",
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT6_004A",
            state = "sweat"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT6_004B",
            state = "sweat"
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT6_005",
            state = "happy",
        },
        -- 东方兔居中
        {
            role = 199981,
            say = "ACT_WV_PLOT6_006",
        },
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
                    role = 199981
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10011,
                    fadePos = "left_1",
                    state = "normal"
                },
                {
                    fadeIn = 0.3,
                    role = 1001001,
                    fadePos = "right_1",
                    state = "normal",
                    flipX = -1
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 梅妮亚与爱丽丝
        {
            role = 10011,
            say = "ACT_WV_PLOT6_007",
            state = "normal",
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT6_008",
            state = "normal"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT6_009",
            state = "happy"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_010",
            state = "normal"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT6_011",
            state = "normal"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT6_012",
            state = "normal"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT6_013",
            state = "normal"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_014",
            state = "normal"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_015",
            state = "sad"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT6_016",
            state = "amazed"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT6_017",
            state = "normal"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_018",
            state = "normal"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT6_019",
            state = "normal"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT6_020",
            state = "normal"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT6_021",
            state = "normal"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_022",
            state = "amazed"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT6_023",
            state = "happy"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_024",
            state = "normal"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT6_025",
            state = "normal"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT6_026"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT6_027"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT6_028",
            state = "normal"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT6_029",
            state = "happy"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_030",
            state = "normal"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_031",
            state = "normal"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT6_032",
            state = "amazed"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_033",
            state = "normal"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_034",
            state = "normal"
        },
        -- 不二一气居中
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1001001
                },
                {
                    fadeOut = 0.3,
                    role = 10011
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 20004,
                    fadePos = "center",
                    state = "amazed"
                },
                {
                    fadeIn = 0.3,
                    role = 10001,
                    fadePos = "right_1",
                    state = "normal"
                },
                {
                    fadeIn = 0.3,
                    role = 199981,
                    fadePos = "left_1",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT6_035",
            state = "amazed",
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT6_036",
            state = "sweat"
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT6_037",
            state = "normal",
        },
        -- 爱丽丝与梅妮亚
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
                    role = 199981
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10011,
                    fadePos = "left_1",
                    state = "normal"
                },
                {
                    fadeIn = 0.3,
                    role = 1001001,
                    fadePos = "right_1",
                    state = "amazed",
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT6_038",
            state = "amazed",
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_039",
            state = "normal"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_040",
            state = "normal"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT6_041",
            state = "normal"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT6_042",
            state = "normal"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_043",
            state = "amazed"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT6_044",
            state = "happy"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_045",
            state = "normal"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_046",
            state = "normal"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT6_047",
            state = "normal"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT6_048",
            state = "normal"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT6_049A",
            state = "normal"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT6_049B",
            state = "normal"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT6_050",
            state = "normal"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_051",
            state = "amazed"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_052",
            state = "normal"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_053",
            state = "normal"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT6_054",
            state = "happy"
        },
        -- 一色清美居中
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1001001
                },
                {
                    fadeOut = 0.3,
                    role = 10011
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 20004,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    fadeIn = 0.3,
                    role = 10001,
                    fadePos = "right_1",
                    state = "amazed"
                },
                {
                    fadeIn = 0.3,
                    role = 199981,
                    fadePos = "left_1",
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT6_055",
            state = "amazed",
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT6_056",
            state = "happy",
        },
        -- 阴影魔王居中
        {
            role = 199998,
            say = "ACT_WV_PLOT6_057",
            sayRoleName = "story_role_name_0",
            commends = {
                {
                    pauseBgm  = true,
                    time = 1
                }
            }
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT6_058",
            state = "amazed",
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT6_059",
            state = "amazed",
        },
        -- 爱丽丝居中
        {
            role = 1001001,
            say = "ACT_WV_PLOT6_060",
            state = "normal",
        },
        -- 魔王居中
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
                    role = 199981
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 1001201,
                    fadePos = "center",
                    state = "normal",
                    flipX = -1
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 1001201,--1001201,
            say = "ACT_WV_PLOT6_061",
            sayRoleName = "ACT_WV_MONSTER_004",
            state = "normal",
            commends = {
                {
                    bgm = "bgm_devil",
                    time = 1
                }
            }
        },
        -- 爱丽丝与魔王
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10010,
                    fadePos = "left_4",
                    state = "happy"
                },
                {
                    move = "left_1",
                    role = 10010,
                    time = 0.5
                },
                {
                    move = "right_1",
                    role = 1001201,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT6_062",
            state = "happy",
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT6_063",
            state = "happy"
        },
        {
            role = 1001201,--1001201,
            say = "ACT_WV_PLOT6_064",
            state = "conscientious"
        },
        {
            role = 1001201,--1001201,
            say = "ACT_WV_PLOT6_065",
            state = "conscientious"
        },
        {
            role = 1001201,--1001201,
            say = "ACT_WV_PLOT6_066",
            state = "normal"
        },
        {
            role = 1001201,--1001201,
            say = "ACT_WV_PLOT6_067",
            state = "normal"
        },
        {
            role = 1001201,--1001201,
            say = "ACT_WV_PLOT6_068",
            state = "normal"
        },
        -- 东方兔居中
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1001201
                },
                {
                    fadeOut = 0.3,
                    role = 10010
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 199981,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 199981,
            say = "ACT_WV_PLOT6_069",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 199981
                },
                {
                    delay = 0.4
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT6_070",
        },
        {
            role = 0,
            say = "ACT_WV_PLOT6_071A"
        },
        {
            role = 199981,
            say = "ACT_WV_PLOT6_072",
        },
        {
            role = 0,
            say = "ACT_WV_PLOT6_073",
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                }   
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 1001201,
                    fadePos = "center",
                    state = "conscientious"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 魔王居中
        {
            role = 1001201,--1001201,
            say = "ACT_WV_PLOT6_074",
            state = "conscientious",
        },
        {
            role = 1001201,--1001201,
            say = "ACT_WV_PLOT6_075",
            state = "conscientious"
        },
        -- 不二一气居中
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1001201,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 20004,
                    fadePos = "left_1",
                    state = "amazed"
                },
                {
                    fadeIn = 0.3,
                    role = 10010,
                    fadePos = "center",
                    state = "amazed"
                },
                {
                    fadeIn = 0.3,
                    role = 10011,
                    fadePos = "right_1",
                    state = "amazed"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT6_076",
            state = "amazed",
        },
        -- 梅妮亚居中
        {
            role = 10011,
            say = "ACT_WV_PLOT6_077",
            state = "amazed",
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT6_078",
            state = "amazed",
        },
        -- 爱丽丝居中
        {
            role = 10010,
            say = "ACT_WV_PLOT6_079",
            state = "amazed",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10010,
                },
                {
                    fadeOut = 0.3,
                    role = 10011,
                },
                {
                    fadeOut = 0.3,
                    role = 20004,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10001,
                    fadePos = "left_1",
                    state = "happy"
                },
                {
                    fadeIn = 0.3,
                    role = 1000301,
                    fadePos = "right_1",
                    state = "cold",
                    flipX = -1
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 一色清美与东方
        {
            role = 10001,
            say = "ACT_WV_PLOT6_080",
            state = "happy",
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT6_081",
            state = "happy"
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT6_082",
            state = "cold"
        },
        -- 不二一气居中
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001,
                },
                {
                    fadeOut = 0.3,
                    role = 1000301,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 20004,
                    fadePos = "center",
                    state = "uncertain"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT6_083",
            state = "uncertain",
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT6_084",
            state = "uncertain"
        },
        -- 一色清美居中
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 20004,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10001,
                    fadePos = "center",
                    state = "conscientious"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT6_085",
            state = "conscientious",
        },
        -- 东方与魔王
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 1001201,
                    fadePos = "right_1",
                    state = "normal"
                },
                {
                    fadeIn = 0.3,
                    role = 10003,
                    fadePos = "left_1",
                    state = "cold"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT6_086",
            state = "cold",
        },
        {
            role = 1001201,--1001201,
            say = "ACT_WV_PLOT6_087",
            state = "normal"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT6_088",
            state = "cold"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT6_089",
            state = "angry",
            commends = {
                {
                    action = "shake",
                    role = 10003,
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
                    role = 10003
                },
                {
                    fadeOut = 0.3,
                    role = 1001201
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
    }
}
