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

    StoryStart = {
        {
            commends = {
                {
                    scene = 2
                },
                {
                    bgm = "bg_wv_lakelady"
                }
            }
        },
        -- 湖中仙女居中
        {
            role = 199994,
            say = "ACT_WV_PLOT8_001",
            state = "conscientious",
            commends = {
                {
                    fadeIn = true,
                    role = 199994,
                },
                {
                    move = true,
                    role = 199994,
                    to = "center"
                }
            }
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_002",
            state = "conscientious"
        },
        -- 魔王与湖中仙女
        {
            role = 199999,
            say = "ACT_WV_PLOT8_003",
            state = "normal",
            commends = {
                {
                    fadeIn = true,
                    role = 199999,
                },
                {
                    move = true,
                    role = 199999,
                    to = "right"
                },
                {
                    move = true,
                    role = 199994,
                    to = "left"
                }
            }
        },
        {
            role = 199999,
            say = "ACT_WV_PLOT8_004",
            state = "conscientious"
        },
        {
            role = 199999,
            say = "ACT_WV_PLOT8_005A",
            state = "conscientious"
        },
        {
            role = 199999,
            say = "ACT_WV_PLOT8_005B",
            state = "conscientious"
        },
        {
            role = 199999,
            say = "ACT_WV_PLOT8_006",
            state = "conscientious"
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_007",
            state = "conscientious"
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_008",
            state = "normal"
        },
        {
            role = 199999,
            say = "ACT_WV_PLOT8_009",
            state = "normal"
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_010",
            state = "happy"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_011"
        },
        -- 场景切换 mark --
        {
            commends = {
                {
                    scene = 3
                },
                {
                    pauseBgm = true
                },
                {
                    fadeOut = true,
                    role = 199999,
                },
                {
                    move = true,
                    role = 199994,
                    to = "center"
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_012"
        },
        {
            menu = true,
            items = {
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
            role = 199994,
            say = "ACT_WV_PLOT8_014",
            state = "happy",
            commends = {
                {
                    fadeIn = true,
                    role = 199994,
                },
                {
                    move = true,
                    role = 199994,
                    to = "center"
                }
            }
        },
        {
            jump = "Story_Ep2"
        }
    },
    ------------- Story Ep1 Option B -------------
    Story_Ep1_Option_B = {
        -- 湖中仙女居中
        {
            role = 199994,
            say = "ACT_WV_PLOT8_016",
            state = "happy",
            commends = {
                {
                    fadeIn = true,
                    role = 199994,
                },
                {
                    move = true,
                    role = 199994,
                    to = "center"
                }
            }
        },
        {
            jump = "Story_Ep2"
        }
    },
    ------------- Story Ep2 -------------
    Story_Ep2 = {
        -- 湖中仙女居中
        {
            role = 199994,
            say = "ACT_WV_PLOT8_017",
            state = "normal",
            commends = {
                {
                    fadeIn = true,
                    role = 199994,
                },
                {
                    move = true,
                    role = 199994,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 199999,
                }
            }
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_018",
            state = "normal"
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_019",
            state = "normal"
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_020",
            state = "normal",
            commends = {
                {
                    bgm = "bg_wv_aloft"
                }
            }
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_021",
            state = "normal"
        },
        {
            menu = true,
            items = {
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
            role = 199994,
            say = "ACT_WV_PLOT8_023A",
            state = "happy"
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_023B",
            state = "happy"
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_024A",
            state = "happy"
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_024B",
            state = "happy"
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_025",
            state = "happy"
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_026",
            state = "happy"
        },
        {
            menu = true,
            items = {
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
            role = 199994,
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
            role = 199994,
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
            role = 199994,
            say = "ACT_WV_PLOT8_031",
            state = "normal"
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_032",
            state = "normal"
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_033",
            state = "normal"
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_034",
            state = "normal"
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_035",
            state = "happy"
        },
        {
            menu = true,
            items = {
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
            role = 199994,
            say = "ACT_WV_PLOT8_037",
            state = "normal"
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_038",
            state = "normal"
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_039",
            state = "normal"
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_040",
            state = "normal"
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_041",
            state = "conscientious"
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_042",
            state = "conscientious"
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_043",
            state = "conscientious"
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_044",
            state = "conscientious"
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_045",
            state = "conscientious"
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_046",
            state = "happy"
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_047",
            state = "happy"
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_048",
            state = "happy"
        },
        {
            role = 199994,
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
            role = 199994,
            say = "ACT_WV_PLOT8_053",
            state = "happy"
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_054",
            state = "happy"
        },
        {
            role = 199994,
            say = "ACT_WV_PLOT8_055",
            state = "conscientious"
        },
        -- 无角色
        {
            role = 0,
            say = "ACT_WV_PLOT8_056",
            commends = {
                {
                    fadeOut = true,
                    role = 199994,
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_057"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_058"
        },
        -- 仙女兔居中
        {
            role = 199982,
            say = "ACT_WV_PLOT8_059",
            commends = {
                {
                    fadeIn = true,
                    role = 199982,
                },
                {
                    move = true,
                    role = 199982,
                    to = "center"
                }
            }
        },
        -- 失重效果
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
        -- 场景是森林
        {
            role = 10001,
            say = "ACT_WV_PLOT8_064",
            state = "conscientious",
            commends = {
                {
                    fadeIn = true,
                    role = 10001,
                },
                {
                    move = true,
                    role = 10001,
                    to = "left"
                },
                {
                    fadeIn = true,
                    role = 20004,
                    state = "normal"
                },
                {
                    move = true,
                    role = 20004,
                    to = "right"
                },
                {
                    fadeOut = true,
                    role = 199982,
                },
                {
                    scene = 1
                }
            }
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT8_065",
            state = "sweat"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT8_066",
            state = "conscientious"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT8_067",
            state = "sweat"
        },
        -- 回忆end --
        -- 天空场景
        -- 仙女兔居中
        {
            role = 0,
            say = "ACT_WV_PLOT8_068",
            commends = {
                {
                    scene = 3
                },
                {
                    fadeIn = true,
                    role = 199982,
                },
                {
                    move = true,
                    role = 199982,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 10001,
                },
                {
                    fadeOut = true,
                    role = 20004,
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
            menu = true,
            items = {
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
            say = "ACT_WV_PLOT8_076"
        },
        {
            role = 199982,
            say = "ACT_WV_PLOT8_077"
        },
        {
            menu = true,
            items = {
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
                    shake = true,
                    role = 199982,
                    count = 3
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = true,
                    role = 199982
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
                    shake = true,
                    role = 199982,
                    count = 3
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = true,
                    role = 199982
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
                    scene = 4
                },
                {
                    pauseBgm = true
                },
                {
                    effect  ="effect_wv_fall"
                },
                {
                    cameraShake = true,
                    count = 2
                }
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
            role = 10002,
            say = "ACT_WV_PLOT8_085",
            commends = {
                {
                    fadeIn = true,
                    role = 10002,
                },
                {
                    move = true,
                    role = 10002,
                    to = "center"
                },
                {
                    bgm = "bg_wv_room"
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
            menu = true,
            items = {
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
        -- 白羽飞鸟居中
        {
            role = 10013,
            say = "ACT_WV_PLOT8_099",
            commends = {
                {
                    fadeIn = true,
                    role = 10013,
                },
                {
                    move = true,
                    role = 10013,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 10002
                }
            }
        },
        {
            menu = true,
            items = {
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
            role = 10013,
            say = "ACT_WV_PLOT8_101"
        },
        {
            jump = "Story_Ep9"
        }
    },
    --------- Story Ep8 Option B ------------
    Story_Ep8_Option_B = {
        {
            role = 10013,
            say = "ACT_WV_PLOT8_103"
        },
        {
            jump = "Story_Ep9"
        }
    },
    --------- Story Ep9 ------------
    Story_Ep9 = {
        {
            role = 10013,
            say = "ACT_WV_PLOT8_104"
        },
        {
            role = 10013,
            say = "ACT_WV_PLOT8_105"
        },
        {
            role = 10013,
            say = "ACT_WV_PLOT8_106"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_107"
        },
        {
            role = 10013,
            say = "ACT_WV_PLOT8_108"
        },
        {
            menu = true,
            items = {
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
            role = 10013,
            say = "ACT_WV_PLOT8_110"
        },
        {
            role = 10013,
            say = "ACT_WV_PLOT8_111"
        },
        {
            role = 10013,
            say = "ACT_WV_PLOT8_112"
        },
        {
            menu = true,
            items = {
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
            role = 10013,
            say = "ACT_WV_PLOT8_115"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_116"
        },
        -- CG mark --
        -- CG插入
        {
            role = 0,
            say = "ACT_WV_PLOT8_117",
            commends = {
                {
                    scene = 5
                },
                {
                    fadeOut = true,
                    role = 10013
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_118"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT8_119"
        }
    }
}
