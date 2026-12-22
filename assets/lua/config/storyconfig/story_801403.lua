return {
    title = "story_801403_title",
    desc = "story_801403_desc",
    chapter_id = "801403",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    -- 总延时: 1.0秒
    Actors = {
        -- 10050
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
        [10050] = {
            role_id = 10050,
            name = "role_name_10050",
            sex = 1,
            scale = {x = 1, y = 1},
            offset = {x = -130, y = -70}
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
                    role = 10050,
                    fadeIn = 0.5,
                    fadePos = "center"

                },
                {
                    role = 10050,
                    state = "NANGUO"
                },
                {
                    delay = 1.0
                },
            }
        },
        -- 今夜除了我，还有别的客人要招待么？真希望你能多分出一点时间来，单独陪我一会儿呢。
        {
            role = 10050,
            say = "story_801403_001",
            state = "NANGUO"
        },
        -- 而不是现在这样，精打细算地把每一小时都拆开来，迫切地做着不同的事……就像我一样。
        {
            role = 10050,
            say = "story_801403_002"
        },
        -- 嗯……酒意似乎有些上头了，说了一些软弱的话呢。
        {
            role = 10050,
            say = "story_801403_003",
            state = "happy"
        },
        -- 呵呵呵……这就是生活啊。
        {
            role = 10050,
            say = "story_801403_004"
        },
        -- 我们努力地完成那些琐碎的工作，不就是为了拥有这一刻的闲散日常吗？
        {
            role = 10050,
            say = "story_801403_005"
        },
        -- 再为我来一杯吧，什么都好，只要是你调的……
        {
            role = 10050,
            say = "story_801403_006",
            state = "smile"
        },
    },
}
