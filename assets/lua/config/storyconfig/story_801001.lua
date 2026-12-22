return {
    title = "story_801001_title",
    desc = "story_801001_desc",
    chapter_id = "801001",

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
        -- 森流歌
        [10040] = {
            role_id = 10040,
            name = "role_name_10040",
            sex = 1,
            scale = {x = 0.95,y = 0.95},
            offset = {x = -140, y = -60}
        },
        [30001] = {
            role_id = 30001,
            name = "role_name_10041_1",
            sex = 1,
            scale = {x = 1.1,y = 1.1},
            offset = {x = 0, y = 0},
            custom = "npc_10041_1",
            custom_head = true
        },
        [30002] = {
            role_id = 30002,
            name = "role_name_10041_2",
            sex = 1,
            scale = {x = 1.1,y = 1.1},
            offset = {x = 0, y = 0},
            custom = "npc_10041_2",
            custom_head = true
        },
        -- 狗子
        [5001001] = {
            role_id = 5001001,
            name = "story_role_name_50010",
            custom = "npc_50010_1",
            sex = 1,
            scale = {x = 0.7,y = 0.7},
            offset = {x = -30, y = -320}
        },
        -- 狗子
        [5001002] = {
            role_id = 5001002,
            name = "story_role_name_50010",
            custom = "npc_50010_2",
            sex = 1,
            scale = {x = 0.7,y = 0.7},
            offset = {x = -30, y = -320}
        },
        -- 狗子
        [5001003] = {
            role_id = 5001003,
            name = "story_role_name_50010",
            custom = "npc_50010_3",
            sex = 1,
            scale = {x = 0.7,y = 0.7},
            offset = {x = -30, y = -320}
        },
        -- 狗子
        [5001004] = {
            role_id = 5001004,
            name = "story_role_name_50010",
            custom = "npc_50010_4",
            sex = 1,
            scale = {x = 0.7,y = 0.7},
            offset = {x = -30, y = -320}
        },
    },
    StoryStart = {
        -- 开场
        {
            commends = {
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "bg_8010_1",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "bgm_daily",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        -- 地址展示
        {
            role = 0,
            say = "story_801001_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 30001,
                    fadePos = "left_1",
                    state = "smile"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30001,
            say = "story_801001_002",
            bubble = "happy",
            commends = {
                {
                    soundEffect = "se_bubble_happy"
                }
            }
        },
        {
            commends = {
                {
                    delay = 0.3
                },
                {
                    soundEffect = "se_door_knock"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 30001,
            say = "story_801001_003"
        },
        {
            commends = {
                {
                    soundEffect = "se_door_open"
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0,
                    role = 10040,
                    fadePos = "right_4"
                },
                {
                    move = "right_1",
                    role = 10040,
                    time = 1
                },
                {
                    delay = 1.3
                }
            }
        },
        {
            role = 10040,
            say = "story_801001_004"
        },
        {
            role = 30001,
            say = "story_801001_005"
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 5001002,
                    fadePos = "right_4"
                },
                {
                    move = "center",
                    role = 5001002,
                    time = 0.5
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 5001002,
            say = "story_801001_006"
        },
        {
            role = 30001,
            say = "story_801001_007",
            state = "happy"
        },
        {
            role = 10040,
            say = "story_801001_008"
        },
        {
            role = 30001,
            say = "story_801001_009",
            state = "smile"
        },
        {
            role = 10040,
            say = "story_801001_010"
        },
        {
            role = 30001,
            say = "story_801001_011"
        },
        {
            role = 10040,
            say = "story_801001_012"
        },
        {
            role = 30001,
            say = "story_801001_013",
            state = "normal"
        },
        {
            role = 30001,
            say = "story_801001_014"
        },
        {
            role = 10040,
            say = "story_801001_015"
        },
        {
            role = 30001,
            say = "story_801001_016"
        },
        {
            role = 5001002,
            say = "story_801001_017",
            commends = {
                {
                    action = "jump",
                    role=  5001002,
                    count = 1,
                    time = 0.3
                }
            }
        },
        {
            role = 30001,
            say = "story_801001_018",
            state = "happy"
        },
        {
            role = 10040,
            say = "story_801001_019"
        },
        -- err:应该是惊讶
        {
            role = 30001,
            say = "story_801001_020",
            state = "however"
        },
        {
            role = 30001,
            say = "story_801001_021",
            state = "smile"
        },
        {
            role = 5001002,
            say = "story_801001_022",
            commends = {
                {
                    action = "shake",
                    role = 5001002,
                    count = 10,
                    time = 0.3
                },
                {
                    fadeOut = 0,
                    role = 5001002
                },
                {
                    fadeIn = 0,
                    role = 5001004,
                    fadePos = "center"
                }
            }
        },
        {
            role = 0,
            say = "story_801001_023"
        },
        {
            role = 30001,
            say = "story_801001_024"
        },
        {
            commends = {
                {
                    fadeOut = 0,
                    role = 5001004,
                },
                {
                    fadeIn = 0,
                    role = 5001003,
                    fadePos = "center"
                },
                {
                    delay = 0.1
                }
            }
        },
        {
            role = 5001003,
            say = "story_801001_025"
        },
        {
            role = 10040,
            say = "story_801001_026"
        },
        {
            role = 30001,
            say = "story_801001_027",
            state = "normal"
        },
        {
            commends = {
                {
                    fadeOut = 0,
                    role = 5001003
                },
                {
                    fadeIn = 0,
                    role = 5001002,
                    fadePos = "center"
                },
                {
                    delay = 0.1
                }
            }
        },
        {
            role = 5001002,
            say = "story_801001_028",
            commends = {
                {
                    action = "jump",
                    role = 5001002,
                    count = 1,
                    time = 0.3
                },
            }
        },
        {
            role = 0,
            say = "story_801001_029",
            commends = {
                {
                    move = "right_4",
                    role = 5001002,
                    time = 0.5
                }
            }
        },
        {
            role = 30002,
            say = "story_801001_030"
        },
        {
            role = 5001002,
            say = "story_801001_031"
        },
        {
            role = 30002,
            say = "story_801001_032"
        },
        {
            role = 5001002,
            say = "story_801001_033"
        },
        {
            commends = {
                {
                    fadeOut = 0,
                    role = 5001002
                },
                {
                    fadeIn = 0,
                    role = 5001003,
                    fadePos = "right_4"
                },
                {
                    delay = 0.1
                }
            }
        },
        {
            role = 0,
            say = "story_801001_034",
            commends = {
                {
                    move = "right_2",
                    role = 5001003,
                    time = 0.3
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 30002,
                    fadePos = "right_4"
                },
                {
                    move = "right_2",
                    role = 30002,
                    time = 0.7
                },
                {
                    delay = 0.3
                },
                {
                    move = "left_2",
                    role = 30001,
                    time = 0.5
                },
                {
                    move = "center",
                    role = 10040,
                    time = 0.5
                },
                {
                    move = "right_1",
                    role = 5001003,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30002,
            say = "story_801001_035"
        },
        -- err:应该是惊讶
        {
            role = 10040,
            say = "story_801001_036",
            state = "however"
        },
        {
            role = 30002,
            say = "story_801001_037",
            state = "smile",
            bubble = "happy",
            commends = {
                {
                    soundEffect = "se_bubble_happy"
                },
                {
                    role = 10040,
                    state = "normal"
                }
            }
        },
        {
            role = 5001003,
            say = "story_801001_038"
        },
        {
            role = 30002,
            say = "story_801001_039",
            state = "angry"
        },
        {
            role = 30002,
            say = "story_801001_040"
        },
        -- err:应该是惊讶
        {
            role = 30001,
            say = "story_801001_041",
            state = "however"
        },
        {
            role = 10040,
            say = "story_801001_042",
            state = "normal"
        },
        {
            role = 30002,
            say = "story_801001_043"
        },
        {
            role = 10040,
            say = "story_801001_044"
        },
        {
            role = 30002,
            say = "story_801001_045",
            state = "however"
        },
        {
            role = 10040,
            say = "story_801001_046",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801001_047",
            state = "angry",
        },
        {
            role = 30002,
            say = "story_801001_048",
            state = "normal",
            commends = {
                {
                    action = "shake",
                    role = 30002,
                    count = 10,
                    time = 0.3
                }
            }
        },
        {
            role = 30001,
            say = "story_801001_049"
        },
        {
            role = 30002,
            say = "story_801001_050",
            state = "angry",
            commends = {
                {
                    action = "shake",
                    role = 30002,
                    count = 10,
                    time = 0.3
                }
            }
        },
        {
            role = 30002,
            say = "story_801001_051",
            state = "however",
            commends = {
                {
                    role = 30001,
                    state = "smile"
                }
            }
        },
        {
            role = 10040,
            say = "story_801001_052",
            state = "normal",
        },
        {
            role = 10040,
            say = "story_801001_053",
            commends = {
                {
                    role = 30001,
                    state = "normal"
                },
                {
                    role = 30002,
                    state = "normal"
                }
            }
        },
        {
            role = 10040,
            say = "story_801001_054",
            state = "however"
        },
        {
            role = 30002,
            say = "story_801001_055"
        },
        {
            role = 10040,
            say = "story_801001_056",
            state = "angry"
        },
        {
            role = 30002,
            say = "story_801001_057"
        },
        {
            role = 10040,
            say = "story_801001_058"
        },
        {
            role = 30001,
            say = "story_801001_059",
            state = "smile"
        },
        {
            role = 10040,
            say = "story_801001_060"
        },
        {
            role = 30001,
            say = "story_801001_061",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801001_062",
            state = "however",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        {
            role = 10040,
            say = "story_801001_063"
        },
        {
            role = 10040,
            say = "story_801001_064"
        },
        {
            role = 30002,
            say = "story_801001_065",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801001_066",
            state = "however"
        },
        {
            role = 30002,
            say = "story_801001_067",
            state = "normal"
        },
        {
            role = 10040,
            say = "story_801001_068"
        },
        {
            role = 30001,
            say = "story_801001_069",
            state = "normal",
            commends = {
                {
                    fadeOut = 0,
                    role = 5001003
                },
                {
                    fadeIn = 0,
                    role = 5001002,
                    fadePos = "right_1"
                },
            }
        },
        {
            role = 30002,
            say = "story_801001_070",
            state = "angry",
            bubble = "surprise",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            role = 30001,
            say = "story_801001_071",
            state = "smile"
        },
        {
            role = 30002,
            say = "story_801001_072",
            state = "however",
            fontSize = 24,
            commends = {
                {
                    action = "shake",
                    role = 50002,
                    count = 10,
                    time = 0.3
                }
            }
        },
        {
            role = 30001,
            say = "story_801001_073",
            state = "happy",
            fontSize = 36
        },
        {
            role = 30002,
            say = "story_801001_074",
            fontSize = 48,
            state = "angry",
            commends  ={
                {
                    action = "jump",
                    role = 30002,
                    count = 1,
                    time = 0.3
                }
            }
        },
        {
            role = 30001,
            say = "story_801001_075",
            fontSize = 36,
            commends = {
                {
                    role = 30002,
                    state = "normal"
                }
            }
        },
        {
            role = 10040,
            say = "story_801001_076"
        },
        {
            role = 10040,
            say = "story_801001_077",
            state = "smile"
        },
        {
            role = 5001002,
            say = "story_801001_078",
            commends = {
                {
                    action = "jump",
                    role = 5001002,
                    count = 1,
                    time = 0.3
                }
            }
        },
        {
            role = 10040,
            say = "story_801001_079",
            state = "normal"
        },
        {
            role = 10040,
            say = "story_801001_080",
            state = "smile"
        },
        {
            role = 30001,
            say = "story_801001_081",
            state = "angry",
            bubble = "surprise",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            role = 10040,
            say = "story_801001_082",
            state = "however"
        },
        {
            role = 30001,
            say = "story_801001_083",
            state = "smile"
        },
        {
            role = 30002,
            say = "story_801001_084",
            state = "normal"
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
    }
}