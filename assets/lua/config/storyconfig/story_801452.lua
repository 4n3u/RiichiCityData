return {
    title = "story_801452_title",
    desc = "story_801452_desc",
    chapter_id = "801452",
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
                --     state = "smile"
                -- },
                {
                    delay = 1.0
                },
            }
        },
        -- 对我来说，钢琴并不只是一件乐器，演奏也不是单纯的兴趣爱好或谋生手段。
        {
            role = 10007,
            say = "story_801452_001"
        },
        -- 与其说它们是冰冷的外物，不如说是我感知世界的延伸，或者说，是我身体的一部分。
        {
            role = 10007,
            say = "story_801452_002"
        },
        -- 我曾通过弹奏音符触摸世界的样子，也在如今通过琴声谱写独属于我的世界。
        {
            role = 10007,
            say = "story_801452_003"
        },
        -- 同时，我也将我心底描绘的世界分享给众人倾听，我希望他们能为此感受到快乐，哪怕一丝也好。
        {
            role = 10007,
            say = "story_801452_004"
        },
        -- 嗯，这也是我喜欢医院钢琴师这份工作的原因之一呢。
        {
            role = 10007,
            say = "story_801452_005",
            -- state = "happy"
        },
        -- 如果我的琴声能帮助更多的人……不，哪怕只是多帮助一个人，对我来说就已经是最开心的事。
        {
            role = 10007,
            say = "story_801452_006",
            -- state = "smile"
        },
    },
}
