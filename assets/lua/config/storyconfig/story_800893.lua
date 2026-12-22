return {
    title = "story_800893_title",
    desc = "story_800893_desc",
    chapter_id = "800893",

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
                    role = 10003,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 10003,
            say = "story_800893_001",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        {
            role = 10003,
            say = "story_800893_002"
        },
        {
            commends = {
                {
                    sayDisplay = false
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