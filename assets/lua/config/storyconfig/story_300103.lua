return {
    title = "story_300103_title",
    desc = "story_300103_desc",
    chapter_id = "300103",
    -- Controller = "MoStoryCtrl",

    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },

    Actors = {
        [0] = {
            role_id = 0,
            sex = 2
        },
        -- DORADORA
        [30000] = {
            role_id = 30000,
            name = "story_role_name_6",
            sex = 1,
            custom = "npc_30000"
        }
    },

    StoryStart = {
        -- 入场 - 黑屏处理
        {
            commends = {
                {
                    setSayDialog = "GuideSayDialog",
                },
                {
                    bgm = "bgm_daily",
                    time = 2
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "bg_entry",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 1.7
                }
            }
        },
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 30000,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 30000,
            say = "story_300103_001",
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
            role = 30000,
            say = "story_300103_002",
            nameInject = true,
        },
        -- 做一个黑屏的退场
        {
            commends = {
                {
                    fadeOut = 0.3,
                    role = 30000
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