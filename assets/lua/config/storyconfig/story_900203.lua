return {
    chapter_id = "900203",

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
        -- 天宫健一
        [20002] = {
            role_id = 20002,
            name = "role_name_20002",
            sex = 2,
            scale = {x = 1.12,y = 1.12},
            offset = {x = 0, y = -30}
        },
    },
    -- 天宫建一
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
                    role = 20002,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                },
            }
        },
        {
            role = 0,
            say = "story_900203_001",
            gray = "false"
        },
        {
            menu = {
                {
                    text = "story_900203_002_1_1",
                    jump = "Story_002_1"
                },
                {
                    text = "story_900203_002_2_1",
                    jump = "Story_002_2"
                },
            }
        }
    },
    Story_002_1 = {
        {
            role = 0,
            say = "story_900203_002_1_2",
            gray = "false"
        },
        {
            role = 0,
            say = "story_900203_002_1_3",
            gray = "false"
        },
    },
    Story_002_2 = {
        {
            role = 0,
            say = "story_900203_002_2_2",
            gray = "false"
        },
        {
            role = 0,
            say = "story_900203_002_2_3",
            gray = "false"
        },
    }
}