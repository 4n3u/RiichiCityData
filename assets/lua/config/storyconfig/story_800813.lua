return {
    title = "story_800813_title",
    desc = "story_800813_desc",
    chapter_id = "800813",
    chapter_unlock = "story_800813_unlock",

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
            name = "story_role_name_9"
        },
        -- 天气播报员
        [99998] = {
            role_id = 99998,
            sex = 1,
            name = "story_role_name_800810"
        },
        -- 乌帕
        [41009] = {
            role_id = 41009,
            sex = 1,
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
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "left_1",
                },
                {
                    fadeIn = 0.5,
                    role = 10037,
                    fadePos = "left_2"
                },
                {
                    fadeIn = 0.5,
                    role = 10038,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                },
                {
                    soundEffect = "se_door_open"
                },
                {
                    delay = 0.5
                },
                {
                    soundEffect = "se_door_close"
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0,
                    role = 20007,
                    fadePos = "right_4"
                },
                {
                    move = "right_2",
                    role = 20007,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 20007,
            say = "story_800813_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    bgm = "bgm_daily",
                    time = 2
                }
            }
        },
        {
            role = 20007,
            say = "story_800813_002"
        },
        {
            role = 10038,
            say = "story_800813_003",
            state = "happy",
            commends = {
                {
                    move = "right_1",
                    role = 10038,
                    time = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "story_800813_004",
            state = "happy",
            commends = {
                {
                    action = "jump",
                    role = 10001,
                    time = 0.3,
                    count = 1
                }
            }
        },
        -- 回忆
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001
                },
                {
                    fadeOut = 0.3,
                    role = 10037
                },
                {
                    fadeOut = 0.3,
                    role = 10038
                },
                {
                    fadeOut = 0.3,
                    role = 20007
                },
                {
                    sayDisplay = false
                },
                {
                    pauseBgm = true,
                    time = 0.5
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
            say = "story_800813_005"
        },
        {
            commends = {
                {
                    scene = "bg_bedroom_2",
                    transition = "black",
                    time = 1
                },
                {
                    delay = 0.5
                },
                {
                    resumeBgm = true,
                    time = 0.5
                },
                {
                    filter = "",
                    time = 0.5
                },
                {
                    fadeIn = 0.3,
                    role = 10037,
                    fadePos = "left_2"
                },
                {
                    fadeIn = 0.3,
                    role = 10001,
                    fadePos = "left_1",
                    state = "happy"
                },
                {
                    fadeIn = 0.3,
                    role = 20007,
                    fadePos = "right_1",
                    state = "angry"
                },
                {
                    fadeIn = 0.3,
                    role = 10038,
                    fadePos = "right_2"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 20007,
            say = "story_800813_006"
        },
        {
            role = 20007,
            say = "story_800813_007",
            state = "normal",
        },
        {
            role = 20007,
            say = "story_800813_008",
            state = "angry"
        },
        {
            role = 10001,
            say = "story_800813_009",
            state = "shy",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            role = 10001,
            say = "story_800813_010"
        },
        {
            role = 20007,
            say = "story_800813_011"
        },
        {
            role = 20007,
            say = "story_800813_012"
        },
        {
            role = 10037,
            say = "story_800813_013"
        },
        {
            role = 10037,
            say = "story_800813_014"
        },
        {
            role = 10037,
            say = "story_800813_015"
        },
        {
            role = 10037,
            say = "story_800813_016"
        },
        {
            role = 10037,
            say = "story_800813_017",
            state = "happy"
        },
        {
            role = 20007,
            say = "story_800813_018"
        },
        {
            role = 10037,
            say = "story_800813_019",
            state = "however"
        },
        {
            role = 20007,
            say = "story_800813_020"
        },
        {
            role = 10037,
            say = "story_800813_021",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            commends = {
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10037,
            say = "story_800813_022",
            commends = {
                {
                    role = 10001,
                    state = "shy"
                },
                {
                    role = 10038,
                    state = "however"
                }
            }
        },
        {
            role = 10037,
            say = "story_800813_023"
        },
        {
            role = 20007,
            say = "story_800813_024",
            state = "however"
        },
        {
            role = 20007,
            say = "story_800813_025",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800813_026"
        },
        {
            role = 20007,
            say = "story_800813_027",
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 20007,
                    time = 0.5
                },
                {
                    delay = 0.5
                },
                {
                    move = "center",
                    role = 10001,
                    time = 0.5
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 三人
        {
            role = 99999,
            say = "story_800813_028",
            gray = "none",
            commends = {
                {
                    role = 10001,
                    bubble = "doubt"
                },
                {
                    role = 10037,
                    bubble = "doubt"
                },
                {
                    role = 10038,
                    bubble = "doubt"
                },
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        -- 过渡
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10001
                },
                {
                    fadeOut = 0.3,
                    role = 10037
                },
                {
                    fadeOut = 0.3,
                    role = 10038
                },
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    scene = "",
                    transition = "black",
                    time = 1.5
                },
                {
                    delay = 0.5
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    delay = 3
                }
            }
        },
        {
            commends = {
                {
                    sayDisplay = false
                },
                {
                    scene = "bg_bedroom_2",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "left_2"
                },
                {
                    fadeIn = 0.5,
                    role = 10037,
                    fadePos = "center"
                },
                {
                    fadeIn = 0.5,
                    role = 20007,
                    fadePos = "right_2",
                    state = "however"
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 天气播报员
        {
            role = 99998,
            say = "story_800813_029",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    bgm = "BGM_SG_HumamCommunity",
                    time = 2
                }
            }
        },
        {
            role = 99998,
            say = "story_800813_030"
        },
        {
            role = 99998,
            say = "story_800813_031"
        },
        {
            role = 99998,
            say = "story_800813_032"
        },
        {
            role = 10001,
            say = "story_800813_033",
            bubble = "surprise",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            role = 10037,
            say = "story_800813_034",
            state = "however"
        },
        {
            role = 10001,
            say = "story_800813_035"
        },
        {
            role = 10037,
            say = "story_800813_036"
        },
        {
            role = 10037,
            say = "story_800813_037"
        },
        {
            role = 10037,
            say = "story_800813_038"
        },
        {
            role = 10037,
            say = "story_800813_039"
        },
        {
            role = 10037,
            say = "story_800813_040"
        },
        {
            role = 10037,
            say = "story_800813_041",
            state = "angry"
        },
        {
            role = 10001,
            say = "story_800813_042",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            role = 10037,
            say = "story_800813_043",
            state = "however"
        },
        {
            role = 10037,
            say = "story_800813_044"
        },
        {
            role = 10037,
            say = "story_800813_045",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800813_046"
        },
        {
            role = 10001,
            say = "story_800813_047"
        },
        {
            role = 10001,
            say = "story_800813_048",
            state = "shy"
        },
        {
            role = 10037,
            say = "story_800813_049",
            state = "however",
            bubble = "trouble",
            commends = {
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        {
            role = 10037,
            say = "story_800813_050"
        },
        {
            role = 20007,
            say = "story_800813_051",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800813_052",
        },
        {
            role = 20007,
            say = "story_800813_053",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800813_054"
        },
        {
            role = 0,
            say = "story_800813_055"
        },
        {
            role = 10037,
            say = "story_800813_056"
        },
        {
            role = 10037,
            say = "story_800813_057"
        },
        {
            role = 20007,
            say = "story_800813_058",
            state = "normal"
        },
        {
            role = 10037,
            say = "story_800813_059"
        },
        {
            role = 10037,
            say = "story_800813_060"
        },
        {
            role = 10037,
            say = "story_800813_061",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800813_062",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800813_063"
        },
        {
            role = 20007,
            say = "story_800813_064"
        },
        {
            role = 10037,
            say = "story_800813_065",
            state = "normal",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            role = 10037,
            say = "story_800813_066"
        },
        {
            role = 20007,
            say = "story_800813_067",
            state = "smile"
        },
        {
            role = 10001,
            say = "story_800813_068",
            state = "smile"
        },
        {
            role = 10001,
            say = "story_800813_069"
        },
        {
            role = 20007,
            say = "story_800813_070",
            state = "angry",
            commends = {
                {
                    action = "shake",
                    role = 20007,
                    time = 0.3,
                    count = 10
                }
            }
        },
        {
            role = 10037,
            say = "story_800813_071"
        },
        {
            role = 10001,
            say = "story_800813_072",
            state = "smile"
        },
        {
            role = 20007,
            say = "story_800813_073"
        },
        {
            role = 10001,
            say = "story_800813_074"
        },
        {
            role = 10001,
            say = "story_800813_075"
        },
        {
            role = 20007,
            say = "story_800813_076"
        },
        {
            role = 20007,
            say = "story_800813_077"
        },
        {
            role = 20007,
            say = "story_800813_078"
        },
        {
            role = 10037,
            say = "story_800813_079",
            state = "however"
        },
        {
            role = 20007,
            say = "story_800813_080",
            state = "normal"
        },
        {
            role = 10037,
            say = "story_800813_081"
        },
        {
            role = 10001,
            say = "story_800813_082",
            state = "shy"
        },
        {
            role = 10037,
            say = "story_800813_083"
        },
        {
            role = 10001,
            say = "story_800813_084",
            state = "smile"
        },
        {
            role = 10037,
            say = "story_800813_085"
        },
        {
            commends = {
                -- mark:搞鼓机械的声音
                {
                    soundEffect = "se_maintenance"
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 20007,
            say = "story_800813_086",
            state = "normal",
        },
        {
            role = 10037,
            say = "story_800813_087",
            state = "however"
        },
        {
            role = 10001,
            say = "story_800813_088",
            state = "smile"
        },
        {
            role = 10037,
            say = "story_800813_089"
        },
        {
            role = 10037,
            say = "story_800813_090",
            state = "smile"
        },
        {
            role = 10001,
            say = "story_800813_091"
        },
        {
            commends = {
                {
                    soundEffect = "se_maintenance"
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 10001,
            say = "story_800813_092"
        },
        {
            role = 20007,
            say = "story_800813_093",
            state = "happy"
        },
        {
            role = 10001,
            say = "story_800813_094"
        },
        {
            role = 10037,
            say = "story_800813_095",
            state = "normal"
        },
        {
            role = 10001,
            say = "story_800813_096",
            state = "normal"
        },
        {
            role = 10037,
            say = "story_800813_097",
            state = "smile"
        },
        {
            role = 10037,
            say = "story_800813_098"
        },
        {
            role = 10037,
            say = "story_800813_099",
            state = "happy"
        },
        {
            role = 10001,
            say = "story_800813_100",
            state = "shy"
        },
        {
            role = 10001,
            say = "story_800813_101",
            state = "smile"
        },
        {
            role = 10001,
            say = "story_800813_102",
            state = "angry"
        },
        {
            role = 10001,
            say = "story_800813_103",
            state = "smile"
        },
        {
            role = 10037,
            say = "story_800813_104",
            state = "smile"
        },
        {
            role = 10037,
            say = "story_800813_105",
            state = "however"
        },
        {
            role = 10037,
            say = "story_800813_106"
        },
        {
            role = 20007,
            say = "story_800813_107",
            state = "however"
        },
        {
            role = 20007,
            say = "story_800813_108"
        },
        -- 手机铃声
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1
                },
                {
                    soundEffect = "se_vibrate"
                },
                {
                    delay = 1.5
                },
                {
                    action = "shake",
                    role = 20007,
                    time = 0.3,
                    count = 10
                },
                {
                    role = 20007,
                    state = "angry"
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 20007,
            say = "story_800813_109",
        },
        -- 电话展示
        {
            commends = {
                {
                    move = "right_4",
                    role = 10037,
                    time = 0.7
                },
                {
                    move = "right_4",
                    role = 20007,
                    time = 0.7
                },
                {
                    delay = 0.5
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
                    soundEffect = "se_phone_up"
                },
                {
                    object = "phone_seibi",
                    show = "object_phone_call_nagi_bg"
                },
                {
                    object = "phone_seibi",
                    show = "object_phone_call_nagi_text_jp"
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 10001,
            say = "story_800813_110"
        },
        -- 接通
        {
            commends = {
                {
                    soundEffect = "se_phone_put_through"
                },
                {
                    object = "phone_seibi",
                    hide = "object_phone_call_nagi_text_jp"
                },
                {
                    object = "phone_seibi",
                    hide = "object_phone_call_nagi_bg"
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
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "story_800813_111",
            state = "normal"
        },
        {
            role = 10003,
            say = "story_800813_112"
        },
        {
            role = 10003,
            say = "story_800813_113"
        },
        {
            role = 10001,
            say = "story_800813_114",
            state = "however"
        },
        {
            role = 10003,
            say = "story_800813_115"
        },
        {
            role = 10003,
            say = "story_800813_116"
        },
        -- 做一个黑屏的退场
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
                {
                    object = "phone_seibi",
                    playAnim = "Phone_Close",
                    time = 1
                },
                {
                    filter = "bg_black",
                    color = {0,0,0,1},
                    layer = "forward",
                    time = 1
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    fadeOut = 0.3,
                    role = 10001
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