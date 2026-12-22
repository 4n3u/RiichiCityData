return {
    title = "story_801433_title",
    desc = "story_801433_desc",
    chapter_id = "801435",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    -- 总延时: 1.0秒
    Actors = {
        -- 10010
        -- 旁白
        [0] = {
            role_id = 0,
            sex = 2
        },
        [1] = {
            role_id = 0,
            sex = 2,
            name = "player_name",
        },
        [10010] = {
            role_id = 10010,
            name = "role_name_10010",
            sex = 1,
            scale = {x = 1.1,y = 1.1},
            offset = {x = -30, y = -60}
        },
    },
    StoryStart = {
        {
            commends = {
                {
                    viewColor = { 0, 0, 0, 0.0 }
                },
                {
                    sceneColor = { 0, 0, 0, 0.75 }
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
                    role = 10010,
                    fadeIn = 0.5,
                    fadePos = "center"
                },
                -- {
                --     role = 10010,
                --     state = "smile"
                -- },
                {
                    delay = 1.0
                },
            }
        },
        -- 呵呵，爱丽丝的咨询费可是不便宜的，这次免费给你建议，可要好好感谢爱丽丝哦？
        {
            role = 10010,
            say = "story_801435_001",
            -- state = "happy"
        },
    },
}
