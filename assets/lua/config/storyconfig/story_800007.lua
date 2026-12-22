return {
    -- 第七章

    -- 角色列表：
    -- 0:旁白
    -- 10001:清美:role_name_10001
    -- 20004:一气:role_name_20004
    -- 10003:东方凪:role_name_10003
    -- 10010:深濑爱丽丝:role_name_10010
    -- 10011:梅妮亚:role_name_10011
    -- 199993:???(阴影状态下的湖中仙女):ACT_WV_MONSTER_006 (与199994共享表情)
    -- 199994:湖中仙女:ACT_WV_MONSTER_005 (实际上就是白羽飞鸟) - 199994
    -- 199999:魔王:ACT_WV_MONSTER_005 -- 199999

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


    title = "ACT_WV_PLOT7_TITLE",
    desc = "ACT_WV_PLOT7_DESC",
    -- 封面背景是魔王城
    coverBG = 2,
    coverRole = {199999,199994},

    chapter_id = "800007",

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
                    bgm = "bgm_devil",
                    time = 1
                },
                {
                    delay = 3
                },
            }
        },
        -- 一色清美与魔王
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "left_1",
                    state = "conscientious"
                },
                {
                    fadeIn = 0.5,
                    role = 1001201,
                    fadePos = "right_1",
                    state = "normal",
                    flipX = -1
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT7_001",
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
            role = 1001201, 
            say = "ACT_WV_PLOT7_002",
            state = "normal"
        },
        {
            role = 1001201, 
            say = "ACT_WV_PLOT7_003",
            state = "normal"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT7_004"
        },
        {
            role = 1001201, 
            say = "ACT_WV_PLOT7_005",
            state = "normal"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT7_006",
            state = "conscientious"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT7_007",
            state = "conscientious"
        },
        {
            role = 1001201, 
            say = "ACT_WV_PLOT7_008",
            state = "normal"
        },
        -- 不二一气居中
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001
                },
                {
                    fadeOut = 0.3,
                    role = 1001201
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 20004,
                    fadePos = "center",
                    state = "happy"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT7_009",
            state = "happy",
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
                    role = 10003,
                    fadePos = "center",
                    state = "cold"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT7_010",
            state = "cold",
        },
        -- 爱丽丝居中
        -- 东方居中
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
                    role = 10010,
                    fadePos = "center",
                    state = "happy"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT7_011",
            state = "happy",
        },
        -- 梅妮亚居中
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10010
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10011,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT7_012",
            state = "normal",
        },
        -- 魔王居中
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
                    role = 1001201,
                    fadePos = "center",
                    state = "conscientious"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 1001201, 
            say = "ACT_WV_PLOT7_013",
            state = "conscientious",
        },
        {
            role = 1001201, 
            say = "ACT_WV_PLOT7_014",
            state = "normal"
        },
        {
            menu = {
                {
                    text = "ACT_WV_PLOT7_015",
                    jump = "Story_Ep1_Option_A"
                },
                {
                    text = "ACT_WV_PLOT7_017",
                    jump = "Story_Ep1_Option_B"
                }
            }
        }
    },
    ---------- Story Ep1 Option A ------------
    Story_Ep1_Option_A = {
        {
            role = 1001201,
            say = "ACT_WV_PLOT7_016",
            state = "normal"
        },
        {
            jump = "Story_Ep2"
        }
    },
    ---------- Story Ep1 Option B ------------
    Story_Ep1_Option_B = {
        {
            role = 1001201,
            say = "ACT_WV_PLOT7_018",
            state = "normal"
        },
        {
            jump = "Story_Ep2"
        }
    },
    ---------- Story Ep2 ------------
    Story_Ep2 = {
        {
            role = 1001201,
            say = "ACT_WV_PLOT7_019",
            state = "conscientious"
        },
        {
            menu = {
                {
                    text = "ACT_WV_PLOT7_020",
                    jump = "Story_Ep3"
                }
            }
        }
    },
    ---------- Story Ep3 ------------
    Story_Ep3 = {
        -- 一色清美与魔王
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 10001,
                    fadePos = "left_1",
                    state = "conscientious"
                },
                {
                    move = "right_1",
                    role = 1001201,
                    time = 0.3
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT7_021",
            state = "conscientious",
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT7_022",
            state = "conscientious"
        },
        {
            role = 1001201, 
            say = "ACT_WV_PLOT7_023",
            state = "conscientious"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1001201
                },
                {
                    fadeOut = 0.3,
                    role = 10001
                },
                {
                    delay = 0.4
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT7_024"
        },
        {
            commends = {
                {
                    fadeIn = 0.3,
                    role = 1001201,
                    fadePos = "center",
                    state = "injured"
                },
                {
                    delay = 0.4
                }
            }
        },
        {
            role = 1001201, 
            say = "ACT_WV_PLOT7_025",
            state = "injured",
            fontSize = 48,
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    action = "shake",
                    role = 1001201,
                    time = 0.3,
                    count = 10
                }
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT7_026",
            state = "conscientious",
            fontSize = 36
        },
        -- 魔王居中
        {
            role = 1001201, 
            say = "ACT_WV_PLOT7_027",
            state = "injured",
        },
        {
            role = 1001201, 
            say = "ACT_WV_PLOT7_028",
            state = "injured"
        },
        {
            role = 1001201, 
            say = "ACT_WV_PLOT7_029",
            state = "injured"
        },
        {
            role = 1001201, 
            say = "ACT_WV_PLOT7_030",
            state = "injured"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1001201
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 20004,
                    fadePos = "center",
                    state = "sweat"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT7_031",
            state = "sweat",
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
                    role = 10010,
                    fadePos = "center",
                    state = "happy"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 爱丽丝居中
        {
            role = 10010,
            say = "ACT_WV_PLOT7_032",
            state = "happy",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10010
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 1001201,
                    fadePos = "center",
                    state = "injured"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 魔王居中
        {
            role = 1001201, 
            say = "ACT_WV_PLOT7_033",
            state = "injured",
        },
        {
            role = 1001201, 
            say = "ACT_WV_PLOT7_034",
            state = "injured"
        },
        {
            menu = {
                {
                    text = "ACT_WV_PLOT7_035",
                    jump = "Story_Ep4"
                }
            }
        }
    },
    ---------- Story Ep4 ------------
    Story_Ep4 = {
        -- 一色清美居中
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1001201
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
            say = "ACT_WV_PLOT7_036",
            state = "conscientious",

        },
        -- 阴影状态下的湖中仙女居中
        {
            role = 1001301,
            say = "ACT_WV_PLOT7_037",
            sayRoleName = "story_role_name_0",
            commends = {
                {
                    pauseBgm = true,
                    time = 0.5
                }
            }
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT7_038",
            state = "amazed",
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
                    role = 10012,
                    fadePos = "left_1",
                    state = "conscientious"
                },
                {
                    fadeIn = 0.3,
                    role = 1001301,
                    fadePos = "right_1",
                    state = "normal",
                    flipX = -1
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 魔王与湖中仙女
        {
            role = 10012, 
            say = "ACT_WV_PLOT7_039",
            state = "conscientious",
        },
        {
            role = 1001301, 
            say = "ACT_WV_PLOT7_040",
            state = "normal",
            sayRoleName = "ACT_WV_MONSTER_005"
        },
        {
            role = 1001301, 
            say = "ACT_WV_PLOT7_041",
            state = "happy"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT7_042A"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT7_042B"
        },
        {
            role = 1001301, 
            say = "ACT_WV_PLOT7_043",
            state = "happy"
        },
        {
            role = 10012,
            say = "ACT_WV_PLOT7_044",
            state = "injured"
        },
        {
            role = 10012, 
            say = "ACT_WV_PLOT7_045",
            state = "injured"
        },
        {
            role = 1001301, 
            say = "ACT_WV_PLOT7_046",
            state = "happy"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT7_047",
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    bgm = "bgm_lakelady",
                    time = 1
                }
            }
        },
        {
            role = 1001301, 
            say = "ACT_WV_PLOT7_048",
            state = "conscientious"
        },
        {
            role = 1001301, 
            say = "ACT_WV_PLOT7_049",
            state = "conscientious"
        },
        {
            role = 1001301, 
            say = "ACT_WV_PLOT7_050",
            state = "conscientious"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10012
                },
                {
                    fadeOut = 0.3,
                    role = 1001301
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10010,
                    fadePos = "center",
                    state = "amazed"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 爱丽丝居中
        {
            role = 10010,
            say = "ACT_WV_PLOT7_051",
            state = "amazed",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10010
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 10003,
                    fadePos = "center",
                    state = "cold"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 东方居中
        {
            role = 10003,
            say = "ACT_WV_PLOT7_052A",
            state = "cold",
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT7_052B",
            state = "cold"
        },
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
                    role = 20004,
                    fadePos = "center",
                    state = "sweat"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT7_053A",
            state = "sweat",
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT7_053B",
            state = "sweat"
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
                    role = 10001,
                    fadePos = "center",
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
            say = "ACT_WV_PLOT7_054",
            state = "conscientious",
        },
        -- 魔王与湖中仙女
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
                    role = 10012,
                    fadePos = "left_1",
                    state = "conscientious"
                },
                {
                    fadeIn = 0.3,
                    role = 1001301,
                    fadePos = "right_1",
                    state = "happy",
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10012, 
            say = "ACT_WV_PLOT7_055",
            state = "conscientious",
        },
        {
            role = 1001301, 
            say = "ACT_WV_PLOT7_056",
            state = "happy"
        },
        {
            role = 10012, 
            say = "ACT_WV_PLOT7_057",
            state = "conscientious"
        },
        -- 湖中仙女居中
        {
            commends = {
                {
                    move = "center",
                    role = 1001301,
                    time = 0.5
                },
                {
                    fadeOut = 0.3,
                    role = 10012,
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 1001301, 
            say = "ACT_WV_PLOT7_058",
            state = "happy",
        },
        {
            role = 1001301, 
            say = "ACT_WV_PLOT7_059",
            state = "happy"
        },
        {
            menu = {
                {
                    text = "ACT_WV_PLOT7_060",
                    jump = "Story_Ep4_Option_A"
                },
                {
                    text = "ACT_WV_PLOT7_062",
                    jump = "Story_Ep4_Option_B"
                }
            }
        }
    },
    ---------- Story Ep4 Option A------------
    Story_Ep4_Option_A = {
        {
            role = 1001301, 
            say = "ACT_WV_PLOT7_061",
            state = "happy"
        },
        {
            jump = "StoryEnd"
        }
    },
    ---------- Story Ep4 Option B------------
    Story_Ep4_Option_B = {
        {
            role = 1001301, 
            say = "ACT_WV_PLOT7_063",
            state = "happy"
        },
        {
            jump = "StoryEnd"
        }
    },
    ---------- Story End------------
    StoryEnd = {
        -- 一色清美与湖中仙女
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10001,
                    fadePos = "left_4",
                    state = "conscientious"
                },
                {
                    move = "left_1",
                    role = 10001,
                    time = 0.5,
                },
                {
                    move = "right_1",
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
            say = "ACT_WV_PLOT7_064",
            state = "conscientious",
        },
        {
            role = 1001301, 
            say = "ACT_WV_PLOT7_065",
            state = "conscientious"
        },
        {
            role = 1001301, 
            say = "ACT_WV_PLOT7_066",
            state = "happy"
        },
        {
            role = 1001301, 
            say = "ACT_WV_PLOT7_067A",
            state = "happy"
        },
        {
            role = 1001301, 
            say = "ACT_WV_PLOT7_067B",
            state = "happy"
        },
        {
            role = 1001301, 
            say = "ACT_WV_PLOT7_068",
            state = "conscientious"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT7_069",
            state = "conscientious"
        },
        {
            role = 1001301, 
            say = "ACT_WV_PLOT7_070",
            state = "conscientious"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT7_071",
            state = "conscientious"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT7_072",
            state = "conscientious"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT7_073",
            state = "conscientious"
        },
        {
            role = 1001301, 
            say = "ACT_WV_PLOT7_074",
            state = "conscientious"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT7_075",
            state = "happy"
        },
        -- 东方与不二一气
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 1001301,
                },
                {
                    fadeOut = 0.3,
                    role = 10001,
                },
                {
                    delay = 0.3,
                },
                {
                    fadeIn = 0.3,
                    role = 20004,
                    fadePos = "right_1",
                    state = "happy"
                },
                {
                    fadeIn=  0.3,
                    role = 10003,
                    fadePos = "left_1",
                    state = "happy"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT7_076",
            state = "happy",
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT7_077",
            state = "happy"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT7_078",
            state = "happy"
        },
        -- 爱丽丝与梅妮亚
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10003,
                },
                {
                    fadeOut = 0.3,
                    role = 20004,
                },
                {
                    delay = 0.3,
                },
                {
                    fadeIn = 0.3,
                    role = 10011,
                    fadePos = "right_1",
                    state = "normal"
                },
                {
                    fadeIn=  0.3,
                    role = 10010,
                    fadePos = "left_1",
                    state = "happy"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT7_079",
            state = "happy",
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT7_080",
            state = "normal"
        },
        -- 魔王居中
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10011,
                },
                {
                    fadeOut = 0.3,
                    role = 10010,
                },
                {
                    delay = 0.3,
                },
                {
                    fadeIn = 0.3,
                    role = 10012,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10012, 
            say = "ACT_WV_PLOT7_081",
            state = "normal",
        },
        {
            role = 10012, 
            say = "ACT_WV_PLOT7_082",
            state = "normal"
        },
        -- 湖中仙女居中
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10012
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 1001301,
                    fadePos = "center",
                    state = "conscientious"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 1001301, 
            say = "ACT_WV_PLOT7_083",
            state = "conscientious",
        },
        {
            role = 1001301, 
            say = "ACT_WV_PLOT7_084",
            state = "conscientious"
        },
        {
            role = 1001301, 
            say = "ACT_WV_PLOT7_085",
            state = "conscientious"
        },
        -- 一色清美居中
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
            say = "ACT_WV_PLOT7_086",
            state = "conscientious",
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT7_087",
            state = "conscientious",
            fontSize = 48
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001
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
