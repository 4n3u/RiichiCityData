return {
    title = "story_801402_title",
    desc = "story_801402_desc",
    chapter_id = "801402",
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
        -- 人们似乎总对调酒师怀有一些奇怪的误解，譬如酒量很好之类。
        {
            role = 10050,
            say = "story_801402_001"
        },
        -- 甚至有一些顾客，会十分好心地为调酒师也点一杯酒，每当这时，总让人有些哭笑不得。
        {
            role = 10050,
            say = "story_801402_002"
        },
        -- 其实，调酒师在工作时是禁止大量饮酒的哦，毕竟这是一门精细的手艺活呢。
        {
            role = 10050,
            say = "story_801402_003",
            state = "smile"
        },
        -- 要是自己先醉醺醺了，连调酒器都握不稳，还怎能为顾客呈上最好的享受呢？
        {
            role = 10050,
            say = "story_801402_004",
            state = "happy"
        },
    },
}
