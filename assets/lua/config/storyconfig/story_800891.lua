return {
    title = "story_800891_title",
    desc = "story_800891_desc",
    chapter_id = "800891",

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
        -- 东方
        [10003] = {
            role_id = 10003,
            name = "role_name_10003",
            sex = 1,
            scale = {x = 1.1,y = 1.1},
            offset = {x = -20, y = -90}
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
                    fadePos = "left_1",
                    state = "YANSU"
                },
                {
                    fadeIn = 0.5,
                    role = 10003,
                    fadePos = "right_1"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10003,
            say = "story_800891_001",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 10003,
            say = "story_800891_002"
        },
        {
            role = 10001,
            say = "story_800891_003",
            state = "angry"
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
                    fadeOut = 0.3,
                    role = 10003
                },
                {
                    delay = 0.5
                }
            }
        }
    },
}