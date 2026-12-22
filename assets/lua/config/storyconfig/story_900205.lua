return {
    chapter_id = "900205",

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
        -- 葵 - 觉醒
        [1002901] = {
            role_id = 10029,
            skin_id = 1002901,
            name = "role_name_10029",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -60, y = -80}
        },
    },
    -- 葵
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
                    delay = 0.2
                },
            }
        },
        {
            role = 0,
            say = "story_900205_001",
            gray = "false"
        },
        {
            menu = {
                {
                    text = "story_900205_002_1_1",
                    jump = "Story_002_1"
                },
                {
                    text = "story_900205_002_2_1",
                    jump = "Story_002_2"
                },
            }
        }
    },
    Story_002_1 = {
        {
            commends = {
                {
                    fadeIn = 0.5,
                    role = 1002901,
                    fadePos = "center"
                },
                {
                    delay = 0.7
                }
            }
        },
        {
            role = 0,
            say = "story_900205_002_1_2",
            gray = "false"
        },
        {
            role = 0,
            say = "story_900205_002_1_3",
            gray = "false"
        },
    },
    Story_002_2 = {
        {
            role = 0,
            say = "story_900205_002_2_2"
        },
        {
            role = 0,
            say = "story_900205_002_2_3"
        },
    }
}