return {
    title = "story_800817_title",
    desc = "story_800817_desc",
    chapter_id = "800817",
    chapter_unlock = "story_800817_unlock",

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
        -- 东方
        [10003] = {
            role_id = 10003,
            name = "role_name_10003",
            sex = 1,
            scale = {x = 1.1,y = 1.1},
            offset = {x = -20, y = -90}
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
                -- mark：天和市
                {
                    scene = "bg_riichicity_sunny",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0,
                    role = 10001,
                    fadePos = "left_4",
                    state = "however"
                },
                {
                    move = "left_1",
                    role = 10001,
                    time = 1
                },
                {
                    delay = 1
                }
            }
        },
        {
            role = 10001,
            say = "story_800817_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    bgm = "bgm_doubt"
                }
            }
        },
        {
            role = 10001,
            say = "story_800817_002"
        },
        {
            role = 10001,
            say = "story_800817_003"
        },
        {
            role = 10001,
            say = "story_800817_004"
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10003,
                    fadePos = "right_1",
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10003,
            say = "story_800817_005"
        },
        {
            role = 10003,
            say = "story_800817_006"
        },
        {
            role = 10003,
            say = "story_800817_007",
            bubble = "hubbub",
            commends = {
                {
                    soundEffect = "se_bubble_hubbub"
                }
            }
        },
        {
            role = 10003,
            say = "story_800817_008"
        },
        {
            role = 10001,
            say = "story_800817_009",
        },
        {
            role = 10001,
            say = "story_800817_010",
            state = "shy"
        },
        {
            role = 10001,
            say = "story_800817_011"
        },
        {
            role = 10003,
            say = "story_800817_012",
            bubble = "angry",
            commends = {
                {
                    soundEffect = "se_bubble_angry"
                }
            }
        },
        {
            role = 10001,
            say = "story_800817_013",
            state = "angry"
        },
        {
            role = 10003,
            say = "story_800817_014",
            commends = {
                {
                    cameraShake = true,
                    time = 0.5,
                    count = 10
                },
                {
                    role = 10001,
                    state = "however"
                }
            }
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 10003,
                    time = 0.5
                },
                {
                    delay = 0.3
                },
                {
                    fadeOut = 0,
                    role = 10003
                },
                {
                    move = "right_1",
                    role = 10001,
                    time = 0.7
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "story_800817_015"
        },
        {
            role = 10001,
            say = "story_800817_016",
            state = "shy",
            bubble = "trouble",
            commends = {
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        {
            role = 10001,
            say = "story_800817_017"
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