return {
    title = "story_800815_title",
    desc = "story_800815_desc",
    chapter_id = "800815",
    chapter_unlock = "story_800815_unlock",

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
        -- DORADORA
        [30008] = {
            role_id = 30008,
            name = "story_role_name_6",
            sex = 1,
            custom = "npc_30008",
            scale = {x = 0.5, y = 0.5},
            offset = {x = -100, y = -80}
        }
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
                    scene = "bg_bedroom_2",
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
                    fadeIn = 0.5,
                    role = 10038,
                    fadePos = "right_2",
                    state = "smile"
                },
                {
                    fadeIn = 0.5,
                    role = 20007,
                    fadePos = "left_2",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10037,
            say = "story_800815_001",
            commends = {
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    bgm = "BGM_SG_HumamCommunity",
                    time = 2
                },
            }
        },
        {
            role = 10037,
            say = "story_800815_002"
        },
        {
            role = 10037,
            say = "story_800815_003"
        },
        {
            role = 10038,
            say = "story_800815_004"
        },
        {
            role = 20007,
            say = "story_800815_005"
        },
        {
            role = 20007,
            say = "story_800815_006",
            state = "angry"
        },
        {
            role = 10038,
            say = "story_800815_007",
            state = "shy"
        },
        {
            role = 20007,
            say = "story_800815_008"
        },
        {
            role = 30008,
            say = "story_800815_009"
        },
        {
            role = 20007,
            say = "story_800815_010"
        },
        {
            role = 20007,
            say = "story_800815_011"
        },
        {
            role = 10037,
            say = "story_800815_012",
            state = "smile"
        },
        {
            role = 20007,
            say = "story_800815_013",
        },
        {
            role = 10037,
            say = "story_800815_014",
            state = "however"
        },
        {
            role = 10037,
            say = "story_800815_015"
        },
        {
            role = 0,
            say = "story_800815_016"
        },
        {
            role = 0,
            say = "story_800815_017"
        },
        {
            role = 20007,
            say = "story_800815_018",
            state = "shy",
        },
        {
            role = 10037,
            say = "story_800815_019"
        },
        {
            role = 20007,
            say = "story_800815_020"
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
    },
}