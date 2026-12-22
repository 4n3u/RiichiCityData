return {
    title = "story_300119_title",
    desc = "story_300119_desc",
    chapter_id = "300119",
    -- Controller = "MoStoryCtrl",

    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    Actors = {
        -- DORADORA
        [30000] = {
            role_id = 30000,
            name = "story_role_name_6",
            sex = 1,
            custom = "npc_30000"
        },
        [0] = {
            role_id = 0,
            sex = 2
        },
    },

    StoryStart = {
        -- 入场
        {
            commends = {
                {
                    setSayDialog = "GuideSayDialog",
                },
                {
                    bgm = "bgm_music_room",
                    time = 2
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    scene = "bg_touhou_mahjong",
                    transition = "blur",
                    time = 2
                },
                {
                    delay = 2
                },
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
            say = "story_300119_001",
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
            role = 10001,
            say = "story_300119_002"
        },
        {
            role = 10001,
            say = "story_300119_003"
        },
        {
            role = 30000,
            say = "story_300119_004"
        },
        {
            role = 30000,
            say = "story_300119_005"
        },
        {
            role = 30000,
            say = "story_300119_006"
        },
        {
            role = 10001,
            say = "story_300119_007"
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
                    scene = "black",
                    transition = "black",
                    time = 1.5
                },
                {
                    pauseBgm = true,
                    time = 2
                },
                {
                    delay = 2
                }
            }
        }
    }
}