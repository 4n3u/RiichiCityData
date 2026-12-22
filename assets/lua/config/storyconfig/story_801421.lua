return {
    title = "story_801421_title",
    desc = "story_801421_desc",
    chapter_id = "801421",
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
        -- 我与酒的第一次缘分，大概是祭典上的御神酒，神的灵力寄居在酒里，饮下便是得到山神的祝福。
        {
            role = 10014,
            say = "story_801421_001"
        },
        -- 那时的我还是个小孩子，自然是不能喝酒的，但仅仅是空气中的酒香，也让我陷入沉醉。
        {
            role = 10014,
            say = "story_801421_002"
        },
        -- 我睡过了整场祭典，最后才被祭典结束的花火炸响声唤醒，哈哈，很丢人吧？
        {
            role = 10014,
            say = "story_801421_003",
            -- state = "happy"
        },
        -- 不过现在的我已经长大了，对于饮酒这方面，我可是很有信心的。
        {
            role = 10014,
            say = "story_801421_004",
            -- state = "smile"
        },
        -- 为我调一杯酒吧？西洋酒的品类我不是很了解，你决定就好。
        {
            role = 10014,
            say = "story_801421_005"
        },
    },
}
