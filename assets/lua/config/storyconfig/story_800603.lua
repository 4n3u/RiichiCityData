return {
    title = "story_800603_title",
    desc = "story_800603_desc",
    chapter_id = "800603",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Controller = "WhiteLoverCtrl",
    coverRole = {50002},
    coverBg = "center_levelinformation_story_bg_03",

    
    Actors = {
        [50000] = {
            role_id = 10013,
            name = "FA_ROLE_NAME_001",
            sex = 1,
            custom = "npc_50000",
            scale = {x = 1,y = 1},
            offset = {x = -80, y = 0}
        },
        [50002] = {
            name = "FA_ROLE_NAME_003",
            sex = 2,
            custom = "npc_50002"
        },
        [500028] = {
            name = "FA_ROLE_NAME_003",
            sex = 2,
            custom = "npc_50002_8"
        },
    },

    StoryStart = {
        -- 开场
        {
            commends = {
                {
                    pauseBgm = true
                },
                {
                    scene = "bg_snowfield",
                    transition = "blur",
                    time = 1.5
                },
                {
                    setSayDialog = "WhiteLoverSayDialog",
                },
                {
                    setOptionsDialog = "WhiteLoverOptionsDialog",
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 1.5
                },
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.7,
                    role = 50000,
                    fadePos = "left_1"
                },
                {
                    fadeIn = 0.7,
                    role = 50002,
                    fadePos = "right_1",
                    flipX = -1
                },
                {
                    delay = 1
                }
            }
        },
        {
            commends = {
                {
                    bgm = "bgm_doubt",
                    time = 3,
                    auto = true
                },
                {
                    delay = 0.1
                }
            }
        },
        {
            role = 0,
            say = "story_800603_001",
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
            role = 0,
            say = "story_800603_002"
        },
        {
            menu = {
                {
                    text = "story_800603_003",
                    jump = "Story_004"
                }
            }
        }
    },
    Story_004 = {
        {
            role = 50000,
            say = "story_800603_004"
        },
        {
            menu = {
                {
                    text = "story_800603_005",
                    jump = "Story_006"
                }
            }
        }
    },
    Story_006 = {
        {
            role = 50000,
            say = "story_800603_006"
        },
        {
            role = 0,
            say = "story_800603_007"
        },
        {
            role = 50002,
            say = "story_800603_008",
        },
        {
            role = 50000,
            say = "story_800603_009"
        },
        {
            role = 0,
            say = "story_800603_010"
        },
        {
            role = 50002,
            say = "story_800603_011"
        },
        {
            role = 50000,
            say = "story_800603_012"
        },
        {
            role = 50002,
            say = "story_800603_013",
        },
        {
            role = 50000,
            say = "story_800603_014"
        },
        -- 表情切换
        -- ……一个魔物，却妄想拥有圣者之心？
        {
            role = 50002,
            say = "story_800603_015",
            state = "JINGYA"
        },
        {
            role = 50000,
            say = "story_800603_016"
        },
        {
            menu = {
                {
                    text = "story_800603_017",
                    jump = "Story_018"
                }
            }
        }
    },
    Story_018 = {
        {
            role = 50000,
            say = "story_800603_018"
        },
        -- 表情切换
        -- 你在和谁说话？
        {
            role = 50002,
            say = "story_800603_019",
            state = "Normal",
        },
        {
            menu = {
                {
                    text = "story_800603_020",
                    jump = "Story_021"
                }
            }
        }
    },
    Story_021 = {
        {
            role = 50000,
            say = "story_800603_021"
        },
        {
            role = 50002,
            say = "story_800603_022"
        },
        {
            role = 50000,
            say = "story_800603_023"
        },
        {
            menu = {
                {
                    text = "story_800603_024",
                    jump = "Story_025"
                }
            }
        }
    },
    Story_025 = {
        {
            role = 50000,
            say = "story_800603_025"
        },
        -- 表情切换
        -- 奇怪的家伙，我从未见过你这样的魔物……
        {
            role = 50002,
            say = "story_800603_026",
            state = "ZHOUMEI"
        },
        {
            role = 50002,
            say = "story_800603_027"
        },
        {
            role = 50002,
            say = "story_800603_028"
        },
        {
            role = 50000,
            say = "story_800603_029"
        },
        -- 表情切换
        -- 并且，我也在寻找圣者之心
        {
            role = 50002,
            say = "story_800603_030",
            state = "Normal"
        },
        {
            role = 50000,
            say = "story_800603_031"
        },
        {
            role = 50002,
            say = "story_800603_032"
        },
        {
            role = 50002,
            say = "story_800603_033"
        },
        {
            role = 0,
            say = "story_800603_034",
            commends = {
                {
                    action = "jump",
                    role = 50002,
                    time = 0.5
                },
                {
                    delay = 0.3
                },
                {
                    fadeOut = 0,
                    role = 50002
                },
                {
                    fadeIn = 0,
                    role = 500028,
                    fadePos = "right_1"
                },
                {
                    delay = 0.5
                },
                {
                    move = "right_4",
                    role = 500028,
                    time = 0.7,
                    effect = "run"
                },
                {
                    delay = 0.7
                },
                {
                    fadeOut = 0.3,
                    role = 500028
                }
            }
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 1.5
                },
                {
                    fadeOut = 0.3,
                    role = 50000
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
    },
}