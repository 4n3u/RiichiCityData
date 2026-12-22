return {
    title = "story_800895_title",
    desc = "story_800895_desc",
    chapter_id = "800895",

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
            }
        },
        {
            role = 0,
            say = "story_800895_001",
            commends = {
                {
                    sayDisplay = true
                }
            }
        },
        {
            menu = {
                {
                    text = "story_800895_002",
                    jump = "Story_003"
                },
                {
                    text = "story_800895_002",
                    jump = "Story_003"
                },
            }
        }
    },
    Story_003 = {
        {
            role = 0,
            say = "story_800895_003"
        },
    }
}