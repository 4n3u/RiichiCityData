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

    StoryStart = {
        {
            commends = {
                {
                    bgm = "bg_wv_battle"
                }
            }
        },
        -- 独眼巨人居中
        {
            role = 199996,
            say = "ACT_WV_PLOT5_001",
            commends = {
                {
                    move = true,
                    role = 199996,
                    to = "center"
                },
                {
                    fadeIn = true,
                    role = 199996
                }
            }
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT5_002",
            state = "amazed",
            commends = {
                {
                    move = true,
                    role = 20004,
                    to = "center"
                },
                {
                    fadeIn = true,
                    role = 20004,
                },
                {
                    fadeOut = true,
                    role = 199996
                }
            }
        },
        -- 东方居中
        {
            role = 10003,
            say = "ACT_WV_PLOT5_003",
            state = "cold",
            commends = {
                {
                    move = true,
                    role = 10003,
                    to = "center"
                },
                {
                    fadeIn = true,
                    role = 10003,
                },
                {
                    fadeOut = true,
                    role = 20004
                }
            }
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT5_004",
            state = "amazed",
            commends = {
                {
                    move = true,
                    role = 10001,
                    to = "center"
                },
                {
                    fadeIn = true,
                    role = 10001,
                },
                {
                    fadeOut = true,
                    role = 10003
                }
            }
        },
        -- 独眼巨人居中
        {
            role = 0,
            say = "ACT_WV_PLOT5_005",
            commends = {
                {
                    move = true,
                    role = 199996,
                    to = "center"
                },
                {
                    fadeIn = true,
                    role = 199996,
                },
                {
                    fadeOut = true,
                    role = 10001
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT5_006"
        },
        {
            menu = true,
            items = {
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
            role = 20004,
            say = "ACT_WV_PLOT5_008",
            state = "sweat",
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
                    move = true,
                    role = 20004,
                    to = "right"
                },
                {
                    fadeIn = true,
                    role = 20004,
                },
                {
                    fadeOut = true,
                    role = 199996
                }
            }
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
            role = 20004,
            say = "ACT_WV_PLOT5_011",
            state = "sweat",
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
                    move = true,
                    role = 20004,
                    to = "right"
                },
                {
                    fadeIn = true,
                    role = 20004,
                },
                {
                    fadeOut = true,
                    role = 199996
                }
            }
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
            commends = {
                {
                    move = true,
                    role = 10003,
                    to = "center"
                },
                {
                    fadeIn = true,
                    role = 10003,
                },
                {
                    fadeOut = true,
                    role = 20004
                },
                {
                    fadeOut = true,
                    role = 10001
                }
            }
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT5_014",
            state = "conscientious",
            commends = {
                {
                    move = true,
                    role = 10001,
                    to = "center"
                },
                {
                    fadeIn = true,
                    role = 10001,
                },
                {
                    fadeOut = true,
                    role = 10003
                },
            }
        },
        -- 不二一气
        {
            role = 20004,
            say = "ACT_WV_PLOT5_015",
            state = "happy",
            commends = {
                {
                    move = true,
                    role = 20004,
                    to = "center"
                },
                {
                    fadeIn = true,
                    role = 20004,
                },
                {
                    fadeOut = true,
                    role = 10001
                },
            }
        },
        -- 无角色
        {
            role = 0,
            say = "ACT_WV_PLOT5_016",
            commends = {
                {
                    fadeOut = true,
                    role = 20004
                },
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT5_017"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT5_018"
        },
        -- 东方居中
        {
            role = 10003,
            say = "ACT_WV_PLOT5_019",
            state = "happy",
            commends = {
                {
                    fadeIn = true,
                    role = 10003
                },
                {
                    move = true,
                    role = 10003,
                    to = "center"
                }
            }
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
            commends = {
                {
                    fadeIn = true,
                    role = 20004
                },
                {
                    move = true,
                    role = 20004,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 10003
                }
            }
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
            commends = {
                {
                    fadeIn = true,
                    role = 10003
                },
                {
                    fadeIn = true,
                    role = 10001
                },
                {
                    move = true,
                    role = 10003,
                    to = "right"
                },
                {
                    move = true,
                    role = 10001,
                    to = "left"
                },
                {
                    fadeOut = true,
                    role = 20004
                }
            }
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
            role = 0,
            say = "ACT_WV_PLOT5_027",
            commends = {
                {
                    fadeIn = true,
                    role = 199996
                },
                {
                    move = true,
                    role = 199996,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 10001
                },
                {
                    fadeOut = true,
                    role = 10003
                }
            }
        },
        {
            menu = true,
            items = {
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
            commends = {
                {
                    fadeIn = true,
                    role = 20004
                },
                {
                    move = true,
                    role = 20004,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 199996
                }
            }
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
            commends = {
                {
                    fadeIn = true,
                    role = 10001
                },
                {
                    move = true,
                    role = 10001,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 20004
                }
            }
        },
        -- 东方居中
        {
            role = 10003,
            say = "ACT_WV_PLOT5_032",
            state = "amazed",
            commends = {
                {
                    fadeIn = true,
                    role = 10003
                },
                {
                    move = true,
                    role = 10003,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 10001
                },
            }
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT5_033",
            state = "amazed",
            commends = {
                {
                    fadeIn = true,
                    role = 20004
                },
                {
                    move = true,
                    role = 20004,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 10003
                },
            }
        },
        {
            menu = true,
            items = {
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
            commends = {
                {
                    fadeIn = true,
                    role = 20004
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
            say = "ACT_WV_PLOT5_035",
            state = "sweat"
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT5_036",
            state = "amazed",
            commends = {
                {
                    fadeIn = true,
                    role = 10001
                },
                {
                    move = true,
                    role = 10001,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 20004
                }
            }
        },
        -- 独眼巨人居中
        {
            role = 0,
            say = "ACT_WV_PLOT5_037",
            commends = {
                {
                    fadeIn = true,
                    role = 199996
                },
                {
                    move = true,
                    role = 199996,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 10001
                }
            }
        },
        -- 东方居中
        {
            role = 0,
            say = "ACT_WV_PLOT5_038",
            commends = {
                {
                    fadeIn = true,
                    role = 10003
                },
                {
                    move = true,
                    role = 10003,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 199996
                }
            }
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
                    fadeOut = true,
                    role = 10003
                },
            }
        },
        -- 东方兔居中
        {
            role = 199981,
            say = "ACT_WV_PLOT5_041",
            commends = {
                {
                    fadeIn = true,
                    role = 199981
                },
                {
                    move = true,
                    role = 199981,
                    to = "center"
                }
            }
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT5_042",
            state = "amazed",
            commends = {
                {
                    fadeIn = true,
                    role = 10001
                },
                {
                    move = true,
                    role = 10001,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 199981
                },
            }
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT5_043",
            state = "sweat",
            commends = {
                {
                    fadeIn = true,
                    role = 20004
                },
                {
                    move = true,
                    role = 20004,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 10001
                }
            }
        },
        -- 东方兔居中
        {
            role = 199981,
            say = "ACT_WV_PLOT5_044",
            commends = {
                {
                    fadeIn = true,
                    role = 199981
                },
                {
                    move = true,
                    role = 199981,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 20004
                }
            }
        },
        {
            role = 199981,
            say = "ACT_WV_PLOT5_045",
        },
        {
            role = 199981,
            say = "ACT_WV_PLOT5_046",
            commends = {
                {
                    shake = true,
                    role = 199981,
                    count = 2
                }
            }
        },
        -- 不二一气与一色清美
        {
            role = 20004,
            say = "ACT_WV_PLOT5_047",
            state = "sweat",
            commends = {
                {
                    fadeIn = true,
                    role = 20004
                },
                {
                    fadeIn = true,
                    role = 10001
                },
                {
                    move = true,
                    role = 20004,
                    to = "left"
                },
                {
                    move = true,
                    role = 10001,
                    to = "right"
                },
                {
                    fadeOut = true,
                    role = 199981
                },
            }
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
            role = 0,
            say = "ACT_WV_PLOT5_050A",
            commends = {
                {
                    fadeIn = true,
                    role = 199996
                },
                {
                    move = true,
                    role = 199996,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 20004
                },
                {
                    fadeOut = true,
                    role = 10001
                }
            }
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
            role = 199997,
            say = "ACT_WV_PLOT5_052",
            commends = {
                {
                    fadeIn = true,
                    role = 199997,
                },
                {
                    move = true,
                    role = 199997,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 199996
                },
            }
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
            role = 199996,
            say = "ACT_WV_PLOT5_054",
            commends = {
                {
                    fadeIn = true,
                    role = 199996,
                },
                {
                    move = true,
                    role = 199996,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 199997
                },
                {
                    shake = true,
                    role = 199996,
                    count = 2
                }
            }
        },
        -- 独眼巨人消失
        {
            role = 0,
            say = "ACT_WV_PLOT5_055",
            commends = {
                {
                    fadeOut = true,
                    role = 199996,
                    time = 1
                },
                {

                }
            }
        },
        -- 不二一气与阴影梅妮亚
        {
            role = 20004,
            say = "ACT_WV_PLOT5_056",
            state = "amazed",
            commends = {
                {
                    fadeIn = true,
                    role = 199997
                },
                {
                    fadeIn = true,
                    role = 20004
                },
                {
                    move = true,
                    role = 199997,
                    to = "right"
                },
                {
                    move = true,
                    role = 20004,
                    to = "left"
                },
            }
        },
        {
            role = 199997,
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
            role = 199997,
            say = "ACT_WV_PLOT5_060"
        },
        {
            menu = true,
            items = {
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
            role = 10011,
            say = "ACT_WV_PLOT5_062",
            state = "amazed",
            commends = {
                {
                    fadeIn = true,
                    role = 10011,
                },
                {
                    move = true,
                    role = 10011,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 20004
                },
                {
                    fadeOut = true,
                    role = 199997
                }
            }
        },
        -- 一色清美与东方兔
        {
            role = 10001,
            say = "ACT_WV_PLOT5_063",
            state = "happy",
            commends = {
                {
                    fadeIn = true,
                    role = 10001,
                },
                {
                    fadeIn = true,
                    role = 199981,
                },
                {
                    move = true,
                    role = 10001,
                    to = "left"
                },
                {
                    move = true,
                    role = 199981,
                    to = "right"
                },
                {
                    fadeOut = true,
                    role = 10011
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT5_064"
        },
        {
            role = 199981,
            say = "ACT_WV_PLOT5_065"
        },
        -- 不二一气与东方兔
        {
            role = 20004,
            say = "ACT_WV_PLOT5_066",
            state = "sweat",
            commends = {
                {
                    fadeIn = true,
                    role = 20004,
                },
                {
                    move = true,
                    role = 10001,
                    to = "left"
                },
                {
                    fadeOut = true,
                    role = 10001
                }
            }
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
                    fadeOut = true,
                    role = 20004
                }
            }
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
            role = 10011,
            say = "ACT_WV_PLOT5_071A",
            state = "normal",
            commends = {
                {
                    fadeIn = true,
                    role = 10011,
                },
                {
                    move = true,
                    role = 10011,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 10001
                },
                {
                    fadeOut = true,
                    role = 199981
                }
            }
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT5_071B",
            state = "normal"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT5_072"
        },
        -- 一色清美与梅妮亚
        {
            role = 10001,
            say = "ACT_WV_PLOT5_073",
            state = "amazed",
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
                    move = true,
                    role = 10011,
                    to = "right"
                },
            }
        },
        -- 不二一气与梅妮亚
        {
            role = 20004,
            say = "ACT_WV_PLOT5_074",
            state = "uncertain",
            commends = {
                {
                    fadeIn = true,
                    role = 20004,
                },
                {
                    move = true,
                    role = 20004,
                    to = "left"
                },
                {
                    fadeOut = true,
                    role = 10001
                }
            }
        },
        {
            role = 10011,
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
            commends = {
                {
                    fadeIn = true,
                    role = 199981,
                },
                {
                    move = true,
                    role = 199981,
                    to = "left"
                },
                {
                    fadeOut = true,
                    role = 20004
                }
            }
        },
        -- 一色清美与梅妮亚
        {
            role = 10001,
            say = "ACT_WV_PLOT5_078",
            state = "normal",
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
                    fadeOut = true,
                    role = 199981
                }
            }
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT5_079",
            state = "normal"
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT5_080",
            state = "normal",
            commends = {
                {
                    move = true,
                    role = 10001,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 10011
                }
            }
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
            commends = {
                {
                    fadeIn = true,
                    role = 199981
                },
                {
                    move = true,
                    role = 199981,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 10001
                }
            }
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT5_083",
            state = "sweat",
            commends = {
                {
                    fadeIn = true,
                    role = 20004
                },
                {
                    move = true,
                    role = 20004,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 199981
                }
            }
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT5_084",
            state = "amazed",
            commends = {
                {
                    fadeIn = true,
                    role = 10001
                },
                {
                    move = true,
                    role = 10001,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 20004
                }
            }
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT5_085",
            state = "sweat",
            commends = {
                {
                    fadeIn = true,
                    role = 20004
                },
                {
                    move = true,
                    role = 20004,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 10001
                }
            }
        },
        -- 东方兔居中
        {
            role = 199981,
            say = "ACT_WV_PLOT5_086",
            commends = {
                {
                    fadeIn = true,
                    role = 199981
                },
                {
                    move = true,
                    role = 199981,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 20004
                },
                {
                    shake = true,
                    role = 199981,
                    count = 1
                }
            }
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
            commends = {
                {
                    fadeIn = true,
                    role = 10001
                },
                {
                    move = true,
                    role = 199981,
                    to = "right"
                },
                {
                    move = true,
                    role = 10001,
                    to = "left"
                }
            }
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
            commends = {
                {
                    fadeIn = true,
                    role = 20004
                },
                {
                    move = true,
                    role = 20004,
                    to = "right"
                },
                {
                    fadeOut = true,
                    role = 199981
                }
            }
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
                    fadeIn = true,
                    role = 10011
                },
                {
                    move = true,
                    role = 10011,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 20004
                },
                {
                    fadeOut = true,
                    role = 10001
                }
            }
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT5_095A",
            state = "happy",
            commends = {
                {
                    fadeIn = true,
                    role = 20004
                },
                {
                    move = true,
                    role = 20004,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 10011
                }
            }
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT5_095B",
            state = "happy"
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT5_096",
            state = "conscientious",
            commends = {
                {
                    fadeIn = true,
                    role = 10001
                },
                {
                    move = true,
                    role = 10001,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 20004
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT5_097"
        },
        -- 爱丽丝居中
        {
            role = 0,
            say = "ACT_WV_PLOT5_098",
            commends = {
                {
                    fadeIn = true,
                    role = 10010,
                    state = "happy"
                },
                {
                    move = true,
                    role = 10010,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 10001
                }
            }
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT5_099",
            state = "happy"
        },
        -- 梅妮亚与爱丽丝
        {
            role = 10011,
            say = "ACT_WV_PLOT5_100",
            state = "amazed",
            commends = {
                {
                    move = true,
                    role = 10010,
                    to = "right"
                },
                {
                    fadeIn = true,
                    role = 10011
                },
                {
                    move = true,
                    role = 10011,
                    to = "left"
                },
            }
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT5_101",
            state = "happy"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT5_102A",
            state = "happy"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT5_102B",
            state = "happy"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT5_103",
            state = "happy"
        },
        -- 一色清美与不二一气
        {
            role = 10001,
            say = "ACT_WV_PLOT5_104",
            state = "amazed",
            commends = {
                {
                    move = true,
                    role = 10001,
                    to = "left"
                },
                {
                    fadeIn = true,
                    role = 10001
                },
                {
                    move = true,
                    role = 20004,
                    to = "right"
                },
                {
                    fadeIn = true,
                    role = 20004,
                    state = "sweat"
                },
                {
                    fadeOut = true,
                    role = 10010,
                },
                {
                    fadeOut = true,
                    role = 10011,
                }
            }
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT5_105",
            state = "sweat"
        },
        -- 梅妮亚居中
        {
            role = 10011,
            say = "ACT_WV_PLOT5_106",
            state = "normal",
            commends = {
                {
                    move = true,
                    role = 10011,
                    to = "center"
                },
                {
                    fadeIn = true,
                    role = 10011
                },
                {
                    fadeOut = true,
                    role = 10001
                },
                {
                    fadeOut = true,
                    role = 20004
                },
            }
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT5_107",
            state = "normal",
            commends = {
                {
                    move = true,
                    role = 20004,
                    to = "center"
                },
                {
                    fadeIn = true,
                    role = 20004
                },
                {
                    fadeOut = true,
                    role = 10011
                },
            }
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT5_108",
            state = "amazed",
            commends = {
                {
                    move = true,
                    role = 10001,
                    to = "center"
                },
                {
                    fadeIn = true,
                    role = 10001
                },
                {
                    fadeOut = true,
                    role = 20004
                },
            }
        },
        -- 爱丽丝居中
        {
            role = 10010,
            say = "ACT_WV_PLOT5_109",
            state = "normal",
            commends = {
                {
                    move = true,
                    role = 10010,
                    to = "center"
                },
                {
                    fadeIn = true,
                    role = 10010
                },
                {
                    fadeOut = true,
                    role = 10001
                },
            }
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT5_110",
            state = "happy",
            commends = {
                {
                    move = true,
                    role = 10001,
                    to = "center"
                },
                {
                    fadeIn = true,
                    role = 10001
                },
                {
                    fadeOut = true,
                    role = 10010
                },
            }
        },
        -- 东方兔居中
        {
            role = 199981,
            say = "ACT_WV_PLOT5_111",
            commends = {
                {
                    move = true,
                    role = 199981,
                    to = "center"
                },
                {
                    fadeIn = true,
                    role = 199981
                },
                {
                    fadeOut = true,
                    role = 10001
                },
            }
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT5_112",
            state = "conscientious",
            commends = {
                {
                    move = true,
                    role = 10001,
                    to = "center"
                },
                {
                    fadeIn = true,
                    role = 10001
                },
                {
                    fadeOut = true,
                    role = 199981
                },
            }
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT5_113",
            state = "uncertain",
            commends = {
                {
                    move = true,
                    role = 20004,
                    to = "center"
                },
                {
                    fadeIn = true,
                    role = 20004
                },
                {
                    fadeOut = true,
                    role = 10001
                },
            }
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT5_114",
            state = "uncertain"
        },
        -- 梅妮亚居中
        {
            role = 10011,
            say = "ACT_WV_PLOT5_115",
            state = "amazed",
            commends = {
                {
                    move = true,
                    role = 10011,
                    to = "center"
                },
                {
                    fadeIn = true,
                    role = 10011
                },
                {
                    fadeOut = true,
                    role = 20004
                },
            }
        },
        -- 爱丽丝居中
        {
            role = 10010,
            say = "ACT_WV_PLOT5_116",
            state = "normal",
            commends = {
                {
                    move = true,
                    role = 10010,
                    to = "center"
                },
                {
                    fadeIn = true,
                    role = 10010
                },
                {
                    fadeOut = true,
                    role = 10011
                },
            }
        },
        {
            menu = true,
            items = {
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
            role = 10010,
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
            role = 10010,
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
            role = 10010,
            say = "ACT_WV_PLOT5_121",
            state = "happy"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT5_122",
            state = "happy"
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT5_123",
            state = "amazed",
            commends = {
                {
                    move = true,
                    role = 10001,
                    to = "center"
                },
                {
                    fadeIn = true,
                    role = 10001
                },
                {
                    fadeOut = true,
                    role = 10010
                },
            }
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT5_124",
            state = "happy",
            commends = {
                {
                    move = true,
                    role = 20004,
                    to = "center"
                },
                {
                    fadeIn = true,
                    role = 20004
                },
                {
                    fadeOut = true,
                    role = 10001
                },
            }
        },
        -- 梅妮亚与爱丽丝
        {
            role = 10010,
            say = "ACT_WV_PLOT5_125",
            state = "normal",
            commends = {
                {
                    move = true,
                    role = 10011,
                    to = "left"
                },
                {
                    fadeIn = true,
                    role = 10011
                },
                {
                    move = true,
                    role = 10010,
                    to = "right"
                },
                {
                    fadeIn = true,
                    role = 10010
                },
                {
                    fadeOut = true,
                    role = 20004
                },
            }
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT5_126",
            state = "normal"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT5_127",
            state = "normal"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT5_128",
            state = "happy"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT5_129",
            state = "normal"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT5_130",
            state = "normal"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT5_131",
            state = "normal"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT5_132",
            state = "normal"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT5_133",
            state = "normal"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT5_134",
            state = "normal"
        },
        -- 一色清美与不二一气
        {
            role = 10001,
            say = "ACT_WV_PLOT5_135",
            state = "conscientious",
            commends = {
                {
                    move = true,
                    role = 10001,
                    to = "left"
                },
                {
                    fadeIn = true,
                    role = 10001
                },
                {
                    move = true,
                    role = 20004,
                    to = "right"
                },
                {
                    fadeIn = true,
                    role = 20004,
                    state = "normal"
                },
                {
                    fadeOut = true,
                    role = 10010
                },
                {
                    fadeOut = true,
                    role = 10011
                },
            }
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
            role = 10010,
            say = "ACT_WV_PLOT5_139",
            state = "happy",
            commends = {
                {
                    move = true,
                    role = 10010,
                    to = "center"
                },
                {
                    fadeIn = true,
                    role = 10010
                },
                {
                    fadeOut = true,
                    role = 10001
                },
                {
                    fadeOut = true,
                    role = 20004
                },
            }
        },
        {
            role = 10010,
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
            role = 199981,
            say = "ACT_WV_PLOT5_142",
            commends = {
                {
                    move = true,
                    role = 199981,
                    to = "center"
                },
                {
                    fadeIn = true,
                    role = 199981
                },
                {
                    fadeOut = true,
                    role = 10010
                },
            }
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT5_143",
            state = "amazed",
            commends = {
                {
                    move = true,
                    role = 10001,
                    to = "center"
                },
                {
                    fadeIn = true,
                    role = 10001
                },
                {
                    fadeOut = true,
                    role = 199981
                },
            }
        },
        -- 爱丽丝居中
        {
            role = 10010,
            say = "ACT_WV_PLOT5_144",
            state = "happy",
            commends = {
                {
                    move = true,
                    role = 10010,
                    to = "center"
                },
                {
                    fadeIn = true,
                    role = 10010
                },
                {
                    fadeOut = true,
                    role = 10001
                },
            }
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT5_145",
            state = "happy"
        }
    }
}
