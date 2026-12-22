return {
    title = "story_800805_title",
    desc = "story_800805_desc",
    chapter_id = "800805",
    chapter_unlock = "story_800805_unlock",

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
                    role = 20007,
                    fadePos = "center",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 20007,
            say = "story_800805_001",
            state = "shy",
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
            say = "story_800805_002"
        },
        {
            role = 0,
            say = "story_800805_003"
        },
        {
            role = 0,
            say = "story_800805_004"
        },
        {
            role = 0,
            say = "story_800805_005"
        },
        {
            role = 0,
            say = "story_800805_006"
        },
        {
            role = 0,
            say = "story_800805_007"
        },
        {
            role = 0,
            say = "story_800805_008"
        },
        {
            role = 0,
            say = "story_800805_009"
        },
        {
            menu = {
                {
                    text = "story_800805_010",
                    jump = "Story_011"
                }
            }
        },
    },
    Story_011 = {
        {
            role = 20007,
            say = "story_800805_011",
            state = "happy"
        },
        {
            role = 20007,
            say = "story_800805_012",
            state = "smile"
        },
        {
            role = 20007,
            say = "story_800805_013",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800805_014"
        },
        {
            role = 20007,
            say = "story_800805_015",
            state = "shy"
        },
        {
            role = 0,
            say = "story_800805_016"
        },
        {
            role = 0,
            say = "story_800805_017"
        },
        {
            role = 0,
            say = "story_800805_018"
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