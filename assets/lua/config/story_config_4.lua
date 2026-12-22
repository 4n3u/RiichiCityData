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
            say = "ACT_WV_PLOT4_001"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT4_002"
        },
        -- 东方居中
        {
            role = 10003,
            say = "ACT_WV_PLOT4_003",
            state = "cold",
            commends = {
                {
                    move = true,
                    role = 10003,
                    to = "center",
                },
            }
        },
        -- 飞龙居中
        {
            role = 199995,
            say = "ACT_WV_PLOT4_004",
            commends = {
                {
                    move = true,
                    role = 199995,
                    to = "center"
                },
                {
                    fadeOut = true,
                    role = 10003
                },
                {
                    shake = true,
                    role = 199995,
                    count = 3
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT4_005A"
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
                    fadeOut = true,
                    role = 199995,
                    time = 1
                }
            }
        },
        -- 一色清美与湖中仙女
        {
            role =  199994,  
            say = "ACT_WV_PLOT4_008",
            state = "normal",
            commends = {
                {
                    move = true,
                    role = 10001,
                    to = "left",
                    state = "amazed"
                },
                {
                    move = true,
                    role =  199994,
                    to = "right"
                },
            },
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT4_009",
            state = "amazed"
        },
        -- 东方与湖中仙女
        {
            role = 10003,
            say = "ACT_WV_PLOT4_010",
            state = "amazed",
            commends = {
                {
                    move = true,
                    role = 10003,
                    to = "left"
                },
                {
                    fadeIn = true,
                    role = 10003
                },
                {
                    fadeOut = true,
                    role = 10001
                },
             
            },
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT4_011",
            state = "cold"
        },
        {
            role =  199994,  
            say = "ACT_WV_PLOT4_012",
            state = "normal"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT4_013",
            state = "amazed"
        },
        {
            role =  199994,  
            say = "ACT_WV_PLOT4_014",
            state = "normal"
        },
        {
            role =  199994,   
            say = "ACT_WV_PLOT4_015",
            state = "normal"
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
            commends = {
     
                {
                    fadeOut = true,
                    role = 10003
                },
                {
                    fadeOut = true,
                    role =  199994
                },
                {
                    move = true,
                    role = 10001,
                    to = "left"
                },
                {
                    move = true,
                    role = 20004,
                    to = "right"
                },
                {
                    fadeIn = true,
                    role = 10001
                },
                {
                    fadeIn = true,
                    role = 20004,
                    state = "happy"
                },
            },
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
            commends = {
                {
                    fadeOut = true,
                    role = 10001
                },
                {
                    move = true,
                    role = 10003,
                    to = "left"
                },
                {
                    fadeIn = true,
                    role = 10003
                }
            },
        },
        -- 一色清美与湖中仙女
        {
            role = 10001,
            say = "ACT_WV_PLOT4_023",
            state = "normal",
            commends = {
                {
                    fadeOut = true,
                    role = 10003
                },
                {
                    fadeOut = true,
                    role = 20004,
                },
                {
                    move = true,
                    role = 10001,
                    to = "left"
                },
                {
                    move = true,
                    role =  199994,
                    to = "right"
                },
                {
                    fadeIn = true,
                    role = 10001,
                },
                {
                    fadeIn = true,
                    role =  199994
                }
            },
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT4_024",
            state = "happy"
        },
        {
            role =  199994,  
            say = "ACT_WV_PLOT4_025",
            state = "normal"
        },
        -- 东方与不二一气
        {
            role = 10003,
            say = "ACT_WV_PLOT4_026",
            state = "amazed",
            commends = {
                {
                    fadeOut = true,
                    role =  199994
                },
                {
                    fadeOut = true,
                    role = 10001
                },
                {
                    fadeIn = true,
                    role = 10003
                },
                {
                    fadeIn = true,
                    role = 20004
                },
                {
                    move = true,
                    role = 10003,
                    to = "left"
                },
                {
                    move = true,
                    role = 20004,
                    to = "right"
                },
            }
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
            commends = {
                {
                    fadeOut = true,
                    role = 10003,
                },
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
                    role = 10001
                }
            }
        },
        {
            menu = true,
            items = {
                {
                    text = "ACT_WV_PLOT4_030",
                    jump = "Story_Ep2"
                }
            }
        },
    },

    Story_Ep2 = {
        -- 湖中仙女居中
        {
            role =  199994,  
            say = "ACT_WV_PLOT4_031",
            state = "normal",
            commends = {
                {
                    fadeOut = true,
                    role = 10001,
                },
                {
                    fadeIn = true,
                    role =  199994,
                },
                {
                    move = true,
                    role =  199994,
                    to = "center"
                }
            }
        },
        {
            menu = true,
            items = {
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
            role =  199994,  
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
            role =  199994,  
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
            role =  199994,  
            say = "ACT_WV_PLOT4_036",
            state = "normal",
        },
        {
            role =  199994,   
            say = "ACT_WV_PLOT4_037",
            state = "normal"
        },
        {
            role =  199994,  
            say = "ACT_WV_PLOT4_038",
            state = "normal"
        },
        {
            role =  199994,  
            say = "ACT_WV_PLOT4_039",
            state = "normal"
        },
        {
            role =  199994,  
            say = "ACT_WV_PLOT4_040",
            state = "normal"
        },
        {
            role =  199994,  
            say = "ACT_WV_PLOT4_041",
            state = "normal"
        },
        {
            menu = true,
            items = {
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
            role = 10001,
            say = "ACT_WV_PLOT4_043",
            state = "conscientious",
            commends = {
                {
                    fadeOut = true,
                    role =  199994,
                },
                {
                    fadeIn = true,
                    role = 10001,
                },
                {
                    move = true,
                    role = 10001,
                    to = "center"
                }
            }
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT4_044",
            state = "conscientious"
        },
        -- 无角色
        {
            role = 0,
            say = "ACT_WV_PLOT4_045",
            commends = {
                {
                    fadeOut = true,
                    role = 10001
                }
            }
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
            role = 10001,
            say = "ACT_WV_PLOT4_048",
            state = "amazed",
            commends = {
                {
                    move = true,
                    role = 10001,
                    to = "left"
                },
                {
                    move = true,
                    role = 20004,
                    to = "right"
                },
                {
                    fadeIn = true,
                    role = 10001
                },
                {
                    fadeIn = true,
                    role = 20004
                }
            }
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT4_049A",
            state = "uncertain"
        },
        {
            role = 10001,
            say = "ACT_WV_PLOT4_050",
            state = "happy"
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT4_051",
            state = "happy"
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT4_052",
            state = "happy",
            commends = {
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
            commends = {
                {
                    move = true,
                    role = 10001,
                    to = "left"
                },
                {
                    fadeIn = true,
                    role = 10003
                },
                {
                    move = true,
                    role = 10003,
                    to = "right"
                },   
            }
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT4_057",
            state = "amazed"
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT4_058",
            state = "happy",
            commends = {
                {
                    fadeOut = true,
                    role = 10001,
                    to = "left"
                },
                {
                    fadeOut = true,
                    role = 10003,
                    to = "left"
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
        -- 东方与一色清美
        {
            role = 10003,
            say = "ACT_WV_PLOT4_061",
            state = "cold",
            commends = {
                {
                    fadeOut = true,
                    role = 20004,
                    to = "left"
                },
                {
                    move = true,
                    role = 10003,
                    to = "left"
                },   
                {
                    fadeIn = true,
                    role = 10003,
                },
                {
                    move = true,
                    role = 10001,
                    to = "right"
                },
                {
                    fadeIn = true,
                    role = 10001,
                },
            }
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
            menu = true,
            items = {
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
                    role = 10001,
                },
            }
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
                    role = 10001,
                },
            }
        },
        {
            jump = "StoryEnd"
        }
    },
    --------- StoryEP5 ----------
    StoryEnd = {
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT4_070",
            state = "happy",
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
                    role = 10003,
                },
            }
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT4_071",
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
                    role = 10001,
                },
            }
        },
        -- 东方居中
        {
            role = 10003,
            say = "ACT_WV_PLOT4_072",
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
                    role = 20004,
                },
            }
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
                    role = 10003,
                },
            }
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT4_077",
            state = "happy",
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
                    role = 20004,
                },
            }
        },
        -- 东方居中
        {
            role = 10003,
            say = "ACT_WV_PLOT4_078",
            state = "amazed",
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
                    role = 10001,
                },
            }
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT4_079",
            state = "amazed"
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
                    pauseBgm = true
                }
            }
        },
        -- 场景切换 mark --
        {
            commends = {
                {
                    changeScene = true,
                    to = 2
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT4_084"
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT4_085A",
            state = "uncertain",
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
                    role = 10003,
                },
            }
        },
        {
            role = 20004,
            say = "ACT_WV_PLOT4_085B",
            state = "uncertain"
        },
        -- 东方居中
        {
            role = 10003,
            say = "ACT_WV_PLOT4_086",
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
                    role = 20004,
                },
            }
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT4_087",
            state = "cold"
        },
        -- 一色清美与东方
        {
            role = 10001,
            say = "ACT_WV_PLOT4_088",
            state = "amazed",
            commends = {
                {
                    move = true,
                    role = 10003,
                    to = "right"
                },   
                {
                    fadeIn = true,
                    role = 10003,
                }, 
                {
                    move = true,
                    role = 10001,
                    to = "left"
                },  
                {
                    fadeIn = true,
                    role = 10001,
                }, 
            }
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT4_089",
            state = "amazed"
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT4_090",
            state = "cold"
        },
        -- 不二一气与东方
        {
            role = 20004,
            say = "ACT_WV_PLOT4_091",
            state = "amazed",
            commends = {
                {
                    move = true,
                    role = 20004,
                    to = "left"
                },   
                {
                    fadeIn = true,
                    role = 20004,
                },
                {
                    fadeOut = true,
                    role = 10001,
                }
            }
        },
        {
            role = 10003,
            say = "ACT_WV_PLOT4_092",
            state = "cold"
        },
        -- 独眼巨人居中 --
        {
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
                    role = 20004,
                },
                {
                    fadeOut = true,
                    role = 10003,
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT4_093"
        },
        {
            role = 0,
            say = "ACT_WV_PLOT4_094"
        },
        -- 此处原本有东方的一句台词
        -- ACT_WV_PLOT4_095,该台词已删除
        {
            role = 199996,
            say = "ACT_WV_PLOT4_096",
            commends = {
                {
                    cameraShake = true,
                    count = 4
                }
            }
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT4_097",
            state = "angry",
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
                    role = 199996,
                }
            }
        },
        -- 无角色
        {
            role = 0,
            say = "ACT_WV_PLOT4_098",
            commends = {
                {
                    fadeOut = true,
                    role = 10001
                }
            }
        },
        {
            role = 0,
            say = "ACT_WV_PLOT4_099",
            commends = {
                {
                    cameraShake = true,
                    count = 2
                }
            }
        },
        -- 不二一气居中
        {
            role = 20004,
            say = "ACT_WV_PLOT4_100",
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
            }
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT4_101",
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
                    role = 20004,
                }
            }
        },
        -- 东方居中
        {
            role = 10003,
            say = "ACT_WV_PLOT4_102",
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
                    role = 10001,
                }
            }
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
                    role = 10003,
                }
            }
        },
        -- 独眼巨人居中
        {
            role = 199996,
            say = "ACT_WV_PLOT4_106",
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
                    role = 20004,
                },
                {
                    shake = true,
                    role = 199996,
                    count = 3
                }
            }
        },
        -- 一色清美居中
        {
            role = 10001,
            say = "ACT_WV_PLOT4_107",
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
                    role = 199996,
                }
            }
        }
    }
}
