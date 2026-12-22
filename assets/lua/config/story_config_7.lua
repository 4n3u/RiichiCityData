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

    StoryStart = {
        {
            commends = {
                {
                    bgm = "bg_wv_devil"
                }
            }
        },
        -- 一色清美与魔王
        {
            role = 10001,
            say = "ACT_WV_PLOT7_001",
            state = "conscientious",
            commends = {
                {
                    fadeIn = true,
                    role = 10001
                },
                {
                    move = true,
                    role = 10001,
                    to = "left",
                },
                {
                    fadeIn = true,
                    role = 199999,
                    state = "normal"
                },
                {
                    move = true,
                    role = 199999,
                    to = "right",
                }
            }
        },
        {
            role = 199999, 
            say = "ACT_WV_PLOT7_002",
            state = "normal"
        },
        {
            role = 199999, 
            say = "ACT_WV_PLOT7_003",
            state = "normal"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT7_004"
        },
        {
            role = 199999, 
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
            role = 199999, 
            say = "ACT_WV_PLOT7_008",
            state = "normal"
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT7_009",
            state = "happy",
            commends = {
                {
                    fadeIn = true,
                    role = 20004
                },
                {
                    move = true,
                    role = 20004,
                    to = "center",
                },
                {
                    fadeOut = true,
                    role = 199999
                },
                {
                    fadeOut = true,
                    role = 10001,
                }
            }
        },
        -- 东方居中
        {
            role = 10003,
            say = "ACT_WV_PLOT7_010",
            state = "cold",
            commends = {
                {
                    fadeIn = true,
                    role = 10003
                },
                {
                    move = true,
                    role = 10003,
                    to = "center",
                },
                {
                    fadeOut = true,
                    role = 20004,
                }
            }
        },
        -- 爱丽丝居中
        {
            role = 10010,
            say = "ACT_WV_PLOT7_011",
            state = "happy",
            commends = {
                {
                    fadeIn = true,
                    role = 10010
                },
                {
                    move = true,
                    role = 10010,
                    to = "center",
                },
                {
                    fadeOut = true,
                    role = 10003,
                }
            }
        },
        -- 梅妮亚居中
        {
            role = 10011,
            say = "ACT_WV_PLOT7_012",
            state = "normal",
            commends = {
                {
                    fadeIn = true,
                    role = 10011
                },
                {
                    move = true,
                    role = 10011,
                    to = "center",
                },
                {
                    fadeOut = true,
                    role = 10010,
                }
            }
        },
        -- 魔王居中
        {
            role = 199999, 
            say = "ACT_WV_PLOT7_013",
            state = "conscientious",
            commends = {
                {
                    fadeIn = true,
                    role = 199999
                },
                {
                    move = true,
                    role = 199999,
                    to = "center",
                },
                {
                    fadeOut = true,
                    role = 10011,
                }
            }
        },
        {
            role = 199999, 
            say = "ACT_WV_PLOT7_014",
            state = "normal"
        },
        {
            menu = true,
            items = {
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
            role = 199999, 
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
            role = 199999, 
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
            role = 199999, 
            say = "ACT_WV_PLOT7_019",
            state = "conscientious"
        },
        {
            menu = true,
            items = {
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
            role = 10001,
            say = "ACT_WV_PLOT7_021",
            state = "conscientious",
            commends = {
                {
                    fadeIn = true,
                    role = 10001
                },
                {
                    move = true,
                    role = 10001,
                    to = "left",
                },
                {
                    move = true,
                    role = 199999,
                    to = "right",
                },
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT7_022",
            state = "conscientious"
        },
        {
            role = 199999, 
            say = "ACT_WV_PLOT7_023",
            state = "conscientious"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT7_024"
        },
        {
            role = 199999, 
            say = "ACT_WV_PLOT7_025",
            state = "injured"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT7_026",
            state = "conscientious"
        },
        -- 魔王居中
        {
            role = 199999, 
            say = "ACT_WV_PLOT7_027",
            state = "injured",
            commends = {
                {
                    move = true,
                    role = 199999,
                    to = "center",
                },
                {
                    fadeOut = true,
                    role = 10001
                }
            }
        },
        {
            role = 199999, 
            say = "ACT_WV_PLOT7_028",
            state = "injured"
        },
        {
            role = 199999, 
            say = "ACT_WV_PLOT7_029",
            state = "injured"
        },
        {
            role = 199999, 
            say = "ACT_WV_PLOT7_030",
            state = "injured"
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT7_031",
            state = "sweat",
            commends = {
                {
                    move = true,
                    role = 20004,
                    to = "center",
                },
                {
                    fadeIn = true,
                    role = 20004
                },
                {
                    fadeOut = true,
                    role = 199999
                }
            }
        },
        -- 爱丽丝居中
        {
            role = 10010,
            say = "ACT_WV_PLOT7_032",
            state = "happy",
            commends = {
                {
                    move = true,
                    role = 10010,
                    to = "center",
                },
                {
                    fadeIn = true,
                    role = 10010
                },
                {
                    fadeOut = true,
                    role = 20004
                }
            }
        },
        -- 魔王居中
        {
            role = 199999, 
            say = "ACT_WV_PLOT7_033",
            state = "injured",
            commends = {
                {
                    move = true,
                    role = 199999,
                    to = "center",
                },
                {
                    fadeIn = true,
                    role = 199999
                },
                {
                    fadeOut = true,
                    role = 10010
                }
            }
        },
        {
            role = 199999, 
            say = "ACT_WV_PLOT7_034",
            state = "injured"
        },
        {
            menu = true,
            items = {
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
            role = 10001,
            say = "ACT_WV_PLOT7_036",
            state = "conscientious",
            commends = {
                {
                    move = true,
                    role = 10001,
                    to = "center",
                },
                {
                    fadeIn = true,
                    role = 10001
                },
                {
                    fadeOut = true,
                    role = 199999
                }
            }
        },
        -- 阴影状态下的湖中仙女居中
        {
            role = 199993,
            say = "ACT_WV_PLOT7_037",
            commends = {
                {
                    move = true,
                    role = 199993,
                    to = "center",
                },
                {
                    fadeIn = true,
                    role = 199994
                },
                {
                    fadeOut = true,
                    role = 10001
                },
                {
                    pauseBgm = true
                }
            }
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT7_038",
            state = "amazed",
            commends = {
                {
                    move = true,
                    role = 10001,
                    to = "center",
                },
                {
                    fadeIn = true,
                    role = 10001
                },
                {
                    fadeOut = true,
                    role = 199993
                }
            }
        },
        -- 魔王与湖中仙女
        {
            role = 199999, 
            say = "ACT_WV_PLOT7_039",
            state = "conscientious",
            commends = {
                {
                    move = true,
                    role = 199999,
                    to = "left",
                },
                {
                    fadeIn = true,
                    role = 199999
                },
                {
                    move = true,
                    role = 199994,
                    to = "right",
                },
                {
                    fadeIn = true,
                    role = 199994,
                    state = "normal"
                },
                {
                    fadeOut = true,
                    role = 10001
                },
                {
                    bgm = "bg_wv_lakelady"
                }
            }
        },
        {
            role = 199994, 
            say = "ACT_WV_PLOT7_040",
            state = "normal"
        },
        {
            role = 199994, 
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
            role = 199994, 
            say = "ACT_WV_PLOT7_043",
            state = "happy"
        },
        {
            role = 199999,
            say = "ACT_WV_PLOT7_044",
            state = "injured"
        },
        {
            role = 199999, 
            say = "ACT_WV_PLOT7_045",
            state = "injured"
        },
        {
            role = 199994, 
            say = "ACT_WV_PLOT7_046",
            state = "happy"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT7_047"
        },
        {
            role = 199994, 
            say = "ACT_WV_PLOT7_048",
            state = "conscientious"
        },
        {
            role = 199994, 
            say = "ACT_WV_PLOT7_049",
            state = "conscientious"
        },
        {
            role = 199994, 
            say = "ACT_WV_PLOT7_050",
            state = "conscientious"
        },
        -- 爱丽丝居中
        {
            role = 10010,
            say = "ACT_WV_PLOT7_051",
            state = "amazed",
            commends = {
                {
                    move = true,
                    role = 10010,
                    to = "center",
                },
                {
                    fadeIn = true,
                    role = 10010
                },
                {
                    fadeOut = true,
                    role = 199999
                },
                {
                    fadeOut = true,
                    role = 199994
                }
            }
        },
        -- 东方居中
        {
            role = 10003,
            say = "ACT_WV_PLOT7_052A",
            state = "cold",
            commends = {
                {
                    move = true,
                    role = 10003,
                    to = "center",
                },
                {
                    fadeIn = true,
                    role = 10003
                },
                {
                    fadeOut = true,
                    role = 10010
                }
            }
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT7_052B",
            state = "cold"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT7_053A",
            state = "sweat",
            commends = {
                {
                    move = true,
                    role = 20004,
                    to = "center",
                },
                {
                    fadeIn = true,
                    role = 20004
                },
                {
                    fadeOut = true,
                    role = 10003
                }
            }
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT7_053B",
            state = "sweat"
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT7_054",
            state = "conscientious",
            commends = {
                {
                    move = true,
                    role = 10001,
                    to = "center",
                },
                {
                    fadeIn = true,
                    role = 10001
                },
                {
                    fadeOut = true,
                    role = 20004
                }
            }
        },
        -- 魔王与湖中仙女
        {
            role = 199999, 
            say = "ACT_WV_PLOT7_055",
            state = "conscientious",
            commends = {
                {
                    move = true,
                    role = 199999,
                    to = "left",
                },
                {
                    fadeIn = true,
                    role = 199999
                },
                {
                    move = true,
                    role = 199994,
                    to = "right",
                },
                {
                    fadeIn = true,
                    role = 199994
                },
                {
                    fadeOut = true,
                    role = 10001
                }
            }
        },
        {
            role = 199994, 
            say = "ACT_WV_PLOT7_056",
            state = "happy"
        },
        {
            role = 199999, 
            say = "ACT_WV_PLOT7_057",
            state = "conscientious"
        },
        -- 湖中仙女居中
        {
            role = 199994, 
            say = "ACT_WV_PLOT7_058",
            state = "happy",
            commends = {
                {
                    move = true,
                    role = 199994,
                    to = "center",
                },
                {
                    fadeIn = true,
                    role = 199994
                },
                {
                    fadeOut = true,
                    role = 199999
                }
            }
        },
        {
            role = 199994, 
            say = "ACT_WV_PLOT7_059",
            state = "happy"
        },
        {
            menu = true,
            items = {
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
            role = 199994, 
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
            role = 199994, 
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
            role = 10001,
            say = "ACT_WV_PLOT7_064",
            state = "conscientious",
            commends = {
                {
                    move = true,
                    role = 199994,
                    to = "right",
                },
                {
                    move = true,
                    role = 10001,
                    to = "left",
                },
                {
                    fadeIn = true,
                    role = 10001
                }
            }
        },
        {
            role = 199994, 
            say = "ACT_WV_PLOT7_065",
            state = "conscientious"
        },
        {
            role = 199994, 
            say = "ACT_WV_PLOT7_066",
            state = "happy"
        },
        {
            role = 199994, 
            say = "ACT_WV_PLOT7_067A",
            state = "happy"
        },
        {
            role = 199994, 
            say = "ACT_WV_PLOT7_067B",
            state = "happy"
        },
        {
            role = 199994, 
            say = "ACT_WV_PLOT7_068",
            state = "conscientious"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT7_069",
            state = "conscientious"
        },
        {
            role = 199994, 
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
            role = 199994, 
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
            role = 10003,
            say = "ACT_WV_PLOT7_076",
            state = "happy",
            commends = {
                {
                    move = true,
                    role = 10003,
                    to = "left",
                },
                {
                    fadeIn = true,
                    role = 10003
                },
                {
                    move = true,
                    role = 20004,
                    to = "right",
                },
                {
                    fadeIn = true,
                    role = 20004,
                    state = "happy"
                },
                {
                    fadeOut = true,
                    role = 10001
                },
                {
                    fadeOut = true,
                    role = 199994
                },
            }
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
            role = 10010,
            say = "ACT_WV_PLOT7_079",
            state = "happy",
            commends = {
                {
                    move = true,
                    role = 10010,
                    to = "left",
                },
                {
                    fadeIn = true,
                    role = 10010
                },
                {
                    move = true,
                    role = 10011,
                    to = "right",
                },
                {
                    fadeIn = true,
                    role = 10011
                },
                {
                    fadeOut = true,
                    role = 10003
                },
                {
                    fadeOut = true,
                    role = 20004
                },
            }
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT7_080",
            state = "normal"
        },
        -- 魔王居中
        {
            role = 199999, 
            say = "ACT_WV_PLOT7_081",
            state = "normal",
            commends = {
                {
                    move = true,
                    role = 199999,
                    to = "center",
                },
                {
                    fadeIn = true,
                    role = 199999
                },
                {
                    fadeOut = true,
                    role = 10011
                },
                {
                    fadeOut = true,
                    role = 10010
                },
            }
        },
        {
            role = 199999, 
            say = "ACT_WV_PLOT7_082",
            state = "normal"
        },
        -- 湖中仙女居中
        {
            role = 199994, 
            say = "ACT_WV_PLOT7_083",
            state = "conscientious",
            commends = {
                {
                    move = true,
                    role = 199994,
                    to = "center",
                },
                {
                    fadeIn = true,
                    role = 199994
                },
                {
                    fadeOut = true,
                    role = 199999
                }
            }
        },
        {
            role = 199994, 
            say = "ACT_WV_PLOT7_084",
            state = "conscientious"
        },
        {
            role = 199994, 
            say = "ACT_WV_PLOT7_085",
            state = "conscientious"
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT7_086",
            state = "conscientious",
            commends = {
                {
                    move = true,
                    role = 10001,
                    to = "center",
                },
                {
                    fadeIn = true,
                    role = 10001
                },
                {
                    fadeOut = true,
                    role = 199994
                }
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT7_087",
            state = "conscientious"
        }
    }
}
