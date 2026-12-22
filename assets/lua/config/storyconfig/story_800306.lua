return{
    title = "story_800306_title",
    desc = "story_800306_desc",
    chapter_id = "800306",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Actors = {
        [99999] = {
            role_id = 0,
            name = "story_role_name_800301",
            sex = 1
        },
        [99998] = {
            role_id = 0,
            name = "story_role_name_800306",
            sex = 1
        },
        -- 钰烛-青年
        [10024] = {
            role_id = 10024,
            skin_id = 1002401,
            name = "role_name_10024",
            sex = 1,
            scale = {x = 1.05,y = 1.05},
            offset = {x = -60, y = -50}
        },
        -- 爱丽丝
        [10010] = {
            role_id = 10010,
            name = "role_name_10010",
            sex = 1,
            scale = {x = 1.1,y = 1.1},
            offset = {x = -30, y = -60}
        },
        -- 小仓奏
        [10021] = {
            role_id = 10021,
            name = "role_name_10021",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -100, y = -55}
        },
        -- 不破真昼
        [10022] = {
            role_id = 10022,
            name = "role_name_10022",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -50, y = -45}
        },
    },

    StoryStart = {
        -- 入场
        {
            commends = {
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    pauseBgm = true
                },
                {
                    scene = "bg_activity_room",
                    transition = "white",
                    time = 1.5
                },
                {
                    filter = "white",
                    color = {240,135,25,0.3},
                    layer = "forward",
                    time = 3
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 1.8
                },
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10024,
                    fadePos = "center"
                },
                {
                    bgm = "bgm_doubt",
                    time = 3
                },
                {
                    delay = 0.7
                }
            },
        },
        {
            role = 99999,
            say = "story_800306_001",
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 10024,
            say = "story_800306_002",
            state = "angry"
        },
        {
            role = 99999,
            say = "story_800306_003"
        },
        {
            role = 99999,
            say = "story_800306_004"
        },
        {
            role = 99999,
            say = "story_800306_005"
        },
        {
            role = 99999,
            say = "story_800306_006"
        },
        {
            role = 10024,
            say = "story_800306_007",
            state = "however"
        },
        {
            role = 99999,
            say = "story_800306_008"
        },
        {
            role = 99999,
            say = "story_800306_009"
        },
        {
            role = 10024,
            say = "story_800306_010",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            role = 99999,
            say = "story_800306_011"
        },
        {
            role = 99999,
            say = "story_800306_012"
        },
        {
            role = 99999,
            say = "story_800306_013"
        },
        -- 回忆结束
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 99999
                },
                {
                    fadeOut = 0.3,
                    role = 10024
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    pauseBgm = true,
                    time = 3
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            commends = {
                {
                    scene = "",
                    transition = "black",
                    time = 2
                },
                {
                    filter = "",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    scene = "bg_night_city",
                    transition = "black",
                    time = 1.5
                },
                {
                    delay = 2
                }
            }
        },
        {
            commends = {
                {
                    bgm = "bgm_rainy",
                    time = 3
                },
                {
                    fadeIn = 1.2,
                    role = 10024,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 10024,
            say = "story_800306_014",
            bubble = "trouble",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        {
            role = 10024,
            say = "story_800306_015"
        },
        {
            role = 10021,
            say = "story_800306_016"
        },
        -- 小仓奏登场
        {
            commends = {
                {
                    move = "right_1",
                    role = 10024,
                    time = 0.7
                },
                {
                    fadeIn = 0,
                    role = 10021,
                    fadePos = "left_4"
                },
                {
                    move = "left_1",
                    role = 10021,
                    time = 0.7,
                    effect = "run"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10024,
            say = "story_800306_017",
            state = "however",
            bubble = "surprise",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            role = 10021,
            say = "story_800306_018",
            state = "angry"
        },
        {
            role = 10024,
            say = "story_800306_019",
            state = "shy"
        },
        {
            role = 10021,
            say = "story_800306_020",
        },
        {
            role = 10021,
            say = "story_800306_021"
        },
        {
            role = 10021,
            say = "story_800306_022"
        },
        {
            role = 10024,
            say = "story_800306_023",
            state = "however"
        },
        {
            role = 10021,
            say = "story_800306_024",
            state = "normal"
        },
        {
            role = 10021,
            say = "story_800306_025",
            state = "smile"
        },
        {
            role = 10024,
            say = "story_800306_026",
            state = "shy"
        },
        {
            role = 10021,
            say = "story_800306_027",
            state = "normal",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            role = 10024,
            say = "story_800306_028"
        },
        {
            role = 10024,
            say = "story_800306_029"
        },
        {
            role = 10021,
            say = "story_800306_030"
        },
        {
            role = 10024,
            say = "story_800306_031"
        },
        {
            role = 10024,
            say = "story_800306_032",
            state = "normal"
        },
        {
            role = 10024,
            say = "story_800306_033"
        },
        {
            role = 10021,
            say = "story_800306_034",
            state = "normal"
        },
        {
            role = 10021,
            say = "story_800306_035",
            state = "smile"
        },
        {
            role = 10024,
            say = "story_800306_036",
            state = "however"
        },
        {
            role = 10021,
            say = "story_800306_037",
            bubble = "kirakira",
            commends = {
                {
                    soundEffect = "se_bubble_kirakira"
                }
            }
        },
        {
            role = 10021,
            say = "story_800306_038"
        },
        {
            role = 10021,
            say = "story_800306_039"
        },
        {
            role = 10021,
            say = "story_800306_040"
        },
        {
            role = 10021,
            say = "story_800306_041"
        },
        {
            role = 10024,
            say = "story_800306_042",
            state = "smile"
        },
        {
            role = 10024,
            say = "story_800306_043",
            state = "normal"
        },
        {
            role = 10024,
            say = "story_800306_044"
        },
        {
            role = 10021,
            say = "story_800306_045"
        },
        {
            role = 10024,
            say = "story_800306_046",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            role = 10021,
            say = "story_800306_047"
        },
        {
            role = 10021,
            say = "story_800306_048",
            commends = {
                {
                    move = "center",
                    role = 10021,
                    effect = "rush",
                    time = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_800306_049"
        },
        {
            role = 10024,
            say = "story_800306_050",
            state = "however",
            bubble = "surprise",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            role = 10021,
            say = "story_800306_051",
            state = "smile"
        },
        {
            role = 10024,
            say = "story_800306_052"
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10022,
                    fadePos = "left_4"
                },
                {
                    move = "left_3",
                    role = 10022,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10022,
            say = "story_800306_053",
        },
        {
            commends = {
                {
                    move = "left_4",
                    role = 10022,
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10024,
            say = "story_800306_054",
            state = "however"
        },
        {
            role = 10021,
            say = "story_800306_055",
            state = "smile"
        },
        {
            commends = {
                {
                    move = "left_2",
                    role = 10022,
                    time = 1
                },
                {
                    move = "center",
                    role = 10021,
                    time = 1
                },
                {
                    move = "right_2",
                    role = 10024,
                    time = 1
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 10022,
            say = "story_800306_056"
        },
        {
            role = 10022,
            say = "story_800306_057",
            state = "angry"
        },
        {
            role = 10024,
            say = "story_800306_058",
            bubble = "sweat",
            state = "however",
            commends = {
                {
                    soundEffect = "se_bubble_sweat"
                }
            }
        },
        {
            role = 10021,
            say = "story_800306_059"
        },
        {
            role = 10022,
            say = "story_800306_060"
        },
        {
            role = 10024,
            say = "story_800306_061"
        },
        {
            role = 10024,
            say = "story_800306_062"
        },
        {
            role = 10022,
            say = "story_800306_063",
            state = "normal"
        },
        {
            role = 10022,
            say = "story_800306_064",
            state = "smile",
            commends = {
                {
                    role = 10024,
                    state = "shy"
                },
                {
                    role = 10021,
                    state = "shy"
                }
            }
        },
        {
            role = 10024,
            say = "story_800306_065",
        },
        {
            role = 10021,
            say = "story_800306_066",
        },
        {
            role = 10024,
            say = "story_800306_067",
        },
        {
            role = 10024,
            say = "story_800306_068",
            state = "normal",
        },
        {
            role = 10021,
            say = "story_800306_069",
            state = "angry",
        },
        {
            role = 10022,
            say = "story_800306_070",
            state = "normal"
        },
        {
            role = 10024,
            say = "story_800306_071"
        },
        {
            role = 10022,
            say = "story_800306_072"
        },
        {
            role = 10024,
            say = "story_800306_073",
            state = "however"
        },
        {
            role = 10022,
            say = "story_800306_074",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            role = 10022,
            say = "story_800306_075"
        },
        {
            role = 10022,
            say = "story_800306_076"
        },
        {
            role = 10021,
            say = "story_800306_077",
            state = "normal",
            bubble = "surprise",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            role = 10021,
            say = "story_800306_078",
            state = "smile"
        },
        {
            role = 10021,
            say = "story_800306_079"
        },
        {
            role = 10022,
            say = "story_800306_080",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            role = 10021,
            say = "story_800306_081",
            state = "normal",
        },
        {
            role = 10024,
            say = "story_800306_082",
            state = "normal"
        },
        {
            role = 10024,
            say = "story_800306_083"
        },
        {
            role = 10022,
            say = "story_800306_084",
        },
        {
            role = 10022,
            say = "story_800306_085"
        },
        {
            role = 10022,
            say = "story_800306_086",
            state = "smile"
        },
        {
            role = 10024,
            say = "story_800306_087",
            state = "however"
        },
        {
            role = 99998,
            say = "story_800306_088",
            fontSize = 76,
            print = "none"
        },
        {
            commends = {
                {
                    role = 10024,
                    state = "however",
                    bubble = "surprise"
                },
                {
                    role = 10021,
                    state = "however",
                    bubble = "surprise"
                },
                {
                    role = 10022,
                    state = "however",
                    bubble = "surprise"
                },
                {
                    soundEffect = "se_bubble_surprise"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_800306_089",
            fontSize = 36
        },
        {
            role = 10022,
            say = "story_800306_090",
            state = "normal"
        },
        {
            role = 10022,
            say = "story_800306_091",
            state = "smile"
        },
        {
            commends = {
                {
                    role = 10022,
                    move = "left_4",
                    time = 0.5,
                    effect = "run"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 0,
            say = "story_800306_092",
            commends = {
                {
                    fadeOut = 0.1,
                    role = 10022
                }
            }
        },
        {
            commends = {
                {
                    role = 10021,
                    move = "left_1",
                    time = 0.5
                },
                {
                    role = 10024,
                    move = "right_1",
                    time = 0.5
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10021,
            say = "story_800306_093",
            state = "angry"
        },
        {
            role = 10021,
            say = "story_800306_094",
            state = "smile"
        },
        {
            role = 10021,
            say = "story_800306_095"
        },
        {
            commends = {
                {
                    move = "left_4",
                    role = 10021,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            commends = {
                {
                    fadeOut = 0,
                    role = 10021
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 10024,
            say = "story_800306_096",
            state = "normal"
        },
        {
            role = 10024,
            say = "story_800306_097"
        },
        {
            role = 10024,
            say = "story_800306_098"
        },
        -- 场景切换
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10024,
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    scene = "bg_music_room",
                    time = 2,
                    transition = "black"
                },
                {
                    delay = 3
                }
            }
        },
        {
            role = 0,
            say = "story_800306_099",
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
                    role = 10010,
                    fadePos = "right_2",
                },
                {
                    fadeIn = 0,
                    role = 10021,
                    fadePos = "left_4",
                    state = "normal"
                },
                {
                    move = "left_3",
                    role = 10021,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            commends = {
                {
                    bgm = "bgm_music_room",
                    time = 2,
                    auto = true
                },
                {
                    move = "center",
                    role = 10021,
                    time = 1.2
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 10021,
            say = "story_800306_100"
        },
        {
            role = 10021,
            say = "story_800306_101"
        },
        {
            role = 10010,
            say = "story_800306_102",
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10022,
                    fadePos = "left_4",
                },
                {
                    move = "left_2",
                    role = 10022,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10022,
            say = "story_800306_103"
        },
        {
            role = 10010,
            say = "story_800306_104"
        },
        {
            role = 10010,
            say = "story_800306_105"
        },
        {
            role = 10010,
            say = "story_800306_106",
            bubble = "trouble",
            commends = {
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        {
            role = 10024,
            say = "story_800306_107"
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10024,
                    fadePos = "left_4"
                },
                {
                    move = "left_1",
                    role = 10024,
                    time = 1
                },
                {
                    move = "right_1",
                    role = 10021,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10010,
            say = "story_800306_108",
            bubble = "shock"
        },
        {
            role = 10024,
            say = "story_800306_109",
            bubble = "sweat"
        },
        {
            role = 10024,
            say = "story_800306_110"
        },
        {
            role = 10024,
            say = "story_800306_111",
            state = "smile"
        },
        {
            role = 10010,
            say = "story_800306_112"
        },
        {
            role = 10010,
            say = "story_800306_113"
        },
        {
            role = 10010,
            say = "story_800306_114",
            bubble = "happy",
            commends = {
                {
                    soundEffect = "se_bubble_happy"
                }
            }
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10010
                },
                {
                    fadeOut = 0.3,
                    role = 10024
                },
                {
                    fadeOut = 0.3,
                    role = 10022
                },
                {
                    fadeOut = 0.3,
                    role = 10021
                },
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