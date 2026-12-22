return {
    title = "story_801442_title",
    desc = "story_801442_desc",
    chapter_id = "801442",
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
        -- 茶道、花道，还有咖啡……理事长的工作之外，我会用这些小爱好充盈自己的生活。
        {
            role = 10023,
            say = "story_801442_001"
        },
        -- 做这些的时候，我总会觉得自己远离了外界的纷扰，四周只剩下一方小桌、道具，以及我自己。
        {
            role = 10023,
            say = "story_801442_002"
        },
        -- 正所谓“禅”……便是如此吧？哎呀，不知不觉进入了了不得的境界呢。
        {
            role = 10023,
            say = "story_801442_003",
            state = "happy"
        },
        -- 前辈想要体验的话，我也可以教你哦。找个空闲的时间，由我手把手来，前辈懂的吧？
        {
            role = 10023,
            say = "story_801442_004",
            state = "smile"
        },
    },
}
