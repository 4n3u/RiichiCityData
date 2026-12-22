return {
    title = "story_800820_title",
    desc = "story_800820_desc",
    chapter_id = "800820",
    chapter_unlock = "story_800820_unlock",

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
                -- mark：卧室
                {
                    scene = "bg_bedroom",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0.5,
                    role = 20007,
                    fadePos = "left_1",
                    state = "angry"
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "right_1",
                    state = "angry"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "story_800820_001",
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
            say = "story_800820_002"
        },
        {
            role = 10001,
            say = "story_800820_003",
            state = "YANSU"
        },
        {
            role = 10001,
            say = "story_800820_004"
        },
        {
            role = 10001,
            say = "story_800820_005",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800820_006"
        },
        {
            role = 10001,
            say = "story_800820_007",
            state = "YANSU"
        },
        {
            role = 10001,
            say = "story_800820_008"
        },
        {
            role = 20007,
            say = "story_800820_009",
            bubble = "doubt",
            commends = {
                {
                    soundEffect = "se_bubble_doubt"
                }
            }
        },
        {
            role = 20007,
            say = "story_800820_010"
        },
        {
            role = 10001,
            say = "story_800820_011",
            state = "angry"
        },
        {
            role = 10001,
            say = "story_800820_012",
            state = "YANSU"
        },
        {
            role = 10001,
            say = "story_800820_013"
        },
        {
            role = 20007,
            say = "story_800820_014"
        },
        {
            role = 10001,
            say = "story_800820_015"
        },
        {
            role = 10001,
            say = "story_800820_016",
            state = "angry"
        },
        {
            role = 10001,
            say = "story_800820_017",
            state = "YANSU"
        },
        {
            role = 20007,
            say = "story_800820_018"
        },
        {
            role = 10001,
            say = "story_800820_019"
        },
        {
            role = 20007,
            say = "story_800820_020"
        },
        {
            role = 20007,
            say = "story_800820_021"
        },
        {
            role = 10001,
            say = "story_800820_022"
        },
        {
            role = 20007,
            say = "story_800820_023"
        },
        {
            role = 10001,
            say = "story_800820_024"
        },
        {
            role = 20007,
            say = "story_800820_025",
            bubble = "shock",
            commends = {
                {
                    soundEffect = "se_bubble_shock"
                }
            }
        },
        {
            role = 10001,
            say = "story_800820_026",
            
        },
        {
            role = 10001,
            say = "story_800820_027"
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
    },
}