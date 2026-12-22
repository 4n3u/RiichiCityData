return {
    title = "story_801412_title",
    desc = "story_801412_desc",
    chapter_id = "801412",
    GlobalPath = {
        ImgPath = "../storyImg",
        AudioPath = "storyBgm",
        EffectPath = "storyBgm"
    },
    -- 总延时: 1.0秒
    Actors = {
        -- 10034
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
        [10034] = {
            role_id = 10034,
            name = "role_name_10034",
            sex = 1,
            scale = {x = 0.9,y = 0.9},
            offset = {x = -140, y = -20}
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
                    role = 10034,
                    fadeIn = 0.5,
                    fadePos = "center"
                },
                {
                    role = 10034,
                    state = "normal"
                },
                {
                    delay = 1.0
                },
            }
        },
        -- 作为圣教的修女，我的日常除了祈福，也包括在忏悔室倾听信徒的告解。
        {
            role = 10034,
            say = "story_801412_001"
        },
        -- 这并非表面看上去那么容易，世间恶业往往超出想象，我亦时时感叹尘世罪孽良多。
        {
            role = 10034,
            say = "story_801412_002",
            state = "however"
        },
        -- 但正因如此，我才应更加虔诚地祈祷，更悉心地代主为诚心忏悔者施以宽恕。
        {
            role = 10034,
            say = "story_801412_003",
            state = "smile"
        },
        -- 此般罪躯苟活于此，若能为世间带去善果一二，便也不负主的宽容了吧。
        {
            role = 10034,
            say = "story_801412_004"
        },
    },
}
