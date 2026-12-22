return {
    title = "story_801453_title",
    desc = "story_801453_desc",
    chapter_id = "801455",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    -- 总延时: 1.0秒
    Actors = {
        -- 10007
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
        [10007] = {
            role_id = 10007,
            name = "role_name_10007",
            sex = 1,
            scale = {x = 1.1,y = 1.1},
            offset = {x = -80, y = -50}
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
                    role = 10007,
                    fadeIn = 0.5,
                    fadePos = "center"
                },
                -- {
                --     role = 10007,
                --     state = "happy"
                -- },
                {
                    delay = 1.0
                },
            }
        },
        -- 再给我一杯漂亮的酒吧，队长。希望它像今早初绽的百合一样美丽。
        {
            role = 10007,
            say = "story_801454_001",
            -- state = "happy"
        },
    },
}
