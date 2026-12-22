return {
    title = "story_800812_title",
    desc = "story_800812_desc",
    chapter_id = "800812",
    chapter_unlock = "story_800812_unlock",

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
        -- 冈部伦太郎&牧濑红莉栖
        [99999] = {
            role_id = 0,
            sex = 1,
            name = "story_role_name_800808"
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
                -- mark：街道
                {
                    scene = "dr_prologue_bg02",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 20007,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 20007,
            say = "story_800812_001",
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
            role = 20007,
            say = "story_800812_002"
        },
        {
            role = 10001,
            say = "story_800812_003",
            commends = {
                {
                    fadeIn = 0,
                    role = 10001,
                    fadePos = "right_4",
                    state = "YANSU"
                },
                {
                    move = "right_1",
                    role = 10001,
                    time = 0.5,
                    effect = "run"
                },
                {
                    move = "left_1",
                    role = 20007,
                    time = 0.5
                }
            }
        },
        {
            role = 20007,
            say = "story_800812_004",
            bubble = "surprise",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            role = 20007,
            say = "story_800812_005",
        },
        {
            role = 20007,
            say = "story_800812_006",
        },
        {
            role = 20007,
            say = "story_800812_007",
            state = "smile"
        },
        {
            role = 10001,
            say = "story_800812_008",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800812_009",
            state = "angry",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            role = 10001,
            say = "story_800812_010",
            state = "YANSU"
        },
        {
            role = 10001,
            say = "story_800812_011"
        },
        {
            role = 20007,
            say = "story_800812_012"
        },
        {
            role = 20007,
            say = "story_800812_013"
        },
        {
            role = 10001,
            say = "story_800812_014",
        },
        {
            role = 10001,
            say = "story_800812_015"
        },
        {
            role = 20007,
            say = "story_800812_016",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        {
            role = 10001,
            say = "story_800812_017"
        },
        {
            role = 10001,
            say = "story_800812_018"
        },
        {
            role = 20007,
            say = "story_800812_019"
        },
        {
            role = 10001,
            say = "story_800812_020",
            state = "angry"
        },
        {
            role = 10001,
            say = "story_800812_021"
        },
        {
            role = 20007,
            say = "story_800812_022",
            state = "angry"
        },
        {
            role = 10001,
            say = "story_800812_023"
        },
        {
            role = 10001,
            say = "story_800812_024",
            state = "smile"
        },
        {
            role = 10001,
            say = "story_800812_025"
        },
        {
            role = 10001,
            say = "story_800812_026",
            state = "YANSU"
        },
        {
            role = 20007,
            say = "story_800812_027",
            state = "smile"
        },
        {
            role = 20007,
            say = "story_800812_028",
            state = "shy"
        },
        {
            role = 10001,
            say = "story_800812_029",
            state = "YANSU"
        },
        {
            role = 10001,
            say = "story_800812_030",
            bubble = "trouble",
            commends = {
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        {
            role = 10001,
            say = "story_800812_031"
        },
        {
            role = 20007,
            say = "story_800812_032",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800812_033"
        },
        {
            role = 10001,
            say = "story_800812_034"
        },
        {
            role = 10001,
            say = "story_800812_035"
        },
        {
            role = 10001,
            say = "story_800812_036"
        },
        {
            role = 20007,
            say = "story_800812_037"
        },
        {
            role = 20007,
            say = "story_800812_038"
        },
        {
            role = 10001,
            say = "story_800812_039"
        },
        {
            role = 10001,
            say = "story_800812_040",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            role = 20007,
            say = "story_800812_041"
        },
        {
            role = 20007,
            say = "story_800812_042"
        },
        {
            role = 20007,
            say = "story_800812_043"
        },
        {
            role = 20007,
            say = "story_800812_044"
        },
        {
            role = 10001,
            say = "story_800812_045"
        },
        {
            role = 10001,
            say = "story_800812_046"
        },
        {
            role = 20007,
            say = "story_800812_047",
            state = "shy",
            bubble = "say",
        },
        {
            role = 10001,
            say = "story_800812_048",
            state = "angry",
            commends = {
                {
                    action = "jump",
                    role = 10001,
                    time = 0.3,
                    count = 1
                }
            }
        },
        {
            role = 10001,
            say = "story_800812_049",
            state = "YANSU"
        },
        {
            role = 10001,
            say = "story_800812_050"
        },
        {
            role = 20007,
            say = "story_800812_051",
            state = "angry"
        },
        {
            role = 10001,
            say = "story_800812_052"
        },
        {
            role = 10001,
            say = "story_800812_053"
        },
        {
            role = 20007,
            say = "story_800812_054",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            role = 10001,
            say = "story_800812_055"
        },
        {
            role = 10001,
            say = "story_800812_056"
        },
        {
            role = 10001,
            say = "story_800812_057"
        },
        {
            role = 20007,
            say = "story_800812_058",
            bubble = "surprise",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            role = 10001,
            say = "story_800812_059"
        },
        {
            role = 10001,
            say = "story_800812_060"
        },
        {
            role = 10001,
            say = "story_800812_061"
        },
        {
            role = 20007,
            say = "story_800812_062"
        },
        {
            role = 20007,
            say = "story_800812_063"
        },
        {
            role = 10001,
            say = "story_800812_064",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800812_065"
        },
        {
            role = 10001,
            say = "story_800812_066",
            bubble = "trouble",
            state = "YANSU",
            commends = {
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        {
            role = 10001,
            say = "story_800812_067"
        },
        {
            role = 10001,
            say = "story_800812_068"
        },
        {
            role = 10001,
            say = "story_800812_069"
        },
        {
            role = 10001,
            say = "story_800812_070"
        },
        {
            role = 20007,
            say = "story_800812_071"
        },
        {
            role = 10001,
            say = "story_800812_072"
        },
        {
            role = 10001,
            say = "story_800812_073"
        },
        {
            role = 10001,
            say = "story_800812_074"
        },
        {
            role = 10001,
            say = "story_800812_075"
        },
        {
            role = 20007,
            say = "story_800812_076"
        },
        {
            role = 20007,
            say = "story_800812_077",
            state = "normal"
        },
        {
            role = 10001,
            say = "story_800812_078",
            bubble = "doubt",
            state=  "angry",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            role = 20007,
            say = "story_800812_079"
        },
        {
            role = 20007,
            say = "story_800812_080",
            state = "smile"
        },
        {
            role = 10001,
            say = "story_800812_081",
        },
        {
            role = 20007,
            say = "story_800812_082"
        },
        {
            role = 20007,
            say = "story_800812_083"
        },
        {
            role = 20007,
            say = "story_800812_084"
        },
        {
            role = 20007,
            say = "story_800812_085",
            state = "shy"
        },
        {
            role = 20007,
            say = "story_800812_086",
            state = "smile"
        },
        {
            role = 10001,
            say = "story_800812_087",
            state = "YANSU",
            commends = {
                {
                    action = "shake",
                    role = 10001,
                    time = 0.3,
                    count = 10
                }
            }
        },
        {
            role = 20007,
            say = "story_800812_088"
        },
        {
            role = 20007,
            say = "story_800812_089",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800812_090"
        },
        {
            role = 20007,
            say = "story_800812_091"
        },
        {
            role = 20007,
            say = "story_800812_092",
            state = "shy"
        },
        {
            commends = {
                {
                    role = 20007,
                    state = "smile"
                },
                {
                    move = "right_1",
                    role = 20007,
                    time = 0.7
                },
                {
                    move = "center",
                    role = 10001,
                    time = 0.7
                },
                {
                    delay = 1
                },
                {
                    move = "right_3",
                    role = 20007,
                    time = 0.7
                },
                {
                    delay = 1
                },
                {
                    move = "right_4",
                    role = 20007,
                    time = 0.7
                },
                {
                    delay = 0.7
                },
                {
                    fadeOut = 0,
                    role = 20007
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 10001,
            say = "story_800812_093",
            bubble = "however",
            state = "angry",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            commends = {
                {
                    role = 10001,
                    bubble = "trouble"
                },
                {
                    soundEffect = "se_bubble_trouble"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10001,
            say = "story_800812_094"
        },
        {
            role = 10001,
            say = "story_800812_095",
            state = "YANSU"
        },
        {
            role = 10001,
            say = "story_800812_096"
        },
        {
            role = 10001,
            say = "story_800812_097"
        },
        {
            role = 10001,
            say = "story_800812_098"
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