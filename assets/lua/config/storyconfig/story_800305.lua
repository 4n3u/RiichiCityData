return{
    title = "story_800305_title",
    desc = "story_800305_desc",
    chapter_id = "800305",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    Actors = {
        [99999] = {
            role_id = 0,
            name = "story_role_name_800307",
            sex = 2
        },
        [99998] = {
            role_id = 10024,
            name = "story_role_name_0",
            skin_id = 1002401,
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
                    pauseBgm = true
                },
                {
                    scene = "bg_music_room",
                    transition = "blur",
                    time = 1.5
                },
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
                    delay = 1.8
                },
            }
        },
        {
            role = 0,
            say = "story_800305_001",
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
            role = 0,
            say = "story_800305_002"
        },
        {
            role = 0,
            say = "story_800305_003"
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10021,
                    fadePos = "left_2"
                },
                {
                    fadeIn = 0.5,
                    role = 10022,
                    fadePos = "right_2"
                },
                {
                    fadeIn = 0.5,
                    role = 10024,
                    fadePos = "center"
                },
                {
                    bgm = "bgm_music_room",
                    time = 3
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10021,
            say = "story_800305_004",
            bubble = "trouble",
            commends = {
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        {
            role = 10022,
            say = "story_800305_005"
        },
        {
            role = 10024,
            say = "story_800305_006",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            role = 10024,
            say = "story_800305_007"
        },
        {
            role = 10024,
            say = "story_800305_008"
        },
        {
            role = 10024,
            say = "story_800305_009"
        },
        {
            role = 10021,
            say = "story_800305_010"
        },
        {
            role = 10022,
            say = "story_800305_011"
        },
        {
            role = 10022,
            say = "story_800305_012"
        },
        {
            role = 10021,
            say = "story_800305_013",
            state = "angry"
        },
        {
            role = 10021,
            say = "story_800305_014"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10021
                },
                {
                    fadeOut = 0.3,
                    role = 10024,
                },
                {
                    fadeOut = 0.3,
                    role = 10022
                },
                {
                    delay = 0.5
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
            say = "story_800305_015",
        },
        {
            commends = {
                {
                    delay = 1.5
                }
            }
        },
        {
            commends = {
                {
                    move = "right_1",
                    role = 10010,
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
                    time = 0.7
                },
                {
                    fadeIn = 0,
                    role = 10024,
                    fadePos = "left_4"
                },
                {
                    move = "left_2",
                    role = 10024,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10021,
            say = "story_800305_016",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            role = 10010,
            say = "story_800305_017",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        {
            role = 10010,
            say = "story_800305_018"
        },
        {
            role = 10021,
            say = "story_800305_019"
        },
        {
            role = 10010,
            say = "story_800305_020",
            bubble = "trouble",
            commends = {
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        {
            role = 10010,
            say = "story_800305_021"
        },
        {
            role = 10010,
            say = "story_800305_022"
        },
        {
            role = 10024,
            say = "story_800305_023"
        },
        {
            role = 10010,
            say = "story_800305_024"
        },
        -- ### 震动音效 ###
        {
            commends = {
                {
                    soundEffect = "se_phone_vibrate"
                },
                {
                    delay = 2.5
                }
            }
        },
        {
            role = 0,
            say = "story_800305_025",
            commends = {
                {
                    role = 10010,
                    bubble = "trouble"
                },
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        {
            role = 10010,
            say = "story_800305_026"
        },
        {
            role = 10010,
            say = "story_800305_027"
        },
        {
            role = 10021,
            say = "story_800305_028",
            bubble = "trouble",
            commends = {
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        {
            commends = {
                {
                    move = "left_1",
                    role = 10010,
                    time = 1
                },
                {
                    move = "right_1",
                    role = 10021,
                    time = 1
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            commends = {
                {
                    move = "left_1",
                    role = 10024,
                    time = 1
                },
                {
                    move = "left_4",
                    role = 10010,
                    time = 1
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 10024,
            say = "story_800305_029",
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
                    fadeOut = 0.3,
                    role = 10024
                },
                {
                    fadeOut = 0.3,
                    role = 10021,
                },
                {
                    fadeOut = 0.3,
                    role = 10010
                },
                {
                    delay = 0.5
                }
            }
        },
        -- 场景切换
        {
            commends = {
                {
                    pauseBgm = true
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "bg_rooftop",
                    transition = "black",
                    time = 2
                },
                {
                    delay = 2.5
                }
            }
        },
        -- ### 铁门音效 ####
        {
            commends = {
                {
                    soundEffect = "se_iron_gate"
                },
                {
                    delay = 1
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
                    bgm = "amb_windy",
                    time = 3
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10010,
            say = "story_800305_030",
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
            role = 10010,
            say = "story_800305_031"
        },
        {
            role = 99999,
            say = "story_800305_032"
        },
        {
            role = 10010,
            say = "story_800305_033"
        },
        {
            role = 10010,
            say = "story_800305_034"
        },
        {
            role = 99999,
            say = "story_800305_035"
        },
        {
            role = 99999,
            say = "story_800305_036"
        },
        {
            role = 10010,
            say = "story_800305_037",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            role = 99999,
            say = "story_800305_038"
        },
        {
            role = 99999,
            say = "story_800305_039"
        },
        {
            role = 99999,
            say = "story_800305_040"
        },
        {
            role = 10010,
            say = "story_800305_041"
        },
        {
            role = 10010,
            say = "story_800305_042"
        },
        {
            role = 99999,
            say = "story_800305_043"
        },
        {
            role = 99999,
            say = "story_800305_044"
        },
        {
            role = 99999,
            say = "story_800305_045"
        },
        {
            role = 99999,
            say = "story_800305_046"
        },
        {
            role = 99999,
            say = "story_800305_047"
        },
        {
            role = 99999,
            say = "story_800305_048"
        },
        {
            role = 99999,
            say = "story_800305_049"
        },
        {
            role = 10010,
            say = "story_800305_050"
        },
        {
            role = 10010,
            say = "story_800305_051"
        },
        {
            role = 99999,
            say = "story_800305_052"
        },
        {
            role = 99999,
            say = "story_800305_053"
        },
        {
            role = 10010,
            say = "story_800305_054"
        },
        {
            role = 10010,
            say = "story_800305_055"
        },
        {
            role = 10010,
            say = "story_800305_056"
        },
        {
            role = 10010,
            say = "story_800305_057"
        },
        {
            role = 10010,
            say = "story_800305_058"
        },
        {
            role = 0,
            say = "story_800305_059",
            commends = {
                {
                    role = 10010,
                    bubble = "trouble"
                },
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        {
            role = 99998,
            say = "story_800305_060"
        },
        {
            role = 10010,
            say = "story_800305_061",
            bubble = "surprise",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            role = 10010,
            say = "story_800305_062"
        },
        {
            commends = {
                {
                    move = "right_1",
                    role = 10010,
                    time = 0.7
                },
                {
                    fadeIn = 0,
                    role = 10024,
                    fadePos = "left_4"
                },
                {
                    move = "left_1",
                    role = 10024,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10024,
            say = "story_800305_063"
        },
        {
            role = 10024,
            say = "story_800305_064"
        },
        {
            role = 10024,
            say = "story_800305_065"
        },
        {
            role = 10010,
            say = "story_800305_066",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            role = 10010,
            say = "story_800305_067",
            commends = {
                {
                    action = "squat",
                    time = 1.5,
                    count = 1
                }
            }
        },
        {
            role = 10010,
            say = "story_800305_068"
        },
        {
            commends = {
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 10024,
            say = "story_800305_069"
        },
        {
            role = 10010,
            say = "story_800305_070"
        },
        {
            role = 10010,
            say = "story_800305_071"
        },
        {
            role = 10010,
            say = "story_800305_072"
        },
        {
            role = 10010,
            say = "story_800305_073"
        },
        {
            role = 10010,
            say = "story_800305_074"
        },
        {
            role = 10010,
            say = "story_800305_075"
        },
        {
            role = 10024,
            say = "story_800305_076",
            bubble = "surprise",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            role = 10010,
            say = "story_800305_077"
        },
        {
            role = 10024,
            say = "story_800305_078",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            role = 10024,
            say = "story_800305_079"
        },
        {
            role = 10010,
            say = "story_800305_080"
        },
        {
            role = 10024,
            say = "story_800305_081"
        },
        {
            role = 10024,
            say = "story_800305_082"
        },
        {
            role = 10010,
            say = "story_800305_083"
        },
        {
            role = 10024,
            say = "story_800305_084"
        },
        {
            role = 10024,
            say = "story_800305_085"
        },
        {
            role = 10024,
            say = "story_800305_086"
        },
        {
            role = 10024,
            say = "story_800305_087"
        },
        {
            role = 10024,
            say = "story_800305_088"
        },
        {
            role = 10024,
            say = "story_800305_089",
            state = "smile",
            bubble = "angry",
            commends = {
                {
                    soundEffect = "se_bubble_angry"
                }
            }
        },
        {
            role = 10010,
            say = "story_800305_090"
        },
        {
            role = 10024,
            say = "story_800305_091"
        },
        {
            role = 10024,
            say = "story_800305_092",
            state = "normal"
        },
        {
            role = 10010,
            say = "story_800305_093",
            bubble = "angry",
            commends = {
                {
                    role = 10024,
                    state = "however"
                },
                {
                    soundEffect = "se_bubble_angry"
                }
            }
        },
        {
            role = 0,
            say = "story_800305_094"
        },
        {
            role = 0,
            say = "story_800305_095"
        },
        {
            role = 0,
            say = "story_800305_096"
        },
        {
            role = 0,
            say = "story_800305_097"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10024,
                },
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
                    pauseBgm = true,
                    time = 2
                },
                {
                    scene = "cg_800801_1",
                    transition = "blur",
                    time = 1.5
                },
                {
                    delay = 1.5
                }
            },
            role = 0,
            say = "story_800305_098"
        },
        {
            role = 0,
            say = "story_800305_099"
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