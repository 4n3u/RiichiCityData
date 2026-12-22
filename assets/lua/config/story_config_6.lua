return {
    -- 第六章
    -- 角色列表：
    -- 0:旁白
    -- 10001:清美:role_name_10001
    -- 20004:一气:role_name_20004
    -- 10003:东方凪:role_name_10003
    -- 10010:深濑爱丽丝:role_name_10010
    -- 10011:梅妮亚:role_name_10011

    -- 199998:阴影状态下的魔王:ACT_WV_MONSTER_006
    -- 199999:魔王:ACT_WV_MONSTER_005   --199999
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

    -- 魔王的表情(state):
    -- 01:正常——normal
    -- 02:严肃/认真——conscientious
    -- 03:受伤——injured
    


    title = "ACT_WV_PLOT6_TITLE",
    desc = "ACT_WV_PLOT6_DESC",
    -- 封面背景是魔王城
    coverBG = 2,
    coverRole = {10010,199999},


    StoryStart = {
        {
            commends = {
                {
                    bgm = "bg_wv_fantasy"
                }
            }
        },
        -- 无角色
        {
            role = 0,
            say = "ACT_WV_PLOT6_001"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT6_002"
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT6_003",
            state = "sweat",
            commends = {
                {
                    fadeIn = true,
                    role = 20004
                },
                {
                    move = true,
                    role = 20004,
                    to = "center",
                }
            }
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT6_004A",
            state = "sweat"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT6_004B",
            state = "sweat"
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT6_005",
            state = "happy",
            commends = {
                {
                    fadeIn = true,
                    role = 10001
                },
                {
                    move = true,
                    role = 10001,
                    to = "center",
                },
                {
                    fadeOut = true,
                    role = 20004
                }
            }
        },
        -- 东方兔居中
        {
            role = 199981,
            say = "ACT_WV_PLOT6_006",
            commends = {
                {
                    fadeIn = true,
                    rabbit = true,
                    role = 199981
                },
                {
                    move = true,
                    role = 199981,
                    to = "center",
                },
                {
                    fadeOut = true,
                    role = 10001
                }
            }
        },
        -- 梅妮亚与爱丽丝
        {
            role = 10011,
            say = "ACT_WV_PLOT6_007",
            state = "normal",
            commends = {
                {
                    fadeIn = true,
                    role = 10011,
                    state = "normal"
                },
                {
                    move = true,
                    role = 10011,
                    to = "left",
                },
                {
                    fadeIn = true,
                    role = 10010,
                    state = "normal"
                },
                {
                    move = true,
                    role = 10010,
                    to = "right",
                },
                {
                    fadeOut = true,
                    role = 199981
                }
            }
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT6_008",
            state = "normal"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT6_009",
            state = "happy"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_010",
            state = "normal"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT6_011",
            state = "normal"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT6_012",
            state = "normal"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT6_013",
            state = "normal"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_014",
            state = "normal"
        },
        -- bug mark --
        {
            role = 10011,
            say = "ACT_WV_PLOT6_015",
            state = "sad"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT6_016",
            state = "amazed"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT6_017",
            state = "normal"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_018",
            state = "normal"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT6_019",
            state = "normal"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT6_020",
            state = "normal"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT6_021",
            state = "normal"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_022",
            state = "amazed"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT6_023",
            state = "happy"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_024",
            state = "normal"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT6_025",
            state = "normal"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT6_026"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT6_027"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT6_028",
            state = "normal"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT6_029",
            state = "happy"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_030",
            state = "normal"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_031",
            state = "normal"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT6_032",
            state = "amazed"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_033",
            state = "normal"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_034",
            state = "normal"
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT6_035",
            state = "amazed",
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
                    role = 10010
                },
                {
                    fadeOut = true,
                    role = 10011
                }
            }
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT6_036",
            state = "sweat"
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT6_037",
            state = "normal",
            commends = {
                {
                    fadeIn = true,
                    role = 10001
                },
                {
                    move = true,
                    role = 10001,
                    to = "center",
                },
                {
                    fadeOut = true,
                    role = 20004
                }
            }
        },
        -- 爱丽丝与梅妮亚
        {
            role = 10010,
            say = "ACT_WV_PLOT6_038",
            state = "amazed",
            commends = {
                {
                    fadeIn = true,
                    role = 10010
                },
                {
                    move = true,
                    role = 10010,
                    to = "right",
                },
                {
                    fadeIn = true,
                    role = 10011
                },
                {
                    move = true,
                    role = 10011,
                    to = "left",
                },
                {
                    fadeOut = true,
                    role = 10001
                }
            }
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_039",
            state = "normal"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_040",
            state = "normal"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT6_041",
            state = "normal"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT6_042",
            state = "normal"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_043",
            state = "amazed"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT6_044",
            state = "happy"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_045",
            state = "normal"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_046",
            state = "normal"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT6_047",
            state = "normal"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT6_048",
            state = "normal"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT6_049A",
            state = "normal"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT6_049B",
            state = "normal"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT6_050",
            state = "normal"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_051",
            state = "amazed"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_052",
            state = "normal"
        },
        {
            role = 10011,
            say = "ACT_WV_PLOT6_053",
            state = "normal"
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT6_054",
            state = "happy"
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT6_055",
            state = "amazed",
            commends = {
                {
                    fadeIn = true,
                    role = 10001
                },
                {
                    move = true,
                    role = 10001,
                    to = "center",
                },
                {
                    fadeOut = true,
                    role = 10011
                },
                {
                    fadeOut = true,
                    role = 10010
                }
            }
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT6_056",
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
                    role = 10001
                }
            }
        },
        -- 阴影魔王居中
        {
            role = 199998,
            say = "ACT_WV_PLOT6_057",
            commends = {
                {
                    fadeIn = true,
                    role = 199998,
                },
                {
                    move = true,
                    role = 199998,
                    to = "center",
                },
                {
                    fadeOut = true,
                    role = 20004
                },
                {
                    pauseBgm  = true
                }
            }
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT6_058",
            state = "amazed",
            commends = {
                {
                    fadeIn = true,
                    role = 20004,
                },
                {
                    move = true,
                    role = 20004,
                    to = "center",
                },
                {
                    fadeOut = true,
                    role = 199998
                }
            }
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT6_059",
            state = "amazed",
            commends = {
                {
                    fadeIn = true,
                    role = 10001,
                },
                {
                    move = true,
                    role = 10001,
                    to = "center",
                },
                {
                    fadeOut = true,
                    role = 20004
                }
            }
        },
        -- 爱丽丝居中
        {
            role = 10010,
            say = "ACT_WV_PLOT6_060",
            state = "normal",
            commends = {
                {
                    fadeIn = true,
                    role = 10010,
                },
                {
                    move = true,
                    role = 10010,
                    to = "center",
                },
                {
                    fadeOut = true,
                    role = 10001
                }
            }
        },
        -- 魔王居中
        {
            role = 199999,--199999,
            say = "ACT_WV_PLOT6_061",
            state = "normal",
            commends = {
                {
                    fadeIn = true,
                    role = 199999,
                },
                {
                    move = true,
                    role = 199999,
                    to = "center",
                },
                {
                    fadeOut = true,
                    role = 10010
                },
                {
                    bgm = "bg_wv_devil"
                }
            }
        },
        -- 爱丽丝与魔王
        {
            role = 10010,
            say = "ACT_WV_PLOT6_062",
            state = "happy",
            commends = {
                {
                    fadeIn = true,
                    role = 199999,
                },
                {
                    move = true,
                    role = 199999,
                    to = "right",
                },
                {
                    fadeIn = true,
                    role = 10010,
                },
                {
                    move = true,
                    role = 10010,
                    to = "left",
                },
            }
        },
        {
            role = 10010,
            say = "ACT_WV_PLOT6_063",
            state = "happy"
        },
        {
            role = 199999,--199999,
            say = "ACT_WV_PLOT6_064",
            state = "conscientious"
        },
        {
            role = 199999,--199999,
            say = "ACT_WV_PLOT6_065",
            state = "conscientious"
        },
        {
            role = 199999,--199999,
            say = "ACT_WV_PLOT6_066",
            state = "normal"
        },
        {
            role = 199999,--199999,
            say = "ACT_WV_PLOT6_067",
            state = "normal"
        },
        {
            role = 199999,--199999,
            say = "ACT_WV_PLOT6_068",
            state = "normal"
        },
        -- 东方兔居中
        {
            role = 199981,
            say = "ACT_WV_PLOT6_069",
            commends = {
                {
                    fadeIn = true,
                    role = 199981,
                },
                {
                    move = true,
                    role = 199981,
                    to = "center",
                },
                {
                    fadeOut = true,
                    role = 199999,
                },
                {
                    fadeOut = true,
                    role = 10010,
                },
      
            }
        },
        -- 无角色
        {
            role = 0,
            say = "ACT_WV_PLOT6_070",
            commends = {
                {
                    fadeOut = true,
                    role = 199981,
                },
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT6_071A"
        },
        -- 东方兔居中
        {
            role = 199981,
            say = "ACT_WV_PLOT6_072",
            commends = {
                {
                    fadeIn = true,
                    role = 199981,
                },
                {
                    move = true,
                    role = 199981,
                    to = "center"
                },
      
            }
        },
        -- 无角色
        {
            role = 0,
            say = "ACT_WV_PLOT6_073",
            commends = {
                {
                    fadeOut = true,
                    role = 199981,
                },      
            }
        },
        -- 魔王居中
        {
            role = 199999,--199999,
            say = "ACT_WV_PLOT6_074",
            state = "conscientious",
            commends = {
                {
                    fadeIn = true,
                    role = 199999,
                },    
                {
                    move = true,
                    role = 199999,
                    to = "center"
                },      
            }
        },
        {
            role = 199999,--199999,
            say = "ACT_WV_PLOT6_075",
            state = "conscientious"
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT6_076",
            state = "amazed",
            commends = {
                {
                    fadeIn = true,
                    role = 20004,
                },    
                {
                    move = true,
                    role = 20004,
                    to = "center"
                },      
                {
                    fadeOut = true,
                    role = 199999
                }
            }
        },
        -- 梅妮亚居中
        {
            role = 10011,
            say = "ACT_WV_PLOT6_077",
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
                }
            }
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT6_078",
            state = "amazed",
            commends = {
                {
                    fadeIn = true,
                    role = 20004,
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
        -- 爱丽丝居中
        {
            role = 10010,
            say = "ACT_WV_PLOT6_079",
            state = "amazed",
            commends = {
                {
                    fadeIn = true,
                    role = 10010,
                },    
                {
                    move = true,
                    role = 10010,
                    to = "center"
                },      
                {
                    fadeOut = true,
                    role = 20004
                }
            }
        },
        -- 一色清美与东方
        {
            role = 10001,
            say = "ACT_WV_PLOT6_080",
            state = "happy",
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
                    role = 10003,
                    state = "cold"
                },    
                {
                    move = true,
                    role = 10003,
                    to = "right"
                },   
                {
                    fadeOut = true,
                    role = 10010
                }
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT6_081",
            state = "happy"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT6_082",
            state = "cold"
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT6_083",
            state = "uncertain",
            commends = {
                {
                    fadeIn = true,
                    role = 20004,
                },    
                {
                    move = true,
                    role = 20004,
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
            role = 20004,
            say = "ACT_WV_PLOT6_084",
            state = "uncertain"
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT6_085",
            state = "conscientious",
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
                    role = 20004
                }
            }
        },
        -- 东方与魔王
        {
            role = 10003,
            say = "ACT_WV_PLOT6_086",
            state = "cold",
            commends = {
                {
                    fadeIn = true,
                    role = 10003,
                },    
                {
                    move = true,
                    role = 10003,
                    to = "left"
                }, 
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
                    fadeOut = true,
                    role = 10001
                }
            }
        },
        {
            role = 199999,--199999,
            say = "ACT_WV_PLOT6_087",
            state = "normal"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT6_088",
            state = "cold"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT6_089",
            state = "angry",
            commends = {
                {
                    shake = true,
                    role = 10003,
                    count = 2
                }
            }
        }
    }
}
