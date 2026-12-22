return {
    title = "story_300107_title",
    desc = "story_300107_desc",
    chapter_id = "300107",
    -- Controller = "MoStoryCtrl",

    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Actors = {
        [10001] = {
            role_id = 10001,
            name = "role_name_10001",
            sex = 1,
            scale = {x = 0.85, y = 0.85},
            offset = {x = -110, y = -50}
        },
        [0] = {
            role_id = 0,
            sex = 2
        },
    },

    StoryStart = {
        -- 入场
        {
            commends = {
                {
                    setSayDialog = "GuideSayDialog",
                },
                {
                    bgm = "bgm_daily",
                    time = 2
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "bg_riichicity_sunny",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "center",
                    state = "angry"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "story_300107_001",
            commends = {
                {
                    sayDisplay  =true,
                },
                {
                    uiDisplay = true
                }
            }
        },
        {
            role = 10001,
            say = "story_300107_002",
            state = "happy"
        },
        {
            role = 10001,
            say = "story_300107_003"
        },
        {
            role = 0,
            say = "story_300107_004"
        },
        {
            role = 10001,
            say = "story_300107_005",
            state = "shy"
        },
        {
            menu = {
                {
                    text = "story_300107_006_1_0",
                    jump = "Story_006_1"
                },
                {
                    text = "story_300107_006_2_0",
                    jump = "Story_006_2"
                },
                {
                    text = "story_300107_006_3_0",
                    jump = "Story_006_3"
                },
            }
        }
    },
    Story_006_1 = {
        {
            role = 10001,
            say = "story_300107_006_1_1",
            state = "however"
        },
        {
            jump = "Story_007"
        }
    },
    Story_006_2 = {
        {
            role = 10001,
            say = "story_300107_006_2_1",
            state = "however"
        },
        {
            jump = "Story_007"
        }
    },
    Story_006_3 = {
        {
            role = 10001,
            say = "story_300107_006_3_1",
            state = "angry"
        },
        {
            role = 10001,
            say = "story_300107_006_3_2",
            state = "shy"
        },
        {
            jump = "Story_007"
        }
    },
    Story_007 = {
        {
            role = 0,
            say = "story_300107_007",
            commends = {
                {
                    role = 10001,
                    state = "normal"
                }
            }
        },
        {
            role = 0,
            say = "story_300107_008"
        },
        {
            role = 0,
            say = "story_300107_009"
        },
        {
            role = 0,
            say = "story_300107_010"
        },
        {
            role = 10001,
            say = "story_300107_011",
            bubble = "amazed"
        },
        {
            role = 10001,
            say = "story_300107_012"
        },
        {
            role = 0,
            say = "story_300107_013"
        },
        {
            role = 10001,
            say = "story_300107_014",
            state = "smile"
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    pauseBgm = true,
                    time = 2
                },
                {
                    fadeOut = 0.3,
                    role = 10001
                },
                {
                    sayDisplay = false
                },
                {
                    uiDisplay = false
                },
                {
                    scene = "black",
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