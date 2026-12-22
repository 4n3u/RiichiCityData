return {
    title = "story_800303_title",
    desc = "story_800303_desc",
    chapter_id = "800303",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    Actors = {
        -- 门
        [99998] = {
            role_id = 0,
            name = "story_role_name_800303",
            sex = 2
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
                    pauseBgm = true
                },
                {
                    setSayDialog = "GuideSayDialog"
                },
                {
                    scene = "bg_music_room",
                    transition = "blur",
                    time = 1.5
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
            role = 0,
            say = "story_800303_001",
            commends = {
                {
                    uiDisplay = true,
                },
                {
                    sayDisplay = true
                },
            }
        },
        {
            role = 0,
            say = "story_800303_002"
        },
        {
            role = 0,
            say = "story_800303_003"
        },
        {
            role = 0,
            say = "story_800303_004"
        },
        -- 角色入场
        {
            commends  ={
                {
                    fadeIn = 0.5,
                    role = 10021,
                    fadePos = "left_1"
                },
                {
                    fadeIn = 0.5,
                    role = 10010,
                    fadePos = "right_1"
                },
                {
                    bgm = "bgm_music_room",
                    time = 2
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10021,
            say = "story_800303_005"
        },
        {
            role = 10021,
            say = "story_800303_006",
            state = "smile"
        },
        {
            role = 10010,
            say = "story_800303_007",
        },
        {
            role = 10010,
            say = "story_800303_008"
        },
        {
            role = 10021,
            say = "story_800303_009"
        },
        {
            commends = {
                {
                    move = "left_2",
                    role = 10021,
                    time = 0.7
                },
                {
                    move = "right_2",
                    role = 10010,
                    time = 0.7
                },
                {
                    fadeIn = 0.5,
                    role = 10024,
                    fadePos = "center"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10010,
            say = "story_800303_010"
        },
        {
            role = 10024,
            say = "story_800303_011",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            role = 10021,
            say = "story_800303_012"
        },
        {
            role = 10024,
            say = "story_800303_013",
            state = "shy",
        },
        {
            role = 10021,
            say = "story_800303_014"
        },
        {
            role = 10024,
            say = "story_800303_015"
        },
        {
            role = 10010,
            say = "story_800303_016",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        {
            role = 10024,
            say = "story_800303_017",
            bubble = "trouble",
            commends = {
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        {
            role = 10021,
            say = "story_800303_018"
        },
        {
            role = 0,
            say = "story_800303_019"
        },
        {
            role = 10021,
            say = "story_800303_020",
        },
        {
            role = 10024,
            say = "story_800303_021",
            commends = {
                {
                    action = "jump",
                    time = 0.3,
                    count = 1,
                    role = 10024
                }
            }
        },
        {
            role = 10010,
            say = "story_800303_022",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            role = 10024,
            say = "story_800303_023",
            state = "normal",
            bubble = "trouble",
            commends = {
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        {
            role = 10010,
            say = "story_800303_024",
        },
        {
            role = 10010,
            say = "story_800303_025"
        },
        {
            role = 10021,
            say = "story_800303_026",
            state = "happy",
            bubble = "happy",
            commends = {
                {
                    soundEffect = "se_bubble_happy"
                }
            }
        },
        {
            role = 10021,
            say = "story_800303_027"
        },
        {
            role = 10021,
            say = "story_800303_028"
        },
        {
            role = 10010,
            say = "story_800303_029",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            role = 10021,
            say = "story_800303_030",
            state = "normal"
        },
        {
            role = 10021,
            say = "story_800303_031",
        },
        {
            role = 10010,
            say = "story_800303_032",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            role = 10010,
            say = "story_800303_033"
        },
        {
            role = 10021,
            say = "story_800303_034",
            state = "smile"
        },
        {
            role = 10021,
            say = "story_800303_035"
        },
        {
            role = 10010,
            say = "story_800303_036"
        },
        {
            role = 10010,
            say = "story_800303_037",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            role = 10024,
            say = "story_800303_038",
            state = "normal"
        },
        {
            role = 10021,
            say = "story_800303_039",
            state = "angry"
        },
        {
            role = 10010,
            say = "story_800303_040"
        },
        -- ##### 敲门声音效 ####
        {
            role = 99998,
            say = "story_800303_041",
            commends = {
                {
                    soundEffect = "se_door_knock"
                }
            }
        },
        {
            role = 0,
            say = "story_800303_042"
        },
        -- 不破真昼登场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10024
                },
                {
                    fadeOut = 0.3,
                    role = 10010
                },
                {
                    fadeOut = 0.3,
                    role = 10021
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10022,
                    fadePos = "right_4"
                },
                {
                    move = "center",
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
            say = "story_800303_043"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10022
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10010,
                    fadePos = "right_2",
                },
                {
                    fadeIn = 0.5,
                    role = 10021,
                    fadePos = "left_2",
                    state = "normal"
                },
                {
                    fadeIn = 0.5,
                    role = 10024,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10010,
            say = "story_800303_044",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                },
                {
                    role = 10021,
                    bubble = "shock"
                },
                {
                    role = 10024,
                    bubble = "shock"
                }
            }
        },
        {
            role = 10021,
            say = "story_800303_045",
        },
        {
            role = 10021,
            say = "story_800303_046",
            state = "smile"
        },
        {
            role = 10024,
            say = "story_800303_047",
            state = "normal"
        },
        {
            role = 10010,
            say = "story_800303_048"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10024
                },
                {
                    fadeOut = 0.3,
                    role = 10010
                },
                {
                    fadeOut = 0.3,
                    role = 10021
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10022,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10022,
            say = "story_800303_049"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10022
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10010,
                    fadePos = "right_2",
                },
                {
                    fadeIn = 0.5,
                    role = 10021,
                    fadePos = "left_2",
                },
                {
                    fadeIn = 0.5,
                    role = 10024,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10010,
            say = "story_800303_050",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10024
                },
                {
                    fadeOut = 0.3,
                    role = 10010
                },
                {
                    fadeOut = 0.3,
                    role = 10021
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10022,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10022,
            say = "story_800303_051"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10022
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10010,
                    fadePos = "right_2",
                },
                {
                    fadeIn = 0.5,
                    role = 10021,
                    fadePos = "left_2",
                },
                {
                    fadeIn = 0.5,
                    role = 10024,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10010,
            say = "story_800303_052",
            bubble = "surprise",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            role = 10021,
            say = "story_800303_053",
            state = "normal",
            bubble = "surprise",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            role = 10024,
            say = "story_800303_054",
            bubble = "trouble",
            commends = {
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        -- 角色暂时离场
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 3
                },
                {
                    fadeOut = 0.3,
                    role = 10021
                },
                {
                    fadeOut = 0.3,
                    role = 10010
                },
                {
                    fadeOut = 0.3,
                    role = 10024
                },
                {
                    delay = 0.5
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                }
            }
        },
        {
            role = 0,
            say = "story_800303_055",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        {
            commends = {
                {
                    scene = "bg_music_room",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 10021,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10021,
            say = "story_800303_056"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10021
                },
                {
                    delay = 0.3
                }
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
                    delay = 0.7
                }
            }
        },
        {
            role = 10024,
            say = "story_800303_057"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10024
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10010,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10010,
            say = "story_800303_058"
        },
        {
            role = 10010,
            say = "story_800303_059"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10010
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10022,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 0,
            say = "story_800303_060",
            commends = {
                {
                    bgm = "bgm_daily",
                    time = 3
                }
            }
        },
        {
            commends = {
                {
                    delay = 1
                }
            },
        },
        {
            role = 10021,
            say = "story_800303_061",
            state = "normal"
        },
        {
            role = 10024,
            say = "story_800303_062"
        },
        {
            role = 10024,
            say = "story_800303_063"
        },
        {
            role = 10024,
            say = "story_800303_064",
        },
        {
            role = 10021,
            say = "story_800303_065",
        },
        {
            role = 10010,
            say = "story_800303_066",
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10022
                },
                {
                    delay = 0.5
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    scene = "bg_music_room",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 10010,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10010,
            say = "story_800303_067",
        },
        {
            role = 10010,
            say = "story_800303_068"
        },
        {
            role = 0,
            say = "story_800303_069"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10010
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 10021,
                    fadePos = "left_2",
                    state = "happy"
                },
                {
                    fadeIn = 0.5,
                    role = 10024,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    fadeIn = 0.5,
                    role = 10022,
                    fadePos = "right_2",
                    state = "normal"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10021,
            say = "story_800303_070"
        },
        {
            role = 10021,
            say = "story_800303_071"
        },
        {
            role = 10022,
            say = "story_800303_072"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10021
                },
                {
                    fadeOut = 0.3,
                    role = 10022
                },
                {
                    fadeOut = 0.3,
                    role = 10024
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 10010,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10010,
            say = "story_800303_073"
        },
        {
            role = 10010,
            say = "story_800303_074"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10010
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 10022,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10022,
            say = "story_800303_075"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10022
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 10010,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10010,
            say = "story_800303_076"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10010
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 10024,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10024,
            say = "story_800303_077"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10024
                },
                {
                    delay = 0.5
                },
                {
                    fadeIn = 0.5,
                    role = 10010,
                    fadePos = "center",
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10010,
            say = "story_800303_078"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10010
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