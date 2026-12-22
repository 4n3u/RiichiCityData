return {
    title = "story_800871_title",
    desc = "story_800871_desc",
    chapter_id = "800871",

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
    },
    StoryStart = {
        {
            commends = {
                {
                    viewColor = {0,0,0,0}
                },
                {
                    sceneColor = {0,0,0,0.75}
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
                {
                    delay = 0.1
                },
                {
                    fadeIn = 0.5,
                    role = 10001,
                    fadePos = "center",
                    state = "YANSU"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10001,
            say = "story_800871_001",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 10001,
            say = "story_800871_002"
        },
        {
            commends = {
                {
                    sayDisplay = false
                },
                {
                    fadeOut = 0.3,
                    role = 10001
                },
                {
                    delay = 0.5
                }
            }
        }
    },
}