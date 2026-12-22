return {
    -- 第四章

    -- 角色列表：
    -- 0:旁白
    -- 10001:清美:role_name_10001
    -- 20004:一气:role_name_20004
    -- 10003:东方凪:role_name_10003
    -- 199994:湖中仙女:ACT_WV_MONSTER_005
    -- 199995:飞龙:ACT_WV_MONSTER_002
    -- 199996:独眼巨人:ACT_WV_MONSTER_003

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


    -- 本章节有场景切换的需求

    title = "ACT_WV_PLOT4_TITLE",
    desc = "ACT_WV_PLOT4_DESC",
    -- 封面背景是魔王城
    coverBG = 1,
    coverRole = {10003},

    chapter_id = "800004",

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
            say = "ACT_WV_PLOT4_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    bgm = "bgm_battle",
                    time = 1.5
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT4_002"
        },
        -- 东方居中
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 1000302,
                    fadePos = "center",
                    state = "cold"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 1000302,
            say = "ACT_WV_PLOT4_003",
            state = "cold",
        },
        -- 飞龙居中
        -- 东方居中
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1000302,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 199995,
                    fadePos = "center",
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 199995,
            say = "ACT_WV_PLOT4_004",
            fontSize = 48,
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT4_005A",
            fontSize = 36
        },
        {
            role = 0,
            say = "ACT_WV_PLOT4_005B"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT4_006"
        },
        -- 飞龙渐隐效果mark
        {
            role = 0,
            say = "ACT_WV_PLOT4_007",
            commends = {
                {
                    fadeOut = 1,
                    role = 199995,
                },
                {
                    pauseBgm = true,
                    time = 1
                }
            }
        },
        {
            commends = {
                {
                    delay = 1
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 1001301,
                    fadePos = "center",
                    state = "normal",
                    flipX = -1
                },
                {
                    bgm = "bgm_fantasy"
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 一色清美与湖中仙女
        {
            role =  1001301,
            say = "ACT_WV_PLOT4_008",
            state = "normal",
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10001,
                    state = "amazed",
                    fadePos = "left_4"
                },
                {
                    fadeIn = 0,
                    role = 1000302,
                    state = "cold",
                    fadePos = "left_4"
                },
                {
                    fadeIn = 0,
                    role = 20004,
                    state = "normal",
                    fadePos = "left_4"
                },
                {
                    move = "center",
                    role = 10001,
                    time = 0.5
                },
                {
                    move = "left_1",
                    role = 20004,
                    time = 0.5
                },
                {
                    move = "left_2",
                    role = 1000302,
                    time = 0.5
                },
                {
                    move = "right_2",
                    role = 1001301,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT4_009",
            state = "amazed"
        },
        -- 东方与湖中仙女
        {
            role = 1000302,
            say = "ACT_WV_PLOT4_010",
            state = "amazed",
        },
        {
            role = 1000302,
            say = "ACT_WV_PLOT4_011",
            state = "cold"
        },
        {
            role =  1001301,  
            say = "ACT_WV_PLOT4_012",
            state = "normal"
        },
        {
            role = 1000302,
            say = "ACT_WV_PLOT4_013",
            state = "amazed"
        },
        {
            role =  1001301,
            say = "ACT_WV_PLOT4_014",
            state = "normal"
        },
        {
            role =  1001301,   
            say = "ACT_WV_PLOT4_015",
            state = "normal",
            commends = {
                {
                    fadeOut = 0,
                    role = 1000302
                },
                {
                    fadeIn = 0,
                    role = 10003,
                    fadePos = "left_2",
                    state = "cold"
                }
            }
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT4_016",
            state = "cold"
        },
        -- 一色清美与不二一气
        {
            role = 10001,
            say = "ACT_WV_PLOT4_017",
            state = "happy",
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT4_018",
            state = "happy"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT4_019",
            state = "happy"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT4_020A",
            state = "happy"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT4_020B",
            state = "happy"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT4_021",
            state = "happy"
        },
        -- 东方与不二一气
        {
            role = 10003,
            say = "ACT_WV_PLOT4_022",
            state = "angry",
        },
        -- 一色清美与湖中仙女
        {
            role = 10001,
            say = "ACT_WV_PLOT4_023",
            state = "normal",
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT4_024",
            state = "happy"
        },
        {
            role =  1001301,
            say = "ACT_WV_PLOT4_025",
            state = "normal"
        },
        -- 东方与不二一气
        {
            role = 10003,
            say = "ACT_WV_PLOT4_026",
            state = "amazed",
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT4_027",
            state = "normal"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT4_028",
            state = "cold"
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT4_029",
            state = "happy",
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 10001,
                    time = 0.5
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            menu = {
                {
                    text = "ACT_WV_PLOT4_030",
                    jump = "Story_Ep2"
                }
            }
        },
    },

    Story_Ep2 = {
        {
            commends = {
                {
                    move = "right_4",
                    role = 10003,
                    time = 0.5
                },
                {
                    move = 'right_4',
                    role = 20004,
                    time = 0.5,
                },
                {
                    delay = 0.5
                },
                {
                    fadeOut = 0,
                    role = 10001,
                },
                {
                    fadeOut = 0,
                    role = 20004,
                },
                {
                    fadeOut = 0,
                    role = 10003,
                },
                {
                    move = "center",
                    role = 1001301,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 湖中仙女居中
        {
            role =  1001301,  
            say = "ACT_WV_PLOT4_031",
            state = "normal",
        },
        {
            menu = {
                {
                    text = "ACT_WV_PLOT4_032",
                    jump = "Story_Ep2_Option_A"
                },
                {
                    text = "ACT_WV_PLOT4_034",
                    jump = "Story_Ep2_Option_B"
                },
            }
        }
    },

    ------------故事2选项A---------------
    Story_Ep2_Option_A = {
        {
            role =  1001301,  
            say = "ACT_WV_PLOT4_033",
            state = "normal"
        },
        {
            jump = "Story_Ep3"
        }
    },
    ------------故事2选项B---------------
    Story_Ep2_Option_B = {
        {
            role =  1001301,  
            say = "ACT_WV_PLOT4_035",
            state = "normal"
        },
        {
            jump = "Story_Ep3"
        }
    },
    ------------故事3---------------
    Story_Ep3 = {
        {
            role =  1001301,  
            say = "ACT_WV_PLOT4_036",
            state = "normal",
        },
        {
            role =  1001301,   
            say = "ACT_WV_PLOT4_037",
            state = "normal"
        },
        {
            role =  1001301,  
            say = "ACT_WV_PLOT4_038",
            state = "normal"
        },
        {
            role =  1001301,  
            say = "ACT_WV_PLOT4_039",
            state = "normal"
        },
        {
            role =  1001301,  
            say = "ACT_WV_PLOT4_040",
            state = "normal"
        },
        {
            role =  1001301,  
            say = "ACT_WV_PLOT4_041",
            state = "normal"
        },
        {
            menu = {
                {
                    text = "ACT_WV_PLOT4_042",
                    jump = "Story_Ep4"
                },
            }
        }
    },
    Story_Ep4 = {
        -- 一色清美居中
        {
            commends = {
                {
                    fadeOut = 0.1,
                    role = 1001301,
                },
                {
                    delay = 0.1
                },
                {
                    fadeIn = 0.3,
                    role = 10001,
                    fadePos = "center",
                    state = "conscientious"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT4_043",
            state = "conscientious",
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT4_044",
            state = "conscientious"
        },
        -- 无角色
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT4_045",
        },
        {
            role = 0,
            say = "ACT_WV_PLOT4_046"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT4_047A"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT4_047B"
        },
        -- 一色清美与不二一气
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 2000401,
                    fadePos = "right_1",
                    flipX = -1,
                    state = "uncertain"
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "left_1",
                    state = "amazed",
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT4_048",
            state = "amazed",
        },
        {
            role = 2000401,
            say = "ACT_WV_PLOT4_049A",
            state = "uncertain"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT4_050",
            state = "happy"
        },
        {
            role = 2000401,
            say = "ACT_WV_PLOT4_051",
            state = "happy"
        },
        -- 一色清美居中
        {
            commends = {
                {
                    move = "center",
                    role = 10001,
                    time = 0.3
                },
                {
                    fadeOut = 0.3,
                    role = 2000401
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT4_052",
            state = "happy",
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT4_053",
            state = "happy"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT4_054"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT4_055"
        },
        -- 一色清美与东方
        {
            role = 10001,
            say = "ACT_WV_PLOT4_056",
            state = "happy",
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT4_057",
            state = "amazed"
        },
        -- 不二一气居中
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 20004,
                    fadePos = "center",
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT4_058",
            state = "happy",
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT4_059",
            state = "uncertain"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT4_060A",
            state = "uncertain"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT4_060B",
            state = "uncertain"
        },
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
                    role = 10003,
                    fadePos = "center",
                    state = "cold",
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT4_061",
            state = "cold",
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT4_062",
            state = "normal"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT4_063A",
            state = "happy"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT4_063B",
            state = "happy"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT4_064",
            state = "cold"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT4_065",
            state = "cold"
        },
        {
            menu = {
                {
                    text = "ACT_WV_PLOT4_066",
                    jump = "Story_Ep4_Option_A"
                },
                {
                    text = "ACT_WV_PLOT4_068",
                    jump = "Story_Ep4_Option_B"
                }
            }
        }
    },
    --------- StoryEP4 Option A ----------
    Story_Ep4_Option_A = {
        -- 东方居中
        {
            role = 10003,
            say = "ACT_WV_PLOT4_067",
            state = "amazed",
        },
        {
            jump = "StoryEnd"
        }
    },
    --------- StoryEP4 Option B ----------
    Story_Ep4_Option_B = {
        -- 东方居中
        {
            role = 10003,
            say = "ACT_WV_PLOT4_069",
            state = "cold",
        },
        {
            jump = "StoryEnd"
        }
    },
    --------- StoryEP5 ----------
    StoryEnd = {
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10003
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
                    role = 2000401,
                    fadePos = "right_1",
                    state = "happy"
                },
                {
                    delay = 0.3
                }
            }
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT4_070",
            state = "happy",

        },
        -- 不二一气居中
        {
            role = 2000401,
            say = "ACT_WV_PLOT4_071",
            state = "happy",
        },
        -- 东方居中
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001,
                },
                {
                    fadeOut = 0.3,
                    role = 2000401
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10003,
                    fadePos = "center",
                    state = "happy"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT4_072",
            state = "happy",
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT4_073",
            state = "happy"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT4_074"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT4_075",
            state = "cold"
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT4_076",
            state = "happy",
            commends = {
                {
                    filter = "white",
                    color = {255,255,255,0.3},
                    layer = "forward",
                    time = 0.3
                }
            }
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT4_077",
            state = "happy",
            commends = {
                {
                    filter = "white",
                    color = {255,255,255,0.7},
                    layer = "forward",
                    time = 0.3
                }
            }
        },
        -- 东方居中
        {
            role = 10003,
            say = "ACT_WV_PLOT4_078",
            state = "amazed",
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT4_079",
            state = "amazed",
            commends = {
                {
                    filter = "white",
                    color = {255,255,255,1},
                    layer = "forward",
                    time = 0.3
                }
            }
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT4_080",
            state = "amazed"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT4_081",
            state = "amazed"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT4_082"
        },
        -- 场景切换 mark --
        {
            role = 0,
            say = "ACT_WV_PLOT4_083",
            commends = {
                {
                    pauseBgm = true,
                    time = 1
                }
            }
        },
        -- 场景切换 mark --
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10003
                },
                {
                    scene = "bg_8000_2",
                    time = 0
                },
                {
                    delay = 1
                },
                {
                    filter = "",
                    time = 1.5
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT4_084"
        },
        -- 不二一气居中
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 20004,
                    fadePos = "left_1",
                    state = "uncertain",
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "center",
                    state = "amazed",
                },
                {
                    fadeIn = 0.5,
                    role = 1000301,
                    fadePos = "right_1",
                    flipX = -1,
                    state =  "cold"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT4_085A",
            state = "uncertain",
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT4_085B",
            state = "uncertain"
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT4_086",
            state = "cold",
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 199996,
                    fadePos = "right_4"
                },
                {
                    move = "right_2",
                    role = 19999601,
                    time = 0.5,
                    flipX = -1
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT4_087",
            state = "cold"
        },
        -- 一色清美与东方
        {
            role = 10001,
            say = "ACT_WV_PLOT4_088",
            state = "amazed",
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT4_089",
            state = "amazed"
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT4_090",
            state = "cold"
        },
        -- 不二一气与东方
        {
            role = 20004,
            say = "ACT_WV_PLOT4_091",
            state = "amazed",
        },
        {
            role = 1000301,
            say = "ACT_WV_PLOT4_092",
            state = "cold"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT4_093",
            commends = {
                {
                    fadeOut = 0,
                    role = 1000301
                },
                {
                    fadeIn = 0,
                    role = 10003,
                    fadePos = "right_1"
                },
                {
                    bgm = "bgm_battle",
                    time = 1
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT4_094"
        },
        {
            role = 19999601,
            say = "ACT_WV_PLOT4_096",
            fontSize = 48,
            commends = {
                {
                    cameraShake = true,
                    count = 10,
                    time = 0.3
                }
            }
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT4_097",
            state = "angry",
            fontSize = 36,
            commends = {
                {
                    move = "center",
                    role = 10001,
                    time = 0.3
                },   
                {
                    move = "left_1",
                    role = 10003,
                    time = 0.3
                },
                {
                    move = "left_2",
                    role = 20004,
                    time = 0.3
                }
            }
        },
        -- 无角色
        {
            role = 0,
            say = "ACT_WV_PLOT4_098",
        },
        {
            role = 0,
            say = "ACT_WV_PLOT4_099",
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT4_100",
            state = "amazed",
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT4_101",
            state = "amazed",
        },
        -- 东方居中
        {
            role = 10003,
            say = "ACT_WV_PLOT4_102",
            state = "cold",
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT4_103",
            state = "angry"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT4_104",
            state = "angry"
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT4_105",
            state = "sweat",
        },
        -- 独眼巨人居中
        {
            role = 19999601,
            say = "ACT_WV_PLOT4_106",
            fontSize = 48
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT4_107",
            state = "conscientious",
            fontSize = 36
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
                    role = 10003
                },
                {
                    fadeOut = 0.3,
                    role = 19999601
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
