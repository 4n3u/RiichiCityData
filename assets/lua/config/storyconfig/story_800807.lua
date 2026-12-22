return {
    title = "story_800807_title",
    desc = "story_800807_desc",
    chapter_id = "800807",
    chapter_unlock = "story_800807_unlock",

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
        -- 冈部伦太郎&牧濑红莉栖
        [99999] = {
            role_id = 10013,
            sex = 1,
            name = "role_name_10013"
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
                -- mark：天和市_晴天
                {
                    scene = "bg_riichicity_sunny",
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
                    state = "normal"
                },
                {
                    fadeIn = 0.5,
                    role = 10037,
                    fadePos = "right_1",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 20007,
            say = "story_800807_001",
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
            role = 20007,
            say = "story_800807_002"
        },
        {
            role = 20007,
            say = "story_800807_003"
        },
        {
            role = 10037,
            say = "story_800807_004"
        },
        {
            role = 20007,
            say = "story_800807_005"
        },
        {
            role = 20007,
            say = "story_800807_006"
        },
        {
            role = 20007,
            say = "story_800807_007"
        },
        {
            role = 10037,
            say = "story_800807_008"
        },
        {
            role = 10037,
            say = "story_800807_009"
        },
        {
            role = 10037,
            say = "story_800807_010"
        },
        {
            menu = {
                {
                    text = "story_800807_011",
                    jump = "Story_012"
                }
            }
        },
    },
    Story_012 = {
        {
            role = 10037,
            say = "story_800807_012",
            state = "however"
        },
        {
            role = 10037,
            say = "story_800807_013",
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
                    role = 20007
                },
                {
                    fadeOut = 0.3,
                    role = 10037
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