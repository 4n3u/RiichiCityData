return {
    title = "story_801453_title",
    desc = "story_801453_desc",
    chapter_id = "801453",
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
        -- 我啊，现在很喜欢出去旅行呢。
        {
            role = 10007,
            say = "story_801453_001"
        },
        -- 这个世界很大，每个地方都有属于自己的风土人情，有属于自己的音乐和美食。
        {
            role = 10007,
            say = "story_801453_002"
        },
        -- 我喜欢去听那些让人耳目一新的音乐，喜欢品尝那些别出心裁的美食，也喜欢嗅闻独具特色的花香。
        {
            role = 10007,
            say = "story_801453_003"
        },
        -- 不过，我最喜欢的，果然还是用这双眼看遍世界上不同的风景，看尽这个世界的千种模样。
        {
            role = 10007,
            say = "story_801453_004",
            -- state = "happy"
        },
        -- 队长，如果你以后有时间的话，要不要和我一起出去旅行呢？
        {
            role = 10007,
            say = "story_801453_005",
            -- state = "smile"
        },
        -- 我听说队长曾经周游世界各地，如果队长能够做我的旅伴的话，我想那绝对是最棒一次的旅程。
        {
            role = 10007,
            say = "story_801453_006",
            -- state = "happy"
        },
    },
}
