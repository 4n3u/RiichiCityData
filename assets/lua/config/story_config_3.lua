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


    StoryStart = {
        {
            commends = {
                {
                    bgm = "bg_wv_fantasy"
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT3_001"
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
            role = 10003,
            say = "ACT_WV_PLOT3_004",
            state = "angry",
            commends = {
                {
                    move = true,
                    role = 10001,
                    to = "left",
                    state = "normal"
                },
                {
                    move = true,
                    role = 10003,
                    to = "right",
                }
            }
        },
        {
            role = 10003,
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
            commends = {
                {
                    move = true,
                    role = 20004,
                    to = "left",
                },
                {
                    fadeOut = true,
                    role = 10001,
                }
            }
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT3_008",
            state = "normal"
        },
        -- 一色清美与东方
        {
            role = 10003,
            say = "ACT_WV_PLOT3_009",
            state = "cold",
            commends = {
                {
                    move = true,
                    role = 10001,
                    to = "left",
                },
                {
                    fadeIn = true,
                    role = 10001,
                },
                {

                    fadeOut = true,
                    role = 20004
                }
            }
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT3_010A",
            state = "cold"
        },
        {
            role = 10003,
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
            role = 10003,
            say = "ACT_WV_PLOT3_013",
            state = "cold"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT3_014",
            state = "conscientious"
        },
        {
            role = 10003,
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
            role = 10003,
            say = "ACT_WV_PLOT3_020",
            state = "cold"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT3_021",
            state = "amazed"
        },
        {
            role = 10003,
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
                    count = 3
                }
            }
        },
        -- 此处东方的立绘是没有法杖的
        {
            role = 10003,
            say = "ACT_WV_PLOT3_024",
            state = "amazed"
        },
        -- 此处东方的立绘是没有法杖的
        {
            role = 10003,
            say = "ACT_WV_PLOT3_025",
            state = "amazed"
        },
        -- 不二一气与东方
        {
            role = 20004,
            say = "ACT_WV_PLOT3_026",
            state = "amazed",
            commends = {
                {
                    move = true,
                    role = 20004,
                    to = "left",
                },
                {
                    fadeIn = true,
                    role = 20004,
                },
                {

                    fadeOut = true,
                    role = 10001
                }
            }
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
            commends = {
                {
                    move = true,
                    role = 10001,
                    to = "left",
                },
                {
                    fadeIn = true,
                    role = 10001,
                },
                {

                    fadeOut = true,
                    role = 20004
                }
            }
        },
        -- 此处东方的立绘是没有法杖的
        {
            role = 10003,
            say = "ACT_WV_PLOT3_029",
            state = "amazed"
        },
        {
            menu = true,
            items = {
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
            role = 10003,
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
            commends = {
                {
                    move = true,
                    role = 20004,
                    to = "left",
                },
                {
                    fadeIn = true,
                    role = 20004,
                },
                {

                    fadeOut = true,
                    role = 10001
                }
            }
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
            role = 10003,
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
            role = 10003,
            say = "ACT_WV_PLOT3_037",
            state = "cold"
        },
        -- 一色清美与东方
        {
            role = 10001,
            say = "ACT_WV_PLOT3_038",
            state = "conscientious",
            commends = {
                {
                    move = true,
                    role = 10001,
                    to = "left",
                },
                {
                    fadeIn = true,
                    role = 10001,
                },
                {

                    fadeOut = true,
                    role = 20004
                }
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT3_039",
            state = "happy"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT3_040A",
            state = "normal"
        },
        {
            role = 10003,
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
            commends = {
                {
                    move = true,
                    role = 20004,
                    to = "left",
                },
                {
                    fadeIn = true,
                    role = 20004,
                },
                {

                    fadeOut = true,
                    role = 10001
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT3_043",
        },
        -- 阴影状态下的湖中仙女 居中
        -- bug  mark
        {
            role = 199993,
            say = "ACT_WV_PLOT3_044",
            commends = {
                {
                    fadeOut = true,
                    role = 20004
                },
                {
                    fadeOut = true,
                    role = 10003
                },
                {

                    fadeIn = true,
                    role = 199993,
                },
                {
                    move = true,
                    role = 199993,
                    to = "center",
                }
            }
        },
        {
            menu = true,
            items = {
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
            role = 199993,
            say = "ACT_WV_PLOT3_046",
            state = "normal"
        },
        {
            jump = "StoryEnd"
        }
    },
    Story_Ep2_Option_B = {
        {
            role = 199993,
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
            role = 199994,
            say = "ACT_WV_PLOT3_050",
            state = "normal",
            commends = {
                {
                    fadeIn = true,
                    role = 20004
                },
                {
                    move = true,
                    role = 20004,
                    to = "left"
                },
                {
                    move = true,
                    role = 199994,
                    to = "right",
                },
                {
                    fadeOut = true,
                    role = 199993
                }
            }
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT3_051",
            state = "sweat"
        },
        -- 一色清美与湖中仙女
        {
            role = 10001,
            say = "ACT_WV_PLOT3_052",
            state = "happy",
            commends = {
                {
                    fadeOut = true,
                    role = 20004
                },
                {
                    fadeIn = true,
                    role = 10001
                },
                {
                    move = true,
                    role = 10001,
                    to = "left"
                },
            }
        },
        -- 不二一气与湖中仙女
        {
            role = 20004,
            say = "ACT_WV_PLOT3_053",
            state = "amazed",
            commends = {
                {
                    fadeOut = true,
                    role = 10001
                },
                {
                    fadeIn = true,
                    role = 20004
                },
                {
                    move = true,
                    role = 20004,
                    to = "left"
                },
            }
        },
        -- 湖中仙女居中
        {
            role = 199994,  
            say = "ACT_WV_PLOT3_054",
            state = "normal",
            commends = {
                {
                    fadeOut = true,
                    role = 20004
                },
                {
                    move = true,
                    role = 199994,
                    to = "center"
                },
            }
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
            role = 199994,  
            say = "ACT_WV_PLOT3_057",
            state = "normal"
        },
        -- 东方居中
        {
            role = 10003,
            say = "ACT_WV_PLOT3_058",
            state = "cold",
            commends = {
                {
                    fadeOut = true,
                    role = 199994
                },
                {
                    move = true,
                    role = 10003,
                    to = "center"
                },
                {
                    fadeIn = true,
                    role = 10003,
                },
            }
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT3_059",
            state = "happy",
            commends = {
                {
                    fadeOut = true,
                    role = 10003
                },
                {
                    move = true,
                    role = 20004,
                    to = "center"
                },
                {
                    fadeIn = true,
                    role = 20004,
                },
            }
        },
        -- 东方居中
        {
            role = 10003,
            say = "ACT_WV_PLOT3_060",
            state = "amazed",
            commends = {
                {
                    fadeOut = true,
                    role = 20004
                },
                {
                    move = true,
                    role = 10003,
                    to = "center"
                },
                {
                    fadeIn = true,
                    role = 10003,
                },
            }
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT3_061",
            state = "amazed",
            commends = {
                {
                    fadeOut = true,
                    role = 10003
                },
                {
                    move = true,
                    role = 10001,
                    to = "center"
                },
                {
                    fadeIn = true,
                    role = 10001,
                },
            }
        },
        -- 湖中仙女居中
        {
            role = 199994,   
            say = "ACT_WV_PLOT3_062",
            state = "normal",
            commends = {
                {
                    fadeOut = true,
                    role = 10001
                },
                {
                    move = true,
                    role = 199994,
                    to = "center",
                    state = "normal"
                },
                {
                    fadeIn = true,
                    role = 199994,
                },
            }
        },
        {
            role = 199994,  
            say = "ACT_WV_PLOT3_063",
            state = "normal"
        },
        {
            role = 199994,  
            say = "ACT_WV_PLOT3_064",
            state = "happy"
        },
        -- 东方与湖中仙女
        {
            role = 10003,
            say = "ACT_WV_PLOT3_065",
            state = "amazed",
            commends = {
                {
                    move = true,
                    role = 199994,
                    to = "right"
                },
                {
                    fadeIn = true,
                    role = 10003,
                },
                {
                    move = true,
                    role = 10003,
                    to = "left"
                },
            }
        },
        {
            role = 199994,  
            say = "ACT_WV_PLOT3_066",
            state = "happy"
        },
        {
            role = 199994,  
            say = "ACT_WV_PLOT3_067",
            state = "happy"
        },
        -- 飞龙居中
        {
            role = 199995,
            say = "ACT_WV_PLOT3_068",
            commends = {
                {
                    fadeIn = true,
                    role = 199995,
                },
                {
                    move = true,
                    role = 199995,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 10003,
                },
                {
                    fadeOut = true,
                    role = 199994,
                },
                {
                    shake = true,
                    role = 199995,
                    count = 2
                }
            }
        },
        -- 一色清美
        {
            role = 10001,
            say = "ACT_WV_PLOT3_069",
            state = "angry",
            commends = {
                {
                    fadeIn = true,
                    role = 10001,
                },
                {
                    move = true,
                    role = 10001,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 199995,
                },
            }
        },
        -- 东方
        {
            role = 10003,
            say = "ACT_WV_PLOT3_070",
            state = "amazed",
            commends = {
                {
                    fadeOut = true,
                    role = 10001,
                },
                {
                    fadeIn = true,
                    role = 10003,
                },
                {
                    move = true,
                    role = 10003,
                    to = "center"
                },
                {
                    shake = true,
                    role = 10003,
                    count = 2
                }
            }
        },
        -- 不二一气
        {
            role = 20004,
            say = "ACT_WV_PLOT3_071",
            state = "sweat",
            commends = {
                {
                    fadeOut = true,
                    role = 10003,
                },
                {
                    fadeIn = true,
                    role = 20004,
                },
                {
                    move = true,
                    role = 20004,
                    to = "center"
                }
            }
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
            commends = {
                {
                    fadeOut = true,
                    role = 20004,
                },
                {
                    move = true,
                    role = 10001,
                    to = "center"
                },
                {
                    fadeIn = true,
                    role = 10001,
                }
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT3_074",
            state = "conscientious"
        },
    },
}
