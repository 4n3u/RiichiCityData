return {
    title = "story_801413_title",
    desc = "story_801413_desc",
    chapter_id = "801415",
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
                    state = "smile"
                },
                {
                    delay = 1.0
                },
            }
        },
        -- 勤勉之人总能获得主的嘉奖，您的努力经营会得到应有的报偿，队长。
        {
            role = 10034,
            say = "story_801414_001"
        },
    },
}
