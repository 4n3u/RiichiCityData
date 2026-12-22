return {
    title = "story_800816_title",
    desc = "story_800816_desc",
    chapter_id = "800816",
    chapter_unlock = "story_800816_unlock",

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
        },
        [99999] = {
            role_id = 99999,
            name = "story_role_name_800808",
            sex = 2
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
                    state = "shy"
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
            role = 20007,
            say = "story_800816_001",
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
            say = "story_800816_002"
        },
        {
            role = 20007,
            say = "story_800816_003"
        },
        {
            role = 10037,
            say = "story_800816_004"
        },
        {
            role = 10037,
            say = "story_800816_005"
        },
        {
            role = 10037,
            say = "story_800816_006"
        },
        {
            role = 20007,
            say = "story_800816_007"
        },
        {
            role = 10038,
            say = "story_800816_008",
            state = "however"
        },
        {
            role = 10037,
            say = "story_800816_009",
            state = "smile"
        },
        {
            role = 0,
            say = "story_800816_010"
        },
        {
            role = 10037,
            say = "story_800816_011"
        },
        {
            role = 10037,
            say = "story_800816_012"
        },
        {
            role = 20007,
            say = "story_800816_013",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800816_014"
        },
        {
            role = 10038,
            say = "story_800816_015"
        },
        {
            role = 10037,
            say = "story_800816_016",
            commends = {
                {
                    pauseBgm = true,
                    time = 1
                }
            }
        },
        {
            role = 10037,
            say = "story_800816_017",
            state = "angry"
        },
        {
            role = 0,
            say = "story_800816_018",
            commends = {
                {
                    role = 10037,
                    state = "however"
                }
            }
        },
        {
            role = 0,
            say = "story_800816_019"
        },
        {
            role = 10037,
            say = "story_800816_020",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800816_021",
            state = "angry"
        },
        -- 两人
        {
            role = 99999,
            say = "story_800816_022",
            gray = "none"
        },
        {
            role = 10038,
            say = "story_800816_023",
            state = "shy"
        },
        {
            role = 20007,
            say = "story_800816_024"
        },
        {
            role = 10037,
            say = "story_800816_025",
            state = "however"
        },
        {
            role = 10038,
            say = "story_800816_026"
        },
        {
            role = 10038,
            say = "story_800816_027"
        },
        {
            role = 10038,
            say = "story_800816_028"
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