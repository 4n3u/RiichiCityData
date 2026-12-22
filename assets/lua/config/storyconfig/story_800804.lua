return {
    title = "story_800804_title",
    desc = "story_800804_desc",
    chapter_id = "800804",
    chapter_unlock = "story_800804_unlock",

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
                {
                    fadeIn = 0.5,
                    role = 10037,
                    fadePos = "center",
                    state = "however"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10037,
            say = "story_800804_001",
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
            role = 10037,
            say = "story_800804_002"
        },
        {
            role = 10037,
            say = "story_800804_003",
            state = "angry"
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10001,
                    fadePos = "left_4"
                },
                {
                    move = "left_1",
                    role = 10001,
                    time = 0.7
                },
                {
                    move = "right_1",
                    role = 10037,
                    time = 0.7
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10001,
            say = "story_800804_004"
        },
        {
            role = 10001,
            say = "story_800804_005"
        },
        {
            role = 10001,
            say = "story_800804_006"
        },
        {
            role = 10001,
            say = "story_800804_007",
            state = "angry"
        },
        {
            commends = {
                {
                    fadeIn = 0,
                    role = 10038,
                    fadePos = "right_4",
                    state = "happy"
                },
                {
                    move = "left_2",
                    role = 10001,
                    time = 0.7
                },
                {
                    move = "center",
                    role = 10037,
                    time = 0.7
                },
                {
                    move = "right_2",
                    role = 10038,
                    time = 0.7
                },
                {
                    role = 10037,
                    state = "normal"
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10038,
            say = "story_800804_008",
        },
        {
            role = 10001,
            say = "story_800804_009",
            state = "smile"
        },
        {
            role = 10001,
            say = "story_800804_010",
            state = "normal",
            bubble = "however",
            commends = {
                {
                    soundEffect = "se_bubble_however"
                }
            }
        },
        {
            role = 10001,
            say = "story_800804_011",
            state = "shy"
        },
        {
            role = 10038,
            say = "story_800804_012",
            state = "smile"
        },
        {
            role = 10001,
            say = "story_800804_013",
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
    }
}