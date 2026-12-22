return {
    title = "story_801443_title",
    desc = "story_801443_desc",
    chapter_id = "801444",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    -- 总延时: 1.0秒
    Actors = {
        -- 10023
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
        [10023] = {
            role_id = 10023,
            name = "role_name_10023",
            sex = 1,
            scale = {x = 0.88,y = 0.88},
            offset = {x = -80, y = 10}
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
                    role = 10023,
                    fadeIn = 0.5,
                    fadePos = "center"

                },
                {
                    role = 10023,
                    state = "smile"
                },
                {
                    delay = 1.0
                },
            }
        },
        -- 生意真不错啊，前辈，没想到你除了麻雀，连调酒的技法都这么出众。
        {
            role = 10023,
            say = "story_801444_001"
        },
    },
}
