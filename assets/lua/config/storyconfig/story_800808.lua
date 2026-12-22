return {
    title = "story_800808_title",
    desc = "story_800808_desc",
    chapter_id = "800808",
    chapter_unlock = "story_800808_unlock",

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
            role_id = 0,
            sex = 1,
            name = "story_role_name_800808"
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
                    role = 10037,
                    fadePos = "right_1",
                    state = "however"
                },
                {
                    fadeIn = 0.5,
                    role = 20007,
                    fadePos = "left_1",
                    state = "normal"
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10037,
            say = "story_800808_001",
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
            say = "story_800808_002"
        },
        {
            role = 10037,
            say = "story_800808_003"
        },
        {
            role = 10037,
            say = "story_800808_004"
        },
        {
            role = 10037,
            say = "story_800808_005"
        },
        {
            role = 20007,
            say = "story_800808_006",
            state = "angry"
        },
        {
            role = 10037,
            say = "story_800808_007"
        },
        {
            role = 10037,
            say = "story_800808_008"
        },
        {
            role = 10037,
            say = "story_800808_009"
        },
        {
            role = 10037,
            say = "story_800808_010"
        },
        {
            role = 10037,
            say = "story_800808_011"
        },
        {
            role = 20007,
            say = "story_800808_012",
            bubble = "trouble",
            commends = {
                {
                    soundEffect = "se_bubble_trouble"
                }
            }
        },
        {
            role = 10037,
            say = "story_800808_013"
        },
        {
            role = 10037,
            say = "story_800808_014"
        },
        {
            menu = {
                {
                    text = "story_800808_015",
                    jump = "Story_016"
                }
            }
        },
    },
    Story_016 = {
        {
            role = 99999,
            say = "story_800808_016",
            gray = "none"
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "center",
                    state = "smile"
                },
                {
                    move = "right_2",
                    role = 10037,
                    time = 0.5
                },
                {
                    move = "left_2",
                    role = 20007,
                    time = 0.5
                },
                {
                    delay = 0.5
                }
            }
        },
        {
            role = 10001,
            say = "story_800808_017"
        },
        {
            role = 10001,
            say = "story_800808_018",
            state = "normal"
        },
        {
            role = 10001,
            say = "story_800808_019"
        },
        {
            role = 10037,
            say = "story_800808_020",
            state = "angry"
        },
        {
            role = 20007,
            say = "story_800808_020",
            state = "normal"
        },
        {
            role = 10037,
            say = "story_800808_021",
        },
        {
            role = 10001,
            say = "story_800808_022",
        },
        {
            role = 99999,
            say = "story_800808_023",
            gray = "none",
            commends = {
                {
                    role = 10037,
                    bubble = "however",
                    state = "however"
                },
                {
                    role = 20007,
                    bubble = "however",
                },
                {
                    soundEffect = "se_bubble_however"
                }
            }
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