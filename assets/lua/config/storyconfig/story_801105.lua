return {
    title = "story_801105_title",
    desc = "story_801105_desc",
    chapter_id = "801105",
    Controller = "AKCtrl",
    GlobalPath = {
        ImgPath = "../StoryImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    Actors = {
        [0] = {
            role_id = 0,
            sex = 2
        },
        -- 赤木
        [30001] = {
            role_id = 20008,
            name = "story_role_name_801101",
            sex = 2,
            scale = { x = 0.93, y = 0.93 },
            offset = { x = -180, y = 0 }
        },
        -- 天
        [30003] = {
            role_id = 20010,
            name = "story_role_name_801103",
            sex = 2,
            scale = { x = 0.9, y = 0.9 },
            offset = { x = -60, y = 0 }
        },
    },

    StoryStart = {
        -- 开场
        {
            commends = {
                {
                    scene = "bg_ak_1_1",
                    transition = "blur",
                    time = 2
                },
                {
                    bgm = "amb_wind",
                    time = 2
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    setSayDialog = "AKSayDialog"
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 30003,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 0,
            say = "story_801105_001",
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
            say = "story_801105_002"
        },
        {
            role = 0,
            say = "story_801105_003"
        },
        {
            role = 0,
            say = "story_801105_004"
        },
        {
            role = 30003,
            say = "story_801105_005"
        },
        {
            role = 0,
            say = "story_801105_006"
        },
        {
            role = 0,
            say = "story_801105_007"
        },
        {
            role = 30003,
            say = "story_801105_008",
            state = "happy",
            commends = {
                {
                    roleVoice = "e13",
                    role = 20010
                }
            }
        },
        {
            role = 30003,
            say = "story_801105_009",
            commends = {
                {
                    roleVoice = "f01",
                    role = 20010
                }
            }
        },
        {
            role = 0,
            say = "story_801105_010"
        },
        {
            role = 30003,
            say = "story_801105_011",
            commends = {
                {
                    roleVoice = "f02",
                    role = 20010
                }
            }
        },
        {
            role = 0,
            say = "story_801105_012"
        },
        {
            role = 0,
            say = "story_801105_013"
        },
        {
            role = 30003,
            say = "story_801105_014",
            state = "normal",
            commends = {
                {
                    roleVoice = "f03",
                    role = 20010
                }
            }
        },
        {
            commends = {
                {
                    move = "right_4",
                    role = 30003,
                    time = 1
                },
                {
                    delay = 0.6
                },
                {
                    fadeOut = 0.3,
                    role = 30003,
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 0,
            say = "story_801105_015"
        },
        {
            role = 0,
            say = "story_801105_016"
        },
        {
            role = 0,
            say = "story_801105_017"
        },
        {
            role = 0,
            say = "story_801105_018"
        },
        {
            role = 0,
            say = "story_801105_019"
        },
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
                    time = 2
                },
                {
                    delay = 2.5
                }
            }
        }
    }
}