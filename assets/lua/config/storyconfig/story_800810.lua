return {
    title = "story_800810_title",
    desc = "story_800810_desc",
    chapter_id = "800810",
    chapter_unlock = "story_800810_unlock",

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
                    setSayDialog = "NarrationSayDialog"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 20007,
            say = "story_800810_001",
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
            role = 20007,
            say = "story_800810_002"
        },
        {
            role = 20007,
            say = "story_800810_003"
        },
        {
            commends = {
                {
                    setSayDialog = "GuideSayDialog"
                },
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
                    role = 20007,
                    state = "however",
                    fadePos = "center"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 20007,
            say = "story_800810_004",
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
            role = 20007,
            say = "story_800810_005"
        },
        {
            role = 20007,
            say = "story_800810_006"
        },
        {
            role = 20007,
            say = "story_800810_007",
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
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10037,
                    fadePos = "right_2",
                    state = "shy"
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10038,
                    fadePos = "left_2",
                    state = "happy"
                },
                {
                    delay = 1
                },
            }
        },
        {
            role = 10038,
            say = "story_800810_008",
            commends = {
                {
                    bgm = "bgm_daily",
                    time = 2
                }
            }
        },
        {
            role = 20007,
            say = "story_800810_009",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800810_010"
        },
        {
            role = 10037,
            say = "story_800810_011"
        },
        {
            role = 10037,
            say = "story_800810_012",
            state = "however"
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
                    fadeOut = 0.3,
                    role = 10038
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
                    delay = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "story_800810_013"
        },
        {
            role = 10001,
            say = "story_800810_014",
            state = "happy"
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
                    role = 10038,
                    fadePos = "left_2",
                    state = "smile"
                },
                {
                    fadeIn = 0.5,
                    role = 10037,
                    fadePos = "right_2"
                },
                {
                    fadeIn = 0.5,
                    role = 20007,
                    fadePos = "center",
                    state = "however"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 20007,
            say = "story_800810_015"
        },
        {
            role = 10038,
            say = "story_800810_016"
        },
        {
            role = 20007,
            say = "story_800810_017"
        },
        {
            role = 10038,
            say = "story_800810_018",
            state = "happy"
        },
        {
            role = 10001,
            say = "story_800810_019"
        },
        {
            role = 10037,
            say = "story_800810_020",
            state = "shy"
        },
        {
            role = 10037,
            say = "story_800810_021",
            state = "however"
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
                    fadeOut = 0.3,
                    role = 10038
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
                    delay = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "story_800810_022"
        },
        {
            role = 10001,
            say = "story_800810_023"
        },
        {
            role = 10001,
            say = "story_800810_024",
            state = "happy"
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
                    role = 10038,
                    fadePos = "left_2",
                    state = "smile"
                },
                {
                    fadeIn = 0.5,
                    role = 10037,
                    fadePos = "right_2",
                    state = "shy"
                },
                {
                    fadeIn = 0.5,
                    role = 20007,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10037,
            say = "story_800810_025"
        },
        {
            role = 10001,
            say = "story_800810_026"
        },
        {
            role = 20007,
            say = "story_800810_027",
            state = "happy"
        },
        {
            role = 10037,
            say = "story_800810_028",
            state = "smile"
        },
        {
            role = 20007,
            say = "story_800810_029",
            bubble = "surprise",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            role = 10037,
            say = "story_800810_030",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800810_031",
            state = "normal"
        },
        {
            role = 10001,
            say = "story_800810_032"
        },
        {
            role = 20007,
            say = "story_800810_033",
            state = "shy"
        },
        {
            role = 20007,
            say = "story_800810_034"
        },
        {
            role = 20007,
            say = "story_800810_035"
        },
        {
            role = 20007,
            say = "story_800810_036",
            state = "happy"
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 20007,
                    time = 0.7,
                },
                {
                    delay = 1
                },
                {
                    soundEffect = "se_door_open"
                },
                {
                    delay = 0.3
                },
                {
                    soundEffect = "se_door_close"
                },
                {
                    delay = 0.5
                },
                {
                    fadeOut = 0,
                    role = 20007
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "center",
                    state = "smile"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10038,
            say = "story_800810_037",
            state = "happy"
        },
        {
            role = 10037,
            say = "story_800810_038",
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
            say = "story_800810_039",
            state = "normal"
        },
        {
            role = 10001,
            say = "story_800810_040",
            state = "smile"
        },
        {
            role = 10037,
            say = "story_800810_041",
            state = "happy"
        },
        {
            role = 10037,
            say = "story_800810_042",
            state = "normal",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                },
                {
                    role = 10028,
                    state = "shy"
                }
            }
        },
        {
            role = 10001,
            say = "story_800810_043",
            state = "normal"
        },
        {
            role = 10001,
            say = "story_800810_044"
        },
        {
            role = 10001,
            say = "story_800810_045",
            state = "smile"
        },
        {
            role = 10037,
            say = "story_800810_046",
            state = "smile",
            commends = {
                {
                    role = 10038,
                    state = "normal"
                }
            }
        },
        {
            role = 10001,
            say = "story_800810_047",
        },
        {
            role = 10037,
            say = "story_800810_048"
        },
        {
            role = 10037,
            say = "story_800810_049",
            state = "however"
        },
        {
            role = 10037,
            say = "story_800810_050",
        },
        {
            role = 10001,
            say = "story_800810_051",
            state = "shy",
        },
        {
            commends = {
                {
                    role = 10001,
                    bubble = "however"
                },
                {
                    soundEffect = "se_bubble_however"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10001,
            say = "story_800810_052"
        },
        {
            role = 10001,
            say = "story_800810_053",
            commends = {
                {
                    role = 10038,
                    state = "shy"
                }
            }
        },
        {
            role = 10037,
            say = "story_800810_054",
            state = "angry"
        },
        {
            role = 10001,
            say = "story_800810_055",
            state = "normal"
        },
        {
            role = 10001,
            say = "story_800810_056"
        },
        {
            role = 10037,
            say = "story_800810_057",
            state = "normal"
        },
        {
            role = 10037,
            say = "story_800810_058",
            state = "however"
        },
        {
            role = 10001,
            say = "story_800810_059"
        },
        {
            role = 10037,
            say = "story_800810_060"
        },
        {
            role = 10001,
            say = "story_800810_061",
        },
        {
            role = 10037,
            say = "story_800810_062"
        },
        {
            role = 10001,
            say = "story_800810_063",
            state = "smile"
        },
        {
            role = 10001,
            say = "story_800810_064"
        },
        {
            role = 10037,
            say = "story_800810_065",
            state = "angry",
            bubble = "surprise",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            role = 10037,
            say = "story_800810_066",
            state = "however"
        },
        {
            role = 10037,
            say = "story_800810_067"
        },
        {
            role = 10001,
            say = "story_800810_068",
            state = "shy"
        },
        {
            role = 10037,
            say = "story_800810_069",
            state = "shy"
        },
        {
            role = 10037,
            say = "story_800810_070",
            state = "normal",
            commends = {
                {
                    role = 10038,
                    state = "normal"
                }
            }
        },
        {
            role = 10037,
            say = "story_800810_071",
            state = "however"
        },
        {
            role = 10001,
            say = "story_800810_072",
            state = "happy"
        },
        {
            role = 10037,
            say = "story_800810_073",
            state = "happy"
        },
        {
            role = 10001,
            say = "story_800810_074",
            state = "smile"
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