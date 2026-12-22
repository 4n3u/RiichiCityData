return {
    title = "story_800803_title",
    desc = "story_800803_desc",
    chapter_id = "800803",
    chapter_unlock = "story_800803_unlock",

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
            name = "story_role_name_800804",
            sex = 2,
            scale = {x = 0.83,y = 0.83},
            offset = {x = -180, y = 0}
        },
        -- 冈部伦太郎
        [2000701] = {
            role_id = 20007,
            name = "story_role_name_800804",
            sex = 2,
            custom = "npc_2000701",
            scale = {x = 0.78,y = 0.78},
            offset = {x = -60, y = -35}
        },
        -- 牧濑红莉栖
        [10037] = {
            role_id = 10037,
            name = "story_role_name_800805",
            sex = 1,
            scale = {x = 0.91,y = 0.91},
            offset = {x = -150, y = -60}
        },
        -- 椎名真由理
        [10038] = {
            role_id = 10038,
            name = "story_role_name_800806",
            sex = 1,
            scale = {x = 0.88,y = 0.88},
            offset = {x = -110, y = -90}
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
                -- mark：杂物间
                {
                    scene = "bg_utility_room",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
            }
        },
        {
            role = 0,
            say = "story_800803_001",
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
            role = 0,
            say = "story_800803_002"
        },
        {
            role = 0,
            say = "story_800803_003"
        },
        {
            commends = {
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
            say = "story_800803_004"
        },
        {
            role = 10001,
            say = "story_800803_005"
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10038,
                    fadePos = "right_4",
                    state = "however"
                },
                {
                    move = "left_1",
                    role = 10001,
                    time = 0.7
                },
                {
                    move = "right_1",
                    role = 10038,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10038,
            say = "story_800803_006",
        },
        {
            role = 10038,
            say = "story_800803_007",
            state = "angry"
        },
        {
            role = 10038,
            say = "story_800803_008"
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10037,
                    fadePos = "right_4",
                    state = "however"
                },
                {
                    fadeIn = 0,
                    role = 20007,
                    fadePos = "right_4",
                    state = "normal"
                },
                {
                    move = "left_2",
                    role = 10038,
                    time = 1
                },
                {
                    move = "center",
                    role = 20007,
                    time = 1
                },
                {
                    move = "right_2",
                    role = 10037,
                    time = 1
                },
                {
                    move = "left_4",
                    role = 10001,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10037,
            say = "story_800803_009"
        },
        {
            role = 10038,
            say = "story_800803_010",
            state = "angry"
        },
        {
            role = 10038,
            say = "story_800803_011",
            state = "smile",
            sayRoleName = "role_name_10038"
        },
        {
            role = 10038,
            say = "story_800803_012",
            state = "happy"
        },
        {
            role = 20007,
            say = "story_800803_013",
            state = "angry"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 20007
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 2000701,
                    fadePos = "center"
                },
                {
                    role = 2000701,
                    say = "story_800803_014",
                    state = "shy",
                    sayRoleName = "story_role_name_800807",
                }
            }
        },
        {
            role = 10037,
            say = "story_800803_015",
            state = "normal"
        },
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 2000701,
                },
                {
                    delay = 0.3
                },
                {
                    fadeIn = 0.3,
                    role = 20007,
                    fadePos = "center",
                    state = "angry",
                    sayRoleName = "role_name_20007"
                },
                {
                    delay = 0.3
                }
            }
        },
        {
            role = 20007,
            say = "story_800803_016"
        },
        {
            commends = {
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
                    delay = 0.3
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "center",
                    state = "smile"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "story_800803_017"
        },
        {
            role = 10001,
            say = "story_800803_018"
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
                    role = 20007,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    fadeIn = 0.5,
                    role = 10037,
                    fadePos = "right_2",
                    state = "normal"
                },
                {
                    fadeIn = 0.5,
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
            menu = {
                {
                    text = "story_800803_019",
                    jump = "Story_020"
                }
            }
        },
    },
    Story_020 = {
        {
            role = 0,
            say = "story_800803_020",
            commends = {
                {
                    role = 10037,
                    state = "however"
                },
                {
                    role = 10038,
                    state = "however"
                },
                {
                    role = 20007,
                    state = "however"
                }
            }
        },
        {
            role = 0,
            say = "story_800803_021"
        },
        {
            role = 0,
            say = "story_800803_022"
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
    }
}