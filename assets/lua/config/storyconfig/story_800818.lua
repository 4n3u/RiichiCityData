return {
    title = "story_800818_title",
    desc = "story_800818_desc",
    chapter_id = "800818",
    chapter_unlock = "story_800818_unlock",

    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    lan_set = {
        ["en"] = true,
        ["ko"] = true,
        ["cn"] = true,
        ["chs"] = true,
    },
    Objects = {
        ["phone_seibi"] = {
            name = "phone_seibi",
            desc = "清美手机"
        }
    },
    Actors = {
        -- 旁白
        [0] = {
            role_id = 0,
            sex = 2
        },
        [10001] = {
            role_id = 10001,
            name = "role_name_10001",
            sex = 1,
            scale = {x = 0.85, y = 0.85},
            offset = {x = -110, y = -50}
        },
        -- 东方
        [10003] = {
            role_id = 10003,
            name = "role_name_10003",
            sex = 1,
            scale = {x = 1.1,y = 1.1},
            offset = {x = -20, y = -90}
        },
        -- 冈部伦太郎
        [20007] = {
            role_id = 20007,
            sex = 2,
            scale = {x = 0.83,y = 0.83},
            offset = {x = -180, y = 0}
        },
        -- 冈部伦太郎
        [2000701] = {
            role_id = 20007,
            sex = 2,
            custom = "npc_2000701",
            scale = {x = 0.78,y = 0.78},
            offset = {x = -60, y = -35}
        },
        -- 牧濑红莉栖
        [10037] = {
            role_id = 10037,
            sex = 1,
            scale = {x = 0.91,y = 0.91},
            offset = {x = -150, y = -60}
        },
        -- 椎名真由理
        [10038] = {
            role_id = 10038,
            sex = 1,
            scale = {x = 0.88,y = 0.88},
            offset = {x = -110, y = -90}
        },
        -- 三人
        [99999] = {
            role_id = 0,
            sex = 1,
            name = "story_role_name_800808"
        },
        -- 天气播报员
        [99998] = {
            role_id = 0,
            sex = 1,
            name = "role_name_20001"
        },
        -- 乌帕
        [41009] = {
            role_id = 41009,
            sex = 1,
        },
        -- 铃羽
        [41004] = {
            role_id = 41001,
            sex = 1,
            name = "story_role_name_0"
        },
        -- 黑衣人ABC
        [41005] = {
            role_id = 41005,
            sex = 2,
            name = "story_role_name_41005",
            scale = {x = 1.04, y = 1.05},
            offset = {x = 0, y = -300},
            custom = "npc_41005"
        },
        [41006] = {
            role_id = 41006,
            sex = 2,
            name = "story_role_name_41006",
            scale = {x = 1.04, y = 1.05},
            offset = {x = 0, y = -300},
            custom = "npc_41005"
        },
        [41007] = {
            role_id = 41007,
            sex = 2,
            name = "story_role_name_41007",
            scale = {x = 1.04, y = 1.05},
            offset = {x = 0, y = -300},
            custom = "npc_41005"
        },
    },
    StoryStart = {
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 0
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    setSayDialog = "GuideSayDialog"
                },
                -- mark：卧室
                {
                    scene = "bg_bedroom_2",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
            }
        },
        {
            role = 0,
            say = "story_800818_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    bgm = "amb_rain_1",
                    time = 2
                }
            }
        },
        -- 手机
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "left_2",
                    state = "shy"
                },
                {
                    object = "phone_seibi",
                    move = "center",
                    time = 0
                },
                {
                    object = "phone_seibi",
                    playAnim = "Phone_Open",
                    time = 1
                },
                {
                    object = "phone_seibi",
                    show = "object_phone_call_on_nagi_bg"
                },
                {
                    object = "phone_seibi",
                    show = "object_phone_call_on_nagi_text_jp"
                },
                {
                    delay = 1.5
                },
            }
        },
        {
            role = 10001,
            say = "story_800818_002"
        },
        {
            role = 10001,
            say = "story_800818_003"
        },
        {
            role = 10003,
            say = "story_800818_004"
        },
        {
            role = 10003,
            say = "story_800818_005"
        },
        {
            role = 10003,
            say = "story_800818_006"
        },
        {
            role = 10003,
            say = "story_800818_007"
        },
        {
            role = 10001,
            say = "story_800818_008",
            state = "angry"
        },
        -- 电话挂断
        {
            commends = {
                {
                    soundEffect = "se_phone_hang_up"
                },
                {
                    commends = {
                        {
                            object = "phone_seibi",
                            hide = "object_phone_call_on_nagi_bg"
                        },
                        {
                            object = "phone_seibi",
                            hide = "object_phone_call_on_nagi_text_jp"
                        },
                    }
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "story_800818_009",
            state = "however",
            bubble = "trouble",
            commends = {
                {
                    soundEffect = "se_bubble_trouble"
                },
                {
                    object = "phone_seibi",
                    playAnim = "Phone_Close",
                    time = 1
                }
            }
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
                    fadeIn = 0.5,
                    role = 10037,
                    fadePos = "center",
                    state = "however"
                },
                {
                    fadeIn = 0.5,
                    role = 10038,
                    fadePos = "right_2",
                    state = "shy"
                },
                {
                    fadeIn = 0.5,
                    role = 20007,
                    fadePos = "left_2"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10038,
            say = "story_800818_010"
        },
        {
            role = 10038,
            say = "story_800818_011"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10038,
                },
                {
                    fadeOut = 0.3,
                    role = 10037,
                },
                {
                    fadeOut = 0.3,
                    role = 20007,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "center",
                    state = "shy"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "story_800818_012"
        },
        {
            role = 10001,
            say = "story_800818_013"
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
                    fadeIn = 0.5,
                    role = 10037,
                    fadePos = "center",
                    state = "however"
                },
                {
                    fadeIn = 0.5,
                    role = 10038,
                    fadePos = "right_2",
                    state = "shy"
                },
                {
                    fadeIn = 0.5,
                    role = 20007,
                    fadePos = "left_2"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10037,
            say = "story_800818_014"
        },
        {
            role = 10001,
            say = "story_800818_015"
        },
        {
            role = 20007,
            say = "story_800818_016"
        },
        {
            role = 10001,
            say = "story_800818_017"
        },
        {
            role = 20007,
            say = "story_800818_018",
            bubble = "say",
        },
        {
            role = 10001,
            say = "story_800818_019"
        },
        {
            role = 10037,
            say = "story_800818_020"
        },
        {
            role = 10038,
            say = "story_800818_021",
            state = "happy"
        },
        {
            role = 20007,
            say = "story_800818_022",
            state = "however"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10038,
                },
                {
                    fadeOut = 0.3,
                    role = 10037,
                },
                {
                    fadeOut = 0.3,
                    role = 20007,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "center",
                    state = "smile"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "story_800818_023"
        },
        {
            role = 10001,
            say = "story_800818_024",
            state = "shy"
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
                    fadeIn = 0.5,
                    role = 10037,
                    fadePos = "center",
                    state = "however"
                },
                {
                    fadeIn = 0.5,
                    role = 10038,
                    fadePos = "right_2",
                    state = "shy"
                },
                {
                    fadeIn = 0.5,
                    role = 20007,
                    fadePos = "left_2",
                    state = "normal"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 20007,
            say = "story_800818_025"
        },
        {
            role = 10038,
            say = "story_800818_026"
        },
        {
            role = 10037,
            say = "story_800818_027"
        },
        {
            role = 10037,
            say = "story_800818_028"
        },
        {
            role = 20007,
            say = "story_800818_029"
        },
        {
            role = 20007,
            say = "story_800818_030"
        },
        {
            role = 20007,
            say = "story_800818_031"
        },
        {
            role = 10037,
            say = "story_800818_032",
            state = "angry",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        {
            role = 20007,
            say = "story_800818_033",
            state = "angry",
            commends = {
                {
                    role = 10037,
                    state = "however"
                }
            }
        },
        {
            role = 20007,
            say = "story_800818_034"
        },
        {
            role = 10037,
            say = "story_800818_035"
        },
        {
            role = 20007,
            say = "story_800818_036",
            state = "normal"
        },
        {
            role = 10037,
            say = "story_800818_037"
        },
        {
            role = 10037,
            say = "story_800818_038"
        },
        {
            role = 10038,
            say = "story_800818_039",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            role = 10037,
            say = "story_800818_040"
        },
        {
            role = 10037,
            say = "story_800818_041"
        },
        {
            role = 20007,
            say = "story_800818_042",
            state = "angry"
        },
        -- 回忆
        {
            commends = {
                {
                    sayDisplay = false
                },
                {
                    pauseBgm = true,
                    time = 0.5
                },
                {
                    fadeOut = 0.3,
                    role = 10037
                },
                {
                    fadeOut = 0.3,
                    role = 20007
                },
                {
                    fadeOut = 0.3,
                    role = 10038
                },
                {
                    scene = "dr_prologue_bg02",
                    transition = "black",
                    time = 1
                },
                {
                    delay = 0.5
                },
                {
                    filter = "white",
                    layer = "forward",
                    time = 0.5,
                    color = { 240, 135, 25, 0.2 }
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "center",
                    state = "YANSU"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "story_800818_043",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 10001,
            say = "story_800818_044"
        },
        {
            commends = {
                {
                    sayDisplay = false
                },
                {
                    scene = "bg_bedroom_2",
                    transition = "black",
                    time = 1
                },
                {
                    delay = 0.5
                },
                {
                    filter = "",
                    time = 0.5
                },
                {
                    fadeIn = 0.3,
                    role = 10037,
                    fadePos = "center",
                    state = "however"
                },
                {
                    fadeIn = 0.3,
                    role = 20007,
                    fadePos = "left_2",
                    state = "angry"
                },
                {
                    fadeIn = 0.3,
                    role = 10038,
                    fadePos = "right_2",
                    state = "shy"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 20007,
            say = "story_800818_045",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    resumeBgm = true,
                    time = 0.5
                }
            }
        },
        {
            role = 10037,
            say = "story_800818_046"
        },
        {
            role = 20007,
            say = "story_800818_047"
        },
        {
            role = 10037,
            say = "story_800818_048",
            state = "angry"
        },
        {
            role = 10001,
            say = "story_800818_049",
            commends = {
                {
                    role = 10037,
                    state = "normal"
                }
            }
        },
        {
            role = 10037,
            say = "story_800818_050",
        },
        {
            role = 10037,
            say = "story_800818_051"
        },
        {
            role = 10037,
            say = "story_800818_052"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10038,
                },
                {
                    fadeOut = 0.3,
                    role = 10037,
                },
                {
                    fadeOut = 0.3,
                    role = 20007,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "center",
                    state = "angry"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "story_800818_053"
        },
        {
            role = 10001,
            say = "story_800818_054"
        },
        -- 敲门声
        {
            commends = {
                {
                    soundEffect = "se_door_knock_heavy"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10038,
            say = "story_800818_055"
        },
        {
            role = 10001,
            say = "story_800818_056",
            state = "angry"
        },
        {
            role = 10001,
            say = "story_800818_057"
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
                    fadeIn = 0.5,
                    role = 20007,
                    fadePos = "center",
                    state = "angry"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 20007,
            say = "story_800818_058"
        },
        {
            commends = {
                {
                    move = "left_1",
                    role = 20007,
                    time = 0.5
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 0,
            say = "story_800818_059"
        },
        {
            commends = {
                {
                    soundEffect = "se_door_knock_quite_heavy"
                },
                {
                    delay = 1
                },
                {
                    fadeOut = 0.3,
                    role = 20007,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    state = "angry"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "story_800818_060"
        },
        {
            commends = {
                {
                    move = "right_2",
                    role = 10001,
                    time = 1
                },
                {
                    pauseBgm = true,
                    time = 0.5
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_800818_061"
        },
        {
            role = 0,
            say = "story_800818_062",
            commends = {
                {
                    soundEffect = "se_door_open_heavy"
                },
                {
                    bgm = "bgm_question",
                    time = 2
                },
                {
                    move = "left_2",
                    role = 10001,
                    time = 0.5
                },
                {
                    fadeIn = 0,
                    role = 41005,
                    fadePos = "right_4"
                },
                {
                    fadeIn = 0,
                    role = 41006,
                    fadePos = "right_4"
                },
                {
                    fadeIn = 0,
                    role = 41007,
                    fadePos = "right_4"
                },
                {
                    move = "center",
                    role = 41006,
                    time = 0.5
                },
                {
                    move = "right_1",
                    role = 41005,
                    time = 0.5
                },
                {
                    move = "right_2",
                    role = 41007,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "story_800818_063",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        {
            role = 10001,
            say = "story_800818_064"
        },
        -- 黑衣人A
        {
            role = 41005,
            say = "story_800818_065"
        },
        {
            role = 41005,
            say = "story_800818_066"
        },
        {
            role = 10001,
            say = "story_800818_067"
        },
        {
            role = 20007,
            say = "story_800818_068"
        },
        {
            role = 10037,
            say = "story_800818_069"
        },
        {
            role = 41005,
            say = "story_800818_070"
        },
        {
            role = 41005,
            say = "story_800818_071"
        },
        {
            role = 10037,
            say = "story_800818_072"
        },
        {
            commends = {
                {
                    move = "left_2",
                    role = 41006,
                    time = 0.5
                },
                {
                    move = "center",
                    role = 41005,
                    time = 0.5
                },
                {
                    move = "left_4",
                    role = 10001,
                    time = 0.5
                },
                {
                    delay = 0.7
                },
                {
                    action = "squat",
                    role = 41006,
                    time = 0.5,
                    count = 1
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 41006,
            say = "story_800818_073"
        },
        {
            role = 0,
            say = "story_800818_074"
        },
        {
            role = 20007,
            say = "story_800818_075"
        },
        {
            role = 20007,
            say = "story_800818_076"
        },
        {
            role = 41005,
            say = "story_800818_077"
        },
        {
            role = 10037,
            say = "story_800818_078"
        },
        {
            role = 0,
            say = "story_800818_079",
            commends = {
                {
                    soundEffect = "se_glock_keep"
                }
            }
        },
        {
            role = 41005,
            say = "story_800818_080"
        },
        {
            role = 41005,
            say = "story_800818_081"
        },
        {
            commends = {
                {
                    soundEffect = "se_glock_fire"
                },
                {
                    action = "shake",
                    role = 41005,
                    time = 0.3,
                    count = 10
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 41005,
            say = "story_800818_082"
        },
        {
            role = 0,
            say = "story_800818_083"
        },
        {
            role = 41004,
            say = "story_800818_084"
        },
        {
            role = 41006,
            say = "story_800818_085"
        },
        {
            role = 41004,
            say = "story_800818_086"
        },
        -- 枪声大作
        {
            commends = {
                {
                    soundEffect = "se_glock_fire_auto"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 41004,
            say = "story_800818_087"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 41005
                },
                {
                    fadeOut = 0.3,
                    role = 41006
                },
                {
                    fadeOut = 0.3,
                    role = 41007
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 20007,
                    fadePos = "center",
                    state = "angry"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 20007,
            say = "story_800818_088"
        },
        {
            role = 20007,
            say = "story_800818_089"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 20007
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "center",
                    state = "angry"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "story_800818_090"
        },
        {
            role = 10001,
            say = "story_800818_091"
        },
        -- CG
        {
            commends = {
                -- 枪声
                {
                    soundEffect = "se_glock_fire"
                },
                {
                    action = "shake",
                    role = 10001,
                    time = 0.3,
                    count = 10
                },
                {
                    delay = 0.3
                },
                -- 耳鸣
                {
                    bgm = "amb_tinnitus",
                    time = 2
                },
                {
                    filter = "white",
                    color = {255,0,0,1},
                    layer = "forward",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    scene = "cg_800818_1",
                    transition = "blur",
                    time = 0
                },
                {
                    filter = "",
                    time = 1
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10001,
            say = "story_800818_092"
        },
        {
            role = 20007,
            say = "story_800818_093"
        },
        {
            role = 0,
            say = "story_800818_094"
        },
        {
            commends = {
                {
                    soundEffect = "se_collision"
                },
                {
                    delay = 0.3
                },
                {
                    filter = "white",
                    color = {255,0,0,1},
                    layer = "forward",
                    time = 1
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10038,
            say = "story_800818_095"
        },
        {
            role = 10037,
            say = "story_800818_096"
        },
        {
            role = 20007,
            say = "story_800818_097"
        },
        {
            commends = {
                {
                    cameraShake = true,
                    time = 0.3,
                    count = 10
                },
                {
                    scene = "cg_800818_2",
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 0,
            say = "story_800818_098",
        },
        {
            role = 0,
            say = "story_800818_099"
        },
        {
            role = 20007,
            say = "story_800818_100"
        },
        {
            role = 41004,
            say = "story_800818_101"
        },
        {
            role = 41004,
            say = "story_800818_102"
        },
        {
            role = 20007,
            say = "story_800818_103"
        },
        {
            role = 0,
            say = "story_800818_104"
        },
        {
            commends = {
                {
                    scene = "white",
                    transition = "white",
                    time = 1
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_800818_105"
        },
        {
            role = 0,
            say = "story_800818_106"
        },
        {
            role = 41004,
            say = "story_800818_107"
        },
        {
            role = 20007,
            say = "story_800818_108"
        },
        {
            role = 41004,
            say = "story_800818_109"
        },
        {
            role = 0,
            say = "story_800818_110"
        },
        -- 做一个黑屏的退场
        {
            commends = {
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
    },
}