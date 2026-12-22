return {
    chapter_id = "900202",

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
        -- 不二一气
        [20004] = {
            role_id = 20004,
            name = "role_name_20004",
            sex = 2,
            scale = {x = 0.98,y = 0.98},
            offset = {x = -140, y = -105}
        },
        
    },
    -- 不二一气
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
                    role = 20004,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                },
            }
        },
        {
            role = 0,
            say = "story_900202_001",
            gray = "false"
        },
        {
            menu = {
                {
                    text = "story_900202_002_1_1",
                    jump = "Story_002_1"
                },
                {
                    text = "story_900202_002_2_1",
                    jump = "Story_002_2"
                },
            }
        }
    },
    Story_002_1 = {
        {
            role = 0,
            say = "story_900202_002_1_2",
            gray = "false"
        },
        {
            role = 0,
            say = "story_900202_002_1_3",
            gray = "false"
        },
    },
    Story_002_2 = {
        {
            role = 0,
            say = "story_900202_002_2_2",
            gray = "false"
        },
        {
            role = 0,
            say = "story_900202_002_2_3",
            gray = "false"
        },
    }
}