return {
    title = "story_800828_title",
    desc = "story_800828_desc",
    chapter_id = "800828",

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
        -- 密涅瓦
        [30011] = {
            role_id = 30011,
            sex = 1,
            name = "story_role_name_30011",
        },
        -- 绘芽子
        [10036] = {
            role_id = 10036,
            sex = 1,
            name = "role_nmae_10036",
            scale = {x = 1,y = 1},
            offset = {x = -50, y = -70}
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
                -- mark：密涅瓦
                {
                    scene = "cg_300101_3",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
                {
                    fadeIn = 0,
                    role = 10036,
                    fadePos = "left_4",
                    state = "smile",
                    subState = "KAIXIN"
                },
                {
                    move = "left_2",
                    role = 10036,
                    time = 1
                },
                {
                    delay = 1.5
                },
                {
                    move = "center",
                    role = 10036,
                    time = 1
                },
                {
                    delay = 1.5
                }
            }
        },
        {
            role = 10036,
            say = "story_800828_001",
            bubble = "happy",
            commends = {
                {
                    soundEffect = "se_bubble_happy"
                },
                {
                    sayDisplay = true
                },
                {
                    uiDisplay = true
                },
                {
                    bgm = "amb_furnace_room",
                    time = 2
                }
            }
        },
        {
            role = 30011,
            say = "story_800828_002"
        },
        {
            role = 30011,
            say = "story_800828_003"
        },
        {
            role = 30011,
            say = "story_800828_004"
        },
        {
            role = 30011,
            say = "story_800828_005"
        },
        {
            role = 10036,
            say = "story_800828_006",
            subState = "JINGYA"
        },
        {
            role = 10036,
            say = "story_800828_007",
        },
        {
            role = 10036,
            say = "story_800828_008",
            subState = "shy"
        },
        {
            role = 30011,
            say = "story_800828_009"
        },
        {
            role = 30011,
            say = "story_800828_010"
        },
        {
            role = 10036,
            say = "story_800828_011",
            subState = "BIXIN"
        },
        {
            role = 10036,
            say = "story_800828_012"
        },
        {
            role = 10036,
            say = "story_800828_013"
        },
        {
            role = 30011,
            say = "story_800828_014",
            commends = {
                {
                    role = 10036,
                    subState = "smile"
                }
            }
        },
        {
            role = 10036,
            say = "story_800828_015"
        },
        {
            role = 10036,
            say = "story_800828_016"
        },
        {
            role = 10036,
            say = "story_800828_017",
            subState = "smile"
        },
        {
            role = 10036,
            say = "story_800828_018",
            subState = "smile"
        },
        {
            role = 10036,
            say = "story_800828_019"
        },
        {
            role = 10036,
            say = "story_800828_020"
        },
        {
            role = 30011,
            say = "story_800828_021"
        },
        {
            role = 30011,
            say = "story_800828_022"
        },
        {
            role = 30011,
            say = "story_800828_023"
        },
        {
            role = 10036,
            say = "story_800828_024",
            subState = "KAIXIN"
        },
        {
            role = 30011,
            say = "story_800828_025"
        },
        {
            role = 10036,
            say = "story_800828_026",
            subState = "smile"
        },
        {
            role = 10036,
            say = "story_800828_027"
        },
        {
            role = 10036,
            say = "story_800828_028"
        },
        {
            role = 30011,
            say = "story_800828_029"
        },
        {
            role = 30011,
            say = "story_800828_030"
        },
        {
            role = 30011,
            say = "story_800828_031"
        },
        {
            role = 30011,
            say = "story_800828_032"
        },
        -- 黑屏
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 10036
                },
                {
                    scene = "black",
                    transition = "black",
                    time = 1
                },
                {
                    sayDisplay = false
                },
                {
                    delay = 1
                },
                {
                    setSayDialog = "NarrationSayDialog"
                },
                {
                    delay = 0.2
                }
            }
        },
        {
            role = 30011,
            say = "story_800828_033",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
    },
}