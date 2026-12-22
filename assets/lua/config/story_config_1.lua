return {

    -- 故事场景:森林
    -- 第一章，本章登场的角色(role)为:
    -- 0:旁白
    -- 10001:清美:role_name_10001
    -- 20004:一气:role_name_20004
    -- 199991:狼:ACT_WV_MONSTER_001

    -- 清美的表情(state):
    -- 前面的序号对应着的是美术资源的后缀
    -- 01:正常——normal
    -- 02:高兴——happy
    -- 03:惊讶——amazed
    -- 04:认真——conscientious
    -- 05:生气——angry

    -- 不二一气的表情(state):
    -- 前面的序号对应着的是美术资源的后缀
    -- 01:正常——normal
    -- 02:惊讶——amazed
    -- 03:流汗——sweat
    -- 04:高兴——happy
    -- 05:疑惑——uncertain



    -- 标题:冒险的开始
    title = "ACT_WV_PLOT1_TITLE",
    -- 描述:这里是哪？又前往何处？
    desc = "ACT_WV_PLOT1_DESC",
    -- 关卡封面的背景:森林
    coverBG = 1,
    -- 关卡封面的角色:一色清美和不二一气
    coverRole = {10001,20004},

    StoryStart = {
        {
            commends = {
                {
                    pauseBgm = true
                }
            }
        },
        -- 无角色
        {
            role = 0,
            say = "ACT_WV_PLOT1_001",
        },
        {
            role = 0,
            say = "ACT_WV_PLOT1_002",
        },
        {
            role = 0,
            say = "ACT_WV_PLOT1_003",
        },
        {
            role = 0,
            say = "ACT_WV_PLOT1_004",
        },
        {
            role = 0,
            say = "ACT_WV_PLOT1_005",
        },
        {
            role = 0,
            say = "ACT_WV_PLOT1_006",
        },
        {
            role = 0,
            say = "ACT_WV_PLOT1_007",
            commends = {
                {
                    bgm = "bg_wv_fantasy"
                }
            }
        },
        -- 清美出现
        -- 此时只有清美一个角色
        {
            role = 10001,
            say = "ACT_WV_PLOT1_008",
            state = "amazed",
            commends = {
                {
                    move = true,
                    role = 10001,
                    to = "center",
                }
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT1_009",
            state = "happy"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT1_010",
            state = "happy"
        },
        -- 不二一气出现，界面左右展示
        -- 清美左，不二右
        {
            role = 20004,
            say = "ACT_WV_PLOT1_011",
            state = "happy",
            commends = {
                {
                    move = true,
                    role = 10001,
                    to = "left",
                    time = 0.0,
                },
                {
                    move = true,
                    role = 20004,
                    to = "right",
                    time = 0.0,
                }
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT1_012",
            state = "conscientious"
        },
        {
            menu = true,
            items = {
                {
                    text = "ACT_WV_PLOT1_013",
                    jump = "Story_Ep1_Option_A"
                },
                {
                    text = "ACT_WV_PLOT1_015",
                    jump = "Story_Ep1_Option_B"
                }
            }
        },
    },
    
    --------------------------故事1的选项A------------------------
    Story_Ep1_Option_A = {
        {
            role = 20004,
            say = "ACT_WV_PLOT1_014",
            state = "uncertain"
        },
        {
            jump = "Story_Ep2"
        }
    },

    --------------------------故事1的选项B------------------------
    Story_Ep1_Option_B = {
        {
            role = 10001,
            say = "ACT_WV_PLOT1_016",
            state = "happy"
        },
        {
            jump = "Story_Ep2"
        }
    },

    --------------------------故事2------------------------
    Story_Ep2 = {
        {
            role = 20004,
            say = "ACT_WV_PLOT1_017",
            state = "sweat"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT1_018",
            state = "sweat"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT1_019",
            state = "conscientious"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT1_020",
            state = "happy"
        },
        {
            menu = true,
            items = {
                {
                    text = "ACT_WV_PLOT1_021",
                    jump = "Story_Ep2_Option_A"
                },
                {
                    text = "ACT_WV_PLOT1_023",
                    jump = "Story_Ep2_Option_B"
                }
            }
        },
    },

    --------------------------故事2的选项A------------------------
    Story_Ep2_Option_A = {
        {
            role = 10001,
            say = "ACT_WV_PLOT1_022",
            state = "normal"
        },
        {
            jump = "StoryEnd"
        },
    },
    --------------------------故事2的选项B------------------------
    Story_Ep2_Option_B = {
        {
            role = 20004,
            say = "ACT_WV_PLOT1_024A",
            state = "uncertain"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT1_024B",
            state = "uncertain"
        },
        {
            jump = "StoryEnd"
        },
    },

    --------------------------故事3------------------------
    StoryEnd = {
        {
            role = 10001,
            say = "ACT_WV_PLOT1_025",
            state = "normal"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT1_026",
            state = "sweat"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT1_027",
            state = "normal"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT1_028",
            state = "normal"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT1_029",
            state = "uncertain"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT1_030",
        },
        -- 一色清美和不二一气隐去，只展示魔狼
        {
            role = 199991,
            say = "ACT_WV_PLOT1_031",
            commends = {
                {
                    move = true,
                    to = "center",
                    role = 199991,
                },
                {
                    fadeOut = true,
                    role = 10001,
                },
                {
                    fadeOut = true,
                    role = 20004
                },
                -- 摄像机抖动mark
                {
                    cameraShake = true,
                    count = 3
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT1_032",
        },
        -- 魔狼隐去，展示一色清美和不二一气
        {
            role = 10001,
            say = "ACT_WV_PLOT1_033",
            state = "amazed",
            commends = {
                {
                    fadeOut = true,
                    role = 199991,
                },
                {
                    fadeIn = true,
                    role = 10001,
                },
                {
                    fadeIn = true,
                    role = 20004
                }
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT1_034",
            state = "happy"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT1_035",
            state = "sweat"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT1_036",
            state = "sweat"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT1_037",
            state = "normal"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT1_038",
            state = "normal"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT1_039",
            state = "normal"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT1_040",
            state = "happy"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT1_041A",
            state = "happy"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT1_041B",
            state = "happy"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT1_042",
            state = "happy"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT1_043",
            state = "happy"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT1_044",
            state = "happy"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT1_045",
            state = "conscientious"
        }
    }
}