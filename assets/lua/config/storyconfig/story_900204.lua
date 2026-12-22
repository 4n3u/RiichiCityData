return {
    chapter_id = "900204",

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
        -- 吸血鬼，状态切换
        [10012] = {
            role_id = 10012,
            name = "role_name_10012",
            sex = 1,
            model = 1,
            scale = {x = 1.2,y = 1.2},
            offset = {x = -10, y = -120}
        },
    },
    -- 吸血鬼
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
                    role = 10012,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                },
            }
        },
        {
            role = 0,
            say = "story_900204_001",
            gray = "false"
        },
        {
            menu = {
                {
                    text = "story_900204_002_1_1",
                    jump = "Story_002_1"
                },
                {
                    text = "story_900204_002_2_1",
                    jump = "Story_002_2"
                },
            }
        }
    },
    Story_002_1 = {
        {
            role = 0,
            say = "story_900204_002_1_2",
            gray = "false"
        },
        {
            role = 0,
            say = "story_900204_002_1_3",
            gray = "false"
        },
    },
    Story_002_2 = {
        {
            role = 0,
            say = "story_900204_002_2_2",
            gray = "false"
        },
        {
            role = 0,
            say = "story_900204_002_2_3",
            gray = "false"
        },
    }
}