return {
    -- 第八章
    -- 角色列表：
    -- 0:旁白
    -- 10001:清美:role_name_10001
    -- 20004:一气:role_name_20004
    -- 10010:深濑爱丽丝:role_name_10010
    -- 10011:梅妮亚:role_name_10011
    -- 199994:湖中仙女:ACT_WV_MONSTER_005 (实际上就是白羽飞鸟)
    -- 199999:魔王:ACT_WV_MONSTER_005
    -- 199982:仙女兔(实际上就是湖中仙女):ACT_WV_MONSTER_005

    -- 正常比例的角色立绘
    -- 10002:三宅环奈:role_name_10002
    -- 10013:白羽飞鸟:role_name_10013
    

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

    -- 湖中仙女的表情(state):
    -- 01:正常——normal
    -- 02:认真——conscientious
    -- 03:屑笑——happy

    -- 魔王的表情(state):
    -- 01:正常——normal
    -- 02:严肃/认真——conscientious
    -- 03:受伤——injured

    -- 本章节有场景切换的需求
    -- 本章节有回忆的需求
    
    title = "ACT_WV_PLOT8_TITLE",
    desc = "ACT_WV_PLOT8_DESC",
    -- 封面背景是天空
    coverBG = 3,
    coverRole = {199994},

    chapter_id = "800008",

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
        -- 三宅
        [10002] = {
            role_id = 10002,
            name = "role_name_10002",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -140, y = -100}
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
        -- 白羽飞鸟
        [1001302] = {
            role_id = 10013,
            name = "role_name_10013",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -125, y = -90}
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
        },
        [199982] = {
            role_id = 199982,
            name = "role_name_10013",
            sex = 1,
            scale = {x = 1, y = 1},
            custom = "npc_50019",
            offset = {x = -120,y = 120}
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
                    bgm = "bgm_lakelady",
                    time = 2
                },
                {
                    delay = 3
                },
            }
        },
        -- 湖中仙女居中
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 1001301,
                    fadePos = "center",
                    flipX = -1,
                    state = "conscientious"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_001",
            state = "conscientious",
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
            role = 1001301,
            say = "ACT_WV_PLOT8_002",
            state = "conscientious"
        },
        -- 魔王与湖中仙女
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 10012,
                    fadePos = "left_1",
                    state = "normal"
                },
                {
                    move = "right_1",
                    role = 1001301,
                    time = 0.3
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10012,
            say = "ACT_WV_PLOT8_003",
            state = "normal",
        },
        {
            role = 10012,
            say = "ACT_WV_PLOT8_004",
            state = "conscientious"
        },
        {
            role = 10012,
            say = "ACT_WV_PLOT8_005A",
            state = "conscientious"
        },
        {
            role = 10012,
            say = "ACT_WV_PLOT8_005B",
            state = "conscientious"
        },
        {
            role = 10012,
            say = "ACT_WV_PLOT8_006",
            state = "conscientious"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_007",
            state = "conscientious"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_008",
            state = "normal"
        },
        {
            role = 10012,
            say = "ACT_WV_PLOT8_009",
            state = "normal"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_010",
            state = "happy"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_011",
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    fadeOut = 0.3,
                    role = 10012
                },
                {
                    fadeOut = 0.3,
                    role = 1001301
                },
                {
                    scene = "white",
                    transition = "blur",
                    time = 3
                },
                {
                    pauseBgm = true,
                    time = 2
                }
            }
        },
        {
            commends = {
                {
                    delay = 3,
                },
                {
                    scene = "bg_8000_3",
                    transition = "blur",
                    time = 3
                },
                {
                    delay = 3
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_012"
        },
        {
            menu = {
                {
                    text = "ACT_WV_PLOT8_013",
                    jump = "Story_Ep1_Option_A"
                },
                {
                    text = "ACT_WV_PLOT8_015",
                    jump = "Story_Ep1_Option_B"
                }
            }
        }
    },
    ------------- Story Ep1 Option A -------------
    Story_Ep1_Option_A = {
        -- 湖中仙女居中
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 1001301,
                    fadePos = "center",
                    state = "happy"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_014",
            state = "happy",
        },
        {
            jump = "Story_Ep2"
        }
    },
    ------------- Story Ep1 Option B -------------
    Story_Ep1_Option_B = {
        -- 湖中仙女居中
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 1001301,
                    fadePos = "center",
                    state = "happy"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_016",
            state = "happy",
        },
        {
            jump = "Story_Ep2"
        }
    },
    ------------- Story Ep2 -------------
    Story_Ep2 = {
        -- 湖中仙女居中
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_017",
            state = "normal",
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_018",
            state = "normal"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_019",
            state = "normal"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_020",
            state = "normal",
            commends = {
                {
                    bgm = "bgm_aloft",
                    time = 2
                }
            }
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_021",
            state = "normal"
        },
        {
            menu = {
                {
                    text = "ACT_WV_PLOT8_022",
                    jump = "Story_Ep3"
                }
            }
        }
    },
    ---------- Story Ep3 ----------
    Story_Ep3 = {
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_023A",
            state = "happy"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_023B",
            state = "happy"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_024A",
            state = "happy"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_024B",
            state = "happy"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_025",
            state = "happy"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_026",
            state = "happy"
        },
        {
            menu = {
                {
                    text = "ACT_WV_PLOT8_027",
                    jump = "Story_Ep3_Option_A"
                },
                {
                    text = "ACT_WV_PLOT8_029",
                    jump = "Story_Ep3_Option_B"
                }
            }
        }
    },
    --------- Story Ep3 Option A ------------
    Story_Ep3_Option_A = {
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_028",
            state = "happy"
        },
        {
            jump = "Story_Ep4"
        }
    },
    --------- Story Ep3 Option B ------------
    Story_Ep3_Option_B = {
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_030",
            state = "happy"
        },
        {
            jump = "Story_Ep4"
        }
    },
    --------- Story Ep4 ------------
    Story_Ep4 = {
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_031",
            state = "normal"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_032",
            state = "normal"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_033",
            state = "normal"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_034",
            state = "normal"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_035",
            state = "happy"
        },
        {
            menu = {
                {
                    text = "ACT_WV_PLOT8_036",
                    jump = "Story_Ep5"
                }
            }
        }
    },
    --------- Story Ep5 ------------
    Story_Ep5 = {
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_037",
            state = "normal"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_038",
            state = "normal"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_039",
            state = "normal"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_040",
            state = "normal"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_041",
            state = "conscientious"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_042",
            state = "conscientious"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_043",
            state = "conscientious"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_044",
            state = "conscientious"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_045",
            state = "conscientious"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_046",
            state = "happy"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_047",
            state = "happy"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_048",
            state = "happy"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_049",
            state = "conscientious"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_050"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_051"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_052"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_053",
            state = "happy"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_054",
            state = "happy"
        },
        {
            role = 1001301,
            say = "ACT_WV_PLOT8_055",
            state = "conscientious"
        },
        -- 无角色
        {
            commends = {
                {
                    filter = "white",
                    color = {255,255,255,1},
                    time = 1,
                    layer = "forward",
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_056",
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_057"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_058"
        },
        {
            commends = {
                {
                    fadeOut = 0,
                    role = 1001301,
                },
                {
                    fadeIn = 0,
                    role = 199982,
                    fadePos = "center",
                },
                {
                    filter = "",
                    time = 1
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 199982,
            say = "ACT_WV_PLOT8_059",
            commends = {
                {
                    action = "shake",
                    role = 199982,
                    time = 0.3,
                    count = 10
                }
            }
        },
        -- 失重效果
        {
            commends = {
                {
                    scene = "bg_black",
                    transition = "black",
                    time = 1
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_060"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_061"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_062"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_063"
        },
        -- 回忆mark --
        -- 一色清美与不二一气
        {
            commends = {
                {
                    scene = "bg_8000_2",
                    transition = "blur",
                    time = 2
                },
                {
                    filter = "white",
                    color = {240,135,25,0.3},
                    layer = "forward",
                    time = 2
                },
                {
                    delay = 1
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 1
                },
                {
                    fadeIn = 0.3,
                    role = 10001,
                    fadePos = "left_1",
                    state = "conscientious"
                },
                {
                    fadeIn = 0.3,
                    role = 2000401,
                    fadePos = "right_1",
                    state = "normal",
                    flipX = -1
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT8_064",
            state = "conscientious",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 2000401,
            say = "ACT_WV_PLOT8_065",
            state = "sweat"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT8_066",
            state = "conscientious"
        },
        {
            role = 2000401,
            say = "ACT_WV_PLOT8_067",
            state = "sweat"
        },
        -- 回忆end --
        -- 天空场景
        -- 仙女兔居中
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001
                },
                {
                    fadeOut = 0.3,
                    role = 2000401
                },
                {
                    scene = "black",
                    transition = "blur",
                    time = 2
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    delay = 1
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 1.5
                },
                {
                    scene = "bg_8000_3",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.3,
                    role = 199982,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_068",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_069"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_070"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_071"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_072"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_073"
        },
        {
            menu = {
                {
                    text = "ACT_WV_PLOT8_074",
                    jump = "Story_Ep6"
                }
            }
        }
    },
    -------- Story Ep6 ----------
    Story_Ep6 = {
        {
            role = 0,
            say = "ACT_WV_PLOT8_075"
        },
        {
            role = 199982,
            say = "ACT_WV_PLOT8_076",
        },
        {
            role = 199982,
            say = "ACT_WV_PLOT8_077",
            commends = {
                {
                    action = "shake",
                    role = 199982,
                    time = 0.3,
                    count = 10
                }
            }
        },
        {
            menu = {
                {
                    text = "ACT_WV_PLOT8_078",
                    jump = "Story_Ep6_Option_A"
                },
                {
                    text = "ACT_WV_PLOT8_080",
                    jump = "Story_Ep6_Option_B"
                }
            }
        }
    },
    -------- Story Ep6 Option A ------------
    Story_Ep6_Option_A = {
        {
            role = 199982,
            say = "ACT_WV_PLOT8_079",
            commends = {
                {
                    action = "shake",
                    role = 199982,
                    time = 0.3,
                    count = 10
                }
            }
        },
        {
            jump = "Story_Ep7"
        }
    },
    -------- Story Ep6 Option B ------------
    Story_Ep6_Option_B = {
        {
            role = 199982,
            say = "ACT_WV_PLOT8_081",
            commends = {
                {
                    action = "shake",
                    role = 199982,
                    time = 0.3,
                    count = 10
                }
            }
        },
        {
            jump = "Story_Ep7"
        }
    },
    -------- Story Ep7 ------------
    -- 场景切换 --
    -- 背景为房间
    Story_Ep7 = {
        -- 无角色
        -- 摔倒音效
        -- 切换场景
        {
            role = 0,
            say = "ACT_WV_PLOT8_082",
            commends = {
                {
                    fadeOut = 0,
                    role = 199982
                },
                {
                    scene = "bg_black",
                    transition = "black",
                    time = 0
                },
                {
                    soundEffect = "se_fall"
                },
                {
                    pauseBgm = true,
                    time = 0
                },
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    sayDisplay = true
                }
            }
        },
        {
            commends = {
                {
                    scene = "bg_bedroom",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_083"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_084"
        },
        -- 三宅居中
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10002,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10002,
            say = "ACT_WV_PLOT8_085",
            commends = {
                {
                    bgm = "bgm_daily",
                    time = 2
                }
            }
        },
        {
            role = 10002,
            say = "ACT_WV_PLOT8_086"
        },
        {
            role = 10002,
            say = "ACT_WV_PLOT8_087"
        },
        {
            role = 10002,
            say = "ACT_WV_PLOT8_088"
        },
        {
            role = 10002,
            say = "ACT_WV_PLOT8_089"
        },
        {
            role = 10002,
            say = "ACT_WV_PLOT8_090"
        },
        {
            menu = {
                {
                    text = "ACT_WV_PLOT8_091",
                    jump = "Story_Ep8"
                }
            }
        }
    },
    ---------- Story Ep8 ----------
    Story_Ep8 = {
        {
            role = 10002,
            say = "ACT_WV_PLOT8_092"
        },
        {
            role = 10002,
            say = "ACT_WV_PLOT8_093"
        },
        {
            role = 10002,
            say = "ACT_WV_PLOT8_094"
        },
        {
            role = 10002,
            say = "ACT_WV_PLOT8_095"
        },
        {
            role = 10002,
            say = "ACT_WV_PLOT8_096"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_097"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_098"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10002
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 1001302,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 1001302,
            say = "ACT_WV_PLOT8_099",
        },
        {
            menu = {
                {
                    text = "ACT_WV_PLOT8_100",
                    jump = "Story_Ep8_Option_A"
                },
                {
                    text = "ACT_WV_PLOT8_102",
                    jump = "Story_Ep8_Option_B"
                }
            }
        }
    },
    --------- Story Ep8 Option A ------------
    Story_Ep8_Option_A = {
        {
            role = 1001302,
            say = "ACT_WV_PLOT8_101"
        },
        {
            jump = "Story_Ep9"
        }
    },
    --------- Story Ep8 Option B ------------
    Story_Ep8_Option_B = {
        {
            role = 1001302,
            say = "ACT_WV_PLOT8_103"
        },
        {
            jump = "Story_Ep9"
        }
    },
    --------- Story Ep9 ------------
    Story_Ep9 = {
        {
            role = 1001302,
            say = "ACT_WV_PLOT8_104"
        },
        {
            role = 1001302,
            say = "ACT_WV_PLOT8_105"
        },
        {
            role = 1001302,
            say = "ACT_WV_PLOT8_106"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_107"
        },
        {
            role = 1001302,
            say = "ACT_WV_PLOT8_108"
        },
        {
            menu = {
                {
                    text = "ACT_WV_PLOT8_109",
                    jump = "Story_Ep10"
                }
            }
        }
    },
    --------- Story_Ep10 --------------
    Story_Ep10 = {
        {
            role = 1001302,
            say = "ACT_WV_PLOT8_110"
        },
        {
            role = 1001302,
            say = "ACT_WV_PLOT8_111"
        },
        {
            role = 1001302,
            say = "ACT_WV_PLOT8_112"
        },
        {
            menu = {
                {
                    text = "ACT_WV_PLOT8_113",
                    jump = "Story_End"
                }
            }
        }
    },
    Story_End = {
        {
            role = 0,
            say = "ACT_WV_PLOT8_114"
        },
        {
            role = 1001302,
            say = "ACT_WV_PLOT8_115"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_116"
        },
        {
            commends = {
                {
                    filter = "white",
                    color = {255,255,255,1},
                    time = 1,
                    layer = "forward"
                },
                {
                    delay = 1.5
                },
                {
                    fadeOut = 0.3,
                    role = 10013
                },
                {
                    delay = 0.5
                },
                {
                    scene = "cg_8000_1",
                    transition = "white",
                    time = 0
                },
                {
                    filter = "",
                    time = 1
                },
                {
                    delay = 1.5
                }
            }
        },
        -- CG mark --
        -- CG插入
        {
            role = 0,
            say = "ACT_WV_PLOT8_117",
        },
        {
            role = 1001302,
            say = "ACT_WV_PLOT8_118"
        },
        {
            role = 1001302,
            say = "ACT_WV_PLOT8_119"
        },
        -- 做一个黑屏的退场
        {
            commends = {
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
