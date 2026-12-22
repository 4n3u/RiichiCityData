return {
    title = "story_801433_title",
    desc = "story_801433_desc",
    chapter_id = "801433",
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
                --     state = "happy"
                -- },
                {
                    delay = 1.0
                },
            }
        },
        -- 真让人惊讶……你的水平，真的只是个业余调酒师吗？
        {
            role = 10010,
            say = "story_801433_001"
        },
        -- 味道的平衡感已经完全不输专业调酒师了，如果你继续在这干下去，其他酒吧都要歇业了吧。
        {
            role = 10010,
            say = "story_801433_002",
            -- state = "normal"
        },
        -- 莫非，你其实是调酒天才之类的？
        {
            role = 10010,
            say = "story_801433_003"
        },
        -- 嘛，当然，单纯只是调酒的天才，和爱丽丝这种全能型天才还是没法比的。
        {
            role = 10010,
            say = "story_801433_004",
            -- state = "happy"
        },
        -- 决定了，下次就请你来当爱丽丝的私人调酒师好了。
        {
            role = 10010,
            say = "story_801433_005",
            -- state = "smile"
        },
        -- 放心，工资绝对丰厚，不会让你失望的。
        {
            role = 10010,
            say = "story_801433_006"
        },
    },
}
