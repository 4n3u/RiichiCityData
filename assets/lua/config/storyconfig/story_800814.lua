return {
    title = "story_800814_title",
    desc = "story_800814_desc",
    chapter_id = "800814",
    chapter_unlock = "story_800814_unlock",

    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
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
            role_id = 0,
            sex = 1,
            name = "story_role_name_800810"
        },
        -- DORADORA
        [30008] = {
            role_id = 30008,
            name = "story_role_name_6",
            sex = 1,
            custom = "npc_30008",
            scale = {x = 0.5, y = 0.5},
            offset = {x = -100, y = -80}
        }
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
                -- mark：街道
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
                    fadePos = "center",
                    state = "however"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "story_800814_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
            }
        },
        {
            commends = {
                {
                    soundEffect = "se_phone_hang_up"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10001,
            say = "story_800814_002",
            state = "angry"
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10037,
                    fadePos = "left_2",
                    state = "however"
                },
                {
                    fadeIn = 0.5,
                    role = 20007,
                    fadePos = "right_2",
                    state = "normal"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10037,
            say = "story_800814_003",
            commends = {
                {
                    bgm = "BGM_SG_HumamCommunity",
                    time = 2
                },
            }
        },
        {
            role = 10001,
            say = "story_800814_004"
        },
        {
            role = 10001,
            say = "story_800814_005",
            state = "shy"
        },
        {
            role = 20007,
            say = "story_800814_006"
        },
        {
            role = 10001,
            say = "story_800814_007",
            state = "smile"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10037
                },
                {
                    fadeOut = 0.3,
                    role = 20007
                },
                {
                    delay = 0.3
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
                    fadeIn = 0,
                    role = 30008,
                    fadePos = "right_4"
                },
                {
                    fadeIn = 0,
                    role = 10038,
                    fadePos = "right_4",
                },
                {
                    move = "right_1",
                    role = 30008,
                    time = 0.5
                },
                {
                    move = "right_2",
                    role = 10038,
                    time = 0.5
                },
                {
                    move = "left_1",
                    role = 10001,
                    time = 0.5,
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10038,
            say = "story_800814_008",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        {
            role = 10001,
            say = "story_800814_009",
            state = "angry"
        },
        {
            role = 10001,
            say = "story_800814_010"
        },
        {
            role = 30008,
            say = "story_800814_011"
        },
        {
            role = 30008,
            say = "story_800814_012"
        },
        {
            role = 10001,
            say = "story_800814_013",
            state = "normal"
        },
        {
            role = 10001,
            say = "story_800814_014",
            state = "angry"
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 10001,
                    time = 1,
                    effect = "run"
                },
                {
                    delay = 1
                },
                {
                    move = "left_1",
                    role = 10038,
                    time = 1,
                },
                {
                    fadeOut = 0,
                    role = 10001
                },
                {
                    delay = 1.2
                }
            }
        },
        {
            role = 10038,
            say = "story_800814_015"
        },
        {
            role = 30008,
            say = "story_800814_016"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10038
                },
                {
                    fadeOut = 0.3,
                    role = 30008
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 10037,
                    fadePos = "right_1",
                },
                {
                    fadeIn = 0.5,
                    role = 20007,
                    fadePos = "left_1"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10037,
            say = "story_800814_017"
        },
        {
            role = 20007,
            say = "story_800814_018"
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
            say = "story_800814_019",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 10001,
            say = "story_800814_020"
        },
        {
            role = 10001,
            say = "story_800814_021"
        },
        {
            role = 10001,
            say = "story_800814_022"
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
                    fadePos = "right_2",
                    state = "however"
                },
                {
                    fadeIn = 0.3,
                    role = 20007,
                    fadePos = "center",
                    state = "angry"
                },
                {
                    fadeIn = 0.3,
                    role = 10038,
                    fadePos = "left_2",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 20007,
            say = "story_800814_023",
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
            role = 10038,
            say = "story_800814_024"
        },
        {
            role = 0,
            say = "story_800814_025"
        },
        {
            role = 10038,
            say = "story_800814_026"
        },
        {
            role = 20007,
            say = "story_800814_027"
        },
        {
            role = 10037,
            say = "story_800814_028"
        },
        {
            role = 10037,
            say = "story_800814_029",
            state = "however"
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