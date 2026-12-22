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

    StoryStart = {
        -- 无角色,
        {
            commends = {
                {
                    bgm = "bg_wv_fantasy"
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT2_001"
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
            role = 10001,
            say = "ACT_WV_PLOT2_006",
            state = "conscientious",
            commends = {
                {
                    move = true,
                    role = 10001,
                    to = "left",
                    state = "normal"
                },
                {
                    move = true,
                    role = 20004,
                    to = "right",
                    state = "normal"
                }
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT2_007",
            state = "happy",
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT2_008",
            state = "happy",
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT2_009",
            state = "happy",
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT2_010",
            state = "normal",
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT2_011",
            state = "happy",
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT2_012",
            state = "amazed",
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT2_013A",
            state = "amazed",
        },
        {
            role = 20004,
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
        -- 阴影状态的东方居中出现
        {
            role = 199992,
            say = "ACT_WV_PLOT2_015",
            commends = {
                {
                    fadeOut = true,
                    role = 10001,
                },
                {
                    fadeOut = true,
                    role = 20004,
                },
                {
                    move = true,
                    to = "center",
                    role = 199992,
                    state = "normal",
                },
                {
                    fadeIn = true,
                    role = 199992,
                },
            }
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT2_016",
            state = "amazed",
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
                    role = 199992
                }
            }
        },
        -- 阴影东方居中
        {
            role = 199992,
            say = "ACT_WV_PLOT2_017",
            commends = {
                {
                    fadeOut = true,
                    role = 10001,
                },
                {
                    fadeIn = true,
                    role = 199992,
                },
                {
                    move = true,
                    role = 199992,
                    to = "center",
                }
            }
        },
        -- 东方居中
        {
            role = 10003,
            say = "ACT_WV_PLOT2_018",
            state = "angry",
            commends = {
                {
                    fadeOut = true,
                    role = 199992,
                },
                {
                    fadeIn = true,
                    role = 10003,
                },
                {
                    move = true,
                    role = 10003,
                    to = "center",
                }
            }
        },
        -- 清美和东方
        {
            role = 10001,
            say = "ACT_WV_PLOT2_019",
            state = "angry",
            commends = {
                {
                    move = true,
                    role = 10001,
                    to = "left"
                },
                {
                    fadeIn = true,
                    role = 10001,
                },
                {
                    fadeIn = true,
                    role = 10003,
                },
                {
                    move = true,
                    role = 10003,
                    to = "right"
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT2_020",
        },
        {
            role = 0,
            say = "ACT_WV_PLOT2_021",
            {
                commends = {
                    cameraShake = true,
                    count = 4
                }
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT2_022",
            state = "angry",
        },
        {
            menu = true,
            items = {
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
            commends = {
                {
                    fadeOut = true,
                    role = 10001,
                },
                {
                    fadeIn = true,
                    role = 20004,
                },
                {
                    move = true,
                    role = 20004,
                    to = "left",
                },
            } 
        },
        -- 一色清美与东方
        {
            role = 10003,
            say = "ACT_WV_PLOT2_028",
            state = "cold",
            commends = {
                {
                    fadeOut = true,
                    role = 20004,
                },
                {
                    fadeIn = true,
                    role = 10001,
                },
                {
                    move = true,
                    role = 10001,
                    to = "left",
                },
            } 
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT2_029",
            state = "cold"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT2_030",
            state = "cold"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT2_031",
            state = "cold"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT2_032",
            state = "cold"
        },
        {
            role = 10003,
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
            commends = {
                {
                    fadeOut = true,
                    role = 10001,
                },
                {
                    fadeIn = true,
                    role = 20004,
                },
                {
                    move = true,
                    role = 20004,
                    to = "left",
                },
            }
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
            commends = {
                {
                    fadeOut = true,
                    role = 20004,
                },
                {
                    fadeIn = true,
                    role = 10001,
                },
                {
                    move = true,
                    role = 10001,
                    to = "left",
                },
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT2_039",
            state = "conscientious"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT2_040",
            state = "cold"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT2_041",
            state = "cold"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT2_042",
            state = "cold"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT2_043",
            state = "cold"
        },
        -- 不二一气与东方
        {
            role = 20004,
            say = "ACT_WV_PLOT2_044A",
            state = "normal",
            commends = {
                {
                    fadeOut = true,
                    role = 10001,
                },
                {
                    fadeIn = true,
                    role = 20004,
                },
                {
                    move = true,
                    role = 20004,
                    to = "left",
                },
            }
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
            commends = {
                {
                    fadeOut = true,
                    role = 20004,
                },
                {
                    fadeIn = true,
                    role = 10001,
                },
                {
                    move = true,
                    role = 10001,
                    to = "left",
                },
            }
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
            role = 10003,
            say = "ACT_WV_PLOT2_048",
            state = "angry"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT2_049",
            state = "angry"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT2_050",
            state = "angry"
        },
        {
            role = 10003,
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
            commends = {
                {
                    fadeOut = true,
                    role = 10001,
                },
                {
                    fadeIn = true,
                    role = 20004,
                },
                {
                    move = true,
                    role = 20004,
                    to = "left",
                },
            }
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
            commends = {
                {
                    fadeOut = true,
                    role = 20004,
                },
                {
                    fadeIn = true,
                    role = 10001,
                },
                {
                    move = true,
                    role = 10001,
                    to = "left",
                },
            }
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT2_056",
            state = "cold"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT2_057A",
            state = "cold"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT2_057B",
            state = "cold"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT2_058A",
            state = "cold"
        },
        {
            role = 10003,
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
            role = 10003,
            say = "ACT_WV_PLOT2_063",
            state = "cold"
        },
        -- 不二一气与东方
        {
            role = 20004,
            say = "ACT_WV_PLOT2_064",
            state = "normal",
            commends = {
                {
                    fadeOut = true,
                    role = 10001,
                },
                {
                    fadeIn = true,
                    role = 20004,
                },
                {
                    move = true,
                    role = 20004,
                    to = "left",
                },
            }
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT2_065",
            state = "cold"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT2_066",
            state = "angry",
            commends = {
                {
                    shake = true,
                    role = 10003,
                    count = 2
                }
            }
        },
    },
}
