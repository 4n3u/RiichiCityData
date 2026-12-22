return {
    chapter_id = "900201",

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
        -- 爱丽丝
        [10010] = {
            role_id = 10010,
            name = "role_name_10010",
            sex = 1,
            scale = {x = 1.1,y = 1.1},
            offset = {x = -30, y = -60}
        },
    },
    -- 爱丽丝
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
                    role = 10010,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                },
            }
        },
        {
            role = 0,
            say = "story_900201_001",
            gray = "false"
        },
        {
            menu = {
                {
                    text = "story_900201_002_1_1",
                    jump = "Story_002_1"
                },
                {
                    text = "story_900201_002_2_1",
                    jump = "Story_002_2"
                },
            }
        }
    },
    Story_002_1 = {
        {
            role = 0,
            say = "story_900201_002_1_2",
            gray = "false"
        },
        {
            role = 0,
            say = "story_900201_002_1_3",
            gray = "false"
        },
    },
    Story_002_2 = {
        {
            role = 0,
            say = "story_900201_002_2_2",
            gray = "false"
        },
        {
            role = 0,
            say = "story_900201_002_2_3",
            gray = "false"
        },
    }
}