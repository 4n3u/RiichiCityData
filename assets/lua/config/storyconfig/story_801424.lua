return {
    title = "story_801423_title",
    desc = "story_801423_desc",
    chapter_id = "801424",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    -- 总延时: 1.0秒
    Actors = {
        -- 10014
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
        [10014] = {
            role_id = 10014,
            name = "role_name_10014",
            sex = 1,
            scale = {x = 1,y = 1},
            offset = {x = -60, y = -35}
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
                    role = 10014,
                    fadeIn = 0.5,
                    fadePos = "center"

                },
                -- {
                --     role = 10014,
                --     state = "normal"
                -- },
                {
                    delay = 1.0
                },
            }
        },
        -- 老样子，按照你的心情为我调一杯就好。
        {
            role = 10014,
            say = "story_801424_001"
        },
    },
}
