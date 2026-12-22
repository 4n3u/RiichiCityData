return {
    title = "story_800606_title",
    desc = "story_800606_desc",
    chapter_id = "800606",

    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Controller = "WhiteLoverCtrl",
    coverRole = {50002,50003},
    coverBg = "center_levelinformation_story_bg_04",

    -- 暂用：
    -- 50003:天海
    -- 50000：白羽飞鸟
    -- 50004:不破真昼
    -- 10034:艾尔茜/修女
    -- 50002:五月女直哉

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
        [50003] = {
            name = "FA_ROLE_NAME_005",
            sex = 1,
            custom = "npc_50003"
        },
        [50004] = {
            name = "FA_ROLE_NAME_004",
            sex = 1,
            custom = "npc_50004",
            offset = {x = -60, y = 0}
        },
        [99999] = {
            name = "FA_ROLE_NAME_003",
            sex = 2,
            custom = "npc_50002_7"
        }
    },

    StoryStart = {
        -- 开场
        {
            commends = {
                {
                    pauseBgm = true
                },
                {
                    setSayDialog = "WhiteLoverSayDialog",
                },
                {
                    setOptionsDialog = "WhiteLoverOptionsDialog",
                },
                {
                    scene = "bg_castle",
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
                    delay = 1.5
                },
            }
        },
        {
            commends = {
                {
                    bgm = "bgm_castle",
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
            say = "story_800606_001",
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
                    fadeIn = 0.7,
                    role = 50000,
                    fadePos = "left_1"
                },
                {
                    fadeIn = 0.7,
                    role = 50004,
                    fadePos = "right_1",
                    flipX = -1
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 50004,
            say = "story_800606_002"
        },
        {
            role = 50004,
            say = "story_800606_003"
        },
        {
            menu = {
                {
                    text = "story_800606_004",
                    jump = "Story_005"
                }
            }
        }
    },
    Story_005 = {
        {
            role = 50000,
            say = "story_800606_005"
        },
        {
            role = 50004,
            say = "story_800606_006"
        },
        {
            role = 0,
            say = "story_800606_007",
            commends = {
                {
                    fadeOut = 0.3,
                    role = 50000
                },
                {
                    pauseBgm = true,
                    time = 2
                },
            }
        },
        -- 表情切换
        -- 再见，“冒险者”
        {
            role = 50004,
            say = "story_800606_008",
            state = "XIAO"
        },
        {
            menu = {
                {
                    text = "story_800606_009",
                    jump = "Story_010"
                }
            }
        }
    },
    Story_010 = {
        {
            role = 50004,
            say = "story_800606_010"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 50004
                },
                {
                    scene = "white",
                    transition = "blur",
                    time = 3
                },
                {
                    delay = 3
                }
            }
        },
        {
            role = 0,
            say = "story_800606_011"
        },
        {
            commends = {
                {
                    scene = "bg_village",
                    transition = "white",
                    time = 5
                },
                {
                    delay = 5
                }
            }
        },
        {
            role = 0,
            say = "story_800606_012"
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 50003,
                    fadePos = "left_1",
                    state = "wunai"
                },
                {
                    fadeIn = 0.5,
                    role = 50002,
                    fadePos = "right_1",
                    state = "ZHOUMEI",
                    flipX = -1
                },
                {
                    bgm = "bgm_village",
                    time = 3
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 0,
            say = "story_800606_013"
        },
        {
            role = 50003,
            say = "story_800606_014",
        },
        -- 表情切换
        -- 看来我不能在和你玩下去了
        {
            role = 50003,
            say = "story_800606_015",
            state = "xiao"
        },
        {
            role = 50002,
            say = "story_800606_016"
        },
        {
            role = 50003,
            say = "story_800606_017"
        },
        {
            role = 50002,
            say = "story_800606_018",
            bubble = "surprise",
            commends = {
                {
                    soundEffect = "se_bubble_surprise"
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800606_019",
                    jump = "Story_020"
                }
            }
        }
    },
    Story_020 = {
        {
            role = 0,
            say = "story_800606_020"
        },
        {
            role = 50002,
            say = "story_800606_021",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        {
            role = 50003,
            say = "story_800606_022",
            commends = {
                {
                    pauseBgm = true,
                    time = 0.3
                }
            }
        },
        {
            role = 50002,
            say = "story_800606_023",
            commends = {
                {
                    action = "shake",
                    role = 50002
                },
                {
                    bgm = "bgm_question",
                    time = 1.5
                }
            }
        },
        {
            role = 50002,
            say = "story_800606_024"
        },
        {
            role = 0,
            say = "story_800606_025"
        },
        {
            role = 0,
            say = "story_800606_026"
        },
        {
            role = 0,
            say = "story_800606_027"
        },
        -- 表情切换
        {
            role = 50002,
            say = "story_800606_028",
            commends = {
                {
                    cameraShake = true
                },
                {
                    fadeOut = 0,
                    role = 50002
                },
                {
                    fadeIn = 0,
                    role = 99999,
                    fadePos = "right_1"
                }
            }
        },
        {
            role = 50003,
            say = "story_800606_029"
        },
        {
            role = 50003,
            say = "story_800606_030"
        },
        {
            role = 0,
            say = "story_800606_031",
            commends = {
                {
                    fadeOut = 0.3,
                    role = 50003
                },
                {
                    move = "center",
                    role = 99999,
                    time = 0.7
                }
            }
        },
        {
            role = 0,
            say = "story_800606_032"
        },
        {
            menu = {
                {
                    text = "story_800606_033",
                    jump = "Story_034"
                }
            }
        }
    },
    Story_034 = {
        {
            role = 50000,
            say = "story_800606_034"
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
                    role = 99999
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
