return {
    title = "story_801443_title",
    desc = "story_801443_desc",
    chapter_id = "801445",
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
                    state = "happy"
                },
                {
                    delay = 1.0
                },
            }
        },
        -- “天才调酒师”什么的，读起来还蛮顺口的，不如以后也这样称呼前辈吧？
        {
            role = 10023,
            say = "story_801445_001",
            state = "happy"
        },
    },
}
