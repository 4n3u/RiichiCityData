return {
    title = "story_300109_title",
    desc = "story_300109_desc",
    chapter_id = "300109",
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
        -- 三宅
        [10002] = {
            role_id = 10002,
            name = "role_name_10002",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -140, y = -100}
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
                    bgm = "bgm_music_room",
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
                    role = 10002,
                    fadePos = "center",
                    state = "smile"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10002,
            say = "story_300109_001",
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
                    fadeIn = 0,
                    role = 10001,
                    fadePos = "left_4",
                },
                {
                    move = "left_1",
                    role = 10001,
                    time = 0.5
                },
                {
                    move = "right_1",
                    role = 10002,
                    time = 0.5
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "story_300109_002",
            bubble = "amazed"
        },
        {
            role = 10002,
            say = "story_300109_003"
        },
        {
            role = 10002,
            say = "story_300109_004",
            state = "normal"
        },
        {
            role = 10002,
            say = "story_300109_005"
        },
        {
            role = 10002,
            say = "story_300109_006"
        },
        {
            role = 10002,
            say = "story_300109_007",
            state = "smile",
            bubble = "happy"
        },
        {
            role = 10001,
            say = "story_300109_008",
            bubble = "amazed"
        },
        {
            role = 10001,
            say = "story_300109_009"
        },
        {
            role = 10002,
            say = "story_300109_010"
        },
        {
            role = 10001,
            say = "story_300109_011"
        },
        {
            menu = {
                {
                    text = "story_300109_012_1_0",
                    jump = "Story_012_1"
                },
                {
                    text = "story_300109_012_2_0",
                    jump = "Story_012_2"
                },
                {
                    text = "story_300109_012_3_0",
                    jump = "Story_012_3"
                },
            }
        },
    },
    Story_012_1 = {
        {
            role = 10001,
            say = "story_300109_012_1_1",
            state = "smile"
        },
        {
            jump = "Story_013"
        }
    },
    Story_012_2 = {
        {
            role = 10001,
            say = "story_300109_012_2_1",
            state = "angry"
        },
        {
            jump = "Story_013"
        }
    },
    Story_012_3 = {
        {
            role = 10001,
            say = "story_300109_012_3_1",
            bubble = "shock"
        },
        {
            role = 10002,
            say = "story_300109_012_3_2"
        },
        {
            jump = "Story_013"
        }
    },
    Story_013 = {
        {
            role = 0,
            say = "story_300109_013"
        },
        {
            role = 10001,
            say = "story_300109_014",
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
                    fadeOut = 0.3,
                    role = 10002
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