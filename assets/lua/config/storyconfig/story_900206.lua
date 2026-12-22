return {
    chapter_id = "900206",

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
        -- 小仓奏
        [10021] = {
            role_id = 10021,
            name = "role_name_10021",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -100, y = -55}
        },
    },
    -- 小仓奏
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
                    setSayDialog = "GuideSayDialog"
                },
                {
                    uiDisplay = false
                },
                {
                    sayDisplay = false
                },
                {
                    fadeIn = 0.5,
                    role = 10021,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 0,
            say = "story_900206_001",
            gray = "false"
        },
        {
            menu = {
                {
                    text = "story_900206_002_1_1",
                    jump = "Story_002_1"
                },
                {
                    text = "story_900206_002_2_1",
                    jump = "Story_002_2"
                },
            }
        }
    },
    Story_002_1 = {
        {
            role = 0,
            say = "story_900206_002_1_2",
            gray = "false"
        },
        {
            role = 0,
            say = "story_900206_002_1_3",
            gray = "false"
        },
    },
    Story_002_2 = {
        {
            role = 0,
            say = "story_900206_002_2_2",
            gray = "false"
        },
        {
            role = 0,
            say = "story_900206_002_2_3",
            gray = "false"
        },
    }
}