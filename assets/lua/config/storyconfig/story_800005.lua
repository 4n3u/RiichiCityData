return {
    -- 第五章
    -- 角色列表：
    -- 0:旁白
    -- 10001:清美:role_name_10001
    -- 20004:一气:role_name_20004
    -- 10003:东方凪:role_name_10003
    -- 10011:梅妮亚:role_name_10011
    -- 10010:深濑爱丽丝:role_name_10010
    -- 199996:独眼巨人:ACT_WV_MONSTER_003
    -- 199997:阴影状态的梅妮亚:ACT_WV_MONSTER_006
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


    -- 本章节有BGM暂停的需求


    title = "ACT_WV_PLOT5_TITLE",
    desc = "ACT_WV_PLOT5_DESC",
    -- 封面背景是魔王城
    coverBG = 2,
    coverRole = {10011,10010},

    chapter_id = "800005",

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
        -- 无角色,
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
        -- 独眼巨人居中
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 19999601,
                    fadePos = "center",
                    flipX = -1
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 19999601,
            say = "ACT_WV_PLOT5_001",
            fontSize = 48,
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                }
            }
        },
        -- 不二一气居中
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 19999601
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10001,
                    fadePos = "right_1",
                    state = "amazed"
                },
                {
                    fadeIn = 0.3,
                    role = 10003,
                    fadePos = "center",
                    state = "cold"
                },
                {
                    fadeIn = 0.3,
                    role = 20004,
                    fadePos = "left_1",
                    state = "amazed"
                },
                {
                    delay = 0.4
                }
            }
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT5_002",
            state = "amazed",
            fontSize = 36
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT5_003",
            state = "cold",
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT5_004",
            state = "amazed",
        },
        -- 独眼巨人居中
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001,
                },
                {
                    fadeOut = 0.3,
                    role = 10003,
                },
                {
                    fadeOut = 0.3,
                    role = 20004
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 19999601,
                    fadePos = "center"
                },
                {
                    delay = 0.4
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT5_005",
            gray = "none"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT5_006",
            gray = "none"
        },
        {
            menu = {
                {
                    text = "ACT_WV_PLOT5_007",
                    jump = "Story_Ep1_Option_A"
                },
                {
                    text = "ACT_WV_PLOT5_010",
                    jump = "Story_Ep1_Option_B"
                }
            }
        }
    },
    ----------- Story Ep1 Option A --------------
    Story_Ep1_Option_A = {
        -- 一色清美与不二一气
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 19999601
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10001,
                    fadePos = "right_1",
                },
                {
                    fadeIn = 0.3,
                    role = 10003,
                    fadePos = "center",
                },
                {
                    fadeIn = 0.3,
                    role = 20004,
                    fadePos = "left_1",
                },
                {
                    delay = 0.4
                }
            }
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT5_008",
            state = "sweat",
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT5_009",
            state = "conscientious"
        },
        {
            jump = "Story_Ep2"
        }
    },
    ----------- Story Ep1 Option B --------------
    Story_Ep1_Option_B = {
        -- 一色清美与不二一气
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 19999601
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10001,
                    fadePos = "right_1",
                },
                {
                    fadeIn = 0.3,
                    role = 10003,
                    fadePos = "center",
                },
                {
                    fadeIn = 0.3,
                    role = 20004,
                    fadePos = "left_1",
                },
                {
                    delay = 0.4
                }
            }
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT5_011",
            state = "sweat",
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT5_012",
            state = "conscientious"
        },
        {
            jump = "Story_Ep2"
        }
    },
    ----------- Story Ep2 --------------
    Story_Ep2 = {
        -- 东方居中
        {
            role = 10003,
            say = "ACT_WV_PLOT5_013",
            state = "happy",
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT5_014",
            state = "conscientious",
        },
        -- 不二一气
        {
            role = 20004,
            say = "ACT_WV_PLOT5_015",
            state = "happy",
        },
        -- 无角色
        {
            role = 0,
            say = "ACT_WV_PLOT5_016",
        },
        {
            role = 0,
            say = "ACT_WV_PLOT5_017"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT5_018"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT5_019",
            state = "happy",
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT5_020",
            state = "happy"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT5_021",
            state = "happy"
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT5_022A",
            state = "normal",
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT5_022B",
            state = "sweat"
        },
        -- 东方与一色清美
        {
            role = 10003,
            say = "ACT_WV_PLOT5_023",
            state = "happy",
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT5_024",
            state = "happy"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT5_025",
            state = "normal"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT5_026",
            state = "cold"
        },
        -- 独眼巨人居中
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001,
                },
                {
                    fadeOut = 0.3,
                    role = 10003,
                },
                {
                    fadeOut = 0.3,
                    role = 20004
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 19999601,
                    fadePos = "center"
                },
                {
                    delay = 0.4
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT5_027",
        },
        {
            menu = {
                {
                    text = "ACT_WV_PLOT5_028",
                    jump = "Story_Ep3"
                }
            }
        },
    },
    ----------- Story Ep3 --------------
    Story_Ep3 = {
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT5_029",
            state = "happy",
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT5_030",
            state = "happy"
        },
        -- 一色清美居中 
        {
            role = 10001,
            say = "ACT_WV_PLOT5_031",
            state = "amazed",
        },
        -- 东方居中
        {
            role = 10003,
            say = "ACT_WV_PLOT5_032",
            state = "amazed",
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT5_033",
            state = "amazed",
        },
        {
            menu = {
                {
                    text = "ACT_WV_PLOT5_034",
                    jump = "Story_Ep4"
                }
            }
        }
    },
    ----------- Story Ep4 --------------
    Story_Ep4 = {
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT5_035",
            state = "sweat"
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT5_036",
            state = "amazed",
        },
        {
            role = 0,
            say = "ACT_WV_PLOT5_037",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 19999601
                },
                {
                    delay = 0.4
                },
                {
                    fadeIn = 0.3,
                    role = 10003,
                    fadePos = "center",
                    state = "amazed"
                },
                {
                    delay = 0.4
                }
            }
        },
        -- 东方居中
        {
            role = 0,
            say = "ACT_WV_PLOT5_038",
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT5_039",
            state = "amazed",
            commends = {
                {
                    shake = true,
                    role = 10003,
                    count = 1
                }
            }
        },
        -- 期望演出：东方 =》 烟雾 =》 东方兔        
        {
            role = 0,
            say = "ACT_WV_PLOT5_040",
            commends = {
                {
                    filter = "white",
                    color = {255,255,255,1},
                    time = 1,
                    layer = "forward"
                },
            },
        },
        {
            commends = {
                {
                    delay = 1
                },
                {
                    fadeOut = 0,
                    role = 10003,
                },
                {
                    fadeIn = 0,
                    role = 199981,
                    fadePos = "center"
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
        -- 东方兔居中
        {
            role = 199981,
            say = "ACT_WV_PLOT5_041",
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT5_042",
            state = "amazed",
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT5_043",
            state = "sweat",
        },
        -- 东方兔居中
        {
            role = 199981,
            say = "ACT_WV_PLOT5_044",
        },
        {
            role = 199981,
            say = "ACT_WV_PLOT5_045",
        },
        {
            role = 199981,
            say = "ACT_WV_PLOT5_046",
            fontSize = 48,
            commends = {
                {
                    action = "shake",
                    role = 199981,
                    time = 0.3,
                    count = 10
                }
            }
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT5_047",
            state = "sweat",
            fontSize = 36
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT5_048",
            state = "conscientious"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT5_049",
            state = "amazed"
        },
        -- 独眼巨人居中
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 199981
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role=  19999601,
                    fadePos = "center"
                },
                {
                    delay = 0.4
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT5_050A",
        },
        {
            role = 0,
            say = "ACT_WV_PLOT5_050B"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT5_051"
        },
        -- 阴影梅妮亚居中
        {
            role = 1001101,
            say = "ACT_WV_PLOT5_052",
            sayRoleName = "story_role_name_0"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT5_053A"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT5_053B"
        },
        -- 独眼巨人居中
        {
            role = 19999601,
            say = "ACT_WV_PLOT5_054",
            commends = {
                {
                    action = "shake",
                    role = 19999601,
                    time = 0.3,
                    count = 10
                }
            }
        },
        -- 独眼巨人消失
        {
            commends = {
                {
                    fadeOut = 0.5,
                    role = 19999601
                },
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT5_055",
        },
        -- 不二一气与阴影梅妮亚
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 20004,
                    fadePos = "center",
                    state = "amazed"
                },
                {
                    bgm = "bgm_fantasy",
                    time = 2
                },
                {
                    delay  = 0.7
                }
            }
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT5_056",
            state = "amazed",
        },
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
                    fadeIn = 0.5,
                    role = 1001101,
                    fadePos = "center",
                    state = "normal",
                    flipX = -1
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 1001101,
            say = "ACT_WV_PLOT5_057"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT5_058",
            state = "amazed"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT5_059",
            state = "uncertain"
        },
        {
            role = 1001101,
            say = "ACT_WV_PLOT5_060"
        },
        {
            menu = {
                {
                    text = "ACT_WV_PLOT5_061",
                    jump = "Story_Ep5"
                }
            }
        }
    },
    ----------- Story Ep5 --------------
    Story_Ep5 = {
        -- 梅妮亚居中
        {
            role = 1001101,
            say = "ACT_WV_PLOT5_062",
            state = "amazed",
            sayRoleName = "role_name_10011"
        },
        -- 一色清美与东方兔
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1001101
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10001,
                    fadePos = "left_1",
                    state = "normal"
                },
                {
                    fadeIn = 0.3,
                    role = 199981,
                    fadePos = "center"
                },
                {
                    fadeIn = 0.3,
                    role = 2000401,
                    fadePos = "right_1",
                    flipX = -1,
                    state = "normal"
                }
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT5_063",
            state = "happy",
        },
        {
            role = 0,
            say = "ACT_WV_PLOT5_064"
        },
        {
            role = 199981,
            say = "ACT_WV_PLOT5_065"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT5_066",
            state = "sweat",
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT5_067",
            state = "amazed"
        },
        -- 一色清美与东方兔
        {
            role = 10001,
            say = "ACT_WV_PLOT5_068",
            state = "amazed",
        },
        {
            role = 199981,
            say = "ACT_WV_PLOT5_069"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT5_070"
        },
        -- 梅妮亚居中
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001
                },
                {
                    fadeOut = 0.3,
                    role = 199981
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
                    role = 1001101,
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 1001101,
            say = "ACT_WV_PLOT5_071A",
            state = "normal",
        },
        {
            role = 1001101,
            say = "ACT_WV_PLOT5_071B",
            state = "normal"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT5_072"
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10001,
                    fadePos = "left_4",
                    state = "amazed"
                },
                {
                    fadeIn = 0,
                    role = 199981,
                    fadePos = "left_4",
                },
                {
                    fadeIn = 0,
                    role = 20004,
                    fadePos = "left_4",
                    state = "uncertain"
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
                    role = 199981,
                    time = 0.5
                },
                {
                    move = "right_1",
                    role = 1001101,
                    time = 0.5
                },
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT5_073",
            state = "amazed",
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT5_074",
            state = "uncertain",
        },
        {
            role = 1001101,
            say = "ACT_WV_PLOT5_075",
            state = "normal"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT5_076A",
            state = "normal"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT5_076B",
            state = "normal"
        },
        -- 东方兔与梅妮亚
        {
            role = 199981,
            say = "ACT_WV_PLOT5_077",
        },
        -- 一色清美与梅妮亚
        {
            role = 10001,
            say = "ACT_WV_PLOT5_078",
            state = "normal",
        },
        {
            role = 1001101,
            say = "ACT_WV_PLOT5_079",
            state = "normal"
        },
        {
            commends = {
                {
                    fadeOut = 0,
                    role = 1001101
                },
                {
                    fadeIn = 0,
                    role = 10011,
                    fadePos = "rihgt_2"
                },
                {
                    move = "right_4",
                    role = 10011,
                    time = 1
                },
                {
                    delay = 0.5
                },
                {
                    move = "right_4",
                    role = 10001,
                    time = 1
                },
                {
                    move = "right_4",
                    role = 20004,
                    time = 1
                },
                {
                    move = "right_4",
                    role = 199981,
                    time = 1
                },
                {
                    delay = 1.5
                },
                {
                    scene = "bg_black",
                    time = 2,
                    transition = "black"
                },
                {
                    delay = 2
                }
            }
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT5_080",
            state = "normal",
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT5_081",
            state = "happy"
        },
        -- 东方兔居中
        {
            role = 199981,
            say = "ACT_WV_PLOT5_082",
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT5_083",
            state = "sweat",
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT5_084",
            state = "amazed",
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT5_085",
            state = "sweat",
        },
        -- 东方兔居中
        {
            role = 199981,
            say = "ACT_WV_PLOT5_086",
        },
        {
            role = 0,
            say = "ACT_WV_PLOT5_087"
        },
        -- 一色清美与东方兔
        {
            role = 10001,
            say = "ACT_WV_PLOT5_088",
            state = "conscientious",
        },
        {
            role = 10003,--199981,
            say = "ACT_WV_PLOT5_089"
        },
        -- 一色清美与不二一气
        {
            role = 20004,
            say = "ACT_WV_PLOT5_090",
            state = "uncertain",
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT5_091",
            state = "angry"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT5_092",
            state = "happy"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT5_093",
            state = "sweat"
        },
        -- 梅妮亚居中
        {
            role = 10011,
            say = "ACT_WV_PLOT5_094",
            state = "normal",
            commends = {
                {
                    scene = "bg_8000_2",
                    transition = "blur",
                    time = 2
                }
            }
        },
        {
            commends = {
                {
                    delay = 1.5
                },
                {
                    fadeIn = 0.5,
                    role = 20004,
                    fadePos = "center",
                    state = "happy",
                },
                {
                    delay = 0.7
                }
            }
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT5_095A",
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT5_095B",
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT5_096",
            commends = {
                {
                    fadeIn = 0,
                    role = 10001,
                    fadePos = "left_4",
                    state = "conscientious",
                },
                {
                    move = "right_4",
                    role = 10001,
                    time = 0.7
                },
                {
                    delay = 0.7
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT5_097"
        },
        {
            commends = {
                {
                    fadeOut = 0,
                    role = 10001,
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
                    fadePos = "center",
                    role = 1001001,
                    state = "happy",
                    flipX = -1
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 爱丽丝居中
        {
            role = 0,
            say = "ACT_WV_PLOT5_098",
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT5_099",
            state = "happy"
        },
        -- 梅妮亚与爱丽丝
        {
            commends = {
                {
                    fadeIn = 0,
                    fadePos = "left_4",
                    role = 10011,
                    state = "amazed"
                },
                {
                    move = "left_1",
                    role = 10011,
                    time = 0.5
                },
                {
                    move = "right_1",
                    role = 1001001,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT5_100",
            state = "amazed",
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT5_101",
            state = "happy"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT5_102A",
            state = "happy"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT5_102B",
            state = "happy"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT5_103",
            state = "happy"
        },
        -- 一色清美与不二一气
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1001001,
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
                    role = 10001,
                    fadePos = "left_1"
                },
                {
                    fadeIn = 0.3,
                    role = 2000401,
                    fadePos = "right_1",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT5_104",
            state = "amazed",
        },
        {
            role = 2000401,
            say = "ACT_WV_PLOT5_105",
            state = "sweat"
        },
        -- 梅妮亚居中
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
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    fadePos = "left_1",
                    role = 10011
                },
                {
                    fadeIn = 0.3,
                    fadePos = "right_1",
                    role = 1001001
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT5_106",
            state = "normal",
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT5_107",
            state = "normal",
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT5_108",
            state = "amazed",
        },
        -- 爱丽丝居中
        {
            role = 1001001,
            say = "ACT_WV_PLOT5_109",
            state = "normal",
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT5_110",
            state = "happy",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10011
                },
                {
                    fadeOut = 0.3,
                    role = 1001001
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    fadePos = "center",
                    role = 199981
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 东方兔居中
        {
            role = 199981,
            say = "ACT_WV_PLOT5_111",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 199981
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    fadePos = "center",
                    role = 10001,
                    state = "conscientious"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT5_112",
            state = "conscientious",
        },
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
                    fadePos = "center",
                    role = 20004,
                    state = "uncertain"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT5_113",
            state = "uncertain",
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT5_114",
            state = "uncertain"
        },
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
                    fadePos = "center",
                    role = 10011,
                    state = "amazed"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 梅妮亚居中
        {
            role = 10011,
            say = "ACT_WV_PLOT5_115",
            state = "amazed",
            commends = {
                {
                    pauseBgm = true,
                    time = 1
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10011
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    fadePos = "center",
                    role = 1001001,
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 爱丽丝居中
        {
            role = 1001001,
            say = "ACT_WV_PLOT5_116",
            state = "normal",
        },
        {
            menu = {
                {
                    text = "ACT_WV_PLOT5_117",
                    jump = "Story_Ep5_Option_A"
                },
                {
                    text = "ACT_WV_PLOT5_119",
                    jump = "Story_Ep5_Option_B"
                }
            }
        }
    },
    --------- Story Ep5 Option A ---------------
    Story_Ep5_Option_A = {
        {
            role = 1001001,
            say = "ACT_WV_PLOT5_118",
            state = "normal"
        },
        {
            jump = "StoryEnd"
        }
    },
    --------- Story Ep5 Option B ---------------
    Story_Ep5_Option_B = {
        {
            role = 1001001,
            say = "ACT_WV_PLOT5_120",
            state = "amazed"
        },
        {
            jump = "StoryEnd"
        }
    },
    --------- Story End ---------------
    StoryEnd = {
        {
            role = 1001001,
            say = "ACT_WV_PLOT5_121",
            state = "happy"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT5_122",
            state = "happy"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1001001
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    fadePos = "right_1",
                    role = 10001,
                    state = "amazed"
                },
                {
                    fadeIn = 0.3,
                    fadePos = "left_1",
                    role = 20004,
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT5_123",
            state = "amazed",
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT5_124",
            state = "happy",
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
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    fadePos = "right_1",
                    role = 1001001,
                    state = "normal"
                },
                {
                    fadeIn = 0.3,
                    fadePos = "left_1",
                    role = 10011,
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 梅妮亚与爱丽丝
        {
            role = 1001001,
            say = "ACT_WV_PLOT5_125",
            state = "normal",
            commends = {
                {
                    bgm = "bgm_battle",
                    time = 2
                }
            }
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT5_126",
            state = "normal"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT5_127",
            state = "normal"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT5_128",
            state = "happy"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT5_129",
            state = "normal"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT5_130",
            state = "normal"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT5_131",
            state = "normal"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT5_132",
            state = "normal"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT5_133",
            state = "normal"
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT5_134",
            state = "normal"
        },
        -- 一色清美与不二一气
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
                    fadePos = "right_1",
                    role = 10001,
                    state = "conscientious"
                },
                {
                    fadeIn = 0.3,
                    fadePos = "left_1",
                    role = 20004,
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT5_135",
            state = "conscientious",
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT5_136",
            state = "normal"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT5_137",
            state = "normal"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT5_138",
            state = "amazed"
        },
        -- 爱丽丝剧中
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
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    fadePos = "center",
                    role = 1001001,
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT5_139",
            state = "happy",
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT5_140",
            state = "happy"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT5_141A"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT5_141B"
        },
        -- 东方兔居中
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1001001
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    fadePos = "center",
                    role = 199981,
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 199981,
            say = "ACT_WV_PLOT5_142",
        },
        -- 一色清美居中
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 199981
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    fadePos = "center",
                    role = 10001,
                    state = "amazed"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT5_143",
            state = "amazed",
        },
        -- 爱丽丝居中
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
                    fadePos = "center",
                    role = 1001001,
                    state = "happy"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT5_144",
            state = "happy",
        },
        {
            role = 1001001,
            say = "ACT_WV_PLOT5_145",
            state = "happy"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1001001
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
